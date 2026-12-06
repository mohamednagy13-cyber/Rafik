import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/theme/app_themes.dart';

/// A started controller with these saved settings (English unless given).
/// Not disposed: init() leaves an audio cache check running.
Future<AppController> startController(
  WidgetTester tester, [
  Map<String, Object> prefs = const {},
]) async {
  rootBundle.clear();
  SharedPreferences.setMockInitialValues({'umrah_app_lang': 'en', ...prefs});
  final c = AppController();
  await tester.runAsync(c.init);
  return c;
}

/// Shows [screen] with the app's theme and texts. The app rebuilds on every
/// controller change; so does this. Pass [inScaffold] false for a screen that
/// has its own Scaffold.
Future<void> showScreen(
  WidgetTester tester,
  AppController c,
  Widget Function() screen, {
  AppLang lang = AppLang.en,
  Size size = const Size(360, 760),
  bool inScaffold = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final body = ListenableBuilder(listenable: c, builder: (_, _) => screen());
  await tester.pumpWidget(
    MaterialApp(
      locale: lang.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppThemes.build(AppThemeId.warmParchment),
      home: inScaffold ? Scaffold(body: body) : body,
    ),
  );
  await tester.pumpAndSettle();
}
