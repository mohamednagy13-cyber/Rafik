import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/azan_settings.dart';
import 'package:umrah_duas/models/hifz.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/screens/hifz_practice_screen.dart';
import 'package:umrah_duas/screens/hifz_screen.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/state/hifz_plan.dart';
import 'package:umrah_duas/state/worship_log.dart';
import 'package:umrah_duas/widgets/hifz_card.dart';
import 'package:umrah_duas/widgets/hifz_sheets.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => loadFonts(robotoPath));

  group('the plan', () {
    late Quran quran;
    late HifzPlan plan;
    final today = DateTime(2026, 12, 30);
    DateTime after(int days) => DateTime(2026, 12, 30 + days);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      quran = await Quran.load();
      plan = HifzPlan();
      await plan.load();
    });

    HifzGoal juz30(HifzOrder order) => HifzGoal(
          from: quran.juzStart(30),
          to: Quran.ayahTotal - 1,
          order: order,
        );

    test('without a goal there is nothing new', () {
      expect(plan.next(quran), isNull);
      expect(plan.review(quran, today), isEmpty);
    });

    test('portions stay in one sura and cover the goal once', () async {
      for (final order in HifzOrder.values) {
        for (final size in HifzPlan.sizes) {
          await plan.forget(0, Quran.ayahTotal - 1);
          await plan.start(juz30(order), size);
          final suras = <int>[];
          for (;;) {
            final next = plan.next(quran);
            if (next == null) break;
            final a = quran.ref(next.from), b = quran.ref(next.to);
            expect(a.sura, b.sura);
            expect(plan.known(next.from, next.to), 0);
            if (suras.lastOrNull != a.sura) suras.add(a.sura);
            await plan.learned(quran, next.from, next.to, today);
          }
          expect(plan.known(quran.juzStart(30), Quran.ayahTotal - 1), 564);
          final expected = [for (var s = 78; s <= 114; s++) s];
          expect(
            suras,
            order == HifzOrder.forward ? expected : expected.reversed,
          );
        }
      }
    });

    test('the longest ayah is a portion of its own', () async {
      final debt = quran.index(2, 282);
      await plan.start(HifzGoal(from: debt, to: debt + 1), 1);
      expect(plan.next(quran), (from: debt, to: debt));
    });

    test('a short remainder is not left for a day of its own', () async {
      final measure = HifzMeasure.of(quran);
      await plan.start(HifzGoal.whole, 4);
      for (var i = 0; i < 60; i++) {
        final next = plan.next(quran)!;
        final sura = quran.sura(quran.ref(next.from).sura);
        final end = sura.start + sura.ayahCount - 1;
        if (next.to < end) {
          expect(measure.pages(next.to + 1, end), greaterThan(0.29));
        }
        await plan.learned(quran, next.from, next.to, today);
      }
    });

    test('reviews move apart when known well, and start over when not',
        () async {
      await plan.learned(quran, 0, 6, today);
      expect(plan.review(quran, today), isEmpty);
      var day = after(1);
      for (final gap in [3, 7, 14, 30, 60, 60]) {
        final [piece] = plan.review(quran, day);
        await plan.reviewed(quran, piece, true, day);
        expect(plan.review(quran, day), isEmpty);
        final due = plan.pieces.single.due;
        expect(due, DateTime(day.year, day.month, day.day + gap));
        day = due;
      }
      await plan.reviewed(quran, plan.pieces.single, false, day);
      expect(plan.pieces.single.due, DateTime(day.year, day.month, day.day + 1));
    });

    test('after two months away a day of review stays a day', () async {
      final measure = HifzMeasure.of(quran);
      await plan.start(HifzGoal.whole, 4);
      for (var i = 0; i < 40; i++) {
        final next = plan.next(quran)!;
        await plan.learned(quran, next.from, next.to, after(i));
      }
      final back = after(100);
      final list = plan.review(quran, back);
      double pages(List<HifzPiece> l) =>
          l.fold(0, (sum, p) => sum + measure.pages(p.from, p.to));
      expect(pages(list), lessThan(6));
      expect(plan.waiting(quran, back).length + list.length, 40);
      // Doing them does not bring more in on the same day.
      for (final p in list) {
        await plan.reviewed(quran, p, true, back);
      }
      expect(plan.review(quran, back), isEmpty);
      expect(plan.waiting(quran, back), isNotEmpty);
    });

    test('knowing all of it leaves nothing new and a bearable review',
        () async {
      await plan.start(HifzGoal.whole, 2);
      await plan.addKnown(quran, 0, Quran.ayahTotal - 1, today);
      expect(plan.next(quran), isNull);
      expect(plan.daysLeft(quran), 0);
      expect(plan.known(0, Quran.ayahTotal - 1), Quran.ayahTotal);
      expect(plan.knownPages(quran), closeTo(604, 0.01));
      final measure = HifzMeasure.of(quran);
      for (var i = 1; i < 150; i++) {
        final list = plan.review(quran, after(i));
        // About a juz a day at most, and nothing waits for long.
        expect(list.fold(0.0, (sum, p) => sum + measure.pages(p.from, p.to)),
            lessThan(22));
        for (final p in list) {
          expect(after(i).difference(p.due).inDays, lessThan(14));
          await plan.reviewed(quran, p, true, after(i));
        }
      }
    });

    test('juz ticked one by one are spread like all at once', () async {
      final measure = HifzMeasure.of(quran);
      for (var juz = 1; juz <= 30; juz++) {
        final range = juzRange(quran, juz);
        await plan.addKnown(quran, range.from, range.to, today);
      }
      final perDay = <DateTime, double>{};
      for (final p in plan.pieces) {
        perDay[p.due] = (perDay[p.due] ?? 0) + measure.pages(p.from, p.to);
      }
      expect(perDay.length, greaterThan(35));
      expect(perDay.values.every((pages) => pages < 20), isTrue);
      expect(plan.pieces.every((p) => p.due.isAfter(today)), isTrue);
      expect(plan.pieces.every((p) => !p.due.isAfter(after(45))), isTrue);
    });

    test('ticking more leaves reviewed portions at their dates', () async {
      final naba = suraRange(quran.sura(78));
      await plan.addKnown(quran, naba.from, naba.to, today);
      final first = plan.pieces.first;
      await plan.reviewed(quran, first, true, today);
      final due = plan.pieces.first.due;
      final again = HifzPlan();
      await again.load();
      final juz = juzRange(quran, 1);
      await again.addKnown(quran, juz.from, juz.to, today);
      expect(again.pieces.firstWhere((p) => p.from == first.from).due, due);
    });

    test('a mark can be taken back with all that was there', () async {
      await plan.start(juz30(HifzOrder.forward), 2);
      final next = plan.next(quran)!;
      await plan.learned(quran, next.from, next.to, today);
      final piece = plan.pieces.single;
      final undo = plan.undoPoint();
      await plan.reviewed(quran, piece, true, today);
      expect(plan.pieces.single.step, 1);
      await undo();
      expect(plan.pieces.single.step, 0);
      expect(plan.pieces.single.due, piece.due);
      final again = HifzPlan();
      await again.load();
      expect(again.pieces.single.step, 0);
    });

    test('a size written as 2.0 does not lose the portions', () async {
      SharedPreferences.setMockInitialValues({
        'rafik_hifz_v1': '{"size":2.0,"pieces":[[7,9,0,"2026-12-30"]]}',
      });
      await plan.load();
      expect(plan.size, 2);
      expect(plan.pieces, hasLength(1));
    });

    test('what was known before is never given as new', () async {
      final naba = quran.sura(78);
      await plan.start(juz30(HifzOrder.forward), 2);
      await plan.addKnown(
          quran, naba.start, naba.start + naba.ayahCount - 1, today);
      expect(quran.ref(plan.next(quran)!.from), const AyahRef(79, 1));
      await plan.forget(naba.start + 10, naba.start + 12);
      expect(plan.next(quran), (from: naba.start + 10, to: naba.start + 12));
      expect(plan.known(naba.start, naba.start + naba.ayahCount - 1),
          naba.ayahCount - 3);
    });

    test("short suras add up to a day's portion", () async {
      await plan.start(juz30(HifzOrder.backward), 2);
      var portions = 0;
      while (!plan.newDone(today)) {
        final next = plan.next(quran)!;
        await plan.learned(quran, next.from, next.to, today);
        portions++;
      }
      expect(portions, greaterThan(1));
      expect(plan.newDone(after(1)), isFalse);
    });

    test('is kept', () async {
      await plan.start(juz30(HifzOrder.backward), 4);
      await plan.learned(quran, 6230, 6235, today);
      final again = HifzPlan();
      await again.load();
      expect(again.goal!.order, HifzOrder.backward);
      expect(again.goal!.from, quran.juzStart(30));
      expect(again.size, 4);
      expect(again.pieces.single.toJson(), [6230, 6235, 0, '2026-12-31']);
      expect(again.next(quran), plan.next(quran));
    });

    test('what cannot be read is dropped, the rest stays', () async {
      SharedPreferences.setMockInitialValues({
        'rafik_hifz_v1': '{"goal":{"from":5,"to":1,"order":"x"},"size":3,'
            '"pieces":[[0,6,99,"2026-12-01"],[3,9,0,"2026-12-01"],'
            '[7,99999,0,"2026-12-01"],["a"],[10,12,0,"never"]],"done":7}',
      });
      await plan.load();
      expect(plan.goal, isNull);
      expect(plan.size, 2);
      expect(plan.pieces.single.toJson(), [0, 6, 5, '2026-12-01']);
      SharedPreferences.setMockInitialValues({'rafik_hifz_v1': '['});
      await plan.load();
      expect(plan.pieces, isEmpty);
    });
  });

  group('the screens', () {
    Future<(AppController, Quran)> begin(
      WidgetTester tester, [
      Map<String, Object> prefs = const {},
    ]) async {
      final c = await startController(tester, prefs);
      final quran = (await tester.runAsync(Quran.load))!;
      return (c, quran);
    }

    HifzGoal naba(Quran quran) {
      final range = suraRange(quran.sura(78));
      return HifzGoal(from: range.from, to: range.to);
    }

    testWidgets('from no plan to the first portion learned', (tester) async {
      final (c, quran) = await begin(tester);
      final l10n = AppLang.en.l10n;
      await showScreen(
        tester,
        c,
        () => HifzScreen(controller: c, quran: quran),
        inScaffold: false,
      );
      await tester.tap(find.text(l10n.hifzOneSura));
      await tester.pump();
      await tester.ensureVisible(find.text(l10n.hifzStart));
      await tester.pump();
      await tester.tap(find.text(l10n.hifzStart));
      await tester.pumpAndSettle();
      expect(c.hifz.goal!.from, quran.sura(67).start);

      final first = c.hifz.next(quran)!;
      await tester.tap(find.text(l10n.hifzMemorize));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.hifzLearned));
      await tester.pumpAndSettle();
      expect(c.hifz.known(first.from, first.to), first.to - first.from + 1);
      expect(find.textContaining('Next review'), findsOneWidget);
      expect(find.text(l10n.hifzNoReview), findsOneWidget);
      // Learning is worship with the Quran.
      expect(c.worship.on(c.worshipDay), {Deed.quran});
    });

    testWidgets('a review hides the words until touched', (tester) async {
      final (c, quran) = await begin(tester);
      final l10n = AppLang.en.l10n;
      final day = c.worshipDay;
      final start = quran.sura(112).start;
      await c.hifz.learned(quran, start, start + 3,
          DateTime(day.year, day.month, day.day - 1));
      await showScreen(
        tester,
        c,
        () => HifzPracticeScreen(
          controller: c,
          quran: quran,
          from: start,
          to: start + 3,
          piece: c.hifz.pieces.single,
        ),
        inScaffold: false,
      );
      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel(l10n.hifzAyahHidden(1)), findsOneWidget);
      final place = tester.getRect(find.byKey(const ValueKey('ayah-1')));
      await tester.tap(find.byKey(const ValueKey('ayah-1')));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(l10n.hifzAyahHidden(1)), findsNothing);
      expect(find.bySemanticsLabel(l10n.hifzAyahHidden(2)), findsOneWidget);
      expect(tester.getRect(find.byKey(const ValueKey('ayah-1'))), place);
      handle.dispose();
    });

    testWidgets('ticking and unticking what is known', (tester) async {
      final (c, quran) = await begin(tester);
      final l10n = AppLang.en.l10n;
      await showScreen(
        tester,
        c,
        () => HifzKnownSheet(
          plan: c.hifz,
          quran: quran,
          today: c.worshipDay,
        ),
      );
      final fatiha = find.byKey(const ValueKey('known-0-6'));
      await tester.tap(fatiha);
      await tester.pumpAndSettle();
      expect(c.hifz.known(0, 6), 7);
      await tester.tap(fatiha);
      await tester.pumpAndSettle();
      expect(c.hifz.known(0, 6), 7);
      await tester.tap(find.text(l10n.hifzRemove));
      await tester.pumpAndSettle();
      expect(c.hifz.pieces, isEmpty);
    });

    testWidgets('leaving does not stop a sound that took over', (tester) async {
      final (c, quran) = await begin(tester);
      final start = quran.sura(112).start;
      await showScreen(
        tester,
        c,
        () => HifzPracticeScreen(
          controller: c,
          quran: quran,
          from: start,
          to: start + 3,
        ),
        inScaffold: false,
      );
      final l10n = AppLang.en.l10n;
      await tester.tap(find.text(l10n.listen));
      await tester.pump();
      expect(find.text(l10n.stop2), findsOneWidget);
      c.toggleAzanPreview(MuadhinVoice.values.first);
      await tester.pump();
      expect(find.text(l10n.listen), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(c.quranPlayingAyah, isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(c.previewingMuadhin, MuadhinVoice.values.first);
      c.stopAllPlayback(silentStatus: true);
    });

    testWidgets('"I know it by heart" can be undone', (tester) async {
      final (c, quran) = await begin(tester);
      final l10n = AppLang.en.l10n;
      final start = quran.sura(112).start;
      await showScreen(
        tester,
        c,
        () => Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HifzPracticeScreen(
                  controller: c,
                  quran: quran,
                  from: start,
                  to: start + 3,
                ),
              ),
            ),
            child: const Text('go'),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.hifzLearned));
      await tester.pumpAndSettle();
      expect(c.hifz.pieces, hasLength(1));
      await tester.tap(find.text(l10n.undo));
      await tester.pumpAndSettle();
      expect(c.hifz.pieces, isEmpty);
    });

    testWidgets('completing a sura known in part asks first', (tester) async {
      final (c, quran) = await begin(tester);
      final sura = suraRange(quran.sura(1));
      await c.hifz.learned(quran, 0, 2, c.worshipDay);
      await showScreen(
        tester,
        c,
        () => HifzKnownSheet(plan: c.hifz, quran: quran, today: c.worshipDay),
      );
      await tester.tap(find.byKey(ValueKey('known-${sura.from}-${sura.to}')));
      await tester.pumpAndSettle();
      expect(c.hifz.known(sura.from, sura.to), 3);
      await tester.tap(find.text(AppLang.en.l10n.hifzLearned));
      await tester.pumpAndSettle();
      expect(c.hifz.known(sura.from, sura.to), 7);
    });

    testWidgets('leaving while it recites stops the recitation',
        (tester) async {
      final (c, quran) = await begin(tester);
      final start = quran.sura(112).start;
      await showScreen(
        tester,
        c,
        () => Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HifzPracticeScreen(
                  controller: c,
                  quran: quran,
                  from: start,
                  to: start + 3,
                ),
              ),
            ),
            child: const Text('go'),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppLang.en.l10n.listen));
      await tester.pump();
      expect(c.isPlaying, isTrue);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(c.isPlaying, isFalse);
      expect(c.quranPlayingAyah, isNull);
    });

    for (final lang in AppLang.values) {
      testWidgets('fit a narrow phone in ${lang.code}', (tester) async {
        final (c, quran) = await begin(tester, {'umrah_app_lang': lang.code});
        const size = Size(320, 640);
        final day = c.worshipDay;
        Future<void> look(Widget Function() screen, bool inScaffold) async {
          await showScreen(tester, c, screen,
              lang: lang, size: size, inScaffold: inScaffold);
          for (var i = 0; i < 4; i++) {
            await tester.drag(
                find.byType(Scrollable).first, const Offset(0, -500));
            await tester.pumpAndSettle();
          }
          await tester.pumpWidget(const SizedBox());
        }

        Widget plan() => HifzScreen(controller: c, quran: quran);
        await look(plan, false);
        await c.hifz.start(naba(quran), 1);
        await c.hifz.learned(quran, 0, 6,
            DateTime(day.year, day.month, day.day - 1));
        await look(plan, false);
        for (final piece in [null, c.hifz.pieces.first]) {
          await look(
            () => HifzPracticeScreen(
              controller: c,
              quran: quran,
              from: 0,
              to: 6,
              piece: piece,
            ),
            false,
          );
        }
        await look(
          () => HifzPlanSheet(plan: c.hifz, quran: quran, today: day),
          true,
        );
        await look(
          () => HifzKnownSheet(plan: c.hifz, quran: quran, today: day),
          true,
        );
        await look(
          () => ListView(
            children: [
              for (final today in [true, false])
                HifzCard(controller: c, quran: quran, onToday: today),
            ],
          ),
          true,
        );
      });
    }
  });
}
