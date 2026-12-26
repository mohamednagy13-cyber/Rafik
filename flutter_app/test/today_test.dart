import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/models/umrah_step.dart';
import 'package:umrah_duas/screens/home_screen.dart';
import 'package:umrah_duas/screens/today_tab.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';
import 'package:umrah_duas/widgets/prayer_day_arc.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

PrayerSchedule _makkah([List<int> adjustments = const [0, 0, 0, 0, 0]]) =>
    PrayerCalculator.calculate(
      date: DateTime(2026, 12, 26),
      lat: 21.4225,
      lng: 39.8262,
      utcOffsetHours: 3,
      method: PrayerMethod.ummAlQura,
      madhab: AsrMadhab.shafi,
      adjustments: adjustments,
    );

void main() {
  setUpAll(() => loadFonts(robotoPath));

  group('prayer times', () {
    test('an adjustment moves only its own prayer', () {
      final plain = _makkah();
      final moved = _makkah([2, 0, -5, 0, 30]);
      int diff(DateTime a, DateTime b) => b.difference(a).inMinutes;
      expect(diff(plain.fajr, moved.fajr), 2);
      expect(diff(plain.dhuhr, moved.dhuhr), 0);
      expect(diff(plain.asr, moved.asr), -5);
      expect(diff(plain.maghrib, moved.maghrib), 0);
      expect(diff(plain.isha, moved.isha), 30);
      expect(moved.sunrise, plain.sunrise);
      expect(moved.middleOfNight, plain.middleOfNight);
      expect(moved.lastThirdOfNight, plain.lastThirdOfNight);
    });

    test('after Fajr the next prayer is Dhuhr, not sunrise', () {
      final s = _makkah();
      final next =
          s.nextPrayerStatus(s.fajr.add(const Duration(minutes: 5)));
      expect(next.nextPrayer, PrayerName.dhuhr);
      expect(next.nextTime, s.dhuhr);
    });

    test('the arc runs forward all day and meets each prayer', () {
      final s = _makkah();
      for (final (i, p) in s.fivePrayers.indexed) {
        expect(
          PrayerDayArc.positionOf(s, p.$2),
          closeTo(0.1 + 0.2 * i, 0.001),
          reason: p.$1.name,
        );
      }
      var last = -1.0;
      for (var m = 0; m < 24 * 60; m += 7) {
        final at = PrayerDayArc.positionOf(
          s,
          DateTime(2026, 12, 26).add(Duration(minutes: m)),
        );
        expect(at, inInclusiveRange(0, 1));
        expect(at, greaterThanOrEqualTo(last));
        last = at;
      }
    });

    test('the time left never reads as zero minutes', () {
      final l10n = AppLang.en.l10n;
      expect(remainingLabel(l10n, const Duration(seconds: 20)), 'in 1 min');
      expect(remainingLabel(l10n, const Duration(minutes: 60)), 'in 1 h 0 min');
      expect(
        remainingLabel(l10n, const Duration(minutes: 81, seconds: 1)),
        'in 1 h 22 min',
      );
    });
  });

  testWidgets('adjustments are kept, limited and reset', (tester) async {
    final c = await startController(tester, {
      'rafik_prayer_adjust_v1': ['3', '0', 'x', '-99', '0'],
    });
    expect(c.prayerAdjustments, [3, 0, 0, -30, 0]);
    await c.setPrayerAdjustment(4, 45);
    expect(c.prayerAdjustments[4], 30);
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getStringList('rafik_prayer_adjust_v1'),
      ['3', '0', '0', '-30', '30'],
    );
    await c.resetPrayerAdjustments();
    expect(c.prayerAdjustments, everyElement(0));
  });

  testWidgets('the adhkar button opens the adhkar for this time of day', (
    tester,
  ) async {
    final c = await startController(tester);
    // An earlier manual choice must not win over the time of day.
    c.setAdhkarTimeMode(
      AdhkarTimeMode.values.firstWhere((m) => m != c.autoAdhkarMode),
    );
    await showScreen(tester, c, () => HomeScreen(controller: c),
        inScaffold: false);
    await tester.tap(find.textContaining(AppLang.en.l10n.startAdhkar).first);
    await tester.pumpAndSettle();
    expect(c.currentSection, DuaSection.adhkar);
    expect(c.effectiveAdhkarMode, c.autoAdhkarMode);
  });

  testWidgets('a pilgrim mid-Umrah sees the next step first and opens it', (
    tester,
  ) async {
    final c = await startController(tester, {
      'umrah_completed_steps_v1': ['miqat', 'talbiyah'],
    });
    await showScreen(tester, c, () => HomeScreen(controller: c),
        inScaffold: false);
    final title = kUmrahGuideSteps[2].title(AppLang.en);
    final step = find.text(title);
    expect(step, findsOneWidget);
    expect(
      tester.getTopLeft(step).dy,
      lessThan(tester.getTopLeft(find.text('For right now')).dy),
    );
    await tester.tap(step);
    await tester.pumpAndSettle();
    expect(find.text('2 of 9 done'), findsOneWidget);
    expect(find.text(title), findsWidgets);
  });

  testWidgets('large system text does not break Today', (tester) async {
    final c = await startController(tester);
    await showScreen(
      tester,
      c,
      () => MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(1.5),
        ),
        child: HomeScreen(controller: c),
      ),
      size: const Size(320, 640),
      inScaffold: false,
    );
    expect(tester.takeException(), isNull);
  });
}
