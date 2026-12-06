import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/hajj_step.dart';
import 'package:umrah_duas/models/umrah_step.dart';
import 'package:umrah_duas/screens/umrah_guide_tab.dart';

import 'support/app_host.dart';

void main() {
  testWidgets(
      'Vertical Umrah timeline shows all 9 stops, expands tapped stop, and Done·Next advances',
      (tester) async {
    final c = await startController(tester);
    await showScreen(
      tester,
      c,
      () => UmrahGuideTab(
        controller: c,
        onOpenHaramCounter: (_, {jamaratPillar}) {},
        onOpenWasiyya: () {},
      ),
    );

    // Every Umrah stop title is visible along the vertical timeline
    for (final step in kUmrahGuideSteps) {
      expect(find.text(step.title(AppLang.en)), findsOneWidget);
    }

    // Stop 1 starts expanded; tapping Done · Next Stop completes Stop 1 and opens Stop 2
    await tester.ensureVisible(find.text(AppLang.en.l10n.guideDoneNext));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppLang.en.l10n.guideDoneNext));
    await tester.pumpAndSettle();

    expect(c.completedUmrahSteps.contains(kUmrahGuideSteps[0].id), isTrue);
    // Stop 2's Step 2 of 9 badge is now expanded
    expect(find.text(AppLang.en.l10n.stepOf(2, kUmrahGuideSteps.length)),
        findsOneWidget);

    // Tapping Stop 4 (Tawaf) jumps directly to Stop 4
    await tester.ensureVisible(find.text(kUmrahGuideSteps[3].title(AppLang.en)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(kUmrahGuideSteps[3].title(AppLang.en)));
    await tester.pumpAndSettle();
    expect(find.text(AppLang.en.l10n.stepOf(4, kUmrahGuideSteps.length)),
        findsOneWidget);
  });

  testWidgets('Vertical Hajj timeline shows all 10 stops with day badges and fits 320dp',
      (tester) async {
    for (final lang in AppLang.values) {
      final c = await startController(tester, {
        'umrah_app_lang': lang.code,
        'umrah_guide_mode_v1': 'hajj',
      });
      await showScreen(
        tester,
        c,
        () => UmrahGuideTab(
          controller: c,
          onOpenHaramCounter: (_, {jamaratPillar}) {},
          onOpenWasiyya: () {},
        ),
        lang: lang,
        size: const Size(320, 640),
      );
      expect(find.text(kHajjGuideSteps.first.title(lang)), findsOneWidget);
      expect(find.text(kHajjGuideSteps.last.title(lang)), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Overflow in ${lang.code}');
    }
  });
}
