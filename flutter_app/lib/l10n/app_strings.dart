import '../models/dua_card.dart';
import 'app_lang.dart';

/// Named access to the strings the controller and several widgets share.
class AppStrings {
  final AppLocalizations l10n;

  const AppStrings(this.l10n);

  String get appTitle => l10n.zikrUmrahDuas;
  String searchHint(int count) => l10n.searchAllDuas(count);
  String get favorites => l10n.favorites;
  String get settingsTitle => l10n.settingsTheme;
  String get languageLabel => l10n.language;
  String get themeLabel => l10n.appearance;
  String get fontSizeLabel => l10n.duaTypographySize;
  String get offlineAudioTitle => l10n.offlineQuranAudio;
  String get offlineAudioDesc => l10n.cacheMisharyAlafasyQuranRecitations;
  String get downloadOfflineBtn => l10n.saveAllQuranAudioOffline;
  String get offlineDoneBtn => l10n.allQuranAudioSavedOffline;
  String get prevBtn => l10n.previous;

  String get readyStatus => l10n.readySwipeOrTapNext;
  String get mutedStatus => l10n.silentModeAutoAdvancesBy;
  String get unmutedStatus => l10n.autoAudioEnabled2;
  String get stoppedStatus => l10n.playbackStopped;
  String get playingQuran => l10n.recitingHolyQuranVerse;
  String get playingDua => l10n.recitingSupplication;
  String get doneCard => l10n.finishedRecitingTapNextTo;

  String get tawafLabel => l10n.tawaf;
  String get saiLabel => l10n.saI;

  String get morningPill => l10n.morning4Am11Am;
  String get afterPrayerPill => l10n.afterPrayerPill;
  String get eveningPill => l10n.evening4Pm11Pm;

  String sectionLabel(DuaSection section, {AdhkarTimeMode? adhkarMode}) {
    return switch (section) {
      DuaSection.umrah => l10n.umrahRites,
      DuaSection.adhkar => switch (adhkarMode) {
          AdhkarTimeMode.evening => l10n.sectionEveningAdhkar,
          AdhkarTimeMode.afterPrayer => l10n.sectionAfterPrayerAdhkar,
          _ => l10n.sectionMorningAdhkar,
        },
      DuaSection.quran => l10n.holyQuran,
      DuaSection.sunnah => l10n.sunnahDuas,
      DuaSection.family => l10n.spouseKids,
      DuaSection.kinship => l10n.kinship,
      DuaSection.friends => l10n.friends,
      DuaSection.ummahDeceased => l10n.ummahDeceased,
      DuaSection.sleep => l10n.sectionSleep,
      DuaSection.travel => l10n.sectionTravel,
      DuaSection.food => l10n.sectionFood,
      DuaSection.fasting => l10n.sectionFasting,
    };
  }

  String repeatLabel(int current, int target) => current >= target
      ? l10n.completed2(current, target)
      : l10n.repeatCounterTap(current, target);

  String doneSectionMessage(DuaSection section) {
    return switch (section) {
      DuaSection.umrah => l10n.completedAllUmrahRitesMay,
      DuaSection.adhkar => l10n.completedAdhkarMayAllahProtect,
      DuaSection.quran => l10n.completedAllHolyQuranDuas,
      DuaSection.sunnah => l10n.completedAllPropheticSunnahDuas,
      _ => l10n.completedAllDuasInThis,
    };
  }
}
