import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/hadith.dart';
import 'package:umrah_duas/screens/hadith_screens.dart';
import 'package:umrah_duas/services/app_search.dart';

import 'support/app_host.dart';
import 'support/render_check.dart' show loadFonts, robotoPath;

void main() {
  setUpAll(() => loadFonts(robotoPath));
  tearDown(HadithBook.forget);

  for (final lang in AppLang.values) {
    test('every ${lang.code} hadith is complete and in a topic', () {
      final book = HadithBook.parse(
        lang,
        File('assets/data/hadith/${lang.code}.txt').readAsStringSync(),
      );
      expect(book.ids.length, greaterThan(100));
      for (final id in book.ids) {
        final hadith = book.byId(id)!;
        expect(hadith.id, id);
        for (final text in [
          hadith.title,
          hadith.text,
          hadith.attribution,
          hadith.grade,
        ]) {
          expect(text, isNotEmpty, reason: '$id');
          expect(text, isNot(matches(RegExp(r'\r|&\w+;'))));
        }
      }
      final main = book.within(0);
      expect(main, hasLength(7));
      expect({for (final t in main) ...t.hadiths}, book.ids.toSet());
      for (final topic in book.topics) {
        expect(topic.title, isNotEmpty);
        expect(topic.hadiths, isNotEmpty);
        final above = book.topics.where((t) => t.id == topic.parent);
        if (topic.parent != 0) {
          expect(above.single.hadiths, containsAll(topic.hadiths));
        }
      }
    });
  }

  test('a file that was cut short is refused', () {
    expect(
      () => HadithBook.parse(
        AppLang.en,
        '${jsonEncode({
          'date': '2026-01-01',
          'ids': [1, 2],
          'topics': <Object>[],
        })}\n[1]',
      ),
      throwsFormatException,
    );
  });

  testWidgets('from a topic to a hadith, saved and found again', (
    tester,
  ) async {
    final c = await startController(tester, {
      // The first is published in no language.
      'hadith_saved_v1': ['999999999'],
    });
    final book = (await tester.runAsync(() => HadithBook.load(AppLang.en)))!;
    final arabic = (await tester.runAsync(() => HadithBook.load(AppLang.ar)))!;
    await showScreen(
      tester,
      c,
      () => HadithLibraryScreen(controller: c),
      inScaffold: false,
    );
    final l10n = AppLang.en.l10n;
    final topic = book.within(0).first;
    await tester.tap(find.text(topic.title));
    await tester.pumpAndSettle();
    final child = book.within(book.within(topic.id).first.id).first;
    await tester.tap(find.text(child.title));
    await tester.pumpAndSettle();
    final hadith = book.byId(child.hadiths.first)!;
    await tester.tap(find.text(hadith.title));
    await tester.pumpAndSettle();
    expect(find.text(hadith.text), findsOneWidget);
    expect(find.text(arabic.byId(hadith.id)!.text), findsOneWidget);
    expect(find.text(hadith.explanation), findsOneWidget);
    expect(find.text('HadeethEnc.com'), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.hadithSave));
    await tester.pumpAndSettle();
    expect(c.hadiths.saved.first, hadith.id);
    expect(find.byTooltip(l10n.hadithUnsave), findsOneWidget);

    // Closes the pages opened above.
    await tester.pumpWidget(const SizedBox());
    await showScreen(
      tester,
      c,
      () => HadithListScreen(
        key: UniqueKey(),
        controller: c,
        title: l10n.hadithSaved,
      ),
      inScaffold: false,
    );
    expect(tester.takeException(), isNull);
    expect(find.text(hadith.title), findsOneWidget);
  });

  testWidgets('a hadith without a translation is shown in Arabic', (
    tester,
  ) async {
    final c = await startController(tester);
    final malay = (await tester.runAsync(() => HadithBook.load(AppLang.ms)))!;
    final arabic = (await tester.runAsync(() => HadithBook.load(AppLang.ar)))!;
    final id = arabic.ids.firstWhere((id) => malay.byId(id) == null);
    await showScreen(
      tester,
      c,
      () => HadithScreen(controller: c, ids: [id], index: 0),
      lang: AppLang.ms,
      inScaffold: false,
    );
    expect(find.text(arabic.byId(id)!.text), findsOneWidget);
    expect(find.text(AppLang.ms.l10n.hadithOtherLanguage), findsOneWidget);
  });

  testWidgets('the search finds a hadith by its words', (tester) async {
    final c = await startController(tester);
    for (final (lang, query) in [
      (AppLang.en, 'intentions'),
      (AppLang.ar, 'الأعمال بالنيات'),
      (AppLang.fr, 'intention'),
    ]) {
      final search = AppSearch(c, lang);
      await tester.runAsync(search.prepare);
      expect(
        search.run(query)[SearchKind.hadith],
        isNotEmpty,
        reason: lang.code,
      );
    }
  });

  testWidgets('fits a narrow phone with large text in every language', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final c = await startController(tester);
    await tester.runAsync(() => HadithBook.load(AppLang.ar));
    for (final lang in AppLang.values) {
      final book = (await tester.runAsync(() => HadithBook.load(lang)))!;
      final topic = book.within(0)[3];
      for (final screen in [
        HadithLibraryScreen(controller: c),
        HadithTopicScreen(controller: c, topic: topic),
        HadithListScreen(controller: c, title: topic.title, ids: topic.hadiths),
        HadithScreen(controller: c, ids: topic.hadiths, index: 1),
      ]) {
        await showScreen(
          tester,
          c,
          () => KeyedSubtree(key: UniqueKey(), child: screen),
          lang: lang,
          size: const Size(320, 640),
          inScaffold: false,
        );
        expect(tester.takeException(), isNull, reason: lang.code);
      }
    }
  });
}
