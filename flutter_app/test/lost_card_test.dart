import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/screens/emergency_sheet.dart';
import 'package:umrah_duas/screens/lost_card_editor.dart';
import 'package:umrah_duas/screens/lost_card_screen.dart';
import 'package:umrah_duas/services/pilgrim_store.dart';
import 'package:umrah_duas/theme/app_themes.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';

import 'support/render_check.dart';

const _filled = {
  'pilgrim_lost_card_v1': '{"name":"Siti Rahmawati","group":"Rombongan 12",'
      '"hotel":"فندق دار التوحيد","address":"Ibrahim Al Khalil St., gate 3",'
      '"hotelPhone":"+966125411111"}',
  'pilgrim_contacts_v1': '[{"name":"Ahmad","phone":"+966500000000"}]',
  'pilgrim_place_hotel_v1': '{"lat":21.42,"lng":39.82,"accuracy":9}',
};

void main() {
  setUpAll(() => loadFonts('assets/fonts/NotoSansArabic-Regular.ttf'));

  final opened = <String>[];

  setUp(() {
    opened.clear();
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.umrahduas/native_android'),
      (call) async {
        opened.add((call.arguments as Map)['uri'] as String);
        return true;
      },
    );
  });

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    AppLang lang = AppLang.en,
    Map<String, Object> stored = const {},
    Size size = const Size(360, 1600),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(stored);
    await tester.pumpWidget(
      MaterialApp(
        locale: lang.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppThemes.build(AppThemeId.darkGold),
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: child,
      ),
    );
    await tester.pumpAndSettle();
  }

  test('phone numbers typed with Arabic or Urdu digits can be dialled', () {
    expect(cleanPhone('٠٥٠ ١٢٣-٤٥٦٧'), '0501234567');
    expect(cleanPhone('+۹۲ ۳۰۰'), '+92300');
    expect(cleanPhone('+966 (12) 541'), '+96612541');
  });

  test('a damaged card reads as empty', () async {
    SharedPreferences.setMockInitialValues({
      'pilgrim_lost_card_v1': '{"hotel":7,"name":"Siti"}',
    });
    final card = await PilgrimStore.loadLostCard();
    expect(card.hotel, '');
    expect(card.name, 'Siti');
  });

  testWidgets('the card is in Arabic and calls the hotel, contact and 911', (
    tester,
  ) async {
    await show(tester, const LostCardScreen(), stored: _filled);
    expect(find.text('ضللت الطريق'), findsOneWidget);
    expect(find.text('فندق دار التوحيد'), findsOneWidget);
    expect(find.text('الإنجليزية'), findsOneWidget);
    // Filled in, so nothing is asked of the pilgrim.
    expect(find.text(AppLang.en.l10n.lostCardFill), findsNothing);
    for (final number in ['+966125411111', '+966500000000', '911', '1966']) {
      await tester.tap(find.text(number));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byIcon(RafikIcons.map));
    await tester.pumpAndSettle();
    expect(opened, [
      'tel:+966125411111',
      'tel:+966500000000',
      'tel:911',
      'tel:1966',
      'https://www.google.com/maps/dir/?api=1&destination=21.420000,39.820000',
    ]);
  });

  testWidgets('an empty card still asks for help, then takes the hotel', (
    tester,
  ) async {
    final l10n = AppLang.en.l10n;
    await show(tester, const LostCardScreen());
    expect(find.text('أرجو مساعدتي'), findsOneWidget);
    expect(find.text('911'), findsOneWidget);
    await tester.tap(find.text(l10n.lostCardFill));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, l10n.lostCardHotel), 'Makkah Towers');
    await tester.enterText(
        find.widgetWithText(TextField, l10n.lostCardHotelPhone), '٠١٢ ٥٤');
    await tester.tap(find.text(l10n.lostCardShow));
    await tester.pumpAndSettle();
    expect(find.text('Makkah Towers'), findsOneWidget);
    expect(find.text('01254'), findsOneWidget);
  });

  testWidgets('the emergency sheet leads to the card', (tester) async {
    await show(tester, const Scaffold(body: EmergencySheet()));
    // Shown as a sheet in the app, so give it a route to close.
    final context = tester.element(find.byType(EmergencySheet));
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: EmergencySheet())));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppLang.en.l10n.lostCard));
    await tester.pumpAndSettle();
    expect(find.byType(LostCardScreen), findsOneWidget);
  });

  // A layout overflow throws and fails the test.
  for (final lang in AppLang.values) {
    testWidgets('card and editor fit a narrow phone in ${lang.code}', (
      tester,
    ) async {
      for (final scale in [1.0, 1.6]) {
        for (final stored in [_filled, const <String, Object>{}]) {
          for (final screen in [
            const LostCardScreen(),
            const LostCardEditor(),
          ]) {
            await show(tester, screen,
                lang: lang,
                stored: stored,
                size: const Size(320, 640),
                textScale: scale);
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox());
          }
        }
      }
    });
  }
}
