import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/divine_names.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/screens/duas_home.dart';
import 'package:umrah_duas/screens/names_screen.dart';
import 'package:umrah_duas/screens/quran_reader.dart';

import 'support/app_host.dart';
import 'support/render_check.dart' show loadFonts, robotoPath;

final raw = File('assets/data/names.json').readAsStringSync();

void main() {
  setUpAll(() => loadFonts(robotoPath));

  test('99 different names, each with its meaning in every language', () {
    final names = DivineNames.parse(raw, drafts: true).visible(AppLang.en);
    expect(names, hasLength(99));
    expect(names.map((n) => Quran.normalize(n.arabic)).toSet(), hasLength(99));
    final arabicLetters = RegExp('[ء-ي]');
    for (final name in names) {
      for (final lang in AppLang.values) {
        expect(name.meaning(lang).trim(), isNotEmpty);
        expect(
          arabicLetters.hasMatch(name.meaning(lang)),
          lang.isRtl,
          reason: '${name.latin} ${lang.code}',
        );
      }
      expect(name.ref == null, name.found == null, reason: name.latin);
    }
  });

  testWidgets('a name said to be in an ayah is in it', (tester) async {
    final quran = (await tester.runAsync(Quran.load))!;
    final names = DivineNames.parse(raw, drafts: true).visible(AppLang.en);
    for (final name in names) {
      final ayah = name.ayah;
      if (ayah == null || name.found != NameFound.name) continue;
      final word = Quran.normalize(name.written ?? name.arabic);
      final bare = word.startsWith('ال') ? word.substring(2) : word;
      final text = Quran.normalize(
        quran.plainRange(ayah.sura, ayah.aya, ayah.aya),
      );
      // The name with or without "al-", after a letter such as "and".
      expect(
        RegExp('(^| )[وبف]?(ال|لل?)?${bare == 'له' ? 'الله' : bare}ا?( |\$)')
            .hasMatch(text),
        isTrue,
        reason: '${name.latin} ${name.ref}: $text',
      );
    }
  });

  test('nothing shows without drafts until every line is approved', () {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    List<DivineName> shown(AppLang lang) =>
        DivineNames.parse(jsonEncode(json), drafts: false).visible(lang);
    expect(shown(AppLang.ar), isEmpty);
    final all = DivineNames.parse(raw, drafts: true).visible(AppLang.ar);
    for (final (i, row) in (json['names'] as List).indexed) {
      (row as Map<String, dynamic>)['review'] = {
        for (final lang in [AppLang.ar, AppLang.fr])
          lang.code: {'text': all[i].wording(lang)},
      };
    }
    expect(shown(AppLang.ar), hasLength(99));
    expect(shown(AppLang.fr), hasLength(99));
    expect(shown(AppLang.en), isEmpty);
    final first = (json['names'] as List).first as Map<String, dynamic>;
    (first['meaning'] as Map<String, dynamic>)['fr'] = 'Autre chose';
    expect(shown(AppLang.fr), isEmpty);
    expect(shown(AppLang.ar), hasLength(99));
  });

  testWidgets('from the Duas home to a name and its ayah', (tester) async {
    final c = await startController(tester);
    await tester.runAsync(Quran.load);
    await showScreen(
      tester,
      c,
      () => DuasHome(controller: c, onOpenReader: () {}, onOpenWasiyya: () {}),
    );
    final l10n = AppLang.en.l10n;
    await tester.scrollUntilVisible(
      find.text(l10n.namesTitle),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text(l10n.namesTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.namesTitle));
    await tester.pumpAndSettle();
    expect(find.text(l10n.guidanceDraft), findsOneWidget);
    await tester.tap(find.text('Ar-Rahman'));
    await tester.pumpAndSettle();
    expect(find.textContaining('whose mercy reaches'), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.next));
    await tester.pumpAndSettle();
    expect(find.text('Ar-Rahim'), findsOneWidget);
    final open = find.textContaining(l10n.openAyah);
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final reader = tester.widget<QuranReader>(find.byType(QuranReader));
    expect((reader.sura, reader.startAya), (1, 3));
  });

  testWidgets('fits a narrow phone with large text in every language', (
    tester,
  ) async {
    final c = await startController(tester);
    await tester.runAsync(Quran.load);
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final lang in AppLang.values) {
      // The grid, a long name, a hadith, and one from the list alone.
      for (final screen in [
        NamesScreen(controller: c),
        for (final i in [84, 70, 22]) NameScreen(controller: c, index: i),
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
