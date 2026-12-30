import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/screens/home_screen.dart';
import 'package:umrah_duas/screens/prayer_tracker_screen.dart';
import 'package:umrah_duas/screens/quran_reader.dart';
import 'package:umrah_duas/screens/search_screen.dart';
import 'package:umrah_duas/screens/umrah_guide_tab.dart';
import 'package:umrah_duas/services/app_search.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';

import 'support/app_host.dart';
import 'support/render_check.dart' show loadFonts, robotoPath;

Future<AppSearch> searchIn(
  WidgetTester tester,
  AppController c, [
  AppLang lang = AppLang.en,
]) async {
  final search = AppSearch(c, lang);
  await tester.runAsync(search.prepare);
  return search;
}

Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => loadFonts(robotoPath));

  testWidgets('finds each kind of thing', (tester) async {
    final c = await startController(tester);
    final search = await searchIn(tester, c);
    List<String> titles(String query, SearchKind kind) => [
      for (final hit in search.run(query)[kind] ?? const <SearchHit>[])
        hit.title,
    ];

    expect(titles('qibla', SearchKind.place), ['Prayer & Qibla']);
    expect(titles('بوصلة', SearchKind.place), ['Prayer & Qibla']);
    expect(titles('Fatiha', SearchKind.sura).single, startsWith('1. '));
    expect(titles('٣٦', SearchKind.sura).single, startsWith('36. '));
    expect(titles('2:255', SearchKind.ayah).single, contains('255'));
    expect(titles('2:999', SearchKind.ayah), isEmpty);
    expect(titles('mercy', SearchKind.meaning), isNotEmpty);
    expect(titles('travel', SearchKind.dua), isNotEmpty);
    expect(titles('raheem', SearchKind.name).single, contains('Ar-Rahim'));
    expect(titles('tawaf', SearchKind.guide), contains(startsWith('Umrah: ')));

    for (final (query, title) in [
      ('hifz', 'Memorization'),
      ('حفظ', 'Memorization'),
      ('streak', AppLang.en.l10n.worshipTitle),
      ('taraweeh', AppLang.en.l10n.ramadanPrepare),
      ('sudais', AppLang.en.l10n.reciters),
      ('eid mubarak', AppLang.en.l10n.greetingCards),
    ]) {
      expect(titles(query, SearchKind.place), contains(title), reason: query);
    }

    final plain = titles('الرحمن', SearchKind.ayah);
    expect(plain.length, greaterThan(50));
    expect(titles('ٱلرَّحْمَٰن', SearchKind.ayah), plain);
  });

  test('what is hidden for review is not found', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // A controller that has loaded nothing has no names and no guidance, as
    // in a release build before the review.
    final search = AppSearch(AppController(), AppLang.en);
    expect(search.run('names')[SearchKind.place], isNull);
    expect(search.run('miqat')[SearchKind.place], isNull);
    expect(search.run('rahman')[SearchKind.name], isNull);
  });

  testWidgets('too little to go on finds nothing', (tester) async {
    final search = await searchIn(tester, await startController(tester));
    for (final query in ['', '   ', 'a', 'ا', 'ًٌ', 'zzzzqq', ':', '0', '999']) {
      expect(search.run(query), isEmpty, reason: '"$query"');
    }
  });

  test('an excerpt starts near the word and keeps the words as they are', () {
    final long = '${'word ' * 20}Allāh is Merciful to all';
    final shown = searchExcerpt(long, 'merciful');
    expect(shown.first.$1, '…');
    expect(shown.where((w) => w.$2).single.$1, 'Merciful');
    expect(shown.length, lessThan(15));
    expect(searchExcerpt('a short text', 'text').first.$1, 'a');
  });

  testWidgets('every place opens', (tester) async {
    final c = await startController(tester);
    final search = AppSearch(c, AppLang.en);
    for (var i = 0; i < search.places().length; i++) {
      // Closes what the last one opened.
      await tester.pumpWidget(const SizedBox());
      await showScreen(
        tester,
        c,
        () => HomeScreen(key: ValueKey(i), controller: c),
        inScaffold: false,
      );
      final from = tester.element(find.byType(HomeScreen));
      search.places()[i].open(from);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: search.places()[i].title);
    }
  });

  testWidgets('from the header to groups, all of one, and an ayah', (
    tester,
  ) async {
    final c = await startController(tester);
    await searchIn(tester, c);
    await showScreen(
      tester,
      c,
      () => HomeScreen(controller: c),
      inScaffold: false,
    );
    final l10n = AppLang.en.l10n;
    await tester.tap(find.byTooltip(l10n.searchApp));
    await tester.pumpAndSettle();
    expect(find.text(l10n.hifzTitle), findsOneWidget);

    await type(tester, 'throne');
    final all = find.textContaining('Show all');
    // The hadiths come last.
    await tester.drag(find.byType(ListView).last, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(find.text(l10n.sourceHadith), findsOneWidget);
    await tester.tap(all.last);
    await tester.pumpAndSettle();
    expect(find.textContaining('${l10n.sourceHadith} ('), findsOneWidget);
    // Back leads to the groups first.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('${l10n.sourceHadith} ('), findsNothing);
    expect(find.byType(SearchScreen), findsOneWidget);

    await type(tester, '2:255');
    await tester.tap(find.byIcon(RafikIcons.menuBook));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final reader = tester.widget<QuranReader>(find.byType(QuranReader));
    expect((reader.sura, reader.startAya), (2, 255));
  });

  testWidgets('a dua opens on its card, also one of another time of day', (
    tester,
  ) async {
    final c = await startController(tester);
    await showScreen(
      tester,
      c,
      () => HomeScreen(controller: c),
      inScaffold: false,
    );
    final adhkar = c.sectionCards(DuaSection.adhkar);
    final times = {for (final d in adhkar) d.timeOfDay};
    expect(times.length, greaterThan(1));
    for (final time in times) {
      final card = adhkar.lastWhere((d) => d.timeOfDay == time);
      c.openDua(card);
      await tester.pump(const Duration(seconds: 1));
      expect(c.activeList[c.currentIndex].keyId, card.keyId);
    }
    final card = c.sectionCards(DuaSection.family).last;
    c.openDua(card);
    await tester.pump(const Duration(seconds: 1));
    expect(c.activeList[c.currentIndex].keyId, card.keyId);
    expect(find.byTooltip(AppLang.en.l10n.duaAllSections), findsOneWidget);
  });

  testWidgets('a guide step and the prayer tracker open', (tester) async {
    final c = await startController(tester);
    final search = await searchIn(tester, c);
    await showScreen(
      tester,
      c,
      () => HomeScreen(controller: c),
      inScaffold: false,
    );
    final hit = search.run('arafah')[SearchKind.guide]!.firstWhere(
      (h) => h.title.startsWith('Hajj'),
    );
    hit.open(tester.element(find.byType(HomeScreen)));
    await tester.pumpAndSettle();
    expect(c.guideMode, 'hajj');
    expect(find.byType(UmrahGuideTab), findsOneWidget);
    await tester.tap(find.byTooltip(AppLang.en.l10n.searchApp));
    await tester.pumpAndSettle();
    await type(tester, 'qada');
    await tester.tap(find.text(AppLang.en.l10n.trackerTitle));
    await tester.pumpAndSettle();
    expect(find.byType(PrayerTrackerScreen), findsOneWidget);
  });

  testWidgets('says so when nothing is found, and fits a narrow phone', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final lang in AppLang.values) {
      final c = await startController(tester, {'umrah_app_lang': lang.code});
      await searchIn(tester, c, lang);
      for (final query in ['', 'zzzzqq', 'الله', '1', lang.l10n.quran]) {
        await showScreen(
          tester,
          c,
          () => SearchScreen(
            key: ValueKey('$lang$query'),
            controller: c,
            query: query,
          ),
          lang: lang,
          size: const Size(320, 640),
          inScaffold: false,
        );
        expect(tester.takeException(), isNull, reason: '${lang.code} $query');
        expect(
          find.text(lang.l10n.searchNothing(query)),
          query == 'zzzzqq' ? findsOneWidget : findsNothing,
        );
      }
    }
  });
}
