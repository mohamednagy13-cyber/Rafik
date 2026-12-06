import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';

void main() {
  group('PrayerCalculator offline astronomical engine', () {
    test('Qibla bearings match reference azimuths worldwide', () {
      // Cairo -> ~136.1° (SE)
      final cairo = PrayerCalculator.calculateQiblaBearing(30.0444, 31.2357);
      expect(cairo, closeTo(136.1, 0.5));

      // London -> ~119.0° (ESE)
      final london = PrayerCalculator.calculateQiblaBearing(51.5072, -0.1276);
      expect(london, closeTo(119.0, 0.5));

      // Jakarta -> ~295.1° (WNW)
      final jakarta = PrayerCalculator.calculateQiblaBearing(-6.2088, 106.8456);
      expect(jakarta, closeTo(295.1, 0.5));

      // New York -> ~58.5° (ENE)
      final nyc = PrayerCalculator.calculateQiblaBearing(40.7128, -74.0060);
      expect(nyc, closeTo(58.5, 0.5));
    });

    test('Distance to Kaaba matches Haversine reference values', () {
      // Cairo to Makkah ~ 1286 km
      final cairoDist = PrayerCalculator.distanceToKaabaKm(30.0444, 31.2357);
      expect(cairoDist, closeTo(1286, 20));

      // Madinah to Makkah ~ 339 km
      final madinahDist = PrayerCalculator.distanceToKaabaKm(24.4672, 39.6111);
      expect(madinahDist, closeTo(339, 10));
    });

    test('Makkah Umm al-Qura schedule is chronologically ordered and accurate', () {
      final schedule = PrayerCalculator.calculate(
        date: DateTime(2026, 11, 20),
        lat: 21.4225,
        lng: 39.8262,
        utcOffsetHours: 3.0,
        method: PrayerMethod.ummAlQura,
        madhab: AsrMadhab.shafi,
      );

      expect(schedule.fajr.isBefore(schedule.sunrise), isTrue);
      expect(schedule.sunrise.isBefore(schedule.dhuhr), isTrue);
      expect(schedule.dhuhr.isBefore(schedule.asr), isTrue);
      expect(schedule.asr.isBefore(schedule.maghrib), isTrue);
      expect(schedule.maghrib.isBefore(schedule.isha), isTrue);

      // Makkah Nov 20 solar noon is ~12:07 PM
      expect(schedule.dhuhr.hour, 12);
      expect(schedule.dhuhr.minute, inInclusiveRange(4, 12));

      // Umm al-Qura non-Ramadan Isha is exactly 90 min after Maghrib (within 1 min)
      final diffMin = schedule.isha.difference(schedule.maghrib).inMinutes;
      expect(diffMin, inInclusiveRange(89, 91));
    });

    test('High-latitude summer (London June 21) never produces NaN or invalid order', () {
      final schedule = PrayerCalculator.calculate(
        date: DateTime(2026, 6, 21),
        lat: 51.5072,
        lng: -0.1276,
        utcOffsetHours: 1.0,
        method: PrayerMethod.mwl,
        madhab: AsrMadhab.hanafi,
      );

      expect(schedule.fajr.isBefore(schedule.sunrise), isTrue);
      expect(schedule.sunrise.isBefore(schedule.dhuhr), isTrue);
      expect(schedule.dhuhr.isBefore(schedule.asr), isTrue);
      expect(schedule.asr.isBefore(schedule.maghrib), isTrue);
      expect(schedule.maghrib.isBefore(schedule.isha), isTrue);
    });
  });
}
