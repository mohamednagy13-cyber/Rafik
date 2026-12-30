import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/models/hifz.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/state/hifz_plan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
}
