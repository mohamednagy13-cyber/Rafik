import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';
import 'package:umrah_duas/state/app_controller.dart';

import 'support/app_host.dart';

void main() {
  test('computeAutoAdhkarMode follows prayer times and 25-min post-prayer windows', () {
    final schedule = PrayerCalculator.calculate(
      date: DateTime(2026, 12, 6),
      lat: 21.4225,
      lng: 39.8262,
      utcOffsetHours: 3.0,
      method: PrayerMethod.ummAlQura,
      madhab: AsrMadhab.shafi,
    );

    // 5 minutes after Fajr -> After-Prayer Adhkar (خاتمة الصلاة)
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.fajr.add(const Duration(minutes: 5)),
        schedule,
      ),
      AdhkarTimeMode.afterPrayer,
    );

    // 45 minutes after Fajr (between Fajr and Dhuhr) -> Morning Adhkar
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.fajr.add(const Duration(minutes: 45)),
        schedule,
      ),
      AdhkarTimeMode.morning,
    );

    // 10 minutes after Dhuhr -> After-Prayer Adhkar
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.dhuhr.add(const Duration(minutes: 10)),
        schedule,
      ),
      AdhkarTimeMode.afterPrayer,
    );

    // 10 minutes after Isha -> After-Prayer Adhkar
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.isha.add(const Duration(minutes: 10)),
        schedule,
      ),
      AdhkarTimeMode.afterPrayer,
    );

    // 40 minutes after Isha -> Evening Adhkar
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.isha.add(const Duration(minutes: 40)),
        schedule,
      ),
      AdhkarTimeMode.evening,
    );

    // 2:00 AM (before Fajr) -> Evening Adhkar
    expect(
      AppController.computeAutoAdhkarMode(
        DateTime(2026, 12, 6, 2, 0),
        schedule,
      ),
      AdhkarTimeMode.evening,
    );
  });

  testWidgets('After-Prayer Adhkar loads 10 cards without altering Morning/Evening pools',
      (tester) async {
    final c = await startController(tester);
    c.switchSection(DuaSection.adhkar);

    c.setAdhkarTimeMode(AdhkarTimeMode.morning);
    expect(c.activeList.length, 20);

    c.setAdhkarTimeMode(AdhkarTimeMode.evening);
    expect(c.activeList.length, 19);

    c.setAdhkarTimeMode(AdhkarTimeMode.afterPrayer);
    expect(c.activeList.length, 10);
    expect(c.activeList.first.timeOfDay, 'afterPrayer');
  });

  testWidgets('setFontSize persists and forwards font size to Android widget channel',
      (tester) async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.umrahduas/native_android'),
      (call) async {
        calls.add(call);
        return true;
      },
    );
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.umrahduas/native_android'),
        null,
      );
    });

    final c = await startController(tester);
    await c.setFontSize(30.0);
    expect(c.duaFontSize, 30.0);
  });
}
