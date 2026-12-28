/// The Umm al-Qura calendar, the official Hijri calendar of Saudi Arabia, for
/// 1440 to 1500 AH (September 2018 to November 2077). Its months follow the
/// calculated moon over Makkah, so no simple rule gives them and they are
/// listed here. Other years use the arithmetic (tabular) calendar.
///
/// The data is the one in Java's HijrahChronology and in ICU. The same list is
/// in PrayerTimeEngine.kt and PrayerTimeEngine.swift, and hijri_calendar_test
/// holds the three together.
class UmmAlQura {
  UmmAlQura._();

  static const int firstYear = 1440;

  /// Julian day number of 1 Muharram [firstYear], 11 September 2018.
  static const int firstDay = 2458373;

  /// The months of each year from [firstYear], Muharram in the highest of the
  /// 12 bits. A set bit is a month of 30 days, a clear one of 29.
  static const List<int> longMonths = [
    0x5D4, 0xADA, 0x55A, 0xAAB, 0x595, 0x749, 0x764, 0xBAA,
    0x5B5, 0x2B6, 0xA56, 0xE4D, 0xB25, 0xB52, 0xB6A, 0x5AD,
    0x2AE, 0x92F, 0x497, 0x64B, 0x6A5, 0x6AC, 0xAD6, 0x55D,
    0x49D, 0xA4D, 0xD16, 0xD95, 0x5AA, 0x5B5, 0x2DA, 0x95B,
    0x4AD, 0x595, 0x6CA, 0x6E4, 0xAEA, 0x4F5, 0x2B6, 0x956,
    0xAAA, 0xB54, 0xBD2, 0x5D9, 0x2EA, 0x96D, 0x4AD, 0xA95,
    0xB4A, 0xBA5, 0x5B2, 0x9B5, 0x4D6, 0xA97, 0x547, 0x693,
    0x749, 0xB55, 0x56A, 0xA6B, 0x52B,
  ];

  static int _monthLength(int year, int month) =>
      29 + ((longMonths[year - firstYear] >> (12 - month)) & 1);

  /// The Julian day number of the first day of each listed year, and of the
  /// year after the last one.
  static final List<int> _yearStarts = () {
    final starts = [firstDay];
    for (var i = 0; i < longMonths.length; i++) {
      var days = 0;
      for (var m = 1; m <= 12; m++) {
        days += _monthLength(firstYear + i, m);
      }
      starts.add(starts.last + days);
    }
    return starts;
  }();

  /// The Hijri date of Julian day number [jdn], or null outside the list.
  static ({int year, int month, int day})? dateOf(int jdn) {
    if (jdn < firstDay || jdn >= _yearStarts.last) return null;
    // A Hijri year has at most 355 days, so this is never too late a year.
    var i = (jdn - firstDay) ~/ 355;
    while (jdn >= _yearStarts[i + 1]) {
      i++;
    }
    var day = jdn - _yearStarts[i] + 1;
    var month = 1;
    while (day > _monthLength(firstYear + i, month)) {
      day -= _monthLength(firstYear + i, month);
      month++;
    }
    return (year: firstYear + i, month: month, day: day);
  }

  /// The Julian day number of the first day of a month.
  static int monthStart(int year, int month) {
    final i = year - firstYear;
    if (i < 0 || i >= longMonths.length) {
      // The tabular calendar, from 1 Muharram 1.
      return 1948440 +
          (year - 1) * 354 +
          (11 * year + 3) ~/ 30 +
          29 * (month - 1) +
          month ~/ 2;
    }
    var start = _yearStarts[i];
    for (var m = 1; m < month; m++) {
      start += _monthLength(year, m);
    }
    return start;
  }
}
