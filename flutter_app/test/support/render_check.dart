import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/main.dart';
import 'package:umrah_duas/models/hajj_step.dart';
import 'package:umrah_duas/models/quran.dart';

/// Real fonts, so that overflows match what a phone would show. The test
/// default draws every letter as a wide square.
///
/// [uiFont] stands in for the interface family. Android falls back to Roboto
/// for Latin letters, so Latin languages pass Roboto here. A family can only be
/// registered once per test file, hence one file per script.
/// [fallback] adds a script that phones draw with a font of their own.
Future<void> loadFonts(String uiFont, {String? fallback}) async {
  Future<ByteData> read(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());
  await (FontLoader('NotoSansArabic')..addFont(read(uiFont))).load();
  await (FontLoader('Amiri')
        ..addFont(read('assets/fonts/Amiri-Regular.ttf'))
        ..addFont(read('assets/fonts/Amiri-Bold.ttf')))
      .load();
}

String get robotoPath =>
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/roboto-regular.ttf';

/// A layout overflow or a missing text throws and fails the test. 320 dp is
/// the narrowest Android phone; 360 dp the most common.
void checkScreens(AppLang lang, {Size size = const Size(360, 740)}) {
  testWidgets('screens fit a ${size.width.round()} dp phone in ${lang.code}', (
    tester,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'umrah_app_lang': lang.code});

    await tester.pumpWidget(const UmrahDuasApp());
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      // The Quran text loads in real time, not on the test's fake clock.
      // Done here: later, real time would also run the Qibla sensors, which
      // tests do not have.
      await Quran.load();
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> closeSheet() async {
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await settle();
    }

    final l10n = lang.l10n;
    // Opens on Today; a tasbih count and the way back.
    expect(find.text(l10n.forRightNow), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(l10n.tasbihTitle),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    // Clear of the bottom bar, not just in the list.
    await tester.ensureVisible(find.text(l10n.tasbihTitle));
    await settle();
    await tester.tap(find.text(l10n.tasbihTitle));
    await settle();
    await tester.tap(find.text(l10n.tasbihTap));
    await settle();
    expect(find.text(l10n.tasbihToday(1)), findsOneWidget);
    await tester.tap(find.byIcon(Icons.palette_outlined));
    await settle();
    expect(find.text(l10n.sebhaShape), findsOneWidget);
    await closeSheet();
    await closeSheet();

    await tester.tap(find.text(l10n.duas).last);
    await settle();
    expect(find.text(l10n.umrahRites), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text(l10n.umrahRites))),
      lang.direction,
    );

    // Category, share and settings sheets.
    await tester.tap(find.text(l10n.umrahRites));
    await settle();
    expect(find.text(l10n.chooseDuaSection(211)), findsOneWidget);
    await closeSheet();

    await tester.tap(find.byIcon(Icons.ios_share_rounded));
    await settle();
    expect(find.text(l10n.shareDuaCard), findsOneWidget);
    await closeSheet();

    await tester.tap(find.byIcon(Icons.tune_rounded));
    await settle();
    for (final other in AppLang.values) {
      expect(find.text(other.nativeName), findsWidgets);
    }
    await closeSheet();

    // Guide (Umrah then Hajj), counter and prayer tabs.
    await tester.tap(find.text(l10n.navPilgrimage).last);
    await settle();
    await tester.tap(find.text(l10n.hajjLabel));
    await settle();
    expect(find.text(kHajjGuideSteps.first.title(lang)), findsWidgets);

    // Pilgrim tools (way back needs fake sensors: see pilgrim_tools_test).
    expect(find.text(l10n.toolWayBack), findsOneWidget);
    await tester.tap(find.text(l10n.toolChecklist));
    await settle();
    expect(find.text(l10n.checklistTitle), findsOneWidget);
    await closeSheet();
    await tester.tap(find.text(l10n.toolEmergency));
    await settle();
    expect(find.text(l10n.emergencyTitle), findsOneWidget);
    await closeSheet();

    await tester.tap(find.text(l10n.counter).last);
    await settle();
    expect(find.text('0 / 7'), findsOneWidget);

    await tester.tap(find.text(l10n.quran).last);
    await settle();
    expect(find.text(l10n.khatmaPlan), findsOneWidget);

    await tester.tap(find.text(l10n.navPrayer).last);
    await settle();
    expect(find.text(l10n.todaySPrayerTimes), findsOneWidget);
    await tester.tap(find.text(l10n.adjustTimes));
    await settle();
    expect(find.text(l10n.adjustTimesHint), findsOneWidget);
    await closeSheet();
    await tester.scrollUntilVisible(
      find.text(l10n.qiblaCompass),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(l10n.qiblaCompass), findsOneWidget);
  });
}
