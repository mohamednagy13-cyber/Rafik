import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';
import 'package:umrah_duas/widgets/sebha.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/screens/tasbih_screen.dart';
import 'package:umrah_duas/models/sebha_style.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/models/dhikr_phrase.dart';
import 'package:umrah_duas/state/tasbih_counter.dart';
import 'support/app_host.dart';

void main() {
  testWidgets('each count draws a bead across, and the style is kept', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final counter = TasbihCounter();
    await counter.load();
    await showScreen(
      tester,
      AppController(),
      () => TasbihScreen(counter: counter),
      inScaffold: false,
    );
    SebhaPainter painter() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter)
        .whereType<SebhaPainter>()
        .first;
    expect(painter().drawn, 0);
    await tester.tap(find.text(AppLang.en.l10n.tasbihTap));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(painter().drawn, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(painter().drawn, 1);

    await tester.tap(find.byIcon(RafikIcons.palette));
    await tester.pumpAndSettle();
    final amber = find.text(AppLang.en.l10n.sebhaAmber);
    await tester.ensureVisible(amber);
    await tester.pumpAndSettle();
    await tester.tap(amber);
    await tester.pumpAndSettle();
    expect(painter().color, SebhaColor.amber);
    final again = TasbihCounter();
    await again.load();
    expect(again.color, SebhaColor.amber);
    expect(again.shape, SebhaShape.round);
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;
  TasbihCounter counter() => TasbihCounter(now: () => now);

  setUp(() {
    now = DateTime(2026, 12, 26, 9);
    SharedPreferences.setMockInitialValues({});
  });

  test('counts each phrase on its own and totals the day', () async {
    final t = counter();
    t.increment();
    t.increment();
    await t.selectPhrase(kDhikrPhrases[1]);
    t.increment();
    expect(t.count, 1);
    expect(t.countOf(kDhikrPhrases[0]), 2);
    expect(t.todayTotal, 3);

    await t.undo();
    await t.undo(); // Never below zero.
    expect(t.count, 0);
    expect(t.todayTotal, 2);
  });

  test('a round of 33 shows full, then the next one starts at 1', () async {
    final t = counter();
    for (var i = 1; i < 33; i++) {
      expect(t.increment(), isFalse);
    }
    expect(t.increment(), isTrue);
    expect((t.inRound, t.rounds), (33, 1));
    t.increment();
    expect((t.inRound, t.rounds), (1, 1));

    await t.setTarget(0);
    expect((t.inRound, t.rounds), (34, 0));
    expect(t.increment(), isFalse);
  });

  test('a new day starts from zero, also with the app open', () {
    final t = counter();
    t.increment();
    now = DateTime(2026, 12, 27, 0, 1);
    expect(t.count, 0);
    expect(t.todayTotal, 0);
    t.increment();
    expect(t.todayTotal, 1);
  });

  test('counts, phrase and round size survive a restart', () async {
    final t = counter();
    await t.selectPhrase(kDhikrPhrases[4]);
    await t.setTarget(100);
    t.increment();
    t.increment();
    await pumpEventQueue();

    final same = counter();
    await same.load();
    expect(same.phrase.id, kDhikrPhrases[4].id);
    expect((same.target, same.count), (100, 2));

    now = now.add(const Duration(days: 1));
    final nextDay = counter();
    await nextDay.load();
    expect(nextDay.todayTotal, 0);
  });

  test('unreadable saved counts start from zero', () async {
    SharedPreferences.setMockInitialValues({
      'rafik_tasbih_counts_v1': '{broken',
      'rafik_tasbih_target_v1': 7,
      'rafik_tasbih_phrase_v1': 'gone',
    });
    final t = counter();
    await t.load();
    expect((t.count, t.target, t.phrase.id),
        (0, 33, kDhikrPhrases.first.id));
  });
}
