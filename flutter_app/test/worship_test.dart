import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/screens/prayer_tracker_screen.dart';
import 'package:umrah_duas/screens/worship_screen.dart';
import 'package:umrah_duas/state/prayer_log.dart';
import 'package:umrah_duas/state/worship_log.dart';
import 'package:umrah_duas/widgets/worship_card.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => loadFonts(robotoPath));

  group('worship days', () {
    final today = DateTime(2026, 12, 30);
    DateTime ago(int days) => DateTime(2026, 12, 30 - days);
    late PrayerLog prayers;
    late WorshipLog log;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prayers = PrayerLog();
      log = WorshipLog(prayers);
      await prayers.load();
      await log.load();
    });

    test('begins with nothing', () {
      expect(log.streak(today), 0);
      expect(log.longest(today), 0);
      expect(log.total, 0);
    });

    test('a row up to yesterday stands while today is open', () async {
      for (final d in [3, 2, 1]) {
        await log.record(ago(d), Deed.adhkar);
      }
      expect(log.streak(today), 3);
      await log.record(today, Deed.quran);
      expect(log.streak(today), 4);
    });

    test('a gap ends the row; the longest and the total stay', () async {
      for (final d in [9, 8, 7, 6, 1]) {
        await log.record(ago(d), Deed.quran);
      }
      expect(log.streak(today), 1);
      expect(log.longest(today), 4);
      expect(log.daysInAll, 5);
      expect(log.streak(ago(-2)), 0);
      expect(log.total, 5);
    });

    test('days without required prayer neither break the row nor count',
        () async {
      await log.record(ago(5), Deed.quran);
      for (final d in [4, 3, 2]) {
        await prayers.setDayOff(ago(d), true);
      }
      await log.record(ago(3), Deed.tasbih);
      await log.record(ago(1), Deed.quran);
      expect(log.streak(today), 3);
    });

    test('the prayers count once all five are prayed', () async {
      for (var i = 0; i < 4; i++) {
        await prayers.setMark(today, i, PrayerMark.prayed);
      }
      expect(log.on(today), isEmpty);
      expect(log.daysInAll, 0);
      await prayers.setMark(today, 4, PrayerMark.prayed);
      expect(log.on(today), {Deed.prayers});
      expect(log.streak(today), 1);
      // Only the tracker marks them.
      await log.toggle(today, Deed.prayers);
      expect(log.on(today), {Deed.prayers});
    });

    test('ticks are kept, and unticking the last one leaves no day', () async {
      await log.record(today, Deed.quran);
      await log.record(today, Deed.quran);
      await log.toggle(today, Deed.kindness);
      await log.setShowCard(false);
      final again = WorshipLog(prayers);
      await again.load();
      expect(again.on(today), {Deed.quran, Deed.kindness});
      expect(again.showCard, isFalse);
      await again.toggle(today, Deed.quran);
      await again.toggle(today, Deed.kindness);
      expect(again.daysInAll, 0);
    });

    test('tasbih counts to 33 within one day of worship', () async {
      final yesterday = ago(1);
      for (var i = 0; i < 20; i++) {
        await log.countTasbih(yesterday);
      }
      final again = WorshipLog(prayers);
      await again.load();
      for (var i = 0; i < 12; i++) {
        await again.countTasbih(yesterday);
      }
      expect(again.on(yesterday), isEmpty);
      await again.countTasbih(yesterday);
      expect(again.on(yesterday), {Deed.tasbih});
      // One more on the new day is not yet its tasbih.
      await again.countTasbih(today);
      expect(again.on(today), isEmpty);
    });

    test('tasbih unticked by hand stays so', () async {
      for (var i = 0; i < 33; i++) {
        await log.countTasbih(today);
      }
      await log.toggle(today, Deed.tasbih);
      await log.countTasbih(today);
      expect(log.on(today), isEmpty);
    });

    test('a day long before the app is not read', () async {
      SharedPreferences.setMockInitialValues({
        'rafik_worship_v1': '{"0001-01-01":"q","2026-12-30":"q"}',
      });
      await log.load();
      expect(log.daysInAll, 1);
    });

    test('what cannot be read is dropped, the rest stays', () async {
      SharedPreferences.setMockInitialValues({
        'rafik_worship_v1':
            '{"2026-12-30":"qzp","x":"q","2026-12-29":5,"2026-12-28":""}',
      });
      await log.load();
      expect(log.on(today), {Deed.quran});
      expect(log.daysInAll, 1);
    });
  });

  test('the palm only grows, and a full one stays in the garden', () {
    expect(Palm.of(0).growth, 0);
    expect(Palm.of(0).stage, 0);
    expect(Palm.of(1).stage, 1);
    expect(Palm.of(299).finished, 0);
    expect(Palm.of(300).growth, 1);
    expect(Palm.of(300).finished, 0);
    expect(Palm.of(300).stage, 5);
    expect(Palm.of(301).finished, 1);
    expect(Palm.of(301).stage, 1);
  });

  group('in the app', () {
    testWidgets('what is done in the app is ticked, opening it is not',
        (tester) async {
      final c = await startController(tester, {
        'quran_bookmark_v1': 20,
        'rafik_tasbih_target_v1': 33,
      });
      Set<Deed> today() => c.worship.on(c.worshipDay);
      await tester.runAsync(c.reloadFromStorage);
      await c.quranProgress.startKhatma(30);
      expect(today(), isEmpty);

      await c.quranProgress.setBookmark(5);
      expect(today(), {Deed.quran});

      for (var i = 0; i < 32; i++) {
        c.tasbih.increment();
      }
      expect(today(), {Deed.quran});
      c.tasbih.increment();
      expect(today(), {Deed.quran, Deed.tasbih});

      c.openSectionAndCard(DuaSection.adhkar, 0);
      c.jumpToIndex(c.activeList.length - 1);
      expect(today(), hasLength(2));
      c.nextCard(autoPlay: false);
      expect(today(), {Deed.quran, Deed.tasbih, Deed.adhkar});

      // The end of another section is not the adhkar.
      await c.worship.toggle(c.worshipDay, Deed.adhkar);
      c.openSectionAndCard(DuaSection.sunnah, 0);
      c.jumpToIndex(c.activeList.length - 1);
      c.nextCard(autoPlay: false);
      expect(today(), {Deed.quran, Deed.tasbih});
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a deed is ticked by hand, the prayers in their tracker',
        (tester) async {
      final c = await startController(tester);
      final l10n = AppLang.en.l10n;
      await showScreen(tester, c, () => WorshipScreen(controller: c),
          inScaffold: false);
      expect(find.text(l10n.worshipBegin), findsOneWidget);
      final kindness = find.byKey(const ValueKey('deed-kindness'));
      await tester.scrollUntilVisible(kindness, 100,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(kindness);
      await tester.pumpAndSettle();
      expect(c.worship.on(c.worshipDay), {Deed.kindness});
      expect(c.worship.streak(c.worshipDay), 1);
      final prayers = find.byKey(const ValueKey('deed-prayers'));
      await tester.scrollUntilVisible(prayers, -80,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(prayers);
      await tester.pumpAndSettle();
      expect(find.byType(PrayerTrackerScreen), findsOneWidget);
    });

    testWidgets('a day before can be ticked from the month', (tester) async {
      final c = await startController(tester);
      final d = c.worshipDay;
      final yesterday = DateTime(d.year, d.month, d.day - 1);
      await showScreen(tester, c, () => WorshipScreen(controller: c),
          inScaffold: false);
      if (yesterday.month != d.month) return;
      final cell = find.byKey(ValueKey('day-${yesterday.month}-${yesterday.day}'));
      await tester.scrollUntilVisible(cell, 150,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.tap(cell);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('deed-quran')).last);
      await tester.pumpAndSettle();
      expect(c.worship.on(yesterday), {Deed.quran});
    });

    testWidgets('the card goes when switched off', (tester) async {
      final c = await startController(tester);
      await showScreen(
          tester, c, () => ListView(children: [WorshipCard(controller: c)]));
      expect(find.text(AppLang.en.l10n.worshipBegin), findsOneWidget);
      await c.worship.setShowCard(false);
      await tester.pumpAndSettle();
      expect(find.text(AppLang.en.l10n.worshipBegin), findsNothing);
    });

    for (final lang in AppLang.values) {
      testWidgets('fits a narrow phone in ${lang.code}', (tester) async {
        final c = await startController(tester, {'umrah_app_lang': lang.code});
        final d = c.worshipDay;
        for (var i = 0; i < 430; i++) {
          final day = DateTime(d.year, d.month, d.day - i);
          await c.worship.record(day, Deed.quran);
          if (i.isEven) await c.worship.record(day, Deed.tasbih);
        }
        const size = Size(320, 640);
        await showScreen(tester, c, () => WorshipScreen(controller: c),
            lang: lang, size: size, inScaffold: false);
        for (var i = 0; i < 5; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, -500));
          await tester.pumpAndSettle();
        }
        await showScreen(
            tester, c, () => ListView(children: [WorshipCard(controller: c)]),
            lang: lang, size: size);
        await tester.pumpWidget(const SizedBox());
      });
    }
  });
}
