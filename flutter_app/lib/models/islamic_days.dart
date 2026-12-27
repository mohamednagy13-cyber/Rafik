import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../services/prayer_calculator.dart';
import 'hijri_month.dart';

/// Whole days from [from] to [to], whatever the clocks did in between.
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

/// The weekday over a narrow column: one letter, but the short name in Urdu,
/// for which there are no letters in the calendar data.
String weekdayInitial(DateTime date, AppLang lang) =>
    (lang == AppLang.ur ? DateFormat.E('ur') : DateFormat('EEEEE', lang.code))
        .format(date);

/// "Today", "Tomorrow", or "In 5 days".
String inDaysLabel(AppLocalizations l10n, int days) => switch (days) {
      0 => l10n.calendarToday,
      1 => l10n.calendarTomorrow,
      _ => l10n.calendarInDays(days),
    };

/// Days of the Hijri year worth knowing.
///
/// The Mawlid, 27 Rajab and 15 Sha'ban are left out on purpose: scholars differ
/// on marking them, and the app does not pick.
enum Occasion {
  newYear(1, 1),
  tasua(1, 9),
  ashura(1, 10),
  ramadan(9, 1),
  lastTenNights(9, 21, 30),
  eidAlFitr(10, 1),

  /// Any six days of the month; marked on the first one possible.
  sixOfShawwal(10, 2),
  dhulHijjahTen(12, 1, 10),
  tarwiyah(12, 8),
  arafah(12, 9),
  eidAlAdha(12, 10),
  tashriq(12, 11, 13);

  const Occasion(this.month, this.day, [int? lastDay])
      : lastDay = lastDay ?? day;

  final int month;
  final int day;
  final int lastDay;

  bool covers(HijriDate h) =>
      h.month == month && h.day >= day && h.day <= lastDay;

  static List<Occasion> on(HijriDate h) =>
      [for (final o in values) if (o.covers(h)) o];

  String title(AppLocalizations l10n) => switch (this) {
        newYear => l10n.dayNewYear,
        tasua => l10n.dayTasua,
        ashura => l10n.dayAshura,
        ramadan => l10n.ramadan,
        lastTenNights => l10n.dayLastTen,
        eidAlFitr => l10n.dayEidFitr,
        sixOfShawwal => l10n.daySixShawwal,
        dhulHijjahTen => l10n.dayDhulHijjah,
        tarwiyah => l10n.dayTarwiyah,
        arafah => l10n.dayArafah,
        eidAlAdha => l10n.dayEidAdha,
        tashriq => l10n.dayTashriq,
      };

  String note(AppLocalizations l10n) => switch (this) {
        newYear => l10n.dayNewYearNote,
        tasua => l10n.dayTasuaNote,
        ashura => l10n.dayAshuraNote,
        ramadan => l10n.dayRamadanNote,
        lastTenNights => l10n.dayLastTenNote,
        eidAlFitr || eidAlAdha => l10n.dayEidNote,
        sixOfShawwal => l10n.daySixShawwalNote,
        dhulHijjahTen => l10n.dayDhulHijjahNote,
        tarwiyah => l10n.dayTarwiyahNote,
        arafah => l10n.dayArafahNote,
        tashriq => l10n.dayTashriqNote,
      };

  List<String> sources(AppLocalizations l10n) => switch (this) {
        newYear || ramadan || tarwiyah => const [],
        tasua => [l10n.sourceMuslim(1134)],
        ashura => [l10n.sourceMuslim(1162)],
        lastTenNights => [l10n.sourceBukhari(2020)],
        eidAlFitr || eidAlAdha => [l10n.sourceBukhari(1990)],
        sixOfShawwal => [l10n.sourceMuslim(1164)],
        dhulHijjahTen => [l10n.sourceBukhari(969)],
        arafah => [l10n.sourceMuslim(1162), l10n.sourceBukhari(1988)],
        tashriq => [l10n.sourceMuslim(1141), l10n.sourceBukhari(1997)],
      };

  /// The next [count] occasions to begin, today included.
  static List<({Occasion occasion, DateTime date})> comingUp(
    DateTime today, {
    int adjustment = 0,
    int count = 5,
  }) {
    final found = <({Occasion occasion, DateTime date})>[];
    var month = HijriMonth.of(today, adjustment: adjustment);
    while (found.length < count) {
      for (final o in values) {
        if (o.month != month.month) continue;
        final date = month.date(o.day);
        if (daysBetween(today, date) >= 0) {
          found.add((occasion: o, date: date));
        }
      }
      month = month.next;
    }
    return found.take(count).toList();
  }
}

/// Why fasting a day is recommended. The names are also sent to Android, which
/// has a text for each (FastingReminderReceiver).
enum FastKind {
  arafah,
  ashura,
  tasua,

  /// 2 Shawwal, when the six days can begin.
  shawwal,
  white,
  weekly;

  /// The strongest reason to fast [date], or null. Null in Ramadan, when the
  /// fast is not a voluntary one, and on the days when fasting is not allowed.
  static FastKind? on(DateTime date, {int adjustment = 0}) {
    final h = PrayerCalculator.gregorianToHijri(date, adjustment: adjustment);
    if (h.month == 9 || fastingNotAllowed(h)) return null;
    return switch ((h.month, h.day)) {
      (12, 9) => arafah,
      (1, 10) => ashura,
      (1, 9) => tasua,
      (10, 2) => shawwal,
      (_, 13 || 14 || 15) => white,
      _ when date.weekday == DateTime.monday ||
            date.weekday == DateTime.thursday =>
        weekly,
      _ => null,
    };
  }

  /// The two Eids and the days of Tashriq.
  static bool fastingNotAllowed(HijriDate h) =>
      Occasion.eidAlFitr.covers(h) ||
      Occasion.eidAlAdha.covers(h) ||
      Occasion.tashriq.covers(h);
}
