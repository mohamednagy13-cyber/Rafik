import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/ramadan_task.dart';
import 'package:umrah_duas/state/ramadan_plan.dart';

import 'support/render_check.dart';

const _key = 'rafik_ramadan_plan_v1';

void main() {
  setUpAll(() => loadFonts(robotoPath));

  group('the lines of a day', () {
    List<RamadanTask> on(int day, {bool fast = false}) =>
        RamadanTask.daily(day, voluntaryFast: fast);

    test('Laylat al-Qadr runs from the evening of day 20 to day 29', () {
      expect(
        [for (var d = 1; d <= 30; d++) if (on(d).contains(RamadanTask.qadr)) d],
        [for (var d = 20; d <= 29; d++) d],
      );
    });

    test('night prayer starts on the evening before day 1', () {
      expect(on(-1), isNot(contains(RamadanTask.night)));
      expect(on(0), contains(RamadanTask.night));
      expect(on(29), contains(RamadanTask.night));
      // Its evening may be the night of Eid.
      expect(on(30), isNot(contains(RamadanTask.night)));
    });

    test('the fast is a duty in the month and voluntary before it', () {
      expect(on(1), contains(RamadanTask.fast));
      expect(on(30), contains(RamadanTask.fast));
      expect(on(1, fast: true), isNot(contains(RamadanTask.voluntaryFast)));
      expect(on(-10), isNot(contains(RamadanTask.fast)));
      expect(on(-10, fast: true), contains(RamadanTask.voluntaryFast));
      expect(on(-10), isNot(contains(RamadanTask.voluntaryFast)));
    });

    test('no voluntary fast on the last two days before the month', () {
      expect(on(-2, fast: true), contains(RamadanTask.voluntaryFast));
      expect(on(-1, fast: true), isNot(contains(RamadanTask.voluntaryFast)));
      expect(on(0, fast: true), isNot(contains(RamadanTask.voluntaryFast)));
    });

    test('Zakat al-Fitr closes the month', () {
      expect(RamadanTask.closing(26), isEmpty);
      expect(RamadanTask.closing(27), [RamadanTask.zakatFitr]);
      expect(RamadanTask.closing(30), [RamadanTask.zakatFitr]);
      expect(RamadanTask.closing(-5), isEmpty);
    });

    test('every line has its texts in every language', () {
      for (final lang in AppLang.values) {
        for (final t in RamadanTask.values) {
          expect(t.title(lang.l10n), isNotEmpty);
          // A statement about the religion never stands without its source.
          expect(t.note(lang.l10n) == null, t.sources(lang.l10n).isEmpty);
        }
      }
    });
  });

  group('the ticks', () {
    final day = DateTime(2027, 2, 12, 23, 50);

    Future<RamadanPlan> load([String? saved]) async {
      SharedPreferences.setMockInitialValues({_key: ?saved});
      final plan = RamadanPlan();
      await plan.load();
      return plan;
    }

    test('stay with their own day and year, also after a restart', () async {
      final plan = await load();
      await plan.toggle('quran', day);
      await plan.toggleOnce('makeUp', 1448);
      final again = RamadanPlan();
      await again.load();
      expect(again.isDone('quran', DateTime(2027, 2, 12)), isTrue);
      expect(again.isDone('quran', DateTime(2027, 2, 13)), isFalse);
      expect(again.isDone('fast', day), isFalse);
      expect(again.isDoneOnce('makeUp', 1448), isTrue);
      expect(again.isDoneOnce('makeUp', 1449), isFalse);
      await again.toggle('quran', day);
      expect(again.isDone('quran', day), isFalse);
    });

    test('damaged data opens empty', () async {
      for (final saved in [
        '',
        'x',
        '[]',
        '7',
        '{"days":[],"once":4,"own":"a"}',
        '{"days":{"2027-02-12":"quran"},"once":{"1448":[3]},"own":[{"id":1}]}',
      ]) {
        final plan = await load(saved);
        expect(plan.isDone('quran', day), isFalse, reason: saved);
        expect(plan.isDoneOnce('3', 1448), isFalse, reason: saved);
        expect(plan.own, isEmpty, reason: saved);
        await plan.toggle('quran', day);
        expect(plan.isDone('quran', day), isTrue, reason: saved);
      }
    });

    test('own lines can be added and removed with their ticks', () async {
      final plan = await load();
      await plan.addOwn('   ');
      expect(plan.own, isEmpty);
      await plan.addOwn(' Call my parents ');
      await plan.addOwn('x' * 200);
      expect(plan.own.first.text, 'Call my parents');
      expect(plan.own.last.text.length, RamadanPlan.maxOwnLength);
      final first = plan.own.first.id;
      await plan.toggle(first, day);
      await plan.removeOwn(first);
      expect(plan.own, hasLength(1));
      expect(plan.isDone(first, day), isFalse);
      // A new line never takes over an old one's ticks.
      await plan.addOwn('Another');
      expect(plan.own.map((o) => o.id).toSet(), hasLength(2));
    });
  });
}
