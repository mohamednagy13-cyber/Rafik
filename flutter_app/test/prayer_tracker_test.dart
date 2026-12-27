import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/screens/prayer_tracker_screen.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/state/prayer_log.dart';
import 'package:umrah_duas/widgets/prayer_marks.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

DateTime _yesterday(AppController c) {
  final d = c.prayerDay;
  return DateTime(d.year, d.month, d.day - 1);
}

void main() {
  setUpAll(() => loadFonts(robotoPath));

  group('the log', () {
    final day = DateTime(2026, 12, 27);
    late PrayerLog log;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      log = PrayerLog();
      await log.load();
    });

    test('an unmarked prayer is not one to make up', () {
      expect(log.marks(day), everyElement(PrayerMark.none));
      expect(log.totalToMakeUp, 0);
    });

    test('missed adds one to make up; changing the mark takes it off', () async {
      await log.setMark(day, 0, PrayerMark.missed);
      await log.setMark(day, 0, PrayerMark.missed);
      expect(log.toMakeUp(0), 1);
      await log.setMark(day, 0, PrayerMark.prayed);
      expect(log.toMakeUp(0), 0);
      // Made up already: taking the mark back does not go below zero.
      await log.setMark(day, 1, PrayerMark.missed);
      await log.madeUpOne(1);
      await log.setMark(day, 1, PrayerMark.none);
      expect(log.toMakeUp(1), 0);
    });

    test('a day off fills only what is unmarked and adds nothing', () async {
      await log.setMark(day, 0, PrayerMark.prayed);
      await log.setMark(day, 1, PrayerMark.missed);
      await log.setDayOff(day, true);
      expect(log.marks(day), [
        PrayerMark.prayed,
        PrayerMark.missed,
        ...List.filled(3, PrayerMark.notRequired),
      ]);
      expect(log.totalToMakeUp, 1);
      await log.setDayOff(day, false);
      expect(log.mark(day, 4), PrayerMark.none);
      expect(log.mark(day, 0), PrayerMark.prayed);
    });

    test('is kept, with a period added', () async {
      await log.setMark(day, 4, PrayerMark.prayed);
      await log.addDaysToMakeUp(30);
      await log.setToMakeUp(2, 7);
      final again = PrayerLog();
      await again.load();
      expect(again.mark(day, 4), PrayerMark.prayed);
      expect([for (var i = 0; i < 5; i++) again.toMakeUp(i)],
          [30, 30, 7, 30, 30]);
    });

    test('what cannot be read is dropped, the rest stays', () async {
      SharedPreferences.setMockInitialValues({
        'rafik_prayer_log_v1':
            '{"days":{"2026-12-27":"pp...","2026-12-26":"zz","x":"ppppp"},'
                '"toMakeUp":[1,2]}',
      });
      await log.load();
      expect(log.mark(day, 1), PrayerMark.prayed);
      expect(log.marks(DateTime(2026, 12, 26)),
          everyElement(PrayerMark.none));
      expect(log.totalToMakeUp, 0);
      SharedPreferences.setMockInitialValues({'rafik_prayer_log_v1': '[]'});
      await log.load();
      expect(log.mark(day, 1), PrayerMark.none);
    });
  });

  testWidgets('the day runs from Fajr to Fajr, and pairs open together', (
    tester,
  ) async {
    final c = await startController(tester);
    final now = c.selectedCityNow;
    final today = c.prayerDay;
    expect(now.isBefore(c.prayerScheduleFor(today).fajr), isFalse);
    expect(
      now.isBefore(
        c.prayerScheduleFor(DateTime(today.year, today.month, today.day + 1))
            .fajr,
      ),
      isTrue,
    );
    expect(c.canMarkPrayer(today, 0), isTrue);
    expect(c.canMarkPrayer(today, 2), c.canMarkPrayer(today, 1));
    expect(c.canMarkPrayer(today, 4), c.canMarkPrayer(today, 3));
    expect(c.canMarkPrayer(_yesterday(c), 4), isTrue);
    expect(
      c.canMarkPrayer(DateTime(today.year, today.month, today.day + 1), 0),
      isFalse,
    );
  });

  testWidgets('one touch on Today marks a prayer, another takes it back', (
    tester,
  ) async {
    final c = await startController(tester);
    await showScreen(tester, c, () => TodayPrayersCard(controller: c));
    final fajr = find.byKey(const ValueKey('today-prayer-0'));
    await tester.tap(fajr);
    await tester.pumpAndSettle();
    expect(c.prayerLog.mark(c.prayerDay, 0), PrayerMark.prayed);
    await tester.tap(fajr);
    await tester.pumpAndSettle();
    expect(c.prayerLog.mark(c.prayerDay, 0), PrayerMark.none);
    // A missed one opens the full screen instead of changing the count.
    await c.prayerLog.setMark(c.prayerDay, 0, PrayerMark.missed);
    await tester.pumpAndSettle();
    await tester.tap(fajr);
    await tester.pumpAndSettle();
    expect(find.byType(PrayerTrackerScreen), findsOneWidget);
    expect(c.prayerLog.toMakeUp(0), 1);
  });

  for (final (lang, size) in [
    (AppLang.en, const Size(320, 640)),
    (AppLang.id, const Size(320, 640)),
    (AppLang.ar, const Size(360, 740)),
    (AppLang.ur, const Size(320, 640)),
  ]) {
    testWidgets('marks a past day and makes a prayer up (${lang.code})', (
      tester,
    ) async {
      final c = await startController(tester, {'umrah_app_lang': lang.code});
      await showScreen(
        tester,
        c,
        () => PrayerTrackerScreen(controller: c),
        lang: lang,
        size: size,
        inScaffold: false,
      );
      final l10n = lang.l10n;
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip(l10n.trackerPreviousWeek));
      await tester.pumpAndSettle();
      final t = c.prayerDay;
      final day = DateTime(t.year, t.month, t.day - 7);
      await tester.tap(find.byKey(const ValueKey('missed-0')));
      await tester.tap(find.byKey(const ValueKey('prayed-1')));
      await tester.pumpAndSettle();
      expect(c.prayerLog.mark(day, 0), PrayerMark.missed);
      expect(c.prayerLog.mark(day, 1), PrayerMark.prayed);

      final list = find.byType(Scrollable).last;
      final add = find.text(l10n.qadaAddPeriod);
      await tester.scrollUntilVisible(add, 150, scrollable: list);
      await tester.pumpAndSettle();
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      // As an Arabic keyboard types it.
      await tester.enterText(find.byType(TextField), '١٠');
      await tester.tap(find.text(l10n.save));
      await tester.pumpAndSettle();
      expect(c.prayerLog.toMakeUp(0), 11);
      expect(c.prayerLog.toMakeUp(4), 10);

      final made = find.byKey(const ValueKey('made-up-0'));
      await tester.ensureVisible(made);
      await tester.pumpAndSettle();
      await tester.tap(made);
      await tester.pumpAndSettle();
      expect(c.prayerLog.toMakeUp(0), 10);
      expect(tester.takeException(), isNull);
    });
  }
}
