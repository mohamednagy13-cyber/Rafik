import '../l10n/app_lang.dart';
import '../services/prayer_calculator.dart';
import 'card_backdrop.dart';
import 'islamic_days.dart';

/// What a greeting card is for. The headline is Arabic in every language; the
/// messages are in the app's language and can be rewritten.
enum Greeting {
  ramadan('رَمَضَانُ مُبَارَك', CardBackdrop.lanterns),
  eidFitr('عِيدُكُمْ مُبَارَك', CardBackdrop.stars),
  eidAdha('عِيدُكُمْ مُبَارَك', CardBackdrop.dunes),
  hajj('حَجٌّ مَبْرُور', CardBackdrop.kaaba),
  umrah('عُمْرَةٌ مَقْبُولَة', CardBackdrop.kaaba),

  /// A reminder to send blessings, not "Jumu'ah Mubarak": scholars differ on
  /// making that a habit, and the app does not pick.
  friday(
    'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّد',
    CardBackdrop.maghrib,
  ),
  thanks('جَزَاكُمُ اللَّهُ خَيْرًا', CardBackdrop.cloth);

  const Greeting(this.headline, this.backdrop);

  final String headline;
  final CardBackdrop backdrop;

  /// The card most people would send on this day.
  static Greeting forDay(HijriDate day, int weekday) =>
      switch ((day.month, day.day)) {
        (8, >= 15) || (9, < 27) => ramadan,
        (9, _) || (10, <= 5) => eidFitr,
        (12, >= 9 && <= 13) => eidAdha,
        (11, >= 20) || (12, _) => hajj,
        _ => weekday == DateTime.friday ? friday : thanks,
      };

  String label(AppLocalizations l10n) => switch (this) {
    ramadan => l10n.ramadan,
    eidFitr => Occasion.eidAlFitr.title(l10n),
    eidAdha => Occasion.eidAlAdha.title(l10n),
    hajj => l10n.hajjLabel,
    umrah => l10n.umrah,
    friday => l10n.greetingFriday,
    thanks => l10n.greetingThanks,
  };

  List<String> messages(AppLocalizations l10n) => switch (this) {
    ramadan => [l10n.greetRamadan1, l10n.greetRamadan2],
    eidFitr => [l10n.greetEid, l10n.greetEidFitr2],
    eidAdha => [l10n.greetEid, l10n.greetEidAdha2],
    hajj => [l10n.greetHajj1, l10n.greetHajj2],
    umrah => [l10n.greetUmrah1, l10n.greetUmrah2],
    friday => [l10n.greetFriday1, l10n.greetFriday2],
    thanks => [l10n.greetThanks1, l10n.greetThanks2],
  };
}
