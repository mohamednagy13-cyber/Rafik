import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/screens/home_screen.dart';
import 'package:umrah_duas/theme/app_themes.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';

import 'support/app_host.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
  return x > y ? x / y : y / x;
}

void main() {
  test('text stays readable in every theme', () {
    for (final id in AppThemeId.values) {
      final t = AppThemeTokens.of(id);
      for (final (name, ink, ground) in [
        ('text on the page', t.textPrimary, t.canvas),
        ('quiet text on the page', t.textSecondary, t.canvas),
        ('quiet text on a card', t.textSecondary, t.surface),
        ('quiet text on a raised card', t.textSecondary, t.surfaceElevated),
        ('gold text on the page', t.goldStrong, t.canvas),
        ('gold text on a card', t.goldStrong, t.surface),
        ('gold text on tinted ground', t.goldStrong, t.primarySurface),
        ('text on tinted ground', t.onPrimarySurface, t.primarySurface),
        ('text on a button', t.onPrimary, t.primary),
        ('text on gold', t.onGold, t.gold),
        ('text on the header', t.onHeader, t.headerBg),
        ('quiet text on the header', t.onHeaderMuted, t.headerBg),
        ('warning on a card', t.danger, t.surface),
        ('the aligned Qibla', t.success, t.surface),
      ]) {
        expect(
          _contrast(ink, ground),
          greaterThanOrEqualTo(4.5),
          reason: '$name, ${id.name}',
        );
      }
    }
  });

  testWidgets('the bottom bar and the counter fit a 320dp phone, day and night', (
    tester,
  ) async {
    final c = await startController(tester, {'umrah_app_lang': 'en'});
    await showScreen(
      tester,
      c,
      () => HomeScreen(controller: c),
      lang: AppLang.en,
      size: const Size(320, 690),
      inScaffold: false,
    );

    final bar = find.byType(NavigationBar);
    for (final icon in [
      RafikIcons.sunrise,
      RafikIcons.menuBook,
      RafikIcons.dua,
      RafikIcons.kaaba,
      RafikIcons.prophetsMosque,
    ]) {
      expect(
        find.descendant(of: bar, matching: find.byIcon(icon)),
        findsWidgets,
      );
    }

    await c.toggleSakinaNightMode();
    await tester.pumpAndSettle();
    expect(c.themeId, AppThemeId.darkGold);

    await tester.tap(
      find.descendant(of: bar, matching: find.text(AppLang.en.l10n.navPilgrimage)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Counter'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
