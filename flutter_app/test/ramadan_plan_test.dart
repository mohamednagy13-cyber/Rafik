import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/models/ramadan_task.dart';
import 'package:umrah_duas/screens/prayer_tracker_screen.dart';
import 'package:umrah_duas/screens/quran_reader.dart';
import 'package:umrah_duas/screens/ramadan_screen.dart';
import 'package:umrah_duas/state/prayer_log.dart';
import 'package:umrah_duas/state/ramadan_plan.dart';
import 'package:umrah_duas/state/worship_log.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

const _key = 'rafik_ramadan_plan_v1';

void main() {
  setUpAll(() => loadFonts(robotoPath));

  group('the lines of a day', () {
    List<RamadanTask> on(int day, {bool fast = false}) =>
        RamadanTask.daily(day, voluntaryFast: fast);

    test('Laylat al-Qadr runs from the evening of day 20 to day 29', () {
      expect(
        [
          for (var d = 1; d <= 30; d++)
            if (on(d).contains(RamadanTask.qadr)) d,
        ],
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

  group('the page', () {
    for (final (lang, size) in [
      (AppLang.en, const Size(320, 640)),
      (AppLang.id, const Size(320, 640)),
      (AppLang.ur, const Size(320, 640)),
      (AppLang.ar, const Size(360, 740)),
    ]) {
      final l10n = lang.l10n;

      Future<void> reveal(WidgetTester tester, Finder what) async {
        await tester.scrollUntilVisible(
          what,
          150,
          scrollable: find
              .descendant(
                of: find.byKey(const ValueKey('ramadan-plan')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.ensureVisible(what);
        await tester.pumpAndSettle();
      }

      testWidgets('prepares before the month (${lang.code})', (tester) async {
        final c = await startController(tester, {'umrah_app_lang': lang.code});
        await showScreen(
          tester,
          c,
          () => RamadanScreen(
            controller: c,
            plan: true,
            clock: () => DateTime(2026, 12, 30, 10),
          ),
          lang: lang,
          size: size,
          inScaffold: false,
        );
        expect(find.text(l10n.ramadanEachDay), findsOneWidget);
        expect(find.byKey(const ValueKey('moon-1')), findsNothing);
        await reveal(tester, find.text(l10n.prepMakeUp));
        await tester.tap(find.text(l10n.prepMakeUp));
        await tester.pumpAndSettle();
        expect(c.ramadanPlan.isDoneOnce('makeUp', 1448), isTrue);

        await reveal(tester, find.byKey(const ValueKey('open-times')));
        await tester.tap(find.byKey(const ValueKey('open-times')));
        await tester.pumpAndSettle();
        expect(find.text(l10n.dayColumn), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('follows a day of the month (${lang.code})', (tester) async {
        await tester.runAsync(Quran.load);
        final c = await startController(tester, {'umrah_app_lang': lang.code});
        await showScreen(
          tester,
          c,
          () => RamadanScreen(
            controller: c,
            plan: true,
            clock: () => DateTime(2027, 2, 12, 10),
          ),
          lang: lang,
          size: size,
          inScaffold: false,
        );
        await tester.tap(find.text(l10n.taskFast));
        await tester.pumpAndSettle();
        expect(c.ramadanPlan.isDone('fast', DateTime(2027, 2, 12)), isTrue);

        // A day that has passed can still be ticked, one to come can't.
        await tester.tap(find.byKey(const ValueKey('moon-6')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('moon-4')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.taskFast));
        await tester.pumpAndSettle();
        expect(c.ramadanPlan.isDone('fast', DateTime(2027, 2, 11)), isTrue);
        expect(c.ramadanPlan.isDone('fast', DateTime(2027, 2, 13)), isFalse);

        await reveal(tester, find.text(l10n.ramadanPlanAdd));
        await tester.tap(find.text(l10n.ramadanPlanAdd));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Call home');
        await tester.tap(find.text(l10n.save));
        await tester.pumpAndSettle();
        await reveal(tester, find.text('Call home'));
        await tester.tap(find.text('Call home'));
        await tester.pumpAndSettle();
        final id = c.ramadanPlan.own.single.id;
        expect(c.ramadanPlan.isDone(id, DateTime(2027, 2, 11)), isTrue);
        await tester.tap(find.byKey(ValueKey('remove-$id')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.delete));
        await tester.pumpAndSettle();
        expect(find.text('Call home'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a line opens what it is about', (tester) async {
      await tester.runAsync(Quran.load);
      final c = await startController(tester);
      final opened = <String>[];
      c.onNavigateToTab = opened.add;
      await showScreen(
        tester,
        c,
        () => RamadanScreen(
          controller: c,
          plan: true,
          clock: () => DateTime(2027, 2, 12, 10),
        ),
        inScaffold: false,
      );
      Future<void> open(String name) async {
        final button = find.byKey(ValueKey('open-$name'));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await open('prayers');
      expect(find.byType(PrayerTrackerScreen), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      await open('adhkar');
      // These go by the time now, not by the page's clock.
      final evening = c.autoAdhkarMode == AdhkarTimeMode.evening;
      expect(opened, [evening ? 'adhkar_evening' : 'adhkar_morning']);
      // Without a khatma, the juz of the day.
      await open('quran');
      final reader = tester.widget<QuranReader>(find.byType(QuranReader));
      final quran = await Quran.load();
      final juz5 = quran.ref(quran.juzStart(5));
      expect((reader.sura, reader.startAya), (juz5.sura, juz5.aya));
    });

    testWidgets('nothing has to be ticked twice', (tester) async {
      final c = await startController(tester);
      final date = DateTime(2027, 2, 12);
      for (var i = 0; i < 5; i++) {
        await c.prayerLog.setMark(date, i, PrayerMark.prayed);
      }
      await showScreen(
        tester,
        c,
        () => RamadanScreen(
          controller: c,
          plan: true,
          clock: () => DateTime(2027, 2, 12, 10),
        ),
        inScaffold: false,
      );
      Finder line(RamadanTask task) => find.text(task.title(AppLang.en.l10n));
      Future<void> tap(RamadanTask task) async {
        await tester.ensureVisible(line(task));
        await tester.pumpAndSettle();
        await tester.tap(line(task));
        await tester.pumpAndSettle();
      }

      // Read from the prayer tracker, so touching it leads there.
      await tap(RamadanTask.prayers);
      expect(find.byType(PrayerTrackerScreen), findsOneWidget);
      expect(c.ramadanPlan.isDone('prayers', date), isFalse);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      // Ticked here, a deed of the day there.
      expect(c.worship.on(date), {Deed.prayers});
      await tap(RamadanTask.adhkar);
      expect(c.worship.on(date), {Deed.prayers, Deed.adhkar});
    });

    testWidgets('large system text does not break it', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final c = await startController(tester);
      for (final now in [DateTime(2026, 12, 30), DateTime(2027, 3, 7, 12)]) {
        await showScreen(
          tester,
          c,
          () => RamadanScreen(
            key: ValueKey(now),
            controller: c,
            plan: true,
            clock: () => now,
          ),
          size: const Size(320, 4000),
          inScaffold: false,
        );
        expect(tester.takeException(), isNull);
      }
    });
  });
}
