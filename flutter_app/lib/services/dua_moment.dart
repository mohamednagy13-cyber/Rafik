import '../models/dua_card.dart';
import 'prayer_calculator.dart';

/// What the Duas home offers first.
enum DuaMoment {
  adhkar,
  sleep,
  suhoor,
  iftar;

  /// The section it opens.
  DuaSection get section => switch (this) {
        DuaMoment.adhkar => DuaSection.adhkar,
        DuaMoment.sleep => DuaSection.sleep,
        DuaMoment.suhoor || DuaMoment.iftar => DuaSection.fasting,
      };

  /// Suhoor counts from this long before Fajr, iftar around Maghrib, and bed
  /// from two hours after Isha.
  static const suhoorBefore = Duration(minutes: 90);
  static const iftarBefore = Duration(minutes: 45);
  static const iftarAfter = Duration(minutes: 30);
  static const bedAfterIsha = Duration(hours: 2);

  /// [schedule] is the prayer day that [now] falls in, which runs on past
  /// midnight; [fajr] is the next one. [has] tells whether a section has
  /// anything to show.
  static DuaMoment at(
    DateTime now, {
    required PrayerSchedule schedule,
    required DateTime fajr,
    required bool fasting,
    required bool Function(DuaSection section) has,
  }) {
    if (fasting && has(DuaSection.fasting)) {
      final untilFajr = fajr.difference(now);
      if (!untilFajr.isNegative && untilFajr <= suhoorBefore) return suhoor;
      if (now.isAfter(schedule.maghrib.subtract(iftarBefore)) &&
          now.isBefore(schedule.maghrib.add(iftarAfter))) {
        return iftar;
      }
    }
    final night = now.isBefore(schedule.fajr) ||
        !now.isBefore(schedule.isha.add(bedAfterIsha));
    return night && has(DuaSection.sleep) ? sleep : adhkar;
  }
}
