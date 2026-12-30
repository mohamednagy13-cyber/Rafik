import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/models/quran_edition.dart';
import 'package:umrah_duas/models/quran_writing.dart';
import 'package:umrah_duas/screens/quran_reader.dart';
import 'package:umrah_duas/screens/quran_tab.dart';
import 'package:umrah_duas/state/quran_library.dart';
import 'package:umrah_duas/state/quran_progress.dart';
import 'package:umrah_duas/widgets/ayah_sheet.dart';
import 'package:umrah_duas/widgets/khatma_sheet.dart';
import 'package:umrah_duas/widgets/reader_options_sheet.dart';

import 'support/app_host.dart';

String _read(String path) => File(path).readAsStringSync();

final Quran quran = Quran.parse(
  uthmani: _read('assets/data/quran/quran-uthmani.txt'),
  simpleClean: _read('assets/data/quran/quran-simple-clean.txt'),
  metaJson: _read('assets/data/quran/quran-meta.json'),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Quran text', () {
    test('has 114 suras and 6,236 ayat, each where the metadata says', () {
      expect(quran.suras, hasLength(114));
      var start = 0;
      for (final sura in quran.suras) {
        expect(sura.start, start, reason: 'sura ${sura.number}');
        start += sura.ayahCount;
      }
      expect(start, Quran.ayahTotal);
      for (var i = 0; i < Quran.ayahTotal; i++) {
        final ref = quran.ref(i);
        expect(quran.index(ref.sura, ref.aya), i);
      }
      expect(quran.ref(0), const AyahRef(1, 1));
      expect(quran.ref(Quran.ayahTotal - 1), const AyahRef(114, 6));
      expect(quran.sura(2).ayahCount, 286);
    });

    test('has a meaning for every ayah in each edition', () {
      // An ayah whose words are known, so that no edition is shifted.
      const throne = {
        QuranEdition.saheeh: 'there is no deity except Him, the Ever-Living',
        QuranEdition.junagarhi: 'اللہ تعالیٰ ہی معبود برحق ہے',
        QuranEdition.kemenag: 'Yang Mahahidup, Yang terus menerus mengurus',
        QuranEdition.ozek: "Allah, O'ndan başka ilâh yoktur",
        QuranEdition.maach: 'Il n’est de divinité digne d’être adorée que Lui',
        QuranEdition.rowwad: 'তিনি ছাড়া কোনো সত্য ইলাহ নেই। তিনি চিরঞ্জীব',
        QuranEdition.omari: 'उसके सिवा कोई पूज्य नहीं। (वह) जीवित है',
        QuranEdition.basmeih: 'tiada Tuhan (yang berhak disembah) melainkan Dia',
        QuranEdition.muyassar: 'الله الذي لا يستحق الألوهية والعبودية إلا هو',
      };
      for (final edition in QuranEdition.values) {
        final text = QuranEditionText.parse(
          edition,
          _read('assets/data/quran/editions/${edition.key}.json'),
        );
        // Tanzil dates its texts, QuranEnc numbers them.
        expect(text.version, matches(RegExp(r'^\d+[.-]\d+[.-]\d+$')));
        for (var i = 0; i < Quran.ayahTotal; i++) {
          expect(text.text(i).trim(), isNotEmpty, reason: '$edition $i');
        }
        final index = quran.index(2, 255);
        expect(text.text(index), contains(throne[edition]!));
        expect(text.search(throne[edition]!), contains(index));
      }
    });

    test('has the same letters in the IndoPak script', () {
      final writing = IndoPakWriting(
        quran,
        IndoPakText.parse(_read('assets/data/quran/quran-indopak.txt')),
      );
      // Consonants only: the scripts write long vowels and hamza differently.
      String bare(String text) => Quran.normalize(text)
          .replaceAll(RegExp('[^\u0621-\u064A]'), '')
          .replaceAll(RegExp('[اءوي]'), '');
      for (var i = 0; i < Quran.ayahTotal; i++) {
        final ref = quran.ref(i);
        final text = writing.text(ref.sura, ref.aya);
        expect(text, isNot(contains(RegExp('[۝٠-٩]'))), reason: '$ref');
        // Two words in this print and one in the other.
        if (ref == const AyahRef(72, 16)) continue;
        expect(
          bare(text),
          bare(quran.forDisplay(ref.sura, ref.aya).text),
          reason: '$ref',
        );
      }
      expect(writing.basmala(1), isNull);
      expect(writing.basmala(2), writing.text(1, 1));
      expect(writing.basmala(9), isNull);
      // Numbered as in the rest of the app, with the pause sign on top.
      expect(writing.sign(1, 1), '\u00A0۝١');
      expect(writing.sign(1, 2), '\u00A0۝٢ۙ');
    });

    test('finds a meaning typed in plain letters', () {
      expect(
        QuranEditionText.fold('Allāh, [All-]Ẓāhir[12]'),
        'allah, [all-]zahir',
      );
      // The Urdu file joins these two letters into one character.
      expect(QuranEditionText.fold('وا\uFEFB'), 'والا');
      expect(QuranEditionText.fold('İlâh, şefaat, ışık'), 'ilah, sefaat, isik');
      expect(QuranEditionText.fold('Le Très Élevé'), 'le tres eleve');
      // A dot below is one letter with it, or a sign of its own.
      expect(QuranEditionText.fold('क़ुरआन'), QuranEditionText.fold('\u0958ुरआन'));
      expect(QuranEditionText.fold('ছাড়া'), QuranEditionText.fold('ছা\u09DCা'));
    });

    test('is shipped unchanged, with the Tanzil notice', () {
      final file = _read('assets/data/quran/quran-uthmani.txt');
      var ayat = 0;
      for (final line in const LineSplitter().convert(file)) {
        if (line.isEmpty || line.startsWith('#')) continue;
        final parts = line.split('|');
        expect(
          quran.text(int.parse(parts[0]), int.parse(parts[1])),
          parts.sublist(2).join('|'),
        );
        ayat++;
      }
      expect(ayat, Quran.ayahTotal);
      for (final notice in const [
        'Tanzil Quran Text (Uthmani',
        'Creative Commons Attribution 3.0',
        'CHANGING IT IS NOT ALLOWED',
        'a link is made to tanzil.net',
      ]) {
        expect(file, contains(notice));
      }
      expect(
        _read('assets/data/quran/quran-simple-clean.txt'),
        contains('Tanzil Quran Text (Simple Clean'),
      );
    });

    test('juz and sajda places match the mushaf', () {
      expect(quran.juzStart(1), 0);
      expect(quran.ref(quran.juzStart(2)), const AyahRef(2, 142));
      expect(quran.ref(quran.juzStart(30)), const AyahRef(78, 1));
      for (var juz = 1; juz <= 30; juz++) {
        expect(quran.juzOf(quran.juzStart(juz)), juz);
        if (juz > 1) expect(quran.juzOf(quran.juzStart(juz) - 1), juz - 1);
      }
      expect(quran.juzOf(Quran.ayahTotal - 1), 30);

      var sajdas = 0;
      for (var i = 0; i < Quran.ayahTotal; i++) {
        final ref = quran.ref(i);
        if (quran.isSajda(ref.sura, ref.aya)) sajdas++;
      }
      expect(sajdas, 15);
      expect(quran.isSajda(7, 206), isTrue);
      expect(quran.isSajda(96, 19), isTrue);
      expect(quran.isSajda(1, 1), isFalse);
    });

    test('pages match the 604-page mushaf, and runs cover each sura once', () {
      expect(quran.pageOf(0), 1);
      expect(quran.pageOf(quran.index(2, 1)), 2);
      expect(quran.pageOf(quran.index(2, 255)), 42);
      expect(quran.pageOf(quran.index(18, 1)), 293);
      expect(quran.pageOf(quran.index(36, 1)), 440);
      expect(quran.pageOf(quran.index(67, 1)), 562);
      expect(quran.pageOf(Quran.ayahTotal - 1), 604);
      for (final sura in quran.suras) {
        var next = 1;
        for (final run in quran.pageRuns(sura.number, 1, sura.ayahCount)) {
          expect(run.from, next);
          expect(quran.pageOf(quran.index(sura.number, run.to)), run.page);
          next = run.to + 1;
        }
        expect(next, sura.ayahCount + 1);
      }
      expect(quran.pageRuns(2, 1, 0), isEmpty);
    });

    test('progress in juz', () {
      expect(quran.juzProgress(0), 0);
      expect(quran.juzProgress(quran.juzStart(2)), 1);
      expect(quran.juzProgress(quran.juzStart(16)), 15);
      expect(quran.juzProgress(Quran.ayahTotal), 30);
      expect(
        quran.juzProgress((quran.juzStart(2) / 2).round()),
        closeTo(0.5, 0.01),
      );
    });

    test('the basmala heading is split off ayah 1 and nothing else changes',
        () {
      for (final sura in quran.suras) {
        final n = sura.number;
        final shown = quran.forDisplay(n, 1);
        if (n == 1 || n == 9) {
          expect(shown.basmala, isNull);
          expect(shown.text, quran.text(n, 1));
          continue;
        }
        expect(
          Quran.normalize(shown.basmala!),
          'بسم الله الرحمن الرحيم',
          reason: 'sura $n',
        );
        expect(shown.text, isNotEmpty);
        expect('${shown.basmala} ${shown.text}', quran.text(n, 1));
      }
      expect(quran.forDisplay(2, 2).basmala, isNull);
    });

    test('search ignores marks and the forms of alef', () {
      expect(quran.search('قل هو الله احد'), contains(quran.index(112, 1)));
      expect(quran.search('إنا أعطيناك'), contains(quran.index(108, 1)));
      expect(quran.search('رب العالمين', limit: 3), hasLength(3));
      expect(quran.search('ب'), isEmpty);
    });

    test('sura names match common spellings and Arabic digits', () {
      bool matches(int sura, String typed) => Quran.latinKey(
            quran.sura(sura).nameLatin,
          ).contains(Quran.latinKey(typed));
      expect(matches(1, 'Fatiha'), isTrue);
      expect(matches(1, 'al-fatihah'), isTrue);
      expect(matches(2, 'Baqarah'), isTrue);
      expect(matches(3, 'Imran'), isTrue);
      expect(matches(18, 'kahf'), isTrue);
      expect(matches(36, 'Yasin'), isTrue);
      expect(matches(55, 'Rahman'), isTrue);
      expect(matches(71, 'Nuh'), isTrue);
      expect(matches(114, 'Fatiha'), isFalse);
      expect(Quran.westernDigits('١١٤'), '114');
      expect(Quran.westernDigits('۳۶'), '36');
    });

    // The duas quote the Quran with their own marks; letters must match.
    test('the Quran duas match the mushaf, apart from the known issue', () {
      String letters(String text) => Quran.normalize(text)
          .replaceAll(RegExp('[^ء-ي ]'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      final duas = {
        for (final name in ['duas', 'daily_duas'])
          ...jsonDecode(_read('assets/data/$name.json'))
              as Map<String, dynamic>,
      };
      final differ = <String>{};
      var cards = 0;
      duas.forEach((section, list) {
        final items = list as List<dynamic>;
        for (var i = 0; i < items.length; i++) {
          final card = items[i] as Map<String, dynamic>;
          final sura = card['surahNum'];
          if (sura is! int || sura < 1) continue;
          cards++;
          final from = card['startAyah'] as int;
          final end = card['endAyah'];
          final last = end is int && end > 0 ? end : from;
          final uthmani = [
            for (var a = from; a <= last; a++) quran.text(sura, a),
          ].join(' ۝ ');
          // Copied from the mushaf, marks and all.
          if (card['dua'] == '﴿$uthmani﴾') continue;
          final mushaf = letters(
            quran.plainRange(sura, from, last),
          );
          final dua = card['dua'] as String;
          final quoted = [
            for (final m in RegExp('﴿(.*?)﴾', dotAll: true).allMatches(dua))
              m[1]!,
          ];
          for (final segment in quoted.isEmpty ? [dua] : quoted) {
            for (final piece in segment.split(RegExp(r'\.\.\.|…'))) {
              final p = letters(piece);
              if (p.isNotEmpty && !mushaf.contains(p)) {
                differ.add('$section-${'${i + 1}'.padLeft(2, '0')}');
              }
            }
          }
        }
      });
      expect(
        cards,
        99,
        reason: 'duas with a surahNum; update when duas are added or removed',
      );
      // quran-38 (Maryam 19:4-5) leaves out part of ayah 5 and has وَهَبْ
      // where the mushaf has فَهَبْ. It waits for the religious reviewer;
      // take it out of this list once the dua is corrected.
      expect(differ, {'quran-38'});
    });
  });

  group('khatma', () {
    test('a 30-day plan is one juz a day', () {
      final plan = Khatma(start: DateTime(2027, 2, 8), days: 30);
      expect(plan.targetCount(quran, 0), 0);
      expect(plan.targetCount(quran, 1), quran.juzStart(2));
      expect(plan.targetCount(quran, 29), quran.juzStart(30));
      expect(plan.targetCount(quran, 30), Quran.ayahTotal);
    });

    test('shorter plans move forward every day and end on the last', () {
      for (final days in const [20, 15, 10, 7]) {
        final plan = Khatma(start: DateTime(2027, 2, 8), days: days);
        var last = 0;
        for (var day = 1; day <= days; day++) {
          final target = plan.targetCount(quran, day);
          expect(target, greaterThan(last), reason: '$days days, day $day');
          last = target;
        }
        expect(last, Quran.ayahTotal);
        expect(
          quran.juzProgress(plan.targetCount(quran, 1)),
          closeTo(30 / days, 0.05),
        );
      }
    });

    test('days are counted from the start date', () {
      final plan = Khatma(start: DateTime(2027, 3, 25, 22, 30), days: 30);
      expect(plan.dayNumber(DateTime(2027, 3, 25, 23, 59)), 1);
      expect(plan.dayNumber(DateTime(2027, 3, 26, 0, 5)), 2);
      // Past the end of March, when many countries change the clock.
      expect(plan.dayNumber(DateTime(2027, 4, 1, 12)), 8);
    });

    test('a saved plan loads back; a broken one is ignored', () {
      final plan = Khatma(start: DateTime(2027, 2, 8), days: 15);
      final back = Khatma.fromJson(jsonDecode(jsonEncode(plan.toJson())))!;
      expect(back.start, plan.start);
      expect(back.days, 15);
      expect(Khatma.fromJson('x'), isNull);
      expect(Khatma.fromJson({'start': 'soon', 'days': 15}), isNull);
      expect(Khatma.fromJson({'start': '2027-02-08', 'days': 0}), isNull);
    });

    test('reading the last ayah finishes the khatma once', () async {
      SharedPreferences.setMockInitialValues({});
      final progress = QuranProgress();
      await progress.load();
      expect(progress.bookmark, isNull);
      expect(progress.readCount, 0);

      await progress.startKhatma(30, today: DateTime(2027, 2, 8));
      expect(await progress.setBookmark(quran.index(2, 5)), isFalse);
      expect(progress.readCount, quran.index(2, 5) + 1);
      expect(await progress.setBookmark(Quran.ayahTotal - 1), isTrue);
      expect(progress.completedKhatmas, 1);
      expect(progress.khatma, isNull);
      // With no plan running, the end of the Quran is only a bookmark.
      expect(await progress.setBookmark(Quran.ayahTotal - 1), isFalse);
      expect(progress.completedKhatmas, 1);

      final again = QuranProgress();
      await again.load();
      expect(again.bookmark, Quran.ayahTotal - 1);
      expect(again.completedKhatmas, 1);
      expect(again.khatma, isNull);
    });

    test('a new plan starts from Al-Fatiha; stopping keeps the bookmark',
        () async {
      SharedPreferences.setMockInitialValues({'quran_bookmark_v1': 300});
      final progress = QuranProgress();
      await progress.load();
      expect(progress.bookmark, 300);
      await progress.startKhatma(10);
      expect(progress.bookmark, isNull);
      expect(progress.khatma?.days, 10);
      await progress.setBookmark(42);
      await progress.stopKhatma();
      expect(progress.khatma, isNull);
      expect(progress.bookmark, 42);
    });
  });

  group('reading choices', () {
    test('follow the language until chosen, then stay', () async {
      SharedPreferences.setMockInitialValues({});
      final library = QuranLibrary();
      await library.load();
      expect(library.editionFor(AppLang.en), QuranEdition.saheeh);
      expect(library.editionFor(AppLang.ar), QuranEdition.muyassar);
      expect(library.viewFor(AppLang.ar), QuranView.pages);
      expect(library.viewFor(AppLang.ur), QuranView.ayat);

      await library.setEdition(QuranEdition.kemenag);
      await library.setView(QuranView.continuous);
      final again = QuranLibrary();
      await again.load();
      expect(again.editionFor(AppLang.en), QuranEdition.kemenag);
      expect(again.viewFor(AppLang.en), QuranView.continuous);
      await again.setEdition(null);
      expect(again.editionFor(AppLang.en), isNull);
    });
  });

  group('screens', () {
    final l10n = AppLang.en.l10n;

    testWidgets('the IndoPak script is kept and fits a narrow phone', (
      tester,
    ) async {
      await tester.runAsync(Quran.load);
      await tester.runAsync(() => QuranEditionText.load(QuranEdition.junagarhi));
      final c = await startController(tester, {'umrah_app_lang': 'ur'});
      await showScreen(
        tester,
        c,
        () => QuranReader(controller: c, quran: quran, sura: 2, startAya: 255),
        lang: AppLang.ur,
        size: const Size(320, 640),
      );
      final t = AppLang.ur.l10n;
      await tester.tap(find.byTooltip(t.readerOptions));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.scriptIndopak));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
      expect(c.quranLibrary.script, QuranScript.indopak);
      expect(find.text(t.indopakSource), findsOneWidget);
      await tester.tap(find.byTooltip(t.close));
      await tester.pumpAndSettle();
      final throne = c.quranLibrary.writing(quran).text(2, 255);
      expect(find.textContaining(throne, findRichText: true), findsOneWidget);

      await c.quranLibrary.setView(QuranView.continuous);
      await tester.pumpAndSettle();
      expect(find.textContaining(throne, findRichText: true), findsOneWidget);

      final again = QuranLibrary();
      await tester.runAsync(again.load);
      expect(again.script, QuranScript.indopak);
      await tester.pumpWidget(const SizedBox());
      again.dispose();
    });

    // A layout overflow throws and fails the test.
    for (final lang in AppLang.values) {
      testWidgets('Quran tab and reader fit a narrow phone in ${lang.code}', (
        tester,
      ) async {
        await tester.runAsync(Quran.load);
        await tester.runAsync(
          () => QuranEditionText.load(QuranEdition.forLang(lang)),
        );
        final c = await startController(tester, {'umrah_app_lang': lang.code});
        // The same view in every language here; the continuous one is below.
        await c.quranLibrary.setView(QuranView.ayat);
        final t = lang.l10n;
        // The space left between the app's top bar and bottom navigation.
        await showScreen(
          tester,
          c,
          () => QuranTab(controller: c),
          lang: lang,
          size: const Size(320, 640.0 - 60 - 61),
        );
        expect(find.text(t.khatmaPlan), findsOneWidget);
        // The list scrolls under the khatma card; the search box has a
        // Scrollable of its own, further down the tree.
        final list = find.byType(Scrollable).first;
        Future<void> scrollTo(Finder target) async {
          await tester.scrollUntilVisible(target, 150, scrollable: list);
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text(t.khatmaPlan));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ChoiceChip, t.khatmaDays(7)));
        await tester.pump();
        await tester.tap(find.byTooltip(t.oneDayMore));
        await tester.pump();
        await tester.scrollUntilVisible(
          find.text(t.khatmaStart),
          120,
          scrollable: find
              .descendant(
                of: find.byType(KhatmaSheet),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.khatmaStart));
        await tester.pumpAndSettle();
        expect(c.quranProgress.khatma?.days, 8);
        expect(
          find.text('${t.khatmaTitle}: ${t.khatmaDayOf(1, 8)}'),
          findsOneWidget,
        );
        // The same row now opens the plan under way.
        await tester.tap(find.textContaining(t.khatmaDayOf(1, 8)));
        await tester.pumpAndSettle();
        expect(find.text(t.khatmaDailyReminder), findsOneWidget);
        await tester.tap(find.byTooltip(t.close));
        await tester.pumpAndSettle();

        await scrollTo(find.text(quran.sura(1).name(lang)));
        await tester.ensureVisible(find.text(t.juzList, skipOffstage: false));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.juzList));
        await tester.pumpAndSettle();
        await scrollTo(find.text(t.juzN(2)));

        // Back to the top for the search box.
        await tester.drag(list, const Offset(0, 3000));
        await tester.pumpAndSettle();
        await scrollTo(find.byType(TextField));
        await tester.enterText(find.byType(TextField), 'الكوثر');
        await tester.pumpAndSettle();
        // The search box holds the same Arabic name, hence the ListTile.
        await scrollTo(
          find.widgetWithText(ListTile, quran.sura(108).name(lang)),
        );
        await scrollTo(find.text(t.ayahMatches(1)));

        // The reader, down to the next-sura button and the source.
        await tester.drag(list, const Offset(0, 3000));
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.text(t.startReading, skipOffstage: false),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.startReading));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('ayah-1-1')), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text(t.quranSource),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.text(t.nextSura(quran.sura(2).name(lang))),
          findsOneWidget,
        );

        await tester.ensureVisible(find.byKey(const ValueKey('ayah-1-7')));
        await tester.pumpAndSettle();
        // Near its top: with the tafsir it is taller than this screen.
        await tester.tapAt(
          tester.getTopLeft(find.byKey(const ValueKey('ayah-1-7'))) +
              const Offset(160, 30),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.saveAyah));
        await tester.pumpAndSettle();
        expect(c.quranLibrary.saved, [quran.index(1, 7)]);
        await tester.tap(find.text(t.ayahImageAction));
        await tester.pumpAndSettle();
        expect(find.text(t.shareBrand), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.markStoppedHere));
        await tester.pumpAndSettle();
        expect(c.quranProgress.bookmark, quran.index(1, 7));
        expect(find.text(t.bookmarkHere), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('"Continue reading" opens the ayah after the bookmark', (
      tester,
    ) async {
      await tester.runAsync(Quran.load);
      final c = await startController(tester, {
        'quran_bookmark_v1': quran.index(18, 9),
      });
      await showScreen(tester, c, () => QuranTab(controller: c));
      await tester.tap(find.text(l10n.continueReading));
      await tester.pumpAndSettle();
      expect(find.text('Al-Kahf'), findsOneWidget);
      expect(find.byKey(const ValueKey('ayah-18-10')), findsOneWidget);
    });

    testWidgets('the reader opens at the chosen ayah, far into a sura', (
      tester,
    ) async {
      final c = await startController(tester);
      await showScreen(
        tester,
        c,
        () => QuranReader(controller: c, quran: quran, sura: 2, startAya: 255),
        inScaffold: false,
      );
      expect(find.byKey(const ValueKey('ayah-2-255')), findsOneWidget);
      expect(find.byKey(const ValueKey('ayah-2-1')), findsNothing);
    });

    for (final lang in AppLang.values) {
      testWidgets('continuous text: tap an ayah, change the options '
          '(${lang.code})', (tester) async {
        final edition = QuranEdition.forLang(lang);
        final meaning =
            await tester.runAsync(() => QuranEditionText.load(edition));
        final c = await startController(tester, {
          'umrah_app_lang': lang.code,
          'quran_continuous_v1': true,
        });
        final t = lang.l10n;
        await showScreen(
          tester,
          c,
          () =>
              QuranReader(controller: c, quran: quran, sura: 2, startAya: 255),
          lang: lang,
          size: const Size(320, 580),
          inScaffold: false,
        );
        expect(find.byKey(const ValueKey('run-2-255')), findsOneWidget);
        expect(find.byKey(const ValueKey('ayah-2-255')), findsNothing);

        await tester.tapOnText(
          find.textRange.ofSubstring(
            quran.text(2, 255).split(' ').take(4).join(' '),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(quran.place(const AyahRef(2, 255), lang)),
            findsOneWidget);
        expect(find.text(meaning!.text(quran.index(2, 255))), findsOneWidget);
        await tester.tap(find.byTooltip(t.close));
        await tester.pumpAndSettle();

        // Between two lines no letter is touched; the ayah still opens.
        await tester.tapAt(
          tester.getTopLeft(find.byKey(const ValueKey('run-2-255'))) +
              const Offset(120, 5),
        );
        await tester.pumpAndSettle();
        expect(find.text(quran.place(const AyahRef(2, 255), lang)),
            findsOneWidget);
        await tester.tap(find.byTooltip(t.close));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(t.readerOptions));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.viewByAyah));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(t.meaningOff),
          120,
          scrollable: find
              .descendant(
                of: find.byType(ReaderOptionsSheet),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.ensureVisible(find.text(t.meaningOff));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.meaningOff));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(t.close));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('ayah-2-255')), findsOneWidget);
        expect(find.byType(MeaningText), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('saved ayat are listed newest first and open the reader', (
      tester,
    ) async {
      await tester.runAsync(Quran.load);
      final c = await startController(tester, {
        'quran_saved_ayat_v1': ['${quran.index(2, 255)}', '9999', 'x'],
      });
      expect(c.quranLibrary.saved, [quran.index(2, 255)]);
      await c.quranLibrary.toggleSaved(quran.index(94, 5));
      await showScreen(tester, c, () => QuranTab(controller: c));
      await tester.tap(find.text(l10n.savedAyat));
      await tester.pumpAndSettle();
      final newer = find.text(quran.place(const AyahRef(94, 5), AppLang.en));
      final older = find.text(quran.place(const AyahRef(2, 255), AppLang.en));
      expect(
        tester.getTopLeft(newer).dy,
        lessThan(tester.getTopLeft(older).dy),
      );
      await tester.tap(older);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ayah-2-255')), findsOneWidget);
    });

    testWidgets('marking the last ayah completes the khatma', (tester) async {
      final c = await startController(tester, {
        'quran_khatma_v1': jsonEncode(
          Khatma(start: DateTime.now(), days: 30).toJson(),
        ),
      });
      expect(c.quranProgress.khatma, isNotNull);
      await showScreen(
        tester,
        c,
        () => QuranReader(controller: c, quran: quran, sura: 114, startAya: 6),
        inScaffold: false,
      );
      await tester.tap(find.byKey(const ValueKey('ayah-114-6')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.markStoppedHere));
      await tester.pumpAndSettle();
      expect(find.text(l10n.khatmaDone), findsOneWidget);
      expect(c.quranProgress.completedKhatmas, 1);

      await tester.tap(find.text(l10n.khatmaNew));
      await tester.pumpAndSettle();
      expect(c.quranProgress.khatma?.days, 30);
      expect(c.quranProgress.bookmark, isNull);
    });
  });
}
