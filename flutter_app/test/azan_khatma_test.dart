import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/azan_settings.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/state/quran_progress.dart';
import 'package:umrah_duas/widgets/settings_sheet.dart';

import 'support/app_host.dart';

void main() {
  test('all 5 Muadhin offline MP3 assets exist and have valid headers', () {
    for (final voice in MuadhinVoice.values) {
      final file = File('assets/${voice.assetPath}');
      expect(file.existsSync(), isTrue, reason: 'Missing ${file.path}');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(100000));
      final isId3 =
          bytes[0] == 0x49 && bytes[1] == 0x44 && bytes[2] == 0x33;
      final isFrame = bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0;
      expect(isId3 || isFrame, isTrue, reason: 'Invalid MP3: ${file.path}');
    }
  });

  test('Azan, pre-prayer, Muadhin & Khatma reminder settings persist', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({'umrah_lang': 'en'});

    final c1 = AppController();
    await c1.init();
    await c1.setAzanEnabled(true);
    await c1.setAzanPrayerEnabled(1, false); // disable Dhuhr
    await c1.setPrePrayerMinutes(15);
    await c1.setMuadhin(MuadhinVoice.alafasy);
    await c1.setKhatmaReminder(enabled: true, hour: 21, minute: 30);
    c1.dispose();

    final c2 = AppController();
    await c2.init();
    expect(c2.azanEnabled, isTrue);
    expect(c2.azanPrayers, [true, false, true, true, true]);
    expect(c2.prePrayerMinutes, 15);
    expect(c2.muadhin, MuadhinVoice.alafasy);
    expect(c2.khatmaReminderEnabled, isTrue);
    expect(c2.khatmaReminderHour, 21);
    expect(c2.khatmaReminderMinute, 30);
    c2.dispose();
  });

  test('KhatmaReminderSnapshot tracks target, remaining Juz, and completion', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final quran = await Quran.load();
    final progress = QuranProgress();

    // Inactive before starting a plan
    expect(
      KhatmaReminderSnapshot.compute(
        quran: quran,
        progress: progress,
        lang: AppLang.en,
      ).active,
      isFalse,
    );

    final day1 = DateTime(2026, 12, 6);
    await progress.startKhatma(30, today: day1);

    // Day 1 with 0 ayat read -> 1.0 Juz remaining
    final snap1 = KhatmaReminderSnapshot.compute(
      quran: quran,
      progress: progress,
      lang: AppLang.en,
      now: day1,
    );
    expect(snap1.active, isTrue);
    expect(snap1.dayNumber, 1);
    expect(snap1.totalDays, 30);
    expect(snap1.todayDone, isFalse);
    expect(snap1.targetPlace, isNotEmpty);
    expect(snap1.remainingJuzText, contains('1.0'));

    // Mark end of Juz 1 as read -> todayDone becomes true
    final day1Target = progress.khatma!.targetCount(quran, 1);
    await progress.setBookmark(day1Target - 1);
    final snapDone = KhatmaReminderSnapshot.compute(
      quran: quran,
      progress: progress,
      lang: AppLang.en,
      now: day1,
    );
    expect(snapDone.todayDone, isTrue);
    expect(snapDone.remainingJuzText, isEmpty);
  });

  testWidgets('SettingsSheet with Azan & Share fits a narrow 320dp phone', (tester) async {
    final c = await startController(tester, {'umrah_app_lang': 'ar'});
    await showScreen(
      tester,
      c,
      () => SettingsSheet(controller: c),
      lang: AppLang.ar,
      size: const Size(320, 640),
    );

    expect(find.text(c.l10n.azanAlertsTitle), findsOneWidget);
    expect(find.text(c.l10n.muadhinMakkah), findsOneWidget);
    expect(find.text(c.l10n.shareAppBtn), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a test azan can be stopped where it was started', (tester) async {
    const channel = MethodChannel('com.umrahduas/native_android');
    final ended = Completer<bool>();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'testAzan') return ended.future;
      if (call.method == 'stopAzan' && !ended.isCompleted) ended.complete(true);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final c = await startController(tester, {'umrah_app_lang': 'en'});
    await showScreen(tester, c, () => SettingsSheet(controller: c));

    final start = find.text(c.l10n.testAzanBtn);
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pump();
    expect(c.testingAzan, isTrue);
    expect(start, findsNothing);

    await tester.tap(find.text(c.l10n.stopAzan));
    await tester.pump();
    await tester.pump();
    expect(ended.isCompleted, isTrue);
    expect(c.testingAzan, isFalse);
    expect(start, findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });
}
