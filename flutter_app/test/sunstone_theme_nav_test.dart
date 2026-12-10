import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/screens/home_screen.dart';
import 'package:umrah_duas/theme/app_themes.dart';
import 'package:umrah_duas/widgets/rafik_nav_icons.dart';

import 'support/app_host.dart';

void main() {
  testWidgets(
      'Al-Mataf Sunstone Light & Dark themes and 5 bespoke nav icons (including Holy Mosque) render cleanly at 320dp',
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

    // Verify all 5 bespoke custom-painted bottom bar icons exist,
    // including the Holy Mosque icon on the Guide tab.
    expect(find.byType(RafikNavIcon), findsNWidgets(5));
    final navIcons = tester
        .widgetList<RafikNavIcon>(find.byType(RafikNavIcon))
        .map((w) => w.kind)
        .toList();
    expect(navIcons, [
      RafikNavIconKind.duas,
      RafikNavIconKind.quran,
      RafikNavIconKind.holyMosque,
      RafikNavIconKind.counter,
      RafikNavIconKind.qibla,
    ]);

    // Verify Al-Mataf Sunstone Light palette tokens (sampled from Option 2 comp)
    expect(AppThemeTokens.warmParchment.headerBg, const Color(0xFF165E52));
    expect(AppThemeTokens.warmParchment.canvas, const Color(0xFFF2F4F3));
    expect(AppThemeTokens.warmParchment.gold, const Color(0xFFC3965B));

    // Toggle to Kaaba Basalt Night mode and tap the Holy Mosque Guide tab
    await c.toggleSakinaNightMode();
    await tester.pumpAndSettle();
    expect(c.themeId, AppThemeId.darkGold);
    expect(AppThemeTokens.darkGold.canvas, const Color(0xFF0F1418));
    expect(AppThemeTokens.darkGold.emerald, const Color(0xFF38B2A0));

    await tester.tap(find.byWidgetPredicate(
      (w) => w is RafikNavIcon && w.kind == RafikNavIconKind.holyMosque,
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
