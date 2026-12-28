import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/pilgrim_tools_data.dart';
import 'package:umrah_duas/screens/checklist_sheet.dart';
import 'package:umrah_duas/screens/emergency_sheet.dart';
import 'package:umrah_duas/screens/way_back_sheet.dart';
import 'package:umrah_duas/services/compass_service.dart';
import 'package:umrah_duas/services/live_location.dart';
import 'package:umrah_duas/services/pilgrim_store.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';
import 'package:umrah_duas/theme/app_themes.dart';
import 'package:umrah_duas/theme/rafik_icons.dart';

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
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  final channelCalls = <MethodCall>[];
  final copied = <String>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    channelCalls.clear();
    copied.clear();
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.umrahduas/native_android'),
      (call) async {
        channelCalls.add(call);
        return false; // nothing can open it: the app must copy instead
      },
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied.add((call.arguments as Map)['text'] as String);
      }
      return null;
    });
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  test('bearing and distance between two points', () {
    // One degree of latitude due north is about 111 km.
    expect(PrayerCalculator.distanceBetweenKm(21, 39, 22, 39),
        closeTo(111.2, 0.5));
    expect(PrayerCalculator.bearingBetween(21, 39, 22, 39), closeTo(0, 0.1));
    expect(PrayerCalculator.bearingBetween(21, 39, 21, 40), closeTo(90, 0.5));
    expect(PrayerCalculator.bearingBetween(22, 39, 21, 39), closeTo(180, 0.1));
  });

  test('checklist ids never repeat', () {
    final ids = [for (final g in kChecklist) ...g.items.map((i) => i.id)];
    expect(ids.toSet().length, ids.length);
  });

  test('damaged saved data is ignored, not fatal', () async {
    SharedPreferences.setMockInitialValues({
      'pilgrim_place_hotel_v1': '{not json',
      'pilgrim_contacts_v1': '"nonsense"',
    });
    expect(await PilgrimStore.loadPlace('hotel'), isNull);
    expect(await PilgrimStore.loadContacts(), isEmpty);
  });

  testWidgets('ticked checklist items are remembered', (tester) async {
    phone(tester);
    await tester.pumpWidget(host(const ChecklistSheet()));
    await tester.pumpAndSettle();
    final total = kChecklist.expand((g) => g.items).length;
    expect(find.text('0 of $total'), findsOneWidget);
    await tester.tap(find.text(AppLang.en.l10n.itemPassport));
    await tester.pumpAndSettle();
    expect(find.text('1 of $total'), findsOneWidget);
    expect(await PilgrimStore.loadChecklist(), {'passport'});
  });

  testWidgets('emergency numbers show, and are copied when they cannot be dialled',
      (tester) async {
    phone(tester);
    await tester.pumpWidget(host(const EmergencySheet()));
    await tester.pumpAndSettle();
    for (final number in ['911', '997', '937', '1966']) {
      expect(find.text(number), findsOneWidget);
    }
    await tester.tap(find.text('997'));
    await tester.pumpAndSettle();
    expect(channelCalls.single.arguments, {'uri': 'tel:997'});
    expect(copied, ['997']);
  });

  testWidgets('a personal contact is saved on the phone', (tester) async {
    phone(tester);
    await tester.pumpWidget(host(const EmergencySheet()));
    await tester.pumpAndSettle();
    final add = find.text(AppLang.en.l10n.addContact);
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Group leader');
    await tester.enterText(find.byType(TextField).last, '+966 50 000-0000');
    await tester.tap(find.text(AppLang.en.l10n.save));
    await tester.pumpAndSettle();
    expect(find.text('Group leader'), findsOneWidget);
    expect((await PilgrimStore.loadContacts()).single.phone, '+966500000000');
  });

  testWidgets('way back: save the hotel, walk away, see how far and which way',
      (tester) async {
    phone(tester);
    final location = StreamController<LocationFix>();
    final compass = FakeCompass();
    await tester.pumpWidget(host(
        WayBackSheet(location: () => location.stream, compass: () => compass)));
    await tester.pump();

    // No reading yet: nothing can be saved.
    final l10n = AppLang.en.l10n;
    final save = find.widgetWithText(FilledButton, l10n.saveThisPlace).first;
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    location.add(const LocationFix(21.4200, 39.8262, 8));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text(l10n.placeNearby), findsOneWidget);
    expect((await PilgrimStore.loadPlace('hotel'))!.lat, 21.4200);

    // 500 m or so north of the hotel, facing north: the hotel is behind.
    location.add(const LocationFix(21.4245, 39.8262, 8));
    compass.controller.add(0);
    await tester.pumpAndSettle();
    expect(find.text(l10n.metersAway(500)), findsOneWidget);
    final arrow = tester.widget<Transform>(find.ancestor(
        of: find.byIcon(RafikIcons.navigation),
        matching: find.byType(Transform)).first);
    // Pointing down: the cosine of the rotation is -1.
    expect(arrow.transform.entry(0, 0), closeTo(-1, 0.01));

    // For the streets, the phone's maps app knows the way.
    await tester.tap(find.text(l10n.walkingDirections));
    await tester.pumpAndSettle();
    expect(
        copied.single,
        'https://www.google.com/maps/dir/?api=1'
        '&destination=21.420000,39.826200&travelmode=walking');
  });

  testWidgets('way back asks before saving a weak reading', (tester) async {
    phone(tester);
    await tester.pumpWidget(host(WayBackSheet(
      location: () => Stream.value(const LocationFix(21.42, 39.82, 180)),
      compass: FakeCompass.new,
    )));
    await tester.pumpAndSettle();
    final l10n = AppLang.en.l10n;
    await tester.tap(find.text(l10n.saveThisPlace).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.placeWeakSignalQuestion(180)), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(await PilgrimStore.loadPlace('hotel'), isNull);
  });

  testWidgets('way back explains a refused permission', (tester) async {
    phone(tester);
    await tester.pumpWidget(host(WayBackSheet(
      location: () => Stream.error(
          const LocationException(LocationProblem.denied)),
      compass: FakeCompass.new,
    )));
    await tester.pumpAndSettle();
    expect(find.text(AppLang.en.l10n.locationPermissionDeclinedYouCan),
        findsOneWidget);
    expect(find.text(AppLang.en.l10n.tryAgain), findsOneWidget);
  });

  // A layout overflow throws and fails the test.
  for (final lang in AppLang.values) {
    testWidgets('tools fit a narrow phone in ${lang.code}', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'pilgrim_place_hotel_v1': '{"lat":21.5,"lng":39.9,"accuracy":10}',
      });
      for (final sheet in [
        const ChecklistSheet(),
        const EmergencySheet(),
        WayBackSheet(
          location: () => Stream.value(const LocationFix(21.42, 39.82, 12)),
          compass: FakeCompass.new,
        ),
      ]) {
        await tester.pumpWidget(host(sheet, lang));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
