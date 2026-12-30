import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/screens/haram_mode_tab.dart';
import 'package:umrah_duas/services/live_location.dart';
import 'package:umrah_duas/state/app_controller.dart';

import 'support/app_host.dart';
import 'support/walks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = AppLang.en.l10n;

  late AppController c;
  late StreamController<LocationFix> fixes;
  late DateTime at;
  late int asked;

  Future<void> open(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    AppLang lang = AppLang.en,
    Size size = const Size(360, 760),
  }) async {
    c = await startController(tester, prefs);
    fixes = StreamController<LocationFix>.broadcast(sync: true);
    at = DateTime(2027);
    asked = 0;
    c.lapTracker
      ..now = (() => at)
      ..locationSource = () {
        asked++;
        return fixes.stream;
      };
    addTearDown(c.lapTracker.stop);
    await showScreen(
      tester,
      c,
      () => HaramModeTab(controller: c),
      lang: lang,
      size: size,
    );
  }

  // Before Flutter 3.50 a test's timers are checked before its tearDowns run.
  void gpsTest(String name, WidgetTesterCallback body) =>
      testWidgets(name, (tester) async {
        await body(tester);
        c.lapTracker.stop();
      });

  Future<void> turnOn(WidgetTester tester, [AppLang lang = AppLang.en]) async {
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(lang.l10n.gpsLapTurnOn),
      80,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text(lang.l10n.gpsLapTurnOn));
    await tester.pumpAndSettle();
    await tester.tap(find.text(lang.l10n.gpsLapTurnOn));
    await tester.pumpAndSettle();
  }

  Future<void> follow(
    WidgetTester tester,
    Iterable<(double, double)> path,
  ) async {
    for (final p in path) {
      final (lat, lng) = latLng(p);
      fixes.add(LocationFix(lat, lng, 6));
      at = at.add(kStep);
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  gpsTest('off by default: no location is read and tapping counts', (
    tester,
  ) async {
    await open(tester);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    await tester.tap(find.text('0 / 7'));
    await tester.pumpAndSettle();
    expect(c.tawafLaps, 1);
    expect(asked, 0);
  });

  gpsTest('counts rounds, and the last one waits for a tap', (
    tester,
  ) async {
    await open(tester);
    await turnOn(tester);
    expect(find.text(l10n.gpsLapNoSignal), findsOneWidget);
    await follow(tester, tawafPath(30, 1.15));
    expect(find.text('1 / 7'), findsOneWidget);
    expect(find.text(l10n.gpsLapCounted(1)), findsOneWidget);

    await follow(tester, tawafPath(30, 6.15).skip(32));
    expect(c.tawafLaps, 6);
    await follow(tester, tawafPath(30, 1.1));
    expect(c.tawafLaps, 6);
    expect(find.text(l10n.gpsLapConfirmLast), findsOneWidget);

    await tester.tap(find.text('6 / 7'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(c.tawafLaps, 7);
    expect(find.text(l10n.counterDoneTitle(l10n.tawaf)), findsOneWidget);
    expect(c.lapTracker.isOn, isFalse);
  });

  gpsTest('a tap right after GPS counted asks before adding another', (
    tester,
  ) async {
    await open(tester);
    await turnOn(tester);
    await follow(tester, tawafPath(30, 1.15));
    await tester.tap(find.text('1 / 7'));
    await tester.pumpAndSettle();
    expect(c.tawafLaps, 1);
    expect(find.text(l10n.gpsLapAlready(1)), findsOneWidget);
    await tester.tap(find.text(l10n.gpsLapCountAnyway));
    await tester.pumpAndSettle();
    expect(c.tawafLaps, 2);
  });

  gpsTest('undo leaves the lap to a tap; Jamarat turns GPS off', (
    tester,
  ) async {
    await open(tester, prefs: {'umrah_lap_tawaf': 1});
    await turnOn(tester);
    await follow(tester, tawafPath(30, 1.15));
    expect(c.tawafLaps, 2);
    await tester.tap(find.text(l10n.undo2));
    await tester.pumpAndSettle();
    expect(c.tawafLaps, 1);
    expect(find.text(l10n.gpsLapUnsure), findsOneWidget);

    await c.setLapMode('jamarat');
    await tester.pumpAndSettle();
    expect(c.lapTracker.isOn, isFalse);
    expect(find.byType(Switch), findsNothing);
  });

  gpsTest('location refused: says so, tapping still counts, retry asks', (
    tester,
  ) async {
    await open(tester);
    await turnOn(tester);
    fixes.addError(const LocationException(LocationProblem.denied));
    await tester.pumpAndSettle();
    expect(find.text(l10n.gpsLapDenied), findsOneWidget);
    await tester.tap(find.text('0 / 7'));
    await tester.pumpAndSettle();
    expect(c.tawafLaps, 1);
    await tester.tap(find.byTooltip(l10n.tryAgain));
    await tester.pump();
    expect(asked, 2);
  });

  // A layout overflow throws and fails the test.
  for (final lang in AppLang.values) {
    gpsTest('fits a narrow phone in ${lang.code}', (tester) async {
      await open(
        tester,
        prefs: {'umrah_lap_mode': 'sai'},
        lang: lang,
        size: const Size(320, 640.0 - 60 - 61),
      );
      await turnOn(tester, lang);
      await follow(tester, saiPath(1));
      expect(c.saiLaps, 1);
      expect(find.text(lang.l10n.gpsLapCounted(1)), findsOneWidget);
      fixes.addError(const LocationException(LocationProblem.denied));
      await tester.pumpAndSettle();
      expect(find.text(lang.l10n.gpsLapDenied), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
