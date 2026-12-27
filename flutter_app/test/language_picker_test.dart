import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/main.dart';

void main() {
  Future<void> start(WidgetTester tester) async {
    rootBundle.clear(); // files cached by an earlier test would never load
    await tester.pumpWidget(const UmrahDuasApp());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('first launch asks for the language and remembers it',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await start(tester);
    for (final lang in AppLang.values) {
      expect(find.text(lang.nativeName), findsOneWidget);
    }
    await tester.tap(find.text(AppLang.id.nativeName));
    await tester.pumpAndSettle();
    expect(find.text(AppLang.id.l10n.forRightNow), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('umrah_app_lang'), 'id');
  });

  testWidgets('choosing Arabic, the default, is also remembered',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await start(tester);
    await tester.tap(find.text(AppLang.ar.nativeName));
    await tester.pumpAndSettle();
    expect(find.text(AppLang.ar.l10n.forRightNow), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('umrah_app_lang'), 'ar');
  });

  testWidgets('a returning user goes straight to the app', (tester) async {
    SharedPreferences.setMockInitialValues({'umrah_app_lang': 'en'});
    await start(tester);
    expect(find.text(AppLang.ur.nativeName), findsNothing);
    expect(find.byType(Scaffold), findsWidgets);
    expect(find.text(AppLang.en.l10n.forRightNow), findsOneWidget);
  });

  testWidgets('the clock is dark on the language choice, light on the header',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.padding = const FakeViewPadding(top: 90);
    addTearDown(tester.view.reset);
    await start(tester);
    expect(
      SystemChrome.latestStyle?.statusBarIconBrightness,
      Brightness.dark,
    );
    await tester.tap(find.text(AppLang.en.nativeName));
    await tester.pumpAndSettle();
    expect(
      SystemChrome.latestStyle?.statusBarIconBrightness,
      Brightness.light,
    );
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.dark);
  });
}
