import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/screens/quran_reader.dart';
import 'package:umrah_duas/screens/ramadan_screen.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';
import 'package:umrah_duas/services/ramadan.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

PrayerSchedule _makkah(DateTime date, {int hijriAdjustment = 0}) =>
    PrayerCalculator.calculate(
      date: DateTime(date.year, date.month, date.day),
      lat: 21.4225,
      lng: 39.8262,
      utcOffsetHours: 3,
      method: PrayerMethod.ummAlQura,
      madhab: AsrMadhab.shafi,
      hijriAdjustment: hijriAdjustment,
    );

void main() {
  setUpAll(() => loadFonts(robotoPath));

  group('the month', () {
    test('is found from before, inside and after', () {
      final next = RamadanMonth.around(DateTime(2026, 12, 26, 22));
      expect(next.firstDay, DateTime(2027, 2, 8));
      expect(next.hijriYear, 1448);
      expect(next.dayNumber(DateTime(2027, 2, 7, 23, 59)), 0);
      expect(next.dayNumber(DateTime(2027, 2, 8)), 1);
      expect(next.contains(DateTime(2027, 3, 9)), isTrue);
      expect(next.contains(DateTime(2027, 3, 10)), isFalse);
      expect(
        RamadanMonth.around(DateTime(2027, 2, 20)).firstDay,
        DateTime(2027, 2, 8),
      );
      expect(
        RamadanMonth.around(DateTime(2027, 3, 10)).firstDay,
        DateTime(2028, 1, 28),
      );
    });

    test('moves with the Hijri correction, at any time of year', () {
      for (final today in [DateTime(2026, 12, 26), DateTime(2027, 2, 20)]) {
        for (var adjust = -2; adjust <= 2; adjust++) {
          expect(
            RamadanMonth.around(today, hijriAdjustment: adjust).firstDay,
            DateTime(2027, 2, 8 - adjust),
          );
        }
      }
    });

    test('a corrected first day also gets the later Isha of Ramadan', () {
      final day = DateTime(2027, 2, 7);
      Duration gap(PrayerSchedule s) => s.isha.difference(s.maghrib);
      final moved = gap(_makkah(day, hijriAdjustment: 1));
      expect(moved.inMinutes - gap(_makkah(day)).inMinutes, 30);
    });
  });

  group('the next event', () {
    final month = RamadanMonth.around(DateTime(2027, 2, 8));
    FastingMoment? at(DateTime now) => FastingMoment.next(month, now, _makkah);

    test('goes from suhoor to iftar to the next suhoor', () {
      final first = _makkah(DateTime(2027, 2, 8));
      final early = at(first.fajr.subtract(const Duration(minutes: 40)))!;
      expect((early.day, early.event), (1, FastEvent.suhoorEnds));
      expect(early.remaining, const Duration(minutes: 40));
      final noon = at(first.dhuhr)!;
      expect((noon.day, noon.event), (1, FastEvent.iftar));
      expect(noon.time, first.maghrib);
      final night = at(first.maghrib)!;
      expect((night.day, night.event), (2, FastEvent.suhoorEnds));
    });

    test('starts on the evening before and stops after the last iftar', () {
      final eve = _makkah(DateTime(2027, 2, 7));
      expect(at(eve.dhuhr), isNull);
      final evening = at(eve.isha)!;
      expect((evening.day, evening.event), (1, FastEvent.suhoorEnds));
      expect(at(_makkah(DateTime(2027, 3, 9)).dhuhr)!.day, 30);
      expect(at(_makkah(DateTime(2027, 3, 9)).isha), isNull);
    });
  });

  for (final (lang, size) in [
    (AppLang.en, const Size(320, 640)),
    (AppLang.id, const Size(320, 640)),
    (AppLang.ar, const Size(360, 740)),
    (AppLang.ur, const Size(320, 640)),
  ]) {
    testWidgets('timetable fits, corrects the date and opens a juz '
        '(${lang.code})', (tester) async {
      await tester.runAsync(Quran.load);
      final c = await startController(tester, {'umrah_app_lang': lang.code});
      await showScreen(
        tester,
        c,
        () => RamadanScreen(controller: c),
        lang: lang,
        size: size,
        inScaffold: false,
      );
      final l10n = lang.l10n;
      expect(find.text(l10n.imsak), findsNothing);

      final before = c.ramadan.firstDay;
      final hijri = c.hijriToday;
      await tester.tap(find.byTooltip(l10n.oneDayLater));
      await tester.pumpAndSettle();
      expect(c.ramadan.firstDay.difference(before).inHours, closeTo(24, 1));
      expect(c.hijriToday, isNot(hijri));

      final imsak = find.text(l10n.showImsakTitle);
      await tester.ensureVisible(imsak);
      await tester.pumpAndSettle();
      await tester.tap(imsak);
      await tester.pumpAndSettle();
      expect(find.text(l10n.imsak), findsOneWidget);

      final juz2 = find.widgetWithText(TextButton, '2');
      await tester.ensureVisible(juz2);
      await tester.pumpAndSettle();
      await tester.tap(juz2);
      await tester.pumpAndSettle();
      final reader = tester.widget<QuranReader>(find.byType(QuranReader));
      expect((reader.sura, reader.startAya), (2, 142));
      expect(tester.takeException(), isNull);
    });
  }
}
