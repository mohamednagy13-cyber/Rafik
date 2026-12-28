import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/l10n/card_labels.dart';
import 'package:umrah_duas/models/dua_about.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/screens/duas_home.dart';
import 'package:umrah_duas/screens/home_screen.dart';
import 'package:umrah_duas/services/dua_moment.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

void main() {
  setUpAll(() => loadFonts(robotoPath));

  group('the moment', () {
    late AppController c;

    DuaMoment at(DateTime day, int hour, int minute,
        {bool fasting = true, bool empty = false}) {
      final now = DateTime(day.year, day.month, day.day, hour, minute);
      final PrayerSchedule today = c.prayerScheduleFor(day);
      return DuaMoment.at(
        now,
        schedule: today,
        fajr: now.isBefore(today.fajr)
            ? today.fajr
            : c.prayerScheduleFor(day.add(const Duration(days: 1))).fajr,
        fasting: fasting,
        has: (_) => !empty,
      );
    }

    testWidgets('follows the prayer times', (tester) async {
      c = await startController(tester);
      final day = DateTime(2027, 2, 20);
      final s = c.prayerScheduleFor(day);
      DuaMoment near(DateTime t, int minutes, {bool fasting = true}) {
        final m = t.add(Duration(minutes: minutes));
        return at(day, m.hour, m.minute, fasting: fasting);
      }

      expect(near(s.fajr, -60), DuaMoment.suhoor);
      expect(near(s.fajr, -60, fasting: false), DuaMoment.sleep);
      expect(near(s.fajr, 10), DuaMoment.adhkar);
      expect(near(s.maghrib, -60), DuaMoment.adhkar);
      expect(near(s.maghrib, -20), DuaMoment.iftar);
      expect(near(s.maghrib, 10), DuaMoment.iftar);
      expect(near(s.maghrib, -20, fasting: false), DuaMoment.adhkar);
      expect(near(s.isha, 60), DuaMoment.adhkar);
      expect(at(day, 23, 50), DuaMoment.sleep);
      expect(at(day, 23, 50, empty: true), DuaMoment.adhkar);
    });
  });

  Future<AppController> open(WidgetTester tester) async {
    final c = await startController(tester);
    await showScreen(
      tester,
      c,
      () => HomeScreen(controller: c),
      inScaffold: false,
    );
    await tester.tap(find.text('Duas').last);
    await tester.pumpAndSettle();
    return c;
  }

  testWidgets('a section opens its cards, and back returns home', (
    tester,
  ) async {
    final c = await open(tester);
    expect(find.byType(DuasHome), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sleep'), 100,
        scrollable: find.byType(Scrollable).last);
    await tester.ensureVisible(find.text('Sleep'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sleep'));
    await tester.pumpAndSettle();
    expect(c.currentSection, DuaSection.sleep);
    expect(find.byType(DuasHome), findsNothing);
    expect(find.text('1 of 17'), findsOneWidget);

    // The phone's own back button.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(DuasHome), findsOneWidget);

    // Another tab and back keeps the cards open; Duas again leaves them.
    await tester.tap(find.byIcon(RafikIcons.playArrow));
    await tester.pumpAndSettle();
    expect(find.byType(DuasHome), findsNothing);
    await tester.tap(find.text('Today').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duas').last);
    await tester.pumpAndSettle();
    expect(find.byType(DuasHome), findsNothing);
    await tester.tap(find.text('Duas').last);
    await tester.pumpAndSettle();
    expect(find.byType(DuasHome), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a search result opens on the dua that was touched', (
    tester,
  ) async {
    final c = await open(tester);
    await tester.enterText(find.byType(TextField), 'travel');
    await tester.pumpAndSettle();
    expect(c.activeList.length, greaterThan(1));
    final second = c.activeList[1];
    await tester.tap(find.text(CardLabels.title(second.title, AppLang.en)).first);
    await tester.pumpAndSettle();
    expect(find.byType(DuasHome), findsNothing);
    expect(c.currentCard!.title, second.title);
  });

  testWidgets('a saved dua opens from the star', (tester) async {
    final c = await open(tester);
    c.openSectionAndCard(DuaSection.quran, 0);
    await c.toggleCurrentFavorite();
    await tester.enterText(find.byType(TextField), 'travel');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(RafikIcons.star));
    await tester.pumpAndSettle();
    expect(c.isFavoritesMode, isTrue);
    expect(c.activeList, hasLength(1));
    await tester.tap(find.byIcon(RafikIcons.arrowBack));
    await tester.pumpAndSettle();
    expect(c.isFavoritesMode, isFalse);
    expect(find.byType(DuasHome), findsOneWidget);
  });

  testWidgets('the unreviewed sections are not offered', (tester) async {
    DuaAbout.showDrafts = false;
    addTearDown(() => DuaAbout.showDrafts = true);
    final c = await open(tester);
    expect(c.totalDuaCount, 211);
    expect(find.text('Sleep'), findsNothing);
    expect(find.text('Through your day'), findsNothing);
    expect(find.text('For right now'), findsOneWidget);
  });

  testWidgets('the note opens in full, with a link to the source', (
    tester,
  ) async {
    final c = await open(tester);
    c.openSectionAndCard(DuaSection.quran, 0);
    c.onNavigateToDuasTab!();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(RafikIcons.infoOutline));
    await tester.pumpAndSettle();
    expect(find.text('About this dua'), findsOneWidget);
    expect(find.byIcon(RafikIcons.openInNew), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
