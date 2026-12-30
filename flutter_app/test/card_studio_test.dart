import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/card_backdrop.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/models/quran_edition.dart';
import 'package:umrah_duas/models/quran_writing.dart';
import 'package:umrah_duas/screens/ayah_card_screen.dart';
import 'package:umrah_duas/widgets/card_canvas.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

void main() {
  late Quran quran;
  late QuranEditionText english;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts(robotoPath);
    quran = await Quran.load();
    english = await QuranEditionText.load(QuranEdition.forLang(AppLang.en));
  });

  CardContent ayah(int sura, int aya, {bool meaning = true}) => ayahContent(
    quran: quran,
    writing: UthmaniWriting(quran),
    ayah: AyahRef(sura, aya),
    meaning: meaning ? english : null,
    lang: AppLang.en,
  );

  CardLayout? fit(CardContent content, CardShape shape, {double wanted = 1}) =>
      CardLayout.fit(content, shape, lockAspect: 2340 / 1080, wanted: wanted);

  group('the text', () {
    test('keeps the size asked for when there is room', () {
      final layout = fit(ayah(112, 1), CardShape.square)!;
      expect(layout.scale, 1);
      expect(layout.height, CardLayout.width);
      expect(layout.body, isTrue);
    });

    test('grows the card rather than cut a long ayah', () {
      final layout = fit(ayah(2, 282), CardShape.square)!;
      expect(layout.scale, CardLayout.smallest);
      expect(layout.height, greaterThan(CardLayout.width * 2));
      expect(layout.body, isTrue);
    });

    test('is left whole or not offered on the lock screen', () {
      expect(fit(ayah(2, 282), CardShape.lockScreen), isNull);
      final all = [
        for (final (s, a) in [(1, 1), (2, 255), (24, 35), (2, 286), (94, 5)])
          fit(ayah(s, a), CardShape.lockScreen),
      ];
      // The meaning goes before the ayah does.
      expect(all.any((l) => l != null && !l.body), isTrue);
      expect(all.last!.body, isTrue);
      for (final l in all.nonNulls) {
        expect(l.height, closeTo(CardLayout.width * 2340 / 1080, 0.01));
      }
    });
  });

  for (final shape in CardShape.values) {
    testWidgets('fits its card, also with large system text (${shape.name})', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(400, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final (s, a) in [(1, 1), (2, 255), (2, 282), (108, 1)]) {
        for (final wanted in [CardLayout.smallest, 1.0, CardLayout.largest]) {
          final content = ayah(s, a);
          final layout = fit(content, shape, wanted: wanted);
          if (layout == null) continue;
          await tester.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Align(
                alignment: Alignment.topCenter,
                child: CardCanvas(
                  content: content,
                  layout: layout,
                  shape: shape,
                  backdrop: CardBackdrop.cloth,
                ),
              ),
            ),
          );
          expect(tester.takeException(), isNull, reason: '$s:$a $wanted');
          // The whole ayah, as it is.
          expect(find.text(content.main), findsOneWidget);
        }
      }
    });
  }

  test('every photograph ships and names its photographer', () {
    final licences = File('assets/licenses/photos.txt').readAsStringSync();
    for (final b in CardBackdrop.values) {
      final asset = b.asset;
      if (asset == null) continue;
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
    for (final id in [
      'gwfecpS8T1A',
      'Y-joaXX7XCQ',
      'wbrtZtfKYaY',
      'nQc_EMhuRUA',
      'QPInlTAwwLg',
    ]) {
      expect(licences, contains(id));
    }
    for (final lang in AppLang.values) {
      expect(
        CardBackdrop.values.map((b) => b.label(lang.l10n)).toSet(),
        hasLength(CardBackdrop.values.length),
        reason: lang.code,
      );
    }
  });

  group('the page', () {
    Future<void> show(
      WidgetTester tester,
      AyahRef ref, {
      AppLang lang = AppLang.en,
    }) async {
      tester.view.display.size = const Size(1080, 2340);
      addTearDown(tester.view.display.reset);
      final c = await startController(tester, {'umrah_app_lang': lang.code});
      await showScreen(
        tester,
        c,
        () => AyahCardScreen(
          quran: quran,
          writing: UthmaniWriting(quran),
          ayah: ref,
          meaning: english,
        ),
        lang: lang,
        size: const Size(320, 640),
        inScaffold: false,
      );
    }

    Future<List<MethodCall>> listen(WidgetTester tester, Object? answer) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('com.umrahduas/native_android'),
        (call) async {
          calls.add(call);
          return answer;
        },
      );
      return calls;
    }

    Future<void> setLock(WidgetTester tester) async {
      final l10n = AppLang.en.l10n;
      await tester.tap(find.text(l10n.cardLock));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.lockSet));
      await tester.pumpAndSettle();
      expect(find.text(l10n.lockAsk), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, l10n.lockSet).last);
      // The picture is made in real time.
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    testWidgets('sets a lock screen as wide as the phone, after asking', (
      tester,
    ) async {
      final calls = await listen(tester, true);
      await show(tester, const AyahRef(94, 5));
      calls.clear();
      await setLock(tester);
      expect(calls.single.method, 'setLockScreen');
      final png = (calls.single.arguments as Map)['png'] as Uint8List;
      final size = await tester.runAsync(() async {
        final buffer = await ui.ImmutableBuffer.fromUint8List(png);
        final image = await ui.ImageDescriptor.encoded(buffer);
        return Size(image.width.toDouble(), image.height.toDouble());
      });
      expect(size, const Size(1080, 2340));
      expect(find.text(AppLang.en.l10n.lockDone), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('says so when the phone refuses', (tester) async {
      await listen(tester, false);
      await show(tester, const AyahRef(94, 5));
      await setLock(tester);
      expect(find.text(AppLang.en.l10n.lockFailed), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('on iPhone it only explains how', (tester) async {
      await listen(tester, true);
      await show(tester, const AyahRef(94, 5));
      await tester.tap(find.text(AppLang.en.l10n.cardLock));
      await tester.pumpAndSettle();
      expect(find.text(AppLang.en.l10n.lockSet), findsNothing);
      expect(find.text(AppLang.en.l10n.lockByHand), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('does not offer the lock screen for a very long ayah', (
      tester,
    ) async {
      await show(tester, const AyahRef(2, 282));
      expect(find.text(AppLang.en.l10n.cardTooLong), findsOneWidget);
      await tester.tap(find.text(AppLang.en.l10n.cardLock));
      await tester.pumpAndSettle();
      expect(find.text(AppLang.en.l10n.shareBrand), findsOneWidget);
    });

    for (final lang in [AppLang.ar, AppLang.ur, AppLang.id, AppLang.fr]) {
      testWidgets('fits a narrow phone in ${lang.code}', (tester) async {
        await show(tester, const AyahRef(2, 255), lang: lang);
        for (final text in [lang.l10n.cardStory, lang.l10n.cardLock]) {
          await tester.tap(find.text(text));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      });
    }
  });
}
