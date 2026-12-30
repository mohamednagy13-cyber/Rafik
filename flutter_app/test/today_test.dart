import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/models/mosque_times.dart';
import 'package:umrah_duas/models/umrah_step.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';
import 'package:umrah_duas/screens/doors_sheet.dart';
import 'package:umrah_duas/screens/home_screen.dart';
import 'package:umrah_duas/screens/places_sheet.dart';
import 'package:umrah_duas/screens/tasbih_screen.dart';
import 'package:umrah_duas/screens/today_tab.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/widgets/prayer_photo.dart';
import 'package:umrah_duas/widgets/unbroken_label.dart';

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

  testWidgets('white text stays readable on every photograph', (tester) async {
    for (final prayer in PrayerName.values) {
      final key = GlobalKey();
      tester.view.physicalSize = const Size(393, 418);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: RepaintBoundary(
              key: key,
              child: PrayerPhoto(
                prayer: prayer,
                tall: true,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
        await precacheImage(
          AssetImage(PrayerPhoto.asset(prayer)),
          key.currentContext!,
        );
        await tester.pumpAndSettle();
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final bytes = (await image.toByteData())!;
        // The prayer's name and time: large text, which needs 3 to 1.
        var sum = 0.0;
        var count = 0;
        for (var y = 95; y < 172; y++) {
          for (var x = 20; x < 260; x++) {
            final i = (y * 393 + x) * 4;
            sum += Color.fromARGB(
              255,
              bytes.getUint8(i),
              bytes.getUint8(i + 1),
              bytes.getUint8(i + 2),
            ).computeLuminance();
            count++;
          }
        }
        final contrast = 1.05 / (sum / count + 0.05);
        debugPrint('${prayer.name}: ${contrast.toStringAsFixed(1)}');
        expect(contrast, greaterThan(4.5), reason: prayer.name);
      });
    }
  });

  testWidgets('adjustments are kept, limited and reset', (tester) async {
    final c = await startController(tester, {
      // Makkah, and an entry that cannot be read.
      MosqueTimes.prefsKey:
          '[{"lat":21.42,"lng":39.83,"min":[3,0,0,-99,0]},{"lat":"x"}]',
    });
    expect(c.prayerAdjustments, [3, 0, 0, -30, 0]);
    await c.setPrayerAdjustment(4, 45);
    expect(c.prayerAdjustments[4], 30);
    final prefs = await SharedPreferences.getInstance();
    final saved = MosqueTimes.decode(prefs.getString(MosqueTimes.prefsKey));
    expect(saved.single.minutes, [3, 0, 0, -30, 30]);
    await c.resetPrayerAdjustments();
    expect(c.prayerAdjustments, everyElement(0));
  });

  testWidgets('adjustments stay with the city they were set in', (tester) async {
    CityPreset city(String id) => kCityPresets.firstWhere((c) => c.id == id);
    final c = await startController(tester);
    await c.selectCityPreset(city('london'));
    await c.setPrayerAdjustment(4, 20);
    await c.selectCityPreset(city('makkah'));
    expect(c.prayerAdjustments, everyElement(0));
    await c.setPrayerAdjustment(0, 2);
    await c.selectCityPreset(city('london'));
    expect(c.prayerAdjustments, [0, 0, 0, 0, 20]);
  });

  group('around midnight in a northern summer', () {
    // London with its summer clock, Isha 30 minutes later than calculated.
    PrayerSchedule on(DateTime day, {int fajr = 0}) => PrayerCalculator.calculate(
      date: day,
      lat: 51.5072,
      lng: -0.1276,
      utcOffsetHours: 1,
      method: PrayerMethod.mwl,
      madhab: AsrMadhab.shafi,
      adjustments: [fajr, 0, 0, 0, 30],
    );
    PrayerSchedule at(DateTime now) => PrayerCalculator.activeSchedule(now, on);

    test('an Isha after midnight is still the next prayer', () {
      final isha = on(DateTime(2026, 7, 29)).isha;
      expect(isha.day, 30, reason: 'the case needs an Isha past midnight');
      final before = isha.subtract(const Duration(minutes: 5));
      final next = at(before).nextPrayerStatus(before);
      expect(next.nextPrayer, PrayerName.isha);
      expect(next.remaining, const Duration(minutes: 5));
    });

    test('the adhkar follow that Isha', () {
      final isha = on(DateTime(2026, 7, 29)).isha;
      AdhkarTimeMode mode(DateTime t) =>
          AppController.computeAutoAdhkarMode(t, at(t));
      expect(mode(DateTime(2026, 7, 29, 18, 30)), AdhkarTimeMode.afterPrayer);
      expect(
        mode(isha.add(const Duration(minutes: 10))),
        AdhkarTimeMode.afterPrayer,
      );
      expect(
        mode(isha.add(const Duration(minutes: 30))),
        AdhkarTimeMode.evening,
      );
    });

    test('a Fajr before midnight starts the next day', () {
      PrayerSchedule early(DateTime day) {
        final s = on(day);
        return PrayerSchedule(
          fajr: DateTime(day.year, day.month, day.day - 1, 23, 48),
          sunrise: s.sunrise,
          dhuhr: s.dhuhr,
          asr: s.asr,
          maghrib: s.maghrib,
          isha: s.isha,
          middleOfNight: s.middleOfNight,
          lastThirdOfNight: s.lastThirdOfNight,
          qiblaBearing: s.qiblaBearing,
          distanceToKaabaKm: s.distanceToKaabaKm,
          hijriDate: s.hijriDate,
        );
      }

      final now = DateTime(2026, 5, 21, 23, 50);
      final next =
          PrayerCalculator.activeSchedule(now, early).nextPrayerStatus(now);
      expect(next.nextPrayer, PrayerName.dhuhr);
      expect(next.nextTime.day, 22);
    });
  });

  testWidgets('the photograph is the one of the prayer shown', (tester) async {
    final c = await startController(tester);
    await showScreen(tester, c, () => HomeScreen(controller: c),
        inScaffold: false);
    PrayerName scene() =>
        tester.widget<PrayerPhoto>(find.byType(PrayerPhoto)).prayer;
    PrayerName next() =>
        c.todayPrayerSchedule.nextPrayerStatus(c.selectedCityNow).nextPrayer;
    expect(scene(), next());
    // Half a day away the next prayer is another one.
    await c.selectCityPreset(kCityPresets.firstWhere((p) => p.id == 'new_york'));
    await tester.pumpAndSettle();
    expect(scene(), next());
    c.onNavigateToTab!('qibla');
    await tester.pump(const Duration(milliseconds: 400));
    expect(scene(), next());
  });

  testWidgets('Today asks for a location until there is one', (tester) async {
    final c = await startController(tester);
    await showScreen(tester, c, () => HomeScreen(controller: c),
        inScaffold: false, size: const Size(360, 1200));
    final l10n = AppLang.en.l10n;
    expect(find.text(l10n.setLocationHint), findsOneWidget);
    expect(find.text(l10n.nearTheKaaba), findsNothing);
    await c.selectCityPreset(kCityPresets.first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.setLocationHint), findsNothing);
    expect(find.text(l10n.nearTheKaaba), findsOneWidget);
  });

  testWidgets('the arrows of cards point to the reading direction', (
    tester,
  ) async {
    // Flutter mirrors this icon in right-to-left text by itself, so choosing
    // the left one there turns it back to the right.
    expect(RafikIcons.chevronRight.matchTextDirection, isTrue);
    final c = await startController(tester, {'umrah_app_lang': 'ar'});
    await showScreen(tester, c, () => HomeScreen(controller: c),
        lang: AppLang.ar, inScaffold: false, size: const Size(360, 1200));
    expect(find.byIcon(RafikIcons.chevronRight), findsWidgets);
    expect(find.byIcon(RafikIcons.chevronLeft), findsNothing);
  });

  testWidgets('the qibla card gives no direction until there is a location', (
    tester,
  ) async {
    final c = await startController(tester);
    await showScreen(tester, c, () => HomeScreen(controller: c),
        inScaffold: false, size: const Size(360, 2400));
    c.onNavigateToTab!('qibla');
    await tester.pump(const Duration(milliseconds: 400));
    final l10n = AppLang.en.l10n;
    expect(find.text(l10n.youAreInMakkahMay), findsNothing);
    expect(find.text(l10n.nearTheKaaba), findsNothing);
    expect(find.text(l10n.setLocation), findsOneWidget);
    await c.selectCityPreset(kCityPresets.first);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(l10n.youAreInMakkahMay), findsOneWidget);
    expect(find.text(l10n.setLocation), findsNothing);
    // Leaves the tab, so that its compass stops.
    c.onNavigateToTab!('today');
    await tester.pumpAndSettle();
  });

  testWidgets('links from notifications open their tab, over any open screen', (
    tester,
  ) async {
    final c = await startController(tester);
    await showScreen(tester, c, () => HomeScreen(controller: c),
        inScaffold: false);
    int tab() => tester
        .widget<NavigationBar>(find.byType(NavigationBar))
        .selectedIndex;
    for (final (link, expected) in [
      ('qibla', HomeTab.prayer),
      ('quran', HomeTab.quran),
      ('duas', HomeTab.duas),
      ('guide', HomeTab.guide),
      ('counter', HomeTab.guide),
      ('adhkar_evening', HomeTab.duas),
      ('today', HomeTab.today),
    ]) {
      c.onNavigateToTab!(link);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tab(), expected.index, reason: link);
      if (link == 'adhkar_evening') {
        expect(c.effectiveAdhkarMode, AdhkarTimeMode.evening);
      }
    }
    final tasbih = find.text(AppLang.en.l10n.tasbihTitle);
    await tester.scrollUntilVisible(
      tasbih,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(tasbih);
    await tester.pumpAndSettle();
    await tester.tap(tasbih);
    await tester.pumpAndSettle();
    expect(find.byType(TasbihScreen), findsOneWidget);
    c.onNavigateToTab!('quran');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TasbihScreen), findsNothing);
    expect(tab(), HomeTab.quran.index);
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
    final start = find.textContaining(AppLang.en.l10n.startAdhkar).first;
    await tester.ensureVisible(start);
    await tester.pumpAndSettle();
    await tester.tap(start);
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
        inScaffold: false, size: const Size(360, 1000));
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

  testWidgets('Today opens the door finder and the places to visit', (
    tester,
  ) async {
    final c = await startController(tester);
    await showScreen(tester, c, () => HomeScreen(controller: c),
        inScaffold: false, size: const Size(360, 2400));
    final l10n = AppLang.en.l10n;

    await tester.tap(find.text(l10n.placesToVisit));
    await tester.pumpAndSettle();
    expect(find.byType(PlacesSheet), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.close));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.findDoor));
    // Not pumpAndSettle: the GPS plugin is not there in tests.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DoorsSheet), findsOneWidget);
  });

  testWidgets('the way back and the emergency numbers are on Today', (
    tester,
  ) async {
    final c = await startController(tester);
    await showScreen(tester, c, () => HomeScreen(controller: c),
        inScaffold: false);
    final l10n = AppLang.en.l10n;
    // Reachable without scrolling.
    expect(find.text(l10n.toolWayBack).hitTestable(), findsOneWidget);
    await tester.tap(find.text(l10n.toolEmergency));
    await tester.pumpAndSettle();
    expect(find.text(l10n.emergencyTitle), findsOneWidget);
  });

  testWidgets('a name too long for its column is made smaller, not broken', (
    tester,
  ) async {
    const style = TextStyle(fontSize: 13);
    Future<double> shown(double width) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: width,
              child: const UnbrokenLabel('Emergency numbers', style: style),
            ),
          ),
        ),
      );
      return tester.widget<Text>(find.byType(Text)).style!.fontSize!;
    }

    expect(await shown(200), 13);
    expect(await shown(55), lessThan(13));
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
