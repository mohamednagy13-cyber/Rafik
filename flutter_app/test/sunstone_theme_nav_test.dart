import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/screens/home_screen.dart';
import 'package:umrah_duas/theme/app_themes.dart';
import 'package:umrah_duas/widgets/rafik_nav_icons.dart';

import 'support/app_host.dart';

void main() {
  testWidgets(
      'Al-Mataf Sunstone Light & Dark themes, 5 bespoke nav icons (Holy Mosque on Guide), and integrated Counter inside Guide render cleanly at 320dp',
      (tester) async {
    final c = await startController(tester, {'umrah_app_lang': 'en'});
    await showScreen(
      tester,
      c,
      () => HomeScreen(controller: c),
      lang: AppLang.en,
      size: const Size(320, 690),
      inScaffold: false,
    );

    // Verify 5 bespoke bottom bar icons (Counter removed from bottom bar
    // and integrated directly inside the Umrah & Hajj Guide tab).
    final navBarIcons = tester
        .widgetList<RafikNavIcon>(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.byType(RafikNavIcon),
          ),
        )
        .map((w) => w.kind)
        .toList();
    expect(navBarIcons, [
      RafikNavIconKind.today,
      RafikNavIconKind.quran,
      RafikNavIconKind.duas,
      RafikNavIconKind.holyMosque,
      RafikNavIconKind.qibla,
    ]);

    // Verify Al-Mataf Sunstone Light & Dark palette tokens
    expect(AppThemeTokens.warmParchment.headerBg, const Color(0xFF165E52));
    expect(AppThemeTokens.warmParchment.canvas, const Color(0xFFF2F4F3));
    expect(AppThemeTokens.warmParchment.gold, const Color(0xFFC3965B));

    await c.toggleSakinaNightMode();
    await tester.pumpAndSettle();
    expect(c.themeId, AppThemeId.darkGold);
    expect(AppThemeTokens.darkGold.canvas, const Color(0xFF0F1418));
    expect(AppThemeTokens.darkGold.emerald, const Color(0xFF38B2A0));

    // Open Guide tab via Holy Mosque icon, then switch to integrated Counter segment
    await tester.tap(find.byWidgetPredicate(
      (w) => w is RafikNavIcon && w.kind == RafikNavIconKind.holyMosque,
    ));
    await tester.pumpAndSettle();
    expect(find.text('Counter'), findsOneWidget);

    await tester.tap(find.text('Counter'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
