import 'package:flutter/widgets.dart';

import '../l10n/app_lang.dart';
import '../services/ramadan.dart';
import '../theme/rafik_icons.dart';

/// One line of the Ramadan plan. Its name is what a tick is saved under, so
/// don't rename one.
enum RamadanTask {
  // Every day.
  fast,
  voluntaryFast,
  prayers,
  quran,
  adhkar,
  iftarDua,
  night,
  qadr,
  charity,

  // Once a year.
  zakatFitr,
  makeUp,
  khatma,
  times,
  doctor,
  duas,
  setAside;

  /// Done before the month begins.
  static const before = [makeUp, khatma, times, doctor, duas, setAside];

  /// The lines of a day, which is counted as in [RamadanMonth.dayNumber]: 1 on
  /// the first day, 0 the day before. [voluntaryFast] tells whether fasting it
  /// is recommended at another time of year.
  ///
  /// A night comes before its day, so the evening of day 20 begins night 21.
  static List<RamadanTask> daily(int day, {required bool voluntaryFast}) {
    final inMonth = day >= 1;
    return [
      if (inMonth) fast,
      // Not on the last two days before the month: al-Bukhari 1914.
      if (day < -1 && voluntaryFast) RamadanTask.voluntaryFast,
      prayers,
      quran,
      adhkar,
      if (inMonth) iftarDua,
      if (day >= 0 && day < RamadanMonth.days) night,
      if (day >= 20 && day < RamadanMonth.days) qadr,
      if (inMonth) charity,
    ];
  }

  /// What is due once at the end of the month.
  static List<RamadanTask> closing(int day) =>
      day >= 27 && day <= RamadanMonth.days ? const [zakatFitr] : const [];

  IconData get icon => switch (this) {
    fast || voluntaryFast => RafikIcons.nightsStay,
    prayers => RafikIcons.prayerRug,
    quran || khatma => RafikIcons.menuBook,
    adhkar => RafikIcons.counter,
    iftarDua || duas => RafikIcons.dua,
    night => RafikIcons.mosque,
    qadr => RafikIcons.autoAwesome,
    charity || zakatFitr || setAside => RafikIcons.handshake,
    makeUp => RafikIcons.history,
    times => RafikIcons.dates,
    doctor => RafikIcons.helpCircle,
  };

  String title(AppLocalizations l10n) => switch (this) {
    fast => l10n.taskFast,
    voluntaryFast => l10n.taskVoluntary,
    prayers => l10n.taskPrayers,
    quran => l10n.taskQuran,
    adhkar => l10n.taskAdhkar,
    iftarDua => l10n.taskIftarDua,
    night => l10n.taskNight,
    qadr => l10n.taskQadr,
    charity => l10n.taskCharity,
    zakatFitr => l10n.taskZakat,
    makeUp => l10n.prepMakeUp,
    khatma => l10n.khatmaPlan,
    times => l10n.prepTimes,
    doctor => l10n.prepDoctor,
    duas => l10n.prepDuas,
    setAside => l10n.prepCharity,
  };

  /// What the Quran or the Sunnah says of it, always with [sources].
  String? note(AppLocalizations l10n) => switch (this) {
    fast => l10n.taskFastNote,
    voluntaryFast => l10n.taskVoluntaryNote,
    night => l10n.taskNightNote,
    qadr => l10n.taskQadrNote,
    charity => l10n.taskCharityNote,
    zakatFitr => l10n.taskZakatNote,
    makeUp => l10n.prepMakeUpNote,
    setAside => l10n.prepCharityNote,
    _ => null,
  };

  List<String> sources(AppLocalizations l10n) => switch (this) {
    fast => ['${l10n.sourceQuran} 2:185'],
    voluntaryFast => [l10n.sourceBukhari(1914)],
    night => [l10n.sourceBukhari(37)],
    qadr => [l10n.sourceBukhari(2017), l10n.sourceTirmidhi(3513)],
    charity => [l10n.sourceBukhari(6)],
    zakatFitr => [l10n.sourceBukhari(1503)],
    makeUp => [l10n.sourceBukhari(1950)],
    setAside => [l10n.sourceTirmidhi(807)],
    _ => const [],
  };

  /// What to say on Laylat al-Qadr: at-Tirmidhi 3513.
  static const qadrDua =
      'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي';
}
