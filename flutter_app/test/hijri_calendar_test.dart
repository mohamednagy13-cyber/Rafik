import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/hijri_month.dart';
import 'package:umrah_duas/models/islamic_days.dart';
import 'package:umrah_duas/screens/hijri_calendar_screen.dart';
import 'package:umrah_duas/screens/home_screen.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';
import 'package:umrah_duas/services/umm_al_qura.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/state/fasting_reminders.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

void main() {
  setUpAll(() => loadFonts(robotoPath));

  group('the month', () {
    test('agrees with the app\'s Hijri date in every year of the list', () {
      for (final adjust in [-2, 0, 2]) {
        var month = HijriMonth.of(DateTime(2020), adjustment: adjust);
        while (month.year < 1500) {
          expect(month.length, anyOf(29, 30));
          for (final d in [1, 2, 15, month.length]) {
            final h = PrayerCalculator.gregorianToHijri(
              month.date(d),
              adjustment: adjust,
            );
            expect((h.year, h.month, h.day), (month.year, month.month, d));
          }
          expect(daysBetween(month.firstDay, month.next.firstDay), month.length);
          expect(month.next.previous.firstDay, month.firstDay);
          month = month.next;
        }
      }
    });
  });

  group('the Umm al-Qura calendar', () {
    test('gives the dates that Saudi Arabia published', () {
      for (final (date, year, month, day) in [
        (DateTime(2024, 3, 11), 1445, 9, 1),
        (DateTime(2025, 3, 1), 1446, 9, 1),
        (DateTime(2025, 6, 6), 1446, 12, 10),
        (DateTime(2026, 2, 18), 1447, 9, 1),
        (DateTime(2026, 6, 16), 1448, 1, 1),
        (DateTime(2026, 12, 28), 1448, 7, 19),
        (DateTime(2027, 2, 8), 1448, 9, 1),
      ]) {
        final h = PrayerCalculator.gregorianToHijri(date);
        expect((h.year, h.month, h.day), (year, month, day), reason: '$date');
      }
    });

    test('is the same list on Android, iPhone and the watch', () {
      for (final (path, start) in [
        (
          'android/app/src/main/kotlin/com/umrahduas/umrah_duas/'
              'PrayerTimeEngine.kt',
          'UMM_AL_QURA_LONG_MONTHS = intArrayOf(',
        ),
        ('ios/Shared/PrayerTimeEngine.swift', 'ummAlQuraLongMonths: [Int] = ['),
      ]) {
        final source = File(path).readAsStringSync();
        expect(source, contains('= ${UmmAlQura.firstDay}'), reason: path);
        expect(source, contains('= ${UmmAlQura.firstYear}'), reason: path);
        final list = source.substring(source.indexOf(start) + start.length);
        final years = RegExp('0x([0-9A-F]{3}),')
            .allMatches(list)
            .map((m) => int.parse(m[1]!, radix: 16));
        expect(years, UmmAlQura.longMonths, reason: path);
      }
    });
  });

  group('recommended fasts', () {
    DateTime day(int month, int d) => HijriMonth(1448, month).date(d);

    test('are never set in Ramadan, on Eid or in the days of Tashriq', () {
      for (var i = 0; i < 3000; i++) {
        final date = DateTime(2026, 1, 1 + i);
        final h = PrayerCalculator.gregorianToHijri(date);
        if (h.month == 9 ||
            (h.month == 10 && h.day == 1) ||
            (h.month == 12 && h.day >= 10 && h.day <= 13)) {
          expect(FastKind.on(date), isNull, reason: '$date');
        }
      }
    });

    test('name the strongest reason', () {
      expect(FastKind.on(day(12, 9)), FastKind.arafah);
      expect(FastKind.on(day(1, 9)), FastKind.tasua);
      expect(FastKind.on(day(1, 10)), FastKind.ashura);
      expect(FastKind.on(day(10, 2)), FastKind.shawwal);
      expect(FastKind.on(day(7, 13)), FastKind.white);
      expect(FastKind.on(day(12, 13)), isNull);
      expect(FastKind.on(day(12, 14)), FastKind.white);
      // 27 December 2026 is a Sunday, 18 Rajab.
      expect(FastKind.on(DateTime(2026, 12, 27)), isNull);
      expect(FastKind.on(DateTime(2026, 12, 28)), FastKind.weekly);
      expect(FastKind.on(DateTime(2026, 12, 31)), FastKind.weekly);
    });

    test('move with the Hijri correction', () {
      final arafah = day(12, 9);
      expect(
        FastKind.on(
          DateTime(arafah.year, arafah.month, arafah.day - 1),
          adjustment: 1,
        ),
        FastKind.arafah,
      );
    });
  });

  test('what comes next, in order, today included', () {
    final next = Occasion.comingUp(DateTime(2026, 12, 27, 15));
    expect(next.map((o) => o.occasion), [
      Occasion.ramadan,
      Occasion.lastTenNights,
      Occasion.eidAlFitr,
      Occasion.sixOfShawwal,
      Occasion.dhulHijjahTen,
    ]);
    expect(next.first.date, DateTime(2027, 2, 8));
    expect(
      Occasion.comingUp(DateTime(2027, 2, 8, 23)).first.occasion,
      Occasion.ramadan,
    );
  });

  group('reminders', () {
    final calls = <MethodCall>[];

    // Not widget tests: their clock never lets Android's answer through.
    Future<AppController> start([Map<String, Object> prefs = const {}]) async {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.umrahduas/native_android'),
        (call) async {
          calls.add(call);
          return call.method.startsWith('consume') ? null : true;
        },
      );
      SharedPreferences.setMockInitialValues(prefs);
      final c = AppController();
      await c.init();
      await pumpEventQueue();
      return c;
    }

    test('each switch asks for its own days', () async {
      final r = (await start()).fastingReminders;
      final today = DateTime(2026, 12, 27);
      expect(r.upcoming(today), isEmpty);

      await r.update(weekly: true, hijriAdjustment: 0);
      final weekly = r.upcoming(today);
      expect(weekly.map((f) => f.kind).toSet(), {FastKind.weekly});
      expect(
        weekly.map((f) => f.date.weekday).toSet(),
        {DateTime.monday, DateTime.thursday},
      );
      // A white Monday is still a Monday.
      expect(
        weekly.where((f) => FastKind.on(f.date) == FastKind.white).length,
        greaterThan(3),
      );

      await r.update(weekly: false, special: true, hijriAdjustment: 0);
      expect(r.upcoming(today).map((f) => f.kind), [
        FastKind.shawwal,
        FastKind.arafah,
        FastKind.tasua,
        FastKind.ashura,
      ]);

      await r.update(white: true, hijriAdjustment: 0);
      final again = FastingReminders();
      await again.load();
      expect((again.weekly, again.white, again.special), (false, true, true));
    });

    test('Android gets the list, and again after a correction', () async {
      final c = await start({
        'rafik_fast_rem_special_v1': true,
        'rafik_fast_rem_h_v1': 19,
      });
      Map<dynamic, dynamic> sent() => calls
          .lastWhere((c) => c.method == 'scheduleFastingReminders')
          .arguments as Map;
      final before = sent();
      expect((before['hour'], before['minute']), (19, 0));
      expect(
        before['fasts'],
        everyElement(matches(r'^\d{4}-\d\d-\d\d [a-z]+$')),
      );
      expect((before['fasts'] as List).length, greaterThanOrEqualTo(3));
      await c.setHijriAdjustment(1);
      expect(sent()['fasts'], isNot(before['fasts']));
    });
  });

  testWidgets('a notification opens the calendar', (tester) async {
    final c = await startController(tester);
    await showScreen(tester, c, () => HomeScreen(controller: c),
        inScaffold: false);
    c.onNavigateToTab!('hijri');
    await tester.pumpAndSettle();
    expect(find.byType(HijriCalendarScreen), findsOneWidget);
  });

  for (final (lang, size) in [
    (AppLang.en, const Size(320, 640)),
    (AppLang.id, const Size(320, 640)),
    (AppLang.ar, const Size(360, 740)),
    (AppLang.ur, const Size(320, 640)),
  ]) {
    testWidgets('the calendar fits and shows a year of days (${lang.code})', (
      tester,
    ) async {
      final c = await startController(tester, {'umrah_app_lang': lang.code});
      await showScreen(
        tester,
        c,
        () => HijriCalendarScreen(controller: c),
        lang: lang,
        // Narrow as the phone, and tall enough to build the day's notes.
        size: Size(size.width, 1000),
        inScaffold: false,
      );
      final l10n = lang.l10n;
      final list = find.byType(Scrollable).first;
      final seen = <String>{};
      for (var i = 0; i < 12; i++) {
        for (final d in [1, 9, 10, 11, 14, 21]) {
          await tester.tap(find.byKey(ValueKey('hijri-$d')));
          await tester.pumpAndSettle();
          for (final o in Occasion.values) {
            if (find.text(o.note(l10n)).evaluate().isNotEmpty) {
              seen.add(o.name);
            }
          }
          expect(tester.takeException(), isNull);
        }
        await tester.tap(find.byTooltip(l10n.calendarNextMonth));
        await tester.pumpAndSettle();
      }
      expect(seen, containsAll(['newYear', 'arafah', 'eidAlAdha', 'tashriq']));

      await tester.tap(find.text(l10n.calendarToday));
      await tester.pumpAndSettle();
      expect(
        find.text(c.hijriToday.format(lang)),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(find.text(l10n.fastWhite), 150,
          scrollable: list);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.fastWhite).last);
      await tester.pumpAndSettle();
      expect(c.fastingReminders.white, isTrue);
      final forward = find.byTooltip(l10n.calendarDayForward);
      await tester.scrollUntilVisible(forward, 150, scrollable: list);
      await tester.pumpAndSettle();
      final before = c.hijriToday;
      await tester.tap(forward);
      await tester.pumpAndSettle();
      expect(c.hijriToday, isNot(before));
      expect(tester.takeException(), isNull);
    });
  }
}
