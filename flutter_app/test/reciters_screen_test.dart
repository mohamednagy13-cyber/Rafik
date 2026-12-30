import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/models/reciter.dart';
import 'package:umrah_duas/screens/quran_reader.dart';
import 'package:umrah_duas/screens/quran_tab.dart';
import 'package:umrah_duas/screens/reciters_screen.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';

import 'support/app_host.dart';

String _read(String path) => File(path).readAsStringSync();

final Quran quran = Quran.parse(
  uthmani: _read('assets/data/quran/quran-uthmani.txt'),
  simpleClean: _read('assets/data/quran/quran-simple-clean.txt'),
  metaJson: _read('assets/data/quran/quran-meta.json'),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppController> open(
    WidgetTester tester, {
    AppLang lang = AppLang.en,
    Map<String, Object> prefs = const {},
    Size size = const Size(360, 2400),
    VoidCallback? onPlay,
  }) async {
    final c = await startController(tester, {
      'umrah_app_lang': lang.code,
      ...prefs,
    });
    await showScreen(
      tester,
      c,
      () => RecitersScreen(
        controller: c,
        quran: quran,
        sura: 2,
        onPlay: onPlay ?? () {},
      ),
      lang: lang,
      size: size,
      inScaffold: false,
    );
    return c;
  }

  final l10n = AppLang.en.l10n;

  testWidgets('search narrows the list, and says when nobody is found', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Abdullah Basfar'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'menshawy');
    await tester.pumpAndSettle();
    expect(find.text('Mohamed Al-Minshawi'), findsNWidgets(2));
    expect(find.text('Abdullah Basfar'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text(l10n.reciterNotFound), findsOneWidget);
    await tester.tap(find.byIcon(RafikIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('Abdullah Basfar'), findsOneWidget);
  });

  testWidgets('the chosen reciter can be found by searching too', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'العفاسي');
    await tester.pumpAndSettle();
    expect(find.text('Mishary Alafasy'), findsOneWidget);
  });

  testWidgets('no favourites explains the star, and the star adds one', (
    tester,
  ) async {
    final c = await open(tester);
    await tester.tap(find.text(l10n.favorites));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reciterNoFavourites), findsOneWidget);

    await tester.tap(find.text(l10n.reciterAll));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Abdullah Basfar'),
        matching: find.byIcon(RafikIcons.starOutline),
      ),
    );
    await tester.pumpAndSettle();
    expect(c.recitations.favourites, {Reciter.basfar});
    await tester.tap(find.text(l10n.favorites));
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('Abdullah Basfar'), findsOneWidget);
  });

  testWidgets('favourites come first when the page opens', (tester) async {
    await open(
      tester,
      prefs: {
        'quran_reciter_favourites_v1': ['basfar'],
      },
    );
    expect(
      tester.getTopLeft(find.text('Abdullah Basfar')).dy,
      lessThan(tester.getTopLeft(find.text('Abdurrahman As-Sudais')).dy),
    );
  });

  testWidgets('choosing one from a filter puts them on top, ready to play', (
    tester,
  ) async {
    var played = 0;
    final c = await open(tester, onPlay: () => played++);
    await tester.tap(find.text(l10n.reciterMujawwad).first);
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsNWidgets(3));
    await tester.tap(find.text('Abdul Basit Abdul Samad'));
    await tester.pumpAndSettle();
    expect(c.recitations.reciter, Reciter.abdulBasitMujawwad);
    expect(find.text(l10n.reciterYours), findsOneWidget);
    await tester.tap(find.text(l10n.reciterPlay('Al-Baqara')));
    expect(played, 1);
    await tester.tap(find.text(l10n.saveWholeQuran));
    await tester.pumpAndSettle();
    expect(find.textContaining('3.4 GB'), findsOneWidget);
  });

  testWidgets('the Quran tab leads to the reciters, and Play to the reader', (
    tester,
  ) async {
    await tester.runAsync(Quran.load);
    final c = await startController(tester);
    await showScreen(
      tester,
      c,
      () => QuranTab(controller: c),
      size: const Size(390, 1600),
    );
    await tester.tap(find.text(AppLang.en.l10n.reciters));
    await tester.pumpAndSettle();
    expect(find.byType(RecitersScreen), findsOneWidget);
    await tester.tap(find.byIcon(RafikIcons.playArrow).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<QuranReader>(find.byType(QuranReader)).play, isTrue);
  });

  testWidgets('nothing saved yet is said as such', (tester) async {
    await open(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, l10n.savedAyat));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reciterNothingSaved), findsOneWidget);
    expect(find.text(l10n.reciterNotFound), findsNothing);
  });

  testWidgets('a save that fails names its reciter, whatever is on screen', (
    tester,
  ) async {
    final c = await open(tester);
    await tester.tap(find.text(l10n.saveThisSura('Al-Baqara')));
    await tester.pump();
    expect(c.recitations.saving, Reciter.alafasy);
    await tester.tap(find.text('Abdullah Basfar'));
    await tester.pump();
    for (var i = 0; i < 50 && c.recitations.saving != null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(c.recitations.saving, isNull);
    await tester.pump();
    final problem = find.text('Mishary Alafasy\n${l10n.saveAudioFailed}');
    expect(problem, findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, l10n.reciterMujawwad));
    await tester.pumpAndSettle();
    expect(problem, findsOneWidget);
  });

  testWidgets('a screen reader hears which reciter is chosen', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'alafasy');
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Mishary Alafasy')),
      isSemantics(isSelected: true, isButton: true),
    );
  });

  testWidgets('every photo in use ships with the app', (tester) async {
    for (final r in Reciter.values) {
      if (r.photo case final photo?) {
        expect(File('assets/images/reciters/$photo').existsSync(), isTrue);
      }
    }
  });

  for (final lang in AppLang.values) {
    testWidgets('fits a narrow phone in ${lang.code}', (tester) async {
      await open(tester, lang: lang, size: const Size(320, 640));
      await tester.dragUntilVisible(
        find.text(lang.l10n.recitersNote),
        find.byType(ListView),
        const Offset(0, -400),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
