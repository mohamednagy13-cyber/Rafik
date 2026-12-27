import '../services/prayer_calculator.dart';

/// One month of the app's calculated Hijri calendar, moved by the user's
/// correction. Agrees with [PrayerCalculator.gregorianToHijri] on every day.
class HijriMonth {
  final int year;
  final int month;
  final int adjustment;

  const HijriMonth(this.year, this.month, {this.adjustment = 0});

  static HijriMonth of(DateTime date, {int adjustment = 0}) {
    final h = PrayerCalculator.gregorianToHijri(date, adjustment: adjustment);
    return HijriMonth(h.year, h.month, adjustment: adjustment);
  }

  /// 1 Muharram 1 is day 0.
  static int _dayCount(int year, int month) =>
      (year - 1) * 354 +
      (11 * year + 3) ~/ 30 +
      29 * (month - 1) +
      month ~/ 2;

  DateTime get firstDay =>
      DateTime(622, 7, 19 + _dayCount(year, month) - adjustment);

  int get length => _dayCount(next.year, next.month) - _dayCount(year, month);

  DateTime date(int day) {
    final first = firstDay;
    return DateTime(first.year, first.month, first.day + day - 1);
  }

  HijriMonth get next => month == 12
      ? HijriMonth(year + 1, 1, adjustment: adjustment)
      : HijriMonth(year, month + 1, adjustment: adjustment);

  HijriMonth get previous => month == 1
      ? HijriMonth(year - 1, 12, adjustment: adjustment)
      : HijriMonth(year, month - 1, adjustment: adjustment);
}
