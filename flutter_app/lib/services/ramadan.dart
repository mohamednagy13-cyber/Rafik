import 'prayer_calculator.dart';

/// Ramadan as the app's calculated calendar has it, moved by the user's Hijri
/// correction. The real first day depends on the moon and on each country.
class RamadanMonth {
  final int hijriYear;
  final DateTime firstDay;

  const RamadanMonth({required this.hijriYear, required this.firstDay});

  /// The month never has more; whether it has 30 is known on the 29th.
  static const int days = 30;

  /// Shown on Today from this many days before the month: time enough to make
  /// up fasts and prepare.
  static const int noticeDays = 60;

  static const int imsakMinutes = 10;

  /// The Ramadan that [today] is in, or else the next one.
  static RamadanMonth around(DateTime today, {int hijriAdjustment = 0}) {
    var day = DateTime(today.year, today.month, today.day);
    // Never more than a lunar year away.
    for (var i = 0; i < 360; i++) {
      final hijri = PrayerCalculator.gregorianToHijri(
        day,
        adjustment: hijriAdjustment,
      );
      if (hijri.month == 9) {
        return RamadanMonth(
          hijriYear: hijri.year,
          firstDay: DateTime(day.year, day.month, day.day - (hijri.day - 1)),
        );
      }
      day = DateTime(day.year, day.month, day.day + 1);
    }
    throw StateError('No Ramadan within a year of $today');
  }

  DateTime date(int day) =>
      DateTime(firstDay.year, firstDay.month, firstDay.day + day - 1);

  /// 1 on the first day, 0 the day before, and so on.
  int dayNumber(DateTime today) =>
      DateTime.utc(today.year, today.month, today.day)
          .difference(DateTime.utc(firstDay.year, firstDay.month, firstDay.day))
          .inDays +
      1;

  bool contains(DateTime today) {
    final n = dayNumber(today);
    return n >= 1 && n <= days;
  }
}

enum FastEvent { suhoorEnds, iftar }

/// Where [now] falls in the fast.
class FastingMoment {
  /// The fast that the next event belongs to, 1 to 30.
  final int day;
  final FastEvent event;
  final DateTime time;
  final Duration remaining;

  const FastingMoment({
    required this.day,
    required this.event,
    required this.time,
    required this.remaining,
  });

  /// The next end of suhoor or iftar, or null outside the month and after the
  /// last iftar. The evening before day 1 already counts down to its suhoor.
  static FastingMoment? next(
    RamadanMonth month,
    DateTime now,
    PrayerSchedule Function(DateTime date) scheduleFor,
  ) {
    final today = month.dayNumber(now);
    for (var day = today; day <= today + 1; day++) {
      if (day < 1 || day > RamadanMonth.days) continue;
      final times = scheduleFor(month.date(day));
      for (final (event, time) in [
        (FastEvent.suhoorEnds, times.fajr),
        (FastEvent.iftar, times.maghrib),
      ]) {
        if (!time.isAfter(now)) continue;
        // On the day before, the countdown starts once that day is over.
        if (today == 0 && now.isBefore(scheduleFor(now).maghrib)) return null;
        return FastingMoment(
          day: day,
          event: event,
          time: time,
          remaining: time.difference(now),
        );
      }
    }
    return null;
  }
}
