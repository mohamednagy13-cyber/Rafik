import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/mushaf.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/screens/quran_reader.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/state/quran_library.dart';
import 'package:umrah_duas/theme/app_themes.dart';
import 'package:umrah_duas/widgets/ayah_sheet.dart';
import 'package:umrah_duas/widgets/mushaf_page.dart';
import 'package:umrah_duas/widgets/reader_options_sheet.dart';

import 'support/app_host.dart';

String _read(String path) => File(path).readAsStringSync();

final Quran quran = Quran.parse(
  uthmani: _read('assets/data/quran/quran-uthmani.txt'),
  simpleClean: _read('assets/data/quran/quran-simple-clean.txt'),
  metaJson: _read('assets/data/quran/quran-meta.json'),
);
final Mushaf mushaf = Mushaf.parse(
  quran,
  _read('assets/data/quran/mushaf-1441.txt'),
);

/// The bare letters, as both spellings share them.
String letters(String text) =>
    Quran.normalize(text.replaceAll('ؤ', 'و').replaceAll('ئ', 'ى'))
        .replaceAll(RegExp('[\u034f\u06dd۞۩٠-٩ ء\u08f0-\u08f3ۥۦ\u065c]'), '')
        .replaceAll('ي', 'ى');

/// Recites without a player.
class _Reciting extends AppController {
  AyahRef? _at;

  @override
  AyahRef? get quranPlayingAyah => _at;

  void hear(AyahRef? ayah) {
    _at = ayah;
    notifyListeners();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    Future<ByteData> read(String path) async =>
        ByteData.sublistView(await File(path).readAsBytes());
    await (FontLoader(
      Mushaf.fontFamily,
    )..addFont(read('assets/fonts/DigitalKhattNewMadina.ttf'))).load();
    await (FontLoader(
      'Amiri',
    )..addFont(read('assets/fonts/Amiri-Regular.ttf'))).load();
  });

  test('has 604 pages of 15 lines, eight on the first two', () {
    for (var p = 1; p <= Quran.pageTotal; p++) {
      expect(mushaf.page(p), hasLength(p < 3 ? 8 : 15), reason: 'page $p');
    }
  });

  test('fills every line to the edge, the space beside ayah signs too', () {
    for (final width in [296.0, 366.0]) {
      for (var p = 1; p <= Quran.pageTotal; p += 4) {
        for (final line in mushafLineWidths(
          mushaf,
          p,
          width,
          AppThemeTokens.lightWhite,
        )) {
          expect(line, closeTo(width, 1), reason: 'page $p');
        }
      }
    }
  });

  test('holds every ayah once, in order, with the letters of the text', () {
    final ayat = List.filled(Quran.ayahTotal, '');
    var last = 0;
    for (var p = 1; p <= Quran.pageTotal; p++) {
      for (final line in mushaf.page(p).whereType<TextLine>()) {
        var end = 0;
        for (final part in line.parts) {
          expect(part.start, end);
          end = part.end;
          expect(part.index - last, inInclusiveRange(0, 1));
          last = part.index;
          expect(quran.pageOf(part.index), p);
          ayat[part.index] += '${line.text.substring(part.start, part.end)} ';
        }
        expect(end, line.text.length);
      }
    }
    for (var i = 0; i < Quran.ayahTotal; i++) {
      final ref = quran.ref(i);
      expect(
        letters(ayat[i]),
        letters(quran.forDisplay(ref.sura, ref.aya).text),
        reason: '$ref',
      );
      expect(ayat[i], contains('۝${arabicNumber(ref.aya)}'));
    }
  });

  test(
    'opens every sura with its heading, and the basmala but for 1 and 9',
    () {
      final headings = <int>[];
      final basmala = <int>[];
      for (var p = 1; p <= Quran.pageTotal; p++) {
        for (final line in mushaf.page(p)) {
          if (line is SuraLine) headings.add(line.sura);
          if (line is BasmalaLine) {
            basmala.add(headings.last);
            expect(letters(line.text), letters(quran.text(1, 1)));
          }
        }
      }
      expect(headings, [for (var s = 1; s <= 114; s++) s]);
      expect(basmala, [
        for (var s = 2; s <= 114; s++)
          if (s != 9) s,
      ]);
    },
  );

  test('the older choice of view is kept', () async {
    for (final (old, view) in [
      (true, QuranView.continuous),
      (false, QuranView.ayat),
    ]) {
      SharedPreferences.setMockInitialValues({'quran_continuous_v1': old});
      final library = QuranLibrary();
      await library.load();
      expect(library.viewFor(AppLang.ar), view);
    }
  });

  for (final (name, size) in [
    ('a small phone', const Size(320, 568)),
    ('a phone on its side', const Size(760, 340)),
    ('a tablet', const Size(800, 1200)),
  ]) {
    testWidgets('pages fit $name', (tester) async {
      await tester.runAsync(() => Mushaf.load(quran));
      final c = await startController(tester, {'umrah_app_lang': 'ar'});
      await showScreen(
        tester,
        c,
        () => QuranReader(controller: c, quran: quran, sura: 112, startAya: 1),
        lang: AppLang.ar,
        size: size,
        inScaffold: false,
      );
      expect(find.byKey(const ValueKey('page-604')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('turn a page, touch an ayah, go to a page, change the view', (
    tester,
  ) async {
    await tester.runAsync(() => Mushaf.load(quran));
    final c = await startController(tester, {'quran_view_v1': 'pages'});
    final t = AppLang.en.l10n;
    await showScreen(
      tester,
      c,
      () => QuranReader(controller: c, quran: quran, sura: 2, startAya: 255),
      inScaffold: false,
    );
    expect(find.byKey(const ValueKey('page-42')), findsOneWidget);

    // A mushaf opens from the right: the next page comes from the left.
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1200);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('page-43')), findsOneWidget);

    // The end of the first line of page 43 is in 2:257.
    final page = tester.getRect(
      find
          .descendant(
            of: find.byType(MushafPage),
            matching: find.byType(CustomPaint),
          )
          .last,
    );
    await tester.tapAt(Offset(page.right - 30, page.top + page.height / 30));
    await tester.pumpAndSettle();
    expect(
      find.text(quran.place(const AyahRef(2, 257), AppLang.en)),
      findsOneWidget,
    );
    await tester.tap(find.text(t.markStoppedHere));
    await tester.pumpAndSettle();
    expect(c.quranProgress.bookmark, quran.index(2, 257));

    await tester.tap(find.text('43'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '605');
    await tester.pump();
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, t.openPage))
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byType(TextField), '٦٠٣');
    await tester.pump();
    await tester.tap(find.text(t.openPage));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('page-603')), findsOneWidget);

    // The other view opens where the page was, and the page again after it.
    await tester.tap(find.byTooltip(t.readerOptions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.viewByAyah));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.close));
    await tester.pumpAndSettle();
    final first = quran.ref(quran.pageStart(603));
    expect(
      find.byKey(ValueKey('ayah-${first.sura}-${first.aya}')),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip(t.readerOptions));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(ReaderOptionsSheet),
        matching: find.text(t.viewPages),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(t.close));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('page-603')), findsOneWidget);
    expect(find.byType(MeaningText), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('turns with the recitation behind another page too', (
    tester,
  ) async {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'umrah_app_lang': 'ar'});
    final c = _Reciting();
    await tester.runAsync(c.init);
    await tester.runAsync(() => Mushaf.load(quran));
    await showScreen(
      tester,
      c,
      () => QuranReader(controller: c, quran: quran, sura: 2, startAya: 1),
      lang: AppLang.ar,
      inScaffold: false,
    );
    PageController pager() => tester
        .widget<PageView>(find.byType(PageView, skipOffstage: false))
        .controller!;
    c.hear(const AyahRef(2, 5));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold())),
    );
    await tester.pumpAndSettle();
    for (final aya in [6, 16, 17, 24, 25, 29, 30]) {
      c.hear(AyahRef(2, aya));
      await tester.pumpAndSettle();
    }
    navigator.pop();
    await tester.pumpAndSettle();
    expect(pager().page, quran.pageOf(quran.index(2, 30)) - 1);
  });

  testWidgets('a screen reader reads each ayah once, in order', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.runAsync(() => Mushaf.load(quran));
    final c = await startController(tester, {'quran_view_v1': 'pages'});
    await showScreen(
      tester,
      c,
      () => QuranReader(controller: c, quran: quran, sura: 114, startAya: 1),
      inScaffold: false,
    );
    for (final (s, a) in [(112, 1), (113, 5), (114, 6)]) {
      expect(
        find.semantics.byLabel(
          '${quran.forDisplay(s, a).text} ${arabicNumber(a)}',
        ),
        findsOne,
      );
    }
    handle.dispose();
  });
}
