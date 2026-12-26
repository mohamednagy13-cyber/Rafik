import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/holy_places.dart';
import 'package:umrah_duas/screens/doors_sheet.dart';
import 'package:umrah_duas/screens/places_sheet.dart';
import 'package:umrah_duas/services/compass_service.dart';
import 'package:umrah_duas/services/live_location.dart';
import 'package:umrah_duas/theme/app_themes.dart';

class FakeCompass implements CompassBackend {
  final controller = StreamController<double>.broadcast();

  @override
  Stream<double> get headingStream => controller.stream;

  @override
  Future<bool> start() async => true;

  @override
  void stop() {}
}

Widget host(Widget child, [AppLang lang = AppLang.en]) => MaterialApp(
      locale: lang.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppThemes.build(AppThemeId.warmParchment),
      home: Scaffold(body: child),
    );

/// Two doors beside the Kaaba; the first has two openings, like Bab al-Umrah.
const _testDoors = [
  Door(number: '62', openings: [(21.4230, 39.8250), (21.4232, 39.8252)]),
  Door(number: '79', openings: [(21.4212, 39.8241)]),
];

void main() {
  final copied = <String>[];
  late StreamController<LocationFix> fixes;
  late FakeCompass compass;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    copied.clear();
    fixes = StreamController<LocationFix>.broadcast();
    compass = FakeCompass();
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.umrahduas/native_android'),
      (call) async => false, // nothing can open it: the app must copy instead
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    });
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  group('doors', () {
    test('each door counts once, at its nearest opening', () {
      final ranked = rankDoors(_testDoors, 21.4233, 39.8253);
      expect(ranked.map((d) => d.door.number), ['62', '79']);
      expect((ranked.first.lat, ranked.first.lng), (21.4232, 39.8252));
      expect(ranked.first.meters, lessThan(20));
    });

    test('the Madinah doors are all around the Prophet\'s Mosque', () {
      expect(kNabawiDoors.length, greaterThan(50));
      final numbers = [
        for (final d in kNabawiDoors)
          if (d.number != null) d.number!,
      ];
      expect(numbers.toSet().length, numbers.length);
      expect(numbers, containsAll(['301', '330', '369']));
      for (final door in kNabawiDoors) {
        for (final (lat, lng) in door.openings) {
          expect(metersBetween(lat, lng, 24.4686, 39.6112), lessThan(600),
              reason: door.number);
        }
      }
    });

    test('the city is the one the pilgrim is nearer to', () {
      expect(nearestCity(21.36, 39.98), HolyCity.makkah);
      expect(nearestCity(24.41, 39.54), HolyCity.madinah);
    });

    testWidgets('shows the nearest Madinah gate and the way to Al-Rawdah',
        (tester) async {
      phone(tester);
      await tester.pumpWidget(host(DoorsSheet(
        location: () => fixes.stream,
        compass: () => compass,
      )));
      // Just north of courtyard gate 330.
      fixes.add(const LocationFix(24.47105, 39.60985, 8));
      await tester.pumpAndSettle();
      final l10n = AppLang.en.l10n;
      expect(find.text(l10n.gateNumber('330')), findsOneWidget);
      expect(find.text(l10n.rawdahTitle), findsOneWidget);
      final rawdah = metersBetween(24.47105, 39.60985, kRawdah.$1, kRawdah.$2);
      expect(find.text(l10n.metersAway(rawdah.round())), findsOneWidget);
    });

    testWidgets('the arrow follows the compass', (tester) async {
      phone(tester);
      await tester.pumpWidget(host(DoorsSheet(
        location: () => fixes.stream,
        compass: () => compass,
        haramDoors: const [
          Door(number: '79', openings: [(21.4260, 39.8262)]), // due north
        ],
      )));
      fixes.add(const LocationFix(21.4230, 39.8262, 8));
      await tester.pumpAndSettle();
      compass.controller.add(90);
      await tester.pumpAndSettle();
      final arrow = tester.widget<Transform>(find
          .ancestor(
            of: find.byIcon(Icons.navigation_rounded).first,
            matching: find.byType(Transform),
          )
          .first);
      // Facing east with the door to the north: the arrow points left.
      final angle = math.atan2(
          arrow.transform.entry(1, 0), arrow.transform.entry(0, 0));
      expect(angle, closeTo(-math.pi / 2, 0.02));
    });

    testWidgets('far from the mosque it says so instead of naming a door',
        (tester) async {
      phone(tester);
      await tester.pumpWidget(host(DoorsSheet(
        location: () => fixes.stream,
        compass: () => compass,
      )));
      fixes.add(const LocationFix(30.05, 31.24, 8)); // Cairo
      await tester.pumpAndSettle();
      final l10n = AppLang.en.l10n;
      expect(find.text(l10n.farFromMosque), findsOneWidget);
      expect(find.textContaining('Gate '), findsNothing);
    });

    testWidgets('a mosque without door positions says so', (tester) async {
      phone(tester);
      await tester.pumpWidget(host(DoorsSheet(
        location: () => fixes.stream,
        compass: () => compass,
        haramDoors: const [],
      )));
      fixes.add(const LocationFix(21.4230, 39.8262, 8));
      await tester.pumpAndSettle();
      expect(find.text(AppLang.en.l10n.noDoorData), findsOneWidget);
    });

    testWidgets('warns when GPS is weak', (tester) async {
      phone(tester);
      await tester.pumpWidget(host(DoorsSheet(
        location: () => fixes.stream,
        compass: () => compass,
      )));
      fixes.add(const LocationFix(24.47105, 39.60985, 60));
      await tester.pumpAndSettle();
      expect(find.text(AppLang.en.l10n.weakGpsHint), findsOneWidget);
    });
  });

  group('places to visit', () {
    test('both cities have places with text in all four languages', () {
      for (final city in HolyCity.values) {
        final places = kVisitPlaces.where((p) => p.city == city);
        expect(places.length, greaterThanOrEqualTo(8), reason: city.name);
        for (final p in places) {
          for (final lang in AppLang.values) {
            expect(p.name.of(lang), isNotEmpty, reason: p.id);
            expect(p.about.of(lang), isNotEmpty, reason: p.id);
          }
          expect(nearestCity(p.lat, p.lng), city, reason: p.id);
        }
      }
    });

    testWidgets('lists the city\'s places with their distance, and opens a map',
        (tester) async {
      phone(tester);
      await tester.pumpWidget(host(PlacesSheet(
        location: () => fixes.stream,
        compass: () => compass,
      )));
      fixes.add(const LocationFix(24.4686, 39.6112, 8));
      await tester.pumpAndSettle();
      final quba = kVisitPlaces.firstWhere((p) => p.id == 'quba');
      expect(find.text(quba.name.en), findsOneWidget);
      final km = metersBetween(24.4686, 39.6112, quba.lat, quba.lng) / 1000;
      expect(find.text(AppLang.en.l10n.kilometersAway(km.toStringAsFixed(1))),
          findsWidgets);

      await tester.tap(find.text(quba.name.en));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.navigation_rounded), findsOneWidget);
      await tester.tap(find.text(AppLang.en.l10n.openInMaps));
      await tester.pumpAndSettle();
      expect(copied.single,
          'https://www.google.com/maps/search/?api=1&query=${quba.lat},${quba.lng}');
    });

    testWidgets('can show the other city', (tester) async {
      phone(tester);
      await tester.pumpWidget(host(PlacesSheet(
        location: () => fixes.stream,
        compass: () => compass,
      )));
      final l10n = AppLang.en.l10n;
      final thawr = kVisitPlaces.firstWhere((p) => p.id == 'thawr');
      expect(find.text(thawr.name.en), findsOneWidget);
      await tester.tap(find.text(l10n.cityMadinah));
      await tester.pumpAndSettle();
      expect(find.text(thawr.name.en), findsNothing);
    });
  });

  testWidgets('can show only the women\'s entrances', (tester) async {
    phone(tester);
    await tester.pumpWidget(host(DoorsSheet(
      location: () => fixes.stream,
      compass: () => compass,
    )));
    fixes.add(const LocationFix(24.47105, 39.60985, 8));
    await tester.pumpAndSettle();
    final l10n = AppLang.en.l10n;
    await tester.tap(find.widgetWithText(FilterChip, l10n.womenEntrance));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gate '), findsNothing);
    expect(find.text(l10n.womenEntrance), findsWidgets);
  });

  // The test font is wider than any real one, so this errs on the safe side.
  for (final lang in AppLang.values) {
    testWidgets('both screens fit a narrow phone in ${lang.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      Future<void> scrollThrough() async {
        for (var i = 0; i < 12; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, -300));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }

      await tester.pumpWidget(host(
        DoorsSheet(location: () => fixes.stream, compass: () => compass),
        lang,
      ));
      fixes.add(const LocationFix(24.4667, 39.6079, 60));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await scrollThrough();

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(host(
        PlacesSheet(location: () => fixes.stream, compass: () => compass),
        lang,
      ));
      fixes.add(const LocationFix(21.4225, 39.8262, 8));
      await tester.pumpAndSettle();
      final hira = kVisitPlaces.first;
      await tester.scrollUntilVisible(find.text(hira.name.of(lang)), 80,
          scrollable: find.byType(Scrollable).last);
      await tester.ensureVisible(find.text(hira.name.of(lang)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(hira.name.of(lang)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await scrollThrough();
    });
  }
}
