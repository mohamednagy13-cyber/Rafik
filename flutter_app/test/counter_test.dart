import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/umrah_step.dart';
import 'package:umrah_duas/screens/haram_mode_tab.dart';
import 'package:umrah_duas/screens/umrah_guide_tab.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';

import 'support/app_host.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppController> controller(
    WidgetTester tester,
    Map<String, Object> prefs,
  ) => startController(tester, prefs);

  Future<void> show(
    WidgetTester tester,
    AppController c,
    Widget Function() screen, {
    AppLang lang = AppLang.en,
    Size size = const Size(360, 760),
  }) => showScreen(tester, c, screen, lang: lang, size: size);

  Future<void> countTo(WidgetTester tester, int rounds) async {
    for (var i = 0; i < rounds; i++) {
      await tester.tap(find.text('$i / 7'));
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.pumpAndSettle();
  }

  final l10n = AppLang.en.l10n;

  testWidgets('a counted round leaves Undo and Reset in reach', (tester) async {
    final c = await controller(tester, {});
    await show(tester, c, () => HaramModeTab(controller: c));
    await countTo(tester, 2);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text(l10n.undo2));
    await tester.pumpAndSettle();
    expect(find.text('1 / 7'), findsOneWidget);
  });

  testWidgets('Tawaf: the round dua shows, and 7 rounds lead on to Sa\'i', (
    tester,
  ) async {
    final c = await controller(tester, {});
    await show(tester, c, () => HaramModeTab(controller: c));
    expect(find.text('End of each round'), findsOneWidget);
    expect(
      find.text('6. Between the Yemeni Corner and the Black Stone'),
      findsOneWidget,
    );

    await countTo(tester, 7);
    expect(find.text(l10n.counterDoneTitle(l10n.tawaf)), findsOneWidget);
    final next =
        kUmrahGuideSteps[kUmrahGuideSteps.indexWhere(
              (s) => s.lapModeLink == 'tawaf',
            ) +
            1];
    expect(
      find.text(l10n.nextStepInGuide(next.title(AppLang.en))),
      findsOneWidget,
    );

    await tester.tap(find.text(l10n.startSaiCounter));
    await tester.pumpAndSettle();
    expect(c.lapMode, 'sai');
    expect(find.text('0 / 7'), findsOneWidget);
    expect(find.text('10. Remembrance on Safa and Marwah'), findsOneWidget);
  });

  testWidgets('Sa\'i: "Open this step" goes to the next guide step', (
    tester,
  ) async {
    final c = await controller(tester, {'umrah_lap_mode': 'sai'});
    String? opened;
    await show(
      tester,
      c,
      () => HaramModeTab(controller: c, onOpenGuideStep: (id) => opened = id),
    );
    await countTo(tester, 7);
    await tester.tap(find.text(l10n.openGuideStep));
    await tester.pumpAndSettle();
    expect(opened, 'halq');
  });

  testWidgets('Jamarat: no dua card, and the next pillar is offered', (
    tester,
  ) async {
    final c = await controller(tester, {
      'umrah_lap_mode': 'jamarat',
      'hajj_jamarat_pillar': 'sughra',
    });
    await show(tester, c, () => HaramModeTab(controller: c));
    expect(find.byIcon(RafikIcons.playArrow), findsNothing);
    await countTo(tester, 7);
    await tester.tap(find.text(l10n.nextPillar(l10n.middle)));
    await tester.pumpAndSettle();
    expect(c.jamaratPillar, 'wusta');
    expect(find.text('0 / 7'), findsOneWidget);
  });

  testWidgets('"Start a new count" clears the finished counter', (
    tester,
  ) async {
    final c = await controller(tester, {});
    await show(tester, c, () => HaramModeTab(controller: c));
    await countTo(tester, 7);
    await tester.tap(find.text(l10n.counterStartAgain));
    await tester.pumpAndSettle();
    expect(c.tawafLaps, 0);
  });

  testWidgets('marking the last Umrah step ends with the completion sheet', (
    tester,
  ) async {
    final ids = kUmrahGuideSteps.map((s) => s.id).toList();
    final c = await controller(tester, {
      'umrah_completed_steps_v1': ids.sublist(0, ids.length - 1),
    });
    await show(
      tester,
      c,
      () => UmrahGuideTab(
        controller: c,
        initialStepId: ids.last,
        onOpenHaramCounter: (_, {jamaratPillar}) {},
        onOpenWasiyya: () {},
      ),
    );
    await tester.tap(find.text(l10n.mark));
    await tester.pumpAndSettle();
    expect(find.text(l10n.umrahCompleteTitle), findsOneWidget);
    expect(find.text(l10n.umrahAcceptMessage), findsOneWidget);
    await tester.tap(find.text(l10n.guideClearTicks));
    await tester.pumpAndSettle();
    expect(c.completedUmrahSteps, isEmpty);
  });

  // A layout overflow throws and fails the test.
  for (final lang in AppLang.values) {
    testWidgets('counter fits a narrow phone in ${lang.code}', (tester) async {
      final c = await controller(tester, {'umrah_trans_lang_v1': 'en'});
      // The space left between the app's top bar and bottom navigation.
      final area = Size(320, 640.0 - 60 - 61);
      await show(
        tester,
        c,
        () => HaramModeTab(controller: c),
        lang: lang,
        size: area,
      );
      await countTo(tester, 7);
      expect(
        find.text(lang.l10n.counterDoneTitle(lang.l10n.tawaf)),
        findsOneWidget,
      );
      await tester.tap(find.text(lang.l10n.startSaiCounter));
      await tester.pumpAndSettle();
      await c.setLapMode('jamarat');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
