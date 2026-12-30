import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/models/tafsir.dart';
import 'package:umrah_duas/screens/tafsir_screen.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';
import 'package:umrah_duas/widgets/ayah_sheet.dart';

import 'support/app_host.dart';
import 'support/render_check.dart' show loadFonts, robotoPath;

String file(String key) =>
    File('assets/data/quran/tafsir/$key.txt').readAsStringSync();

/// Texts and tafsirs load in real time, not on the test's clock.
Future<Quran> loadAll(WidgetTester tester, [List<String>? keys]) async =>
    (await tester.runAsync(() async {
      for (final key in keys ?? [TafsirBook.ar.key, TafsirBook.words]) {
        await LineBook.load(key);
      }
      return Quran.load();
    }))!;

Future<void> open(
  WidgetTester tester,
  AppController c,
  Quran quran,
  AyahRef ayah, {
  AppLang lang = AppLang.en,
  Size size = const Size(360, 760),
}) => showScreen(
  tester,
  c,
  () => TafsirScreen(controller: c, quran: quran, ayah: ayah),
  lang: lang,
  size: size,
  inScaffold: false,
);

void main() {
  setUpAll(() => loadFonts(robotoPath));
  setUp(LineBook.forget);

  test('every tafsir covers the whole Quran, exactly as imported', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final quran = await Quran.load();
    for (final key in [...TafsirBook.values.map((b) => b.key), TafsirBook.words]) {
      final book = LineBook.parse(key, file(key));
      expect(book.version, matches(RegExp(r'^\d+[.-]\d+[.-]\d+$')), reason: key);
      for (var i = 0; i < Quran.ayahTotal; i++) {
        if (key != TafsirBook.words) {
          expect(book.text(i).trim(), isNotEmpty, reason: '$key $i');
          // A text is borrowed from an ayah that has one, in the same sura.
          final from = book.source(i);
          expect(book.source(from), from, reason: '$key $i');
          expect(quran.ref(from).sura, quran.ref(i).sura, reason: '$key $i');
        }
      }
    }
    final arabic = LineBook.parse(TafsirBook.ar.key, file(TafsirBook.ar.key));
    // 2:255.
    expect(arabic.text(261), contains('القيوم الذي قام بنفسه'));
  });

  test('everyone reads in their own language, Malay readers in Indonesian', () {
    for (final lang in AppLang.values) {
      expect(
        TafsirBook.forLang(lang).lang,
        lang == AppLang.ms ? AppLang.id : lang,
      );
    }
  });

  test('a damaged file is refused, not shown one ayah off', () {
    final lines = const LineSplitter().convert(file(TafsirBook.ar.key));
    expect(
      () => LineBook.parse('arabic_mokhtasar', (lines..removeAt(5)).join('\n')),
      throwsFormatException,
    );
  });

  testWidgets('from an ayah to its tafsir', (tester) async {
    final c = await startController(tester, {'umrah_app_lang': 'ar'});
    final quran = await loadAll(tester);
    await showScreen(
      tester,
      c,
      () => Builder(
        builder: (context) => TextButton(
          onPressed: () => showAyahSheet(
            context,
            controller: c,
            quran: quran,
            ref: const AyahRef(2, 255),
            onPlay: () {},
            onMarkRead: () {},
          ),
          child: const Text('open'),
        ),
      ),
      lang: AppLang.ar,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final row = find.text(AppLang.ar.l10n.tafsirRead);
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.textContaining('القيوم الذي قام بنفسه'), findsOneWidget);
    // The word meanings, then the credit at the very end.
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.text(AppLang.ar.l10n.wordMeanings), findsOneWidget);
    expect(
      find.textContaining('QuranEnc.com، الإصدار 1.0.1'),
      findsOneWidget,
    );
  });

  testWidgets('goes from ayah to ayah, to the last one', (tester) async {
    final c = await startController(tester);
    final quran = await loadAll(tester, [TafsirBook.en.key]);
    await open(tester, c, quran, const AyahRef(113, 5));
    final l10n = AppLang.en.l10n;
    await tester.tap(find.text(l10n.nextAyah));
    await tester.pumpAndSettle();
    expect(find.textContaining('114:1'), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      await tester.tap(find.text(l10n.nextAyah), warnIfMissed: false);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('114:6'), findsOneWidget);
    await tester.tap(find.text(l10n.previousAyah));
    await tester.pumpAndSettle();
    expect(find.textContaining('114:5'), findsOneWidget);
  });

  testWidgets('says when it is in another language, and keeps a choice', (
    tester,
  ) async {
    final c = await startController(tester);
    final quran = await loadAll(tester, [TafsirBook.fr.key, TafsirBook.id.key]);
    await open(tester, c, quran, const AyahRef(1, 2), lang: AppLang.ms);
    final note = AppLang.ms.l10n.tafsirOtherLanguage(AppLang.id.nativeName);
    expect(find.text(note), findsOneWidget);
    await tester.tap(find.byIcon(RafikIcons.translate));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Français'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(find.text(note), findsNothing);
    expect(c.quranLibrary.tafsirFor(AppLang.ms), TafsirBook.fr);

    final again = await startController(tester, {'quran_tafsir_v1': 'french_mokhtasar'});
    expect(again.quranLibrary.tafsirFor(AppLang.ms), TafsirBook.fr);
  });

  testWidgets('English names its own source, and whose text is shown', (
    tester,
  ) async {
    final c = await startController(tester);
    final quran = await loadAll(tester, [TafsirBook.en.key]);
    await open(tester, c, quran, const AyahRef(2, 3));
    final l10n = AppLang.en.l10n;
    final other = quran.place(const AyahRef(2, 4), AppLang.en);
    expect(find.text(l10n.tafsirSharedText(other)), findsOneWidget);
    expect(find.textContaining('They believe in the revelation'), findsOneWidget);
    expect(
      find.textContaining('qul.tarteel.ai, version 2025-06-23'),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.nextAyah));
    await tester.pumpAndSettle();
    expect(find.text(l10n.tafsirSharedText(other)), findsNothing);
    expect(find.textContaining('They believe in the revelation'), findsOneWidget);
  });

  test('the Urdu tafsir keeps a passage together', () {
    final book = LineBook.parse(TafsirBook.ur.key, file(TafsirBook.ur.key));
    expect(book.text(0), startsWith('تفسیر'));
    expect(book.source(2), 1);
  });

  testWidgets('a missing file leaves the ayah readable', (tester) async {
    final c = await startController(tester);
    final quran = (await tester.runAsync(Quran.load))!;
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (_) async => null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        null,
      ),
    );
    await open(tester, c, quran, const AyahRef(112, 1));
    expect(find.text(AppLang.en.l10n.tafsirMissing), findsOneWidget);
    expect(find.text(quran.forDisplay(112, 1).text), findsOneWidget);
  });

  testWidgets('fits a narrow phone with large text in every language', (
    tester,
  ) async {
    final c = await startController(tester);
    final quran = await loadAll(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final lang in AppLang.values) {
      await tester.runAsync(() => LineBook.load(TafsirBook.forLang(lang).key));
      await open(
        tester,
        c,
        quran,
        const AyahRef(2, 282),
        lang: lang,
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull, reason: lang.code);
    }
  });
}
