import '../services/prayer_calculator.dart';
import '../services/umm_al_qura.dart';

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

  /// 1 January 1970 is Julian day number 2440588.
  DateTime get firstDay => DateTime(
        1970,
        1,
        1 + UmmAlQura.monthStart(year, month) - 2440588 - adjustment,
      );

  int get length =>
      UmmAlQura.monthStart(next.year, next.month) -
      UmmAlQura.monthStart(year, month);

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
