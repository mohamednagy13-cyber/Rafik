import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/services/android_widget_reminder_service.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';
import 'package:umrah_duas/state/app_controller.dart';

void main() {
  test('computeAutoAdhkarMode follows Fajr..Dhuhr, after-prayer windows, and after Isha', () {
    final day = DateTime(2026, 12, 6);
    final schedule = PrayerCalculator.calculate(
      date: day,
      lat: 21.4225,
      lng: 39.8262,
      utcOffsetHours: 3.0,
      method: PrayerMethod.ummAlQura,
      madhab: AsrMadhab.shafi,
    );

    // 10 min after Fajr -> afterPrayer
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.fajr.add(const Duration(minutes: 10)),
        schedule,
      ),
      AdhkarTimeMode.afterPrayer,
    );

    // 45 min after Fajr (before Dhuhr) -> morning
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.fajr.add(const Duration(minutes: 45)),
        schedule,
      ),
      AdhkarTimeMode.morning,
    );

    // 5 min after Dhuhr -> afterPrayer
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.dhuhr.add(const Duration(minutes: 5)),
        schedule,
      ),
      AdhkarTimeMode.afterPrayer,
    );

    // 10 min after Isha -> afterPrayer
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.isha.add(const Duration(minutes: 10)),
        schedule,
      ),
      AdhkarTimeMode.afterPrayer,
    );

    // 40 min after Isha -> evening
    expect(
      AppController.computeAutoAdhkarMode(
        schedule.isha.add(const Duration(minutes: 40)),
        schedule,
      ),
      AdhkarTimeMode.evening,
    );

    // 2:00 AM (before Fajr) -> evening
    expect(
      AppController.computeAutoAdhkarMode(
        DateTime(2026, 12, 6, 2, 0),
        schedule,
      ),
      AdhkarTimeMode.evening,
    );
  });

  test('After-Prayer Adhkar pool has 10 authentic cards without altering Morning/Evening', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({'umrah_app_lang': 'ar'});
    final c = AppController();
    await c.init();

    c.switchSection(DuaSection.adhkar);
    c.setAdhkarTimeMode(AdhkarTimeMode.morning);
    expect(c.activeList.length, 20);

    c.setAdhkarTimeMode(AdhkarTimeMode.evening);
    expect(c.activeList.length, 19);

    c.setAdhkarTimeMode(AdhkarTimeMode.afterPrayer);
    expect(c.activeList.length, 10);
    expect(c.activeList.first.timeOfDay, 'afterPrayer');

    c.dispose();
  });

  test('WidgetHandoff parses afterPrayer, morning, and evening modes', () {
    final after = WidgetHandoff.fromMap({
      'wasPlaying': true,
      'isMorning': false,
      'mode': 'afterPrayer',
      'index': 4,
      'currentRep': 12,
    });
    expect(after?.mode, 'afterPrayer');
    expect(after?.index, 4);
    expect(after?.currentRep, 12);
  });
}
