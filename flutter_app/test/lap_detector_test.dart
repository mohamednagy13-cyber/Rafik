import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/models/lap_detector.dart';

import 'support/walks.dart';

void main() {
  final later = DateTime(2027, 1, 1, 6);

  group('Tawaf', () {
    test('counts each round just after the Black Stone line', () {
      for (final radius in [15.0, 40.0, 120.0]) {
        final d = TawafDetector(0);
        final path = tawafPath(radius, 5.2).toList();
        final called = walk(d, path);
        expect(d.count, 5, reason: 'radius $radius');
        final round = path.length / 5.2;
        for (var i = 0; i < called.length; i++) {
          final at = called[i] / round;
          expect(at, inInclusiveRange(i + 1, i + 1.2), reason: '$radius');
        }
      }
    });

    test('never counts the seventh round by itself', () {
      final d = TawafDetector(0);
      walk(d, tawafPath(30, 9));
      expect(d.count, 6);
      expect(d.state, LapState.confirmLast);
      expect(d.progress, 1);
    });

    test('drift of ten metres still gives the right count at 40 m', () {
      for (var seed = 0; seed < 20; seed++) {
        final d = TawafDetector(0);
        walk(d, tawafPath(40, 5.35), drift: Drift(10, seed));
        expect(d.count, 5, reason: 'seed $seed');
      }
    });

    test('bad drift near the Kaaba loses rounds, but adds none', () {
      var unsure = 0;
      for (var seed = 0; seed < 60; seed++) {
        final d = TawafDetector(0);
        walk(d, tawafPath(20, 5.35), drift: Drift(12, seed));
        expect(d.count, lessThanOrEqualTo(5), reason: 'seed $seed');
        expect(d.state, isNot(LapState.confirmLast));
        if (d.state == LapState.unsure) unsure++;
      }
      expect(unsure, greaterThan(20));
    });

    test('standing still counts nothing', () {
      for (var seed = 0; seed < 20; seed++) {
        final d = TawafDetector(0);
        walk(d, List.filled(240, (25.0, 5.0)), drift: Drift(6, seed));
        expect(d.count, 0, reason: 'seed $seed');
      }
    });

    test('walking the other way round counts nothing', () {
      final d = TawafDetector(0);
      walk(d, tawafPath(30, 3).toList().reversed);
      expect(d.count, 0);
    });

    test('turned on half way round, it waits for the line', () {
      final d = TawafDetector(0);
      final path = tawafPath(30, 2.2).toList();
      final half = path.length * 5 ~/ 22;
      walk(d, path.sublist(half, half + 4));
      expect(d.state, LapState.waiting);
      walk(d, path.sublist(half + 4), from: DateTime(2027, 1, 1, 0, 0, 20));
      expect(d.count, 1);
    });

    test('a tap close to the line is that round, not one more', () {
      final d = TawafDetector(0);
      final path = tawafPath(30, 2.2).toList();
      final nearEnd = path.length * 10 ~/ 22 - 2;
      walk(d, path.take(nearEnd));
      expect(d.count, 0);
      final at = DateTime(2027).add(kStep * nearEnd);
      d.onTap(at);
      walk(d, path.skip(nearEnd), from: at);
      expect(d.count, 2);
    });

    test('a round with a long silence is left to a tap, then it goes on', () {
      final d = TawafDetector(1);
      final path = tawafPath(30, 2.2).toList();
      final quarter = path.length ~/ 9;
      walk(d, path.take(quarter));
      var at = DateTime(2027).add(kStep * quarter);
      d.tick(at.add(const Duration(seconds: 30)));
      expect(d.state, LapState.noSignal);
      at = at.add(const Duration(minutes: 1));
      final end = path.length * 10 ~/ 22;
      walk(d, path.sublist(quarter + 12, end), from: at);
      expect(d.count, 1);
      expect(d.state, LapState.unsure);
      at = at.add(kStep * (end - quarter - 12));
      d.onTap(at);
      walk(d, path.skip(end), from: at);
      expect(d.count, 3);
    });

    test('undoing a round leaves the next one to a tap', () {
      final d = TawafDetector(0);
      walk(d, tawafPath(30, 1.3));
      expect(d.count, 1);
      d.onUndo();
      walk(d, tawafPath(30, 1.3), from: later);
      expect(d.count, 0);
      expect(d.state, LapState.unsure);
    });

    test('poor readings and other places are not followed', () {
      final d = TawafDetector(0);
      walk(d, tawafPath(30, 1.3), accuracy: 60);
      expect((d.count, d.state), (0, LapState.noSignal));
      walk(d, tawafPath(900, 0.1), from: later);
      expect((d.count, d.state), (0, LapState.away));
    });
  });

  group("Sa'i", () {
    test('counts each length on arrival, Safa to Marwah first', () {
      final d = SaiDetector(0);
      expect(walk(d, saiPath(5.5)), hasLength(5));
      expect(d.count, 5);
    });

    test('never counts the seventh by itself', () {
      final d = SaiDetector(0);
      walk(d, saiPath(7));
      expect((d.count, d.state), (6, LapState.confirmLast));
    });

    test('drift of twenty metres still gives the right count', () {
      var right = 0;
      for (var seed = 0; seed < 40; seed++) {
        final d = SaiDetector(0);
        walk(d, saiPath(5.5), drift: Drift(20, seed));
        expect(d.count, lessThanOrEqualTo(5), reason: 'seed $seed');
        if (d.count == 5) right++;
      }
      expect(right, greaterThanOrEqualTo(38));
    });

    test('with one lap counted it waits at Marwah, not at Safa', () {
      final d = SaiDetector(1);
      walk(d, saiPath(0.5));
      expect((d.count, d.state), (1, LapState.waiting));
    });

    test('turning back before the end counts nothing', () {
      final d = SaiDetector(0);
      final most = saiPath(0.8).toList();
      walk(d, [...most, ...most.reversed]);
      expect((d.count, d.state), (0, LapState.unsure));
    });
  });
}
