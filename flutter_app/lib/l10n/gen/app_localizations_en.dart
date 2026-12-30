// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get small => 'Small';

  @override
  String get middle => 'Middle';

  @override
  String get aqabah => 'Aqabah';

  @override
  String get confirmReset => 'Confirm Reset';

  @override
  String resetTheCurrentCounterOf(Object activeLapCount) {
    return 'Reset the current counter ($activeLapCount of 7)?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get reset => 'Reset';

  @override
  String allahuAkbarPebbleOf7(Object before) {
    return 'Allahu Akbar — Pebble $before of 7';
  }

  @override
  String countedLapOf7(Object before) {
    return 'Counted Lap $before of 7';
  }

  @override
  String get gpsLapTitle => 'Count laps with GPS';

  @override
  String get gpsLapOptional => 'Optional. Tapping always works.';

  @override
  String get gpsLapHowTawaf =>
      'Turn it on when you are in line with the Black Stone. The phone vibrates each time it counts a lap.';

  @override
  String get gpsLapHowSai =>
      'Turn it on at Safa, or at the end where your next lap begins. The phone vibrates each time it counts a lap.';

  @override
  String get gpsLapLimit =>
      'GPS can be tens of metres off inside the Haram and may miss a lap or get one wrong. Keep your own count too.';

  @override
  String get gpsLapSeventh => 'You confirm the seventh lap yourself.';

  @override
  String get gpsLapScreenOn =>
      'Keep the app open and the screen on. Your location stays on this phone.';

  @override
  String get gpsLapTurnOn => 'Turn on GPS counting';

  @override
  String get gpsLapNoSignal =>
      'Looking for a good GPS signal. Tap each lap for now.';

  @override
  String get gpsLapAwayTawaf =>
      'You are too far from the Kaaba for GPS counting.';

  @override
  String get gpsLapAwaySai =>
      'You are too far from Safa and Marwah for GPS counting.';

  @override
  String get gpsLapWaitTawaf =>
      'GPS counting begins in line with the Black Stone.';

  @override
  String get gpsLapWaitSafa => 'GPS counting begins at Safa.';

  @override
  String get gpsLapWaitMarwah => 'GPS counting begins at Marwah.';

  @override
  String gpsLapFollowing(int lap) {
    return 'GPS is following lap $lap.';
  }

  @override
  String gpsLapCounted(int lap) {
    return 'GPS counted lap $lap. If that is wrong, undo it.';
  }

  @override
  String get gpsLapUnsure =>
      'GPS is not sure about this lap. Tap when you finish it.';

  @override
  String get gpsLapConfirmLast =>
      'Lap 7 looks finished. Tap once you have completed it.';

  @override
  String get gpsLapLocationOff =>
      'Location is off. Turn it on, or keep tapping.';

  @override
  String get gpsLapDenied =>
      'Location is not allowed for this app. Keep tapping.';

  @override
  String get gpsLapUnavailable => 'GPS cannot be read right now. Keep tapping.';

  @override
  String gpsLapAlready(int lap) {
    return 'GPS has just counted lap $lap.';
  }

  @override
  String get gpsLapCountAnyway => 'Count another';

  @override
  String get undo => 'Undo';

  @override
  String get tawaf => 'Tawaf';

  @override
  String get saI => 'Sa\'i';

  @override
  String get jamarat => 'Jamarat';

  @override
  String get completed => 'Completed ✓';

  @override
  String get allahuAkbarTap => 'Allahu Akbar · Tap';

  @override
  String get tapAfterEachLap => 'Tap after each lap';

  @override
  String get undo2 => 'Undo';

  @override
  String get favorites => 'Favorites';

  @override
  String get translation => 'Translation';

  @override
  String get nightMode => 'Night Mode';

  @override
  String get duas => 'Duas';

  @override
  String get umrah => 'Umrah';

  @override
  String get counter => 'Counter';

  @override
  String get qibla => 'Qibla';

  @override
  String get search => 'Search';

  @override
  String saved(Object favoritesCount) {
    return 'Saved ($favoritesCount)';
  }

  @override
  String get wasiyya => 'Wasiyya';

  @override
  String get prayerTimesQiblaUpdatedOffline =>
      'Prayer times & Qibla updated offline from your GPS ✓';

  @override
  String get locationServiceGpsIsOff =>
      'Location service (GPS) is off. Enable it or choose a city from the list.';

  @override
  String get locationPermissionDeclinedYouCan =>
      'Location permission declined. You can pick any city manually.';

  @override
  String get locationPermissionIsBlockedIn =>
      'Location permission is blocked in device settings. Choose a city or enable it in settings.';

  @override
  String get gpsTimedOutIndoorsTry =>
      'GPS timed out indoors. Try near a window or pick your city from the list.';

  @override
  String get couldNotReadGpsRight =>
      'Could not read GPS right now. Ensure location is enabled or pick a city.';

  @override
  String get n100Offline => '100% Offline';

  @override
  String get locating => 'Locating...';

  @override
  String get useMyGps => 'Use My GPS';

  @override
  String get cityMethod => 'City & Method';

  @override
  String get privacyFirstCoordinatesStayStrictly =>
      'Privacy-first: coordinates stay strictly on your device — never transmitted to any server.';

  @override
  String get nextPrayer => 'Next prayer';

  @override
  String get inLabel => 'In';

  @override
  String get qiblaCompass => 'Qibla Compass';

  @override
  String get nearTheKaaba => 'Near the Kaaba';

  @override
  String get youAreInMakkahMay =>
      'You are in Makkah — may Allah accept your Umrah';

  @override
  String get alignedWithTheQibla => 'Aligned with the Qibla ✓';

  @override
  String turnRight(Object deltaToQibla) {
    return 'Turn right $deltaToQibla°';
  }

  @override
  String turnLeft(Object deltaToQibla) {
    return 'Turn left $deltaToQibla°';
  }

  @override
  String distanceToKaabaKmMove(Object distanceToKaabaKm) {
    return 'Distance to Kaaba: $distanceToKaabaKm km · Move phone in ∞ to calibrate';
  }

  @override
  String get orientNorth => 'Orient North:';

  @override
  String get liveCompassRotatesAutomaticallyOn =>
      'Live compass rotates automatically on phones with a magnetometer.';

  @override
  String get todaySPrayerTimes => 'Today\'s Prayer Times';

  @override
  String get next => 'Next';

  @override
  String get midnight => 'Midnight';

  @override
  String get last3rdTahajjud => 'Last 3rd (Tahajjud)';

  @override
  String get openMorningAdhkar => 'Open Morning Adhkar';

  @override
  String get openEveningAdhkar => 'Open Evening Adhkar';

  @override
  String get authenticPropheticRemembranceForThis =>
      'Authentic Prophetic remembrance for this time of day';

  @override
  String get cityPrayerCalculation => 'City & Prayer Calculation';

  @override
  String get calculationMethod => 'Calculation Method';

  @override
  String get asrJuristic => 'Asr Juristic:';

  @override
  String get searchCityMakkahCairoJakarta =>
      'Search city (Makkah, Cairo, Jakarta...)';

  @override
  String stepOf(Object stepNumber, Object totalSteps) {
    return 'Step $stepNumber of $totalSteps';
  }

  @override
  String get counter7 => 'Counter (7)';

  @override
  String get done => 'Done ✓';

  @override
  String get mark => 'Mark';

  @override
  String dua(Object i) {
    return 'Dua $i';
  }

  @override
  String get stopAudio => 'Stop Audio';

  @override
  String get listenToDua => 'Listen to Dua';

  @override
  String get jamarat2 => 'Jamarat';

  @override
  String get counter2 => 'Counter';

  @override
  String get addPrayerRequest => 'Add Prayer Request';

  @override
  String get personName => 'Person Name';

  @override
  String get prayerRequest => 'Prayer Request';

  @override
  String get save => 'Save';

  @override
  String get goodnessInThisWorldHereafter =>
      'Goodness in this world & Hereafter';

  @override
  String get personalDuaListWasiyya => 'Personal Dua List (Wasiyya)';

  @override
  String get saveNamesRequestsToPray =>
      'Save names & requests to pray for at the Kaaba — 100% offline';

  @override
  String get addPrayerRequest2 => 'Add Prayer Request';

  @override
  String get uncheckAll => 'Uncheck all';

  @override
  String all(Object all) {
    return 'All ($all)';
  }

  @override
  String pending(Object pendingCount) {
    return 'Pending ($pendingCount)';
  }

  @override
  String prayed(Object doneCount) {
    return 'Prayed ($doneCount)';
  }

  @override
  String get addYourParentsFamilyAnd =>
      'Add your parents, family, and loved ones so you never forget to pray for them at the Kaaba.';

  @override
  String get noItemsInThisFilter => 'No items in this filter';

  @override
  String get delete => 'Delete';

  @override
  String index(Object sectionTitle, Object list) {
    return '$sectionTitle Index ($list)';
  }

  @override
  String get close => 'Close';

  @override
  String get saved2 => '★ Saved';

  @override
  String get save2 => '★ Save';

  @override
  String get share => 'Share';

  @override
  String positionOfTotal(Object index, Object total) {
    return '$index of $total';
  }

  @override
  String get listen => 'Listen';

  @override
  String stop(Object currentRep, Object totalReps) {
    return 'Stop ($currentRep/$totalReps)';
  }

  @override
  String get stop2 => 'Stop';

  @override
  String get nextDua => 'Next Dua';

  @override
  String get confirmLapReset => 'Confirm Lap Reset';

  @override
  String resetCounterCurrentlyOf7(Object modeName, Object count) {
    return 'Reset $modeName counter (currently $count of 7)?';
  }

  @override
  String get lap => '+ Lap';

  @override
  String get duaTranslationTransliteration =>
      'Dua Translation & Transliteration';

  @override
  String get translit => 'Translit';

  @override
  String quranTranslationSource(String source) {
    return 'Quran translation: $source';
  }

  @override
  String get autoSystem => 'Auto System';

  @override
  String get adhkarRemindersAndroidWidget => 'Adhkar Reminders & Widget';

  @override
  String get n100OfflineOnDeviceReminders =>
      '100% offline on-device reminders. To add the widget: long-press your Home Screen → Widgets → Rafik.';

  @override
  String get scheduledOfflineRemindersTheHome =>
      'Scheduled offline reminders & the Home-Screen Widget are active on the installed Android app.';

  @override
  String get morningAdhkar => 'Morning Adhkar';

  @override
  String get eveningAdhkar => 'Evening Adhkar';

  @override
  String get fridayAlKahfSalawat10 => 'Friday (Al-Kahf & Salawat · 10 AM)';

  @override
  String get homeScreenWidgetUpdatedWith =>
      'Home-screen widget updated with current Dua ✓';

  @override
  String get addTheWidgetFromYour =>
      'Add the widget from your Android Home Screen first';

  @override
  String get syncWidget => 'Sync Widget';

  @override
  String get testReminderNotificationSent =>
      'Test reminder notification sent ✓';

  @override
  String get testAlert => 'Test Alert';

  @override
  String get couldNotSaveImage => 'Could not save image';

  @override
  String get formattedDuaCopiedForSharing => 'Formatted Dua copied for sharing';

  @override
  String get shareDuaCard => 'Share Dua Card';

  @override
  String get saveImagePng => 'Save Image PNG';

  @override
  String get copyText => 'Copy Text';

  @override
  String get noMatchingDuasFound => 'No matching Duas found';

  @override
  String get searchResults => 'Search Results';

  @override
  String get tryAnotherArabicKeywordSuch =>
      'Try another Arabic keyword such as forgiveness, rizq, or healing.';

  @override
  String get clearTheSearchBoxTo =>
      'Clear the search box to return to your cards.';

  @override
  String get noFavoritesYet => 'No Favorites Yet';

  @override
  String get tapTheStarButtonOn =>
      'Tap the star button on any Dua card to save it here for quick access.';

  @override
  String get tapTheFavoritesButtonAgain =>
      'Tap the Favorites button again to return.';

  @override
  String opened(Object effectiveAdhkarMode) {
    return 'Opened $effectiveAdhkarMode';
  }

  @override
  String showingFavorites(Object favoriteKeys) {
    return 'Showing Favorites ($favoriteKeys)';
  }

  @override
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  ) {
    return 'Silent reading — repeat ($repNum / $totalReps) • ${remainingSec}s';
  }

  @override
  String silentAutoAdvanceNextIn(Object remainingSec) {
    return 'Silent auto-advance — next in ${remainingSec}s';
  }

  @override
  String finishedMovingToNextCard(Object remainingSec) {
    return 'Finished — moving to next card in ${remainingSec}s';
  }

  @override
  String cachingQuranRecitationsOffline0(Object items) {
    return 'Caching Quran recitations offline (0 / $items)...';
  }

  @override
  String savingOfflineAudio(Object completed, Object total, Object pct) {
    return 'Saving offline audio: $completed / $total ($pct%)';
  }

  @override
  String get allQuranRecitationsCachedReady =>
      'All Quran recitations cached! Ready for offline listening.';

  @override
  String get darkGold => 'Black and gold (night)';

  @override
  String get haramEmerald => 'Haram Emerald';

  @override
  String get pureDaylight => 'Pure Daylight';

  @override
  String get warmParchment => 'Black and gold (day)';

  @override
  String get ummAlQuraMakkah => 'Umm al-Qura (Makkah)';

  @override
  String get muslimWorldLeague => 'Muslim World League';

  @override
  String get egyptianGeneralAuthority => 'Egyptian General Authority';

  @override
  String get univOfIslamicSciencesKarachi =>
      'Univ. of Islamic Sciences, Karachi';

  @override
  String get isnaNorthAmerica => 'ISNA (North America)';

  @override
  String get kemenagIndonesia => 'KEMENAG (Indonesia)';

  @override
  String get diyanetTurkey => 'Diyanet (Turkey)';

  @override
  String get ummAlQura => 'Umm al-Qura';

  @override
  String get mwl => 'MWL';

  @override
  String get egypt => 'Egypt';

  @override
  String get karachi => 'Karachi';

  @override
  String get standardShafiIMalikiHanbali =>
      'Standard (Shafi\'i / Maliki / Hanbali)';

  @override
  String get hanafi => 'Hanafi';

  @override
  String get standard => 'Standard';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get zikrUmrahDuas => 'Rafik: Daily, Umrah & Hajj';

  @override
  String searchAllDuas(int count) {
    return 'Search all $count Duas...';
  }

  @override
  String get settingsTheme => 'Settings & Theme';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get duaTypographySize => 'Dua Typography Size';

  @override
  String get offlineQuranAudio => 'Offline Quran Audio';

  @override
  String get cacheMisharyAlafasyQuranRecitations =>
      'Cache Mishary Alafasy Quran recitations for 100% offline listening.';

  @override
  String get saveAllQuranAudioOffline => 'Save All Quran Audio Offline';

  @override
  String get allQuranAudioSavedOffline => 'All Quran Audio Saved Offline';

  @override
  String get previous => 'Previous';

  @override
  String get readySwipeOrTapNext =>
      'Ready — Swipe or tap Next for continuous recitation';

  @override
  String get silentModeAutoAdvancesBy =>
      'Silent mode — auto-advances by reading duration';

  @override
  String get autoAudioEnabled2 => 'Auto audio enabled';

  @override
  String get playbackStopped => 'Playback stopped';

  @override
  String get recitingHolyQuranVerse => 'Reciting Holy Quran verse...';

  @override
  String get recitingSupplication => 'Reciting supplication...';

  @override
  String get finishedRecitingTapNextTo =>
      'Finished reciting — tap Next to continue';

  @override
  String get morning4Am11Am => 'Morning (4 AM – 11 AM)';

  @override
  String get evening4Pm11Pm => 'Evening (4 PM – 11 PM)';

  @override
  String get umrahRites => 'Umrah Rites';

  @override
  String get holyQuran => 'Holy Quran';

  @override
  String get sunnahDuas => 'Sunnah Duas';

  @override
  String get spouseKids => 'Spouse & Kids';

  @override
  String get kinship => 'Kinship';

  @override
  String get friends => 'Friends';

  @override
  String get ummahDeceased => 'Ummah & Deceased';

  @override
  String completed2(Object current, Object target) {
    return 'Completed ($current / $target)';
  }

  @override
  String repeatCounterTap(Object current, Object target) {
    return 'Repeat Counter: $current / $target (Tap)';
  }

  @override
  String get completedAllUmrahRitesMay =>
      'Completed all Umrah Rites. May Allah accept your Umrah!';

  @override
  String get completedAdhkarMayAllahProtect =>
      'Completed Adhkar. May Allah protect you.';

  @override
  String get completedAllHolyQuranDuas => 'Completed all Holy Quran Duas.';

  @override
  String get completedAllPropheticSunnahDuas =>
      'Completed all Prophetic Sunnah Duas.';

  @override
  String get completedAllDuasInThis => 'Completed all Duas in this section.';

  @override
  String get sectionMorningAdhkar => 'Morning Adhkar';

  @override
  String get sectionEveningAdhkar => 'Evening Adhkar';

  @override
  String get morningAdhkarSwitched => 'Switched to Morning Adhkar';

  @override
  String get eveningAdhkarSwitched => 'Switched to Evening Adhkar';

  @override
  String get loopOn => 'Looping current Dua for memorization';

  @override
  String get loopOff => 'Single-Dua loop turned off';

  @override
  String qiblaBearingDistance(Object degrees, Object direction, Object km) {
    return 'Qibla Bearing: $degrees° ($direction) · $km km';
  }

  @override
  String get duaCardDownloaded => 'Downloaded Dua card PNG successfully';

  @override
  String duaCardSaved(Object filename) {
    return 'Saved Dua card image: $filename';
  }

  @override
  String get shareBrand => 'Rafik · Daily, Umrah & Hajj (Offline)';

  @override
  String get translationOff => 'Off';

  @override
  String get sourceQuran => 'Quran';

  @override
  String get sourceHadith => 'Hadith';

  @override
  String get sourceAthar => 'Companion report';

  @override
  String get sourceGeneral => 'General supplication';

  @override
  String get tagHealing => 'Healing';

  @override
  String get tagProvision => 'Provision (Rizq)';

  @override
  String get tagChildren => 'Righteous Children';

  @override
  String get tagRelief => 'Relief';

  @override
  String get tagMercy => 'Mercy & Forgiveness';

  @override
  String get tagSuccess => 'Success';

  @override
  String get toolChecklist => 'Checklist';

  @override
  String get toolWayBack => 'Way back';

  @override
  String get toolEmergency => 'Emergency';

  @override
  String get checklistTitle => 'Preparation & packing';

  @override
  String get checklistResetQuestion => 'Clear all ticks and start again?';

  @override
  String get checklistDocuments => 'Documents';

  @override
  String get checklistClothing => 'Ihram & clothing';

  @override
  String get checklistHealth => 'Health';

  @override
  String get checklistPhoneMoney => 'Phone & money';

  @override
  String get checklistBeforeTravel => 'Before you travel';

  @override
  String get itemPassport => 'Passport (check its expiry date)';

  @override
  String get itemVisa => 'Visa and Umrah or Hajj permit';

  @override
  String get itemCopies => 'Copies of passport and visa';

  @override
  String get itemVaccines => 'Vaccination certificate (check current rules)';

  @override
  String get itemBooking => 'Hotel address and travel bookings';

  @override
  String get itemIhram => 'Ihram garments, with a spare set';

  @override
  String get itemClothes => 'Comfortable, modest clothes';

  @override
  String get itemFootwear => 'Broken-in comfortable footwear';

  @override
  String get itemBeltBag => 'Belt bag for phone and money';

  @override
  String get itemUnscented => 'Unscented soap and toiletries';

  @override
  String get itemMedicines => 'Your medicines, with prescriptions';

  @override
  String get itemFirstAid => 'Plasters and basic first aid';

  @override
  String get itemBottle => 'Refillable water bottle';

  @override
  String get itemSun => 'Sun protection, such as an umbrella';

  @override
  String get itemSim => 'Saudi SIM card or roaming';

  @override
  String get itemCharger => 'Charger and power bank';

  @override
  String get itemMoney => 'Cash and bank card';

  @override
  String get itemOfflineAudio => 'Save the audio for offline use (Settings)';

  @override
  String get itemRawdah => 'Book the Rawdah visit in Nusuk';

  @override
  String get itemLearnSteps => 'Read through the Umrah steps in the guide';

  @override
  String get itemContacts => 'Add your group leader to emergency contacts';

  @override
  String get itemFamily => 'Share your travel plan with family';

  @override
  String get openNusuk => 'Open Nusuk';

  @override
  String get emergencyTitle => 'Emergency numbers';

  @override
  String get emergencyInsideSaudi =>
      'These numbers work inside Saudi Arabia unless noted.';

  @override
  String get numberUnified =>
      'Unified emergency (Makkah, Madinah, Riyadh, Eastern)';

  @override
  String get numberAmbulance => 'Ambulance (Red Crescent)';

  @override
  String get numberCivilDefense => 'Civil Defence (fire and rescue)';

  @override
  String get numberPolice => 'Police';

  @override
  String get numberHealth => 'Ministry of Health advice line';

  @override
  String get numberPilgrimCare =>
      'Pilgrim care centre (Ministry of Hajj and Umrah)';

  @override
  String get numberPilgrimCareAbroad => 'Pilgrim care centre, also from abroad';

  @override
  String get myContacts => 'My contacts';

  @override
  String get myContactsHint =>
      'Group leader, family, or your country\'s embassy. Kept on this phone only.';

  @override
  String get addContact => 'Add contact';

  @override
  String get contactName => 'Name';

  @override
  String get contactPhone => 'Phone number';

  @override
  String contactDeleteQuestion(Object name) {
    return 'Remove $name from your contacts?';
  }

  @override
  String get call => 'Call';

  @override
  String numberCopied(Object number) {
    return 'Number copied: $number';
  }

  @override
  String get wayBackTitle => 'Find your way back';

  @override
  String get wayBackHint =>
      'Save a place while you are standing at its entrance. It works without internet and stays on this phone.';

  @override
  String get placeHotel => 'Hotel';

  @override
  String get placeTent => 'Tent or meeting point';

  @override
  String get saveThisPlace => 'Save where I am now';

  @override
  String get updatePlace => 'Replace with where I am now';

  @override
  String get placeReplaceQuestion =>
      'Replace the saved place with where you are now?';

  @override
  String placeWeakSignalQuestion(Object meters) {
    return 'The signal is weak: the position may be off by $meters m. Save it anyway?';
  }

  @override
  String get placeDeleteQuestion => 'Delete this saved place?';

  @override
  String get placeCopied => 'Location link copied';

  @override
  String get placeNearby => 'You are very close';

  @override
  String metersAway(Object meters) {
    return '$meters m away';
  }

  @override
  String kilometersAway(Object km) {
    return '$km km away';
  }

  @override
  String locationAccuracy(Object meters) {
    return 'Your position is accurate to about $meters m';
  }

  @override
  String noCompassDirection(Object direction) {
    return 'No compass: head $direction';
  }

  @override
  String get tryAgain => 'Try again';

  @override
  String get linkCopied => 'Link copied';

  @override
  String counterDoneTitle(Object name) {
    return '$name complete';
  }

  @override
  String get counterDoneMessage => 'May Allah accept it from you.';

  @override
  String nextStepInGuide(Object step) {
    return 'Next in the guide: $step';
  }

  @override
  String get openGuideStep => 'Open this step';

  @override
  String get startSaiCounter => 'Start the Sa\'i counter';

  @override
  String nextPillar(Object pillar) {
    return 'Next: $pillar';
  }

  @override
  String get counterStartAgain => 'Start a new count';

  @override
  String get umrahCompleteTitle => 'Your Umrah is complete';

  @override
  String get umrahAcceptMessage => 'May Allah accept your Umrah.';

  @override
  String get hajjCompleteTitle => 'Your Hajj is complete';

  @override
  String get hajjAcceptMessage => 'May Allah accept your Hajj.';

  @override
  String get guideClearTicks => 'Clear the ticks for next time';

  @override
  String get quran => 'Quran';

  @override
  String get suraList => 'Surahs';

  @override
  String get juzList => 'Juz';

  @override
  String juzN(Object n) {
    return 'Juz $n';
  }

  @override
  String ayatCount(Object n) {
    return '$n ayat';
  }

  @override
  String get meccan => 'Meccan';

  @override
  String get medinan => 'Medinan';

  @override
  String get searchQuran => 'Search surahs or ayat';

  @override
  String ayahMatches(Object n) {
    return 'Ayat found: $n';
  }

  @override
  String get khatmaTitle => 'Khatma';

  @override
  String get khatmaStart => 'Start khatma';

  @override
  String khatmaToday(Object place) {
    return 'Today, read up to $place';
  }

  @override
  String khatmaBehind(Object juz) {
    return '$juz juz behind';
  }

  @override
  String khatmaDayOf(Object day, Object days) {
    return 'Day $day of $days';
  }

  @override
  String khatmaProgress(Object percent) {
    return '$percent% of the Quran read';
  }

  @override
  String get continueReading => 'Continue reading';

  @override
  String get startReading => 'Start reading';

  @override
  String get khatmaStop => 'Stop this khatma';

  @override
  String get khatmaStopQuestion => 'Stop this khatma? Your bookmark stays.';

  @override
  String get khatmaDone => 'Khatma complete';

  @override
  String khatmaCompleted(Object n) {
    return 'Khatmas completed: $n';
  }

  @override
  String get khatmaNew => 'Start a new khatma';

  @override
  String get playFromHere => 'Play from this ayah';

  @override
  String get markStoppedHere => 'I read up to here';

  @override
  String get bookmarkHere => 'Where you stopped';

  @override
  String get ayahCopied => 'Ayah copied';

  @override
  String get saveAudioFailed =>
      'Some audio could not be saved. Check the internet and try again.';

  @override
  String nextSura(Object name) {
    return 'Next: $name';
  }

  @override
  String previousSura(Object name) {
    return 'Previous: $name';
  }

  @override
  String get sajda => 'Sajda';

  @override
  String get quranSource =>
      'Quran text: Tanzil Project (tanzil.net), Uthmani script, unchanged.';

  @override
  String get readerOptions => 'Reading options';

  @override
  String get viewPages => 'Mushaf';

  @override
  String get viewPagesHint =>
      'The pages of the Madinah mushaf, line for line. Touch an ayah for its meaning. Text size applies to the other two views.';

  @override
  String get goToPage => 'Go to page';

  @override
  String get openPage => 'Open';

  @override
  String get reciters => 'Reciters';

  @override
  String get recitationNeedsInternet =>
      'This ayah is not saved for this reciter. Connect to the internet, or save the surah first.';

  @override
  String saveThisSura(String name) {
    return 'Save $name';
  }

  @override
  String get saveWholeQuran => 'Save the whole Quran';

  @override
  String saveWholeQuranConfirm(String reciter, String size) {
    return 'The whole Quran by $reciter takes about $size. Wi-Fi is best. Keep Rafik open while it saves; if it stops, it goes on from there next time.';
  }

  @override
  String get startSaving => 'Save';

  @override
  String get stopSaving => 'Stop';

  @override
  String savingAyat(int done, int total) {
    return 'Saving $done of $total ayat';
  }

  @override
  String suraSaved(String name) {
    return '$name is saved';
  }

  @override
  String surasSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count surahs saved',
      one: '1 surah saved',
      zero: 'Plays over the internet',
    );
    return '$_temp0';
  }

  @override
  String get wholeQuranSaved => 'Whole Quran saved';

  @override
  String get deleteAudio => 'Delete saved audio';

  @override
  String deleteAudioConfirm(String reciter) {
    return 'Delete the saved recitation of $reciter from this phone?';
  }

  @override
  String get recitersNote =>
      'Recitations: everyayah.com. A saved surah plays without internet.';

  @override
  String get mushafSource =>
      'Pages: Madinah mushaf, 1441 AH print. Text and font: DigitalKhatt.';

  @override
  String get viewContinuous => 'Continuous';

  @override
  String get viewByAyah => 'Ayah by ayah';

  @override
  String get quranScript => 'Script';

  @override
  String get scriptUthmani => 'Uthmani';

  @override
  String get scriptIndopak => 'IndoPak';

  @override
  String get indopakSource => 'IndoPak text and font: DigitalKhatt.';

  @override
  String get meaning => 'Meaning';

  @override
  String get meaningOff => 'Arabic only';

  @override
  String get meaningMissing =>
      'The translation could not be opened. The Arabic text is complete.';

  @override
  String get textSize => 'Text size';

  @override
  String editionSource(String title, String site, String version) {
    return '$title. From $site, version $version, unchanged.';
  }

  @override
  String pageN(int n) {
    return 'Page $n';
  }

  @override
  String get saveAyah => 'Save ayah';

  @override
  String get unsaveAyah => 'Remove from saved';

  @override
  String get savedAyat => 'Saved';

  @override
  String get savedEmpty =>
      'No saved ayat yet. Open a surah, tap an ayah and choose “Save ayah”.';

  @override
  String get shareAsImage => 'Share as image';

  @override
  String ayahImageSaved(String filename) {
    return 'Image saved: $filename';
  }

  @override
  String meaningMatches(String n) {
    return 'Found in the translation: $n';
  }

  @override
  String get worshipTitle => 'My worship days';

  @override
  String get worshipBegin => 'Begin with one deed today';

  @override
  String worshipStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days in a row',
      one: '$n day in a row',
    );
    return '$_temp0';
  }

  @override
  String worshipToday(int done, int total) {
    return 'Today: $done of $total';
  }

  @override
  String worshipCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get worshipDeeds => 'Deeds of the day';

  @override
  String get worshipAuto =>
      'Rafik ticks what you do in the app. Tick the rest yourself.';

  @override
  String get deedPrayers => 'The five prayers';

  @override
  String get deedPrayersHint => 'From your prayer tracker';

  @override
  String get deedQuranHint => 'Reading, memorizing or review';

  @override
  String get deedAdhkar => 'Adhkar';

  @override
  String get deedAdhkarHint => 'Morning, evening or after prayer';

  @override
  String get deedTasbihHint => '33 or more';

  @override
  String get deedKindness => 'A good deed';

  @override
  String get deedKindnessHint => 'Charity, family, a kind word';

  @override
  String get worshipRowNow => 'In a row';

  @override
  String get worshipLongest => 'Longest row';

  @override
  String get worshipAllDays => 'Days in all';

  @override
  String get worshipRest =>
      'A missed day takes nothing from the palm. Days when prayer is not required do not break the row.';

  @override
  String get worshipShowCard => 'Show the palm on Today';

  @override
  String get palmStage0 => 'Seed';

  @override
  String get palmStage1 => 'Sprout';

  @override
  String get palmStage2 => 'Seedling';

  @override
  String get palmStage3 => 'Young palm';

  @override
  String get palmStage4 => 'Tall palm';

  @override
  String get palmStage5 => 'Palm with dates';

  @override
  String palmGrown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Grown from $n good deeds',
      one: 'Grown from $n good deed',
      zero: 'Plant it with your first good deed',
    );
    return '$_temp0';
  }

  @override
  String palmGarden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n full-grown palms in your garden',
      one: '$n full-grown palm in your garden',
    );
    return '$_temp0';
  }

  @override
  String get palmPicture =>
      'Only a picture of your days, kept on this phone. The reward is with Allah alone.';

  @override
  String get hifzTitle => 'Memorization';

  @override
  String get hifzHint => 'A small portion a day, with its review';

  @override
  String get hifzStart => 'Start memorizing';

  @override
  String get hifzGoal => 'What to memorize';

  @override
  String get hifzWhole => 'Whole Quran';

  @override
  String get hifzOneJuz => 'One juz';

  @override
  String get hifzOneSura => 'One surah';

  @override
  String get hifzOrder => 'Begin with';

  @override
  String get hifzFromStart => 'The beginning';

  @override
  String get hifzFromEnd => 'The short surahs';

  @override
  String get hifzEachDay => 'New each day';

  @override
  String get hifzQuarterPage => '¼ page';

  @override
  String get hifzHalfPage => '½ page';

  @override
  String get hifzOnePage => '1 page';

  @override
  String get hifzTwoPages => '2 pages';

  @override
  String hifzEstimate(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'About $n days, until $date.',
      one: 'About $n day, until $date.',
    );
    return '$_temp0 If you miss a day, the plan waits for you.';
  }

  @override
  String get hifzKnown => 'What I know by heart';

  @override
  String get hifzKnownHint =>
      'Tick what you already know. It joins your review and is not given to you as new.';

  @override
  String hifzAllQuestion(String name) {
    return 'Do you know all of $name by heart? The part not yet learned is added.';
  }

  @override
  String hifzForgetQuestion(String name) {
    return 'Take $name out of what you know by heart? Its review dates are lost.';
  }

  @override
  String get hifzRemove => 'Take out';

  @override
  String hifzPages(int n, int total) {
    return '$n of $total pages by heart';
  }

  @override
  String get hifzLessThanPage => 'Less than a page by heart';

  @override
  String get hifzNew => 'New for today';

  @override
  String get hifzMemorize => 'Memorize';

  @override
  String get hifzNewDone => 'Today’s new portion is done';

  @override
  String get hifzOneMore => 'Take another';

  @override
  String get hifzReview => 'Review for today';

  @override
  String get hifzNoReview => 'Nothing to review today';

  @override
  String hifzWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more wait for the coming days',
      one: '$n more waits for the coming days',
    );
    return '$_temp0';
  }

  @override
  String hifzToReview(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n to review',
      one: '$n to review',
    );
    return '$_temp0';
  }

  @override
  String get hifzTodayDone => 'Done for today';

  @override
  String get hifzGoalDone => 'You know all of it by heart. The reviews go on.';

  @override
  String get hifzChange => 'Change the plan';

  @override
  String get hifzSave => 'Save the plan';

  @override
  String get hifzStop => 'Stop the plan';

  @override
  String get hifzStopQuestion =>
      'Stop the plan? What you know by heart stays in your review.';

  @override
  String get hifzRead => 'Read';

  @override
  String get hifzFirstWords => 'First words';

  @override
  String get hifzHidden => 'Hidden';

  @override
  String get hifzTouchToShow => 'Recite, then touch an ayah to check it';

  @override
  String hifzAyahHidden(int n) {
    return 'Ayah $n, hidden. Touch to show.';
  }

  @override
  String hifzRepeatTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Play $n times',
      one: 'Play $n time',
    );
    return '$_temp0';
  }

  @override
  String get hifzRepeatOn => 'Repeat until stopped';

  @override
  String get hifzLearned => 'I know it by heart';

  @override
  String get hifzWell => 'I knew it well';

  @override
  String get hifzAgain => 'I need it again soon';

  @override
  String hifzNext(String date) {
    return 'Next review: $date';
  }

  @override
  String get hifzTeacher =>
      'Recite to a teacher when you can. The app can’t hear mistakes.';

  @override
  String get hifzJuzMap => 'What you know, juz by juz';

  @override
  String get khatmaPlan => 'Plan a khatma';

  @override
  String get khatmaPlanHint => 'Finish the Quran in 3 to 240 days';

  @override
  String khatmaPagesADay(String date, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'About $pages pages a day',
      one: 'About 1 page a day',
    );
    return '$_temp0, finishing on $date';
  }

  @override
  String get khatmaStartsOver =>
      'Starts again from Al-Fatiha. Your saved ayat stay.';

  @override
  String get khatmaWithRamadan => 'Finish with Ramadan';

  @override
  String get oneDayLess => 'One day less';

  @override
  String get oneDayMore => 'One day more';

  @override
  String get ramadan => 'Ramadan';

  @override
  String get ramadanTimetable => 'Ramadan timetable';

  @override
  String ramadanInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ramadan is expected in $n days',
      one: 'Ramadan is expected tomorrow',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int n) {
    return 'Day $n of Ramadan';
  }

  @override
  String get suhoorEnds => 'Suhoor ends';

  @override
  String get iftar => 'Iftar';

  @override
  String get imsak => 'Imsak';

  @override
  String get showImsakTitle => 'Show imsak';

  @override
  String get showImsakHint =>
      '10 minutes before Fajr, as a margin. The fast itself begins at Fajr.';

  @override
  String ramadanBegins(String date) {
    return 'First day: $date';
  }

  @override
  String get ramadanMoonHint =>
      'Calculated in advance. If your country announces another day, move it here. The Hijri date changes everywhere in the app.';

  @override
  String get oneDayEarlier => 'One day earlier';

  @override
  String get oneDayLater => 'One day later';

  @override
  String get ramadanLastDay =>
      'The 30th is fasted only if the new moon is not seen on the 29th.';

  @override
  String get ramadanKhatma => 'Read a juz a day';

  @override
  String get ramadanKhatmaHint => 'Tap a juz in the timetable to read it.';

  @override
  String get dayColumn => 'Day';

  @override
  String khatmaDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get khatmaTodayDone => 'Today\'s reading is done';

  @override
  String get ramadanPlanTab => 'Plan';

  @override
  String get ramadanTimesTab => 'Timetable';

  @override
  String get ramadanPrepare => 'Prepare for Ramadan';

  @override
  String ramadanPlanDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get ramadanPlanPrivate =>
      'These marks are for you alone. A blank is not counted as missed.';

  @override
  String get ramadanEachDay => 'A little each day';

  @override
  String get ramadanEachDayNote =>
      'The deeds Allah loves most are the most constant, even if they are few.';

  @override
  String get ramadanBefore => 'Before the month';

  @override
  String get ramadanPlanAdd => 'Add your own';

  @override
  String get ramadanPlanAddHint => 'For example: call my parents';

  @override
  String get ramadanPlanRemove => 'Remove this line from every day?';

  @override
  String nightBegins(int n) {
    return 'This evening begins night $n';
  }

  @override
  String get taskFast => 'Fast';

  @override
  String get taskFastNote =>
      'If you are ill or travelling, make it up on other days.';

  @override
  String get taskPrayers => 'The five prayers on time';

  @override
  String taskPrayersMarked(int n) {
    return '$n of 5 marked as prayed';
  }

  @override
  String get taskQuran => 'Quran reading';

  @override
  String get taskAdhkar => 'Morning and evening adhkar';

  @override
  String get taskVoluntary => 'A voluntary fast today';

  @override
  String get taskVoluntaryNote =>
      'Do not fast the last day or two before Ramadan, unless it is a day you usually fast.';

  @override
  String get taskIftarDua => 'Dua at iftar';

  @override
  String get taskNight => 'Taraweeh or night prayer';

  @override
  String get taskNightNote =>
      'Whoever prays in Ramadan with faith, hoping for reward, has his past sins forgiven.';

  @override
  String get taskCharity => 'Give something';

  @override
  String get taskCharityNote =>
      'The Prophet ﷺ was the most generous of people, and most of all in Ramadan.';

  @override
  String get taskQadr => 'Seek Laylat al-Qadr';

  @override
  String get taskQadrNote =>
      'Seek it in the odd nights of the last ten, and say:';

  @override
  String get taskQadrDua =>
      'O Allah, You are Pardoning and love to pardon, so pardon me.';

  @override
  String get taskZakat => 'Zakat al-Fitr';

  @override
  String get taskZakatNote =>
      'Due before people go out to the Eid prayer, for young and old.';

  @override
  String get prepMakeUp => 'Make up fasts from last Ramadan';

  @override
  String get prepMakeUpNote =>
      'Aisha, may Allah be pleased with her, made hers up in Sha\'ban.';

  @override
  String get prepTimes => 'Check the times for your city';

  @override
  String get prepDoctor => 'Ask your doctor about medicine and fasting';

  @override
  String get prepDuas => 'Write down the duas you want to make';

  @override
  String get prepCharity => 'Set aside for charity and iftar meals';

  @override
  String get prepCharityNote =>
      'Whoever gives a fasting person food to break the fast has a reward like his.';

  @override
  String get ayahImageAction => 'Image or wallpaper';

  @override
  String get cardSquare => 'Square';

  @override
  String get cardStory => 'Story';

  @override
  String get cardLock => 'Lock screen';

  @override
  String get cardBackground => 'Background';

  @override
  String get cardTextSize => 'Text size';

  @override
  String get cardMeaning => 'Show the meaning';

  @override
  String get cardMeaningNoRoom =>
      'There is no room for the meaning on a lock screen.';

  @override
  String get cardTooLong => 'This ayah is too long for a lock screen.';

  @override
  String get lockSet => 'Set as lock screen';

  @override
  String get lockAsk => 'Replace the picture on your lock screen now?';

  @override
  String get lockDone => 'Your lock screen has changed.';

  @override
  String get lockFailed =>
      'This phone did not allow it. Share or save the picture, then choose it in the phone\'s wallpaper settings.';

  @override
  String get lockByHand =>
      'Save the picture, then choose it in your phone\'s wallpaper settings.';

  @override
  String get bgCloth => 'Black cloth';

  @override
  String get bgMarble => 'White marble';

  @override
  String get bgKaaba => 'The Kaaba';

  @override
  String get bgStars => 'Night sky';

  @override
  String get bgLanterns => 'Lanterns';

  @override
  String get bgDunes => 'Dunes';

  @override
  String get bgMist => 'Misty hills';

  @override
  String get bgSea => 'Sea';

  @override
  String get greetingCards => 'Greeting cards';

  @override
  String get greetingCardsHint => 'For Ramadan, Eid, Hajj and Umrah';

  @override
  String get greetingMessage => 'Message';

  @override
  String get greetingFrom => 'Your name (optional)';

  @override
  String get greetingOther => 'Another message';

  @override
  String get greetingFriday => 'Friday';

  @override
  String get greetingThanks => 'Thank you';

  @override
  String get greetRamadan1 =>
      'May Allah bring us to Ramadan in good health, and accept our fasting and our prayers.';

  @override
  String get greetRamadan2 => 'A blessed Ramadan to you and your family.';

  @override
  String get greetEid => 'May Allah accept from us and from you.';

  @override
  String get greetEidFitr2 =>
      'A happy Eid to you and your family. May your joy last.';

  @override
  String get greetEidAdha2 =>
      'May Allah accept your sacrifice and your good deeds.';

  @override
  String get greetHajj1 =>
      'May Allah accept your Hajj, forgive you and bring you home safely.';

  @override
  String get greetHajj2 => 'Remember us in your duas on the day of Arafah.';

  @override
  String get greetUmrah1 =>
      'May Allah accept your Umrah and bring you back to His House again.';

  @override
  String get greetUmrah2 => 'Remember us in your duas at the Kaaba.';

  @override
  String get greetFriday1 => 'Send many blessings on the Prophet ﷺ today.';

  @override
  String get greetFriday2 =>
      'Today has an hour when duas are answered. Remember us in yours.';

  @override
  String get greetThanks1 => 'May Allah reward you with good.';

  @override
  String get greetThanks2 =>
      'Thank you for your kindness. May Allah bless you and your family.';

  @override
  String get azanAlertsTitle => 'Azan & Prayer Alerts';

  @override
  String get azanAlertsSubtitle =>
      '100% offline Azan alarms & pre-prayer reminders calculated on-device.';

  @override
  String get azanMasterToggle => 'Enable Azan at Prayer Times';

  @override
  String get azanPrayersLabel => 'Prayers';

  @override
  String get prePrayerReminder => 'Remind Before Next Prayer';

  @override
  String get prePrayerOff => 'Off';

  @override
  String prePrayerMins(int minutes) {
    return '$minutes min';
  }

  @override
  String get muadhinVoiceLabel => 'Azan Voice (Muadhin)';

  @override
  String get muadhinMakkah => 'Makkah · Sheikh Ali Mulla';

  @override
  String get muadhinMadinah => 'Madinah · Sheikh Essam Bukhari';

  @override
  String get muadhinAlafasy => 'Sheikh Mishary Alafasy';

  @override
  String get muadhinAbdulBasit => 'Sheikh Abdul Basit';

  @override
  String get muadhinRifat => 'Sheikh Muhammad Rifat';

  @override
  String get previewAzan => 'Preview';

  @override
  String get stopAzan => 'Stop';

  @override
  String get testAzanBtn => 'Test Azan';

  @override
  String get azanTestStarted =>
      'Playing Azan test… tap Stop in the notification to silence.';

  @override
  String get azanTestStartedIphone =>
      'The azan alert comes in 5 seconds. Lock your phone to try it as it will be.';

  @override
  String get azanIphoneNote =>
      'On iPhone, the alert plays the start of the azan, because Apple limits alert sounds to 30 seconds. Tap the alert to hear the full azan. Open Rafik every few days so that the alerts continue.';

  @override
  String get trackerTitle => 'My prayers';

  @override
  String get trackerHint => 'Touch a prayer once you have prayed it';

  @override
  String get trackerPrivate => 'Kept only on this phone.';

  @override
  String get trackerPrayed => 'Prayed';

  @override
  String get trackerMissed => 'Missed';

  @override
  String get trackerNotYet => 'Not yet time';

  @override
  String get trackerNotRequired => 'Not required';

  @override
  String get trackerNotMarked => 'Not marked';

  @override
  String get trackerDayOff => 'Prayer is not required of me on this day';

  @override
  String get trackerDayOffHint =>
      'For example during menstruation. The rest of the day\'s prayers are not added to make up.';

  @override
  String get trackerPreviousWeek => 'Previous week';

  @override
  String get trackerNextWeek => 'Next week';

  @override
  String get qadaTitle => 'Prayers to make up';

  @override
  String get qadaEmpty =>
      'Nothing now. A prayer you mark as missed is added here.';

  @override
  String get qadaMadeUp => 'Made up one';

  @override
  String get qadaAddPeriod => 'Add a period';

  @override
  String get qadaAddPeriodHint =>
      'How many days? Each day adds one of each of the five prayers. A Hijri year has about 354 days.';

  @override
  String get qadaCorrect => 'Correct the number';

  @override
  String get qadaAdvice =>
      'Scholars differ on making up the prayers of a long period. Ask a scholar about your own case.';

  @override
  String get hijriCalendar => 'Hijri calendar';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarPreviousMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarFast => 'Recommended fast';

  @override
  String get calendarOccasion => 'Occasion';

  @override
  String get calendarComingUp => 'Coming up';

  @override
  String get calendarTomorrow => 'Tomorrow';

  @override
  String calendarInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n days',
      one: 'In $n day',
    );
    return '$_temp0';
  }

  @override
  String get calendarCorrection => 'Correct the Hijri date';

  @override
  String get calendarDayForward => 'Move the date one day on';

  @override
  String get calendarDayBack => 'Move the date one day back';

  @override
  String sourceMuslim(int n) {
    return 'Sahih Muslim $n';
  }

  @override
  String sourceBukhari(int n) {
    return 'Sahih al-Bukhari $n';
  }

  @override
  String sourceTirmidhi(int n) {
    return 'Jami\' at-Tirmidhi $n';
  }

  @override
  String get dayNewYear => 'Hijri new year';

  @override
  String get dayNewYearNote => 'The first day of the Hijri year.';

  @override
  String get dayTasua => 'Tasu\'a';

  @override
  String get dayTasuaNote =>
      'The Prophet ﷺ intended to fast the 9th in the year to come.';

  @override
  String get dayAshura => 'Ashura';

  @override
  String get dayAshuraNote =>
      'Fasting it is hoped to wipe out the sins of the year before.';

  @override
  String get dayRamadanNote => 'The month of fasting.';

  @override
  String get dayLastTen => 'Last ten nights of Ramadan';

  @override
  String get dayLastTenNote =>
      'The Night of Qadr is sought in them. The first begins on the evening of the 20th.';

  @override
  String get dayEidFitr => 'Eid al-Fitr';

  @override
  String get dayEidNote => 'Fasting is not allowed on the day of Eid.';

  @override
  String get daySixShawwal => 'Six days of Shawwal';

  @override
  String get daySixShawwalNote =>
      'Whoever fasts Ramadan and follows it with six days of Shawwal is as if they fasted always. They need not be in a row.';

  @override
  String get dayDhulHijjah => 'First ten days of Dhu al-Hijjah';

  @override
  String get dayDhulHijjahNote =>
      'Good deeds in them are better than on any other days.';

  @override
  String get dayTarwiyah => 'Day of Tarwiyah';

  @override
  String get dayTarwiyahNote => 'Pilgrims go to Mina.';

  @override
  String get dayArafah => 'Day of Arafah';

  @override
  String get dayArafahNote =>
      'Fasting it is hoped to wipe out the sins of the year before and the year after. The Prophet ﷺ did not fast it while standing at Arafah.';

  @override
  String get dayEidAdha => 'Eid al-Adha';

  @override
  String get dayTashriq => 'Days of Tashriq';

  @override
  String get dayTashriqNote =>
      'Days of eating and drinking. Only a pilgrim who has no sacrificial animal may fast them.';

  @override
  String get fastWeekly => 'Mondays and Thursdays';

  @override
  String get fastWeeklyNote =>
      'The Prophet ﷺ used to seek out fasting on Mondays and Thursdays.';

  @override
  String get fastWhite => 'White days';

  @override
  String get fastWhiteNote => 'The 13th, 14th and 15th of the Hijri month.';

  @override
  String get fastSpecial => 'Arafah, Ashura and Shawwal';

  @override
  String get fastSpecialNote =>
      'Before Arafah, Tasu\'a and Ashura, and on the evening of Eid al-Fitr for the six days.';

  @override
  String get fastReminders => 'Fasting reminders';

  @override
  String get fastRemindersHint =>
      'On the evening before, so you can intend the fast and plan suhoor.';

  @override
  String get fastRemindersPhone => 'Reminders arrive in the Android app.';

  @override
  String get fastReminderTime => 'Reminder time';

  @override
  String get khatmaDailyReminder => 'Daily Khatma Reminder';

  @override
  String get khatmaReminderHint =>
      'Reminds you of today\'s Quran target if not completed yet.';

  @override
  String khatmaRemainingJuz(Object juz) {
    return '$juz Juz';
  }

  @override
  String get shareAppBtn => 'Share Rafik with Others';

  @override
  String get shareAppSubtitle =>
      'Share this free, ad-free offline companion with family & friends.';

  @override
  String shareAppMessage(int count) {
    return 'Try Rafik: Daily, Umrah & Hajj (100% free & offline) — Holy Quran, Khatma, $count Duas, Prayer Times, Azan & Pilgrim Guide:\nAndroid: https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nWeb: https://umrah-duas-companion.web.app';
  }

  @override
  String get shareAppCopied => 'App invitation & links copied to clipboard ✓';

  @override
  String get sectionAfterPrayerAdhkar => 'After-Prayer Adhkar';

  @override
  String get afterPrayerPill => 'After Prayer';

  @override
  String get afterPrayerSwitched =>
      'After-Prayer Adhkar (Khatimat al-Salah) selected';

  @override
  String get guideNextStop => 'Next Stop';

  @override
  String get guidePrevStop => 'Previous';

  @override
  String get guideDoneNext => 'Done · Next Stop';

  @override
  String get navToday => 'Today';

  @override
  String get navPilgrimage => 'Pilgrimage';

  @override
  String get navPrayer => 'Prayer';

  @override
  String get umrahHajjTitle => 'Umrah & Hajj';

  @override
  String get prayerQiblaTitle => 'Prayer & Qibla';

  @override
  String get hajjLabel => 'Hajj';

  @override
  String stepsDone(Object done, Object total) {
    return '$done of $total done';
  }

  @override
  String inHoursMinutes(Object h, Object m) {
    return 'in $h h $m min';
  }

  @override
  String inMinutes(Object m) {
    return 'in $m min';
  }

  @override
  String get forRightNow => 'For right now';

  @override
  String adhkarCount(Object n) {
    return '$n adhkar';
  }

  @override
  String get startAdhkar => 'Start';

  @override
  String get guidePromoTitle => 'Umrah and Hajj, step by step';

  @override
  String get guidePromoBody => 'Each stop with its dua, offline';

  @override
  String get yourNextStep => 'Your next step';

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String tasbihToday(Object n) {
    return 'Today: $n';
  }

  @override
  String get tasbihTap => 'Tap anywhere here to count';

  @override
  String get tasbihTarget => 'Round of';

  @override
  String get tasbihNoTarget => 'No limit';

  @override
  String tasbihRounds(Object n) {
    return 'Rounds: $n';
  }

  @override
  String get tasbihResetQuestion =>
      'Set this phrase\'s count for today back to zero?';

  @override
  String qiblaBearingShort(Object degrees, Object direction) {
    return '$degrees° $direction';
  }

  @override
  String get adjustTimes => 'Adjust times';

  @override
  String get adjustTimesHint =>
      'Match your mosque\'s timetable by moving a prayer a few minutes earlier or later. The azan, reminders and widget follow these times. Kept for the city you are in.';

  @override
  String get minutesEarlier => '1 minute earlier';

  @override
  String get minutesLater => '1 minute later';

  @override
  String minutesSigned(Object n) {
    return '$n min';
  }

  @override
  String get adjustReset => 'Set all to zero';

  @override
  String get setLocation => 'Set your location';

  @override
  String get setLocationHint => 'These are the times for Makkah.';

  @override
  String get sebhaCustomize => 'Sebha style';

  @override
  String get sebhaShape => 'Bead shape';

  @override
  String get sebhaColor => 'Color';

  @override
  String get sebhaRound => 'Round';

  @override
  String get sebhaOval => 'Oval';

  @override
  String get sebhaFaceted => 'Faceted';

  @override
  String get sebhaWood => 'Olive wood';

  @override
  String get sebhaAmber => 'Amber';

  @override
  String get sebhaCarnelian => 'Carnelian';

  @override
  String get sebhaEmerald => 'Emerald';

  @override
  String get sebhaOnyx => 'Onyx';

  @override
  String get sebhaPearl => 'Pearl';

  @override
  String get findDoor => 'Nearest door';

  @override
  String get placesToVisit => 'Places to visit';

  @override
  String get cityMakkah => 'Makkah';

  @override
  String get cityMadinah => 'Madinah';

  @override
  String get haramName => 'Masjid al-Haram';

  @override
  String get nabawiName => 'The Prophet\'s Mosque';

  @override
  String gateNumber(Object number) {
    return 'Gate $number';
  }

  @override
  String get womenEntrance => 'Women\'s entrance';

  @override
  String get allDoors => 'All doors';

  @override
  String get otherDoorsNearby => 'Also near you';

  @override
  String get rawdahTitle => 'Al-Rawdah';

  @override
  String get rawdahHint =>
      'Entry needs a Nusuk permit. Men and women have separate times and entrances.';

  @override
  String get farFromMosque => 'You are not near this mosque yet.';

  @override
  String get noDoorData =>
      'Door positions for this mosque are not in the app yet.';

  @override
  String get weakGpsHint => 'GPS is weak here. Check the number on the door.';

  @override
  String get doorsHint =>
      'Works without internet. Your location stays on this phone.';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get mapLinkCopied => 'Map link copied';

  @override
  String get placesHint => 'Check access and visiting times before you go.';

  @override
  String get todayDoorDetail => 'Gates and Rawdah';

  @override
  String get todayPlacesDetail => 'Makkah and Madinah';

  @override
  String get mapDataCredit =>
      'Map data © OpenStreetMap contributors, Overture Maps Foundation';

  @override
  String get walkingDirections => 'Walking directions in Maps';

  @override
  String get courtyardGate => 'Courtyard gate';

  @override
  String get lostCard => 'I\'m lost';

  @override
  String get lostCardHint => 'Arabic card with your hotel and contacts';

  @override
  String get lostCardMeaning => 'It says: I have lost my way. Please help me.';

  @override
  String get lostCardEmpty =>
      'Add your hotel and a contact, so a helper knows where to take you and whom to call.';

  @override
  String get lostCardFill => 'Fill in the card';

  @override
  String get lostCardEdit => 'Edit the card';

  @override
  String get lostCardEditHint =>
      'The people who help you will read this. If you can, copy the hotel\'s name and address in Arabic from its own card. Leave out your room number.';

  @override
  String get lostCardHotel => 'Hotel name';

  @override
  String get lostCardAddress => 'Hotel address or nearest landmark';

  @override
  String get lostCardHotelPhone => 'Hotel phone';

  @override
  String get lostCardGroup => 'Group or campaign name';

  @override
  String get lostCardName => 'Your name';

  @override
  String get lostCardMapHint =>
      'To add a map button to the card, save your hotel in Way back while you are at its entrance.';

  @override
  String get lostCardShow => 'Show the card';

  @override
  String get backupTitle => 'Backup file';

  @override
  String get backupHint =>
      'Moving to a new phone? Save your contacts, hotel, khatma, saved duas and settings to a file, then restore it there. The file can be read by anyone who has it, so keep it private.';

  @override
  String get backupSave => 'Save backup';

  @override
  String get backupRestore => 'Restore';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupSaveFailed =>
      'The backup was not saved. Choose another folder and try again.';

  @override
  String backupRestoreQuestion(String date) {
    return 'Restore the backup from $date? It replaces your contacts, progress and settings on this phone.';
  }

  @override
  String get backupRestored => 'Backup restored';

  @override
  String get backupNotValid =>
      'This file is not a Rafik backup, or it is damaged. Nothing was changed.';

  @override
  String get backupTooNew =>
      'This backup is from a newer version of Rafik. Update the app, then restore it.';

  @override
  String get backupRestoreFailed =>
      'The backup could not be restored. Your data is as it was.';

  @override
  String get guidanceTitle => 'Rules and guidance';

  @override
  String get guidanceDraft => 'Draft, not yet checked by a scholar';

  @override
  String get guidanceDraftBody =>
      'Do not rely on this. The published app hides it until a qualified reviewer approves it.';

  @override
  String get guidanceAvoid => 'Avoid';

  @override
  String get guidanceDiffer => 'Scholars differ';

  @override
  String get guidanceMistake => 'Mistake';

  @override
  String get guidanceInstead => 'Instead';

  @override
  String get guidanceSources => 'Sources';

  @override
  String get guidanceAskScholar =>
      'This is general guidance. For your own case, ask a scholar or your group\'s guide.';

  @override
  String get guidanceLinkCopied => 'Link copied';

  @override
  String get hajjTypeQuestion => 'Which Hajj are you doing?';

  @override
  String get hajjTypeCompare => 'Compare the three kinds';

  @override
  String get drawingReplay => 'Touch the drawing to see the walk again';

  @override
  String get sectionSleep => 'Sleep';

  @override
  String get sectionTravel => 'Travel';

  @override
  String get sectionFood => 'Food';

  @override
  String get sectionFasting => 'Suhoor & iftar';

  @override
  String get duaMomentSuhoor => 'Suhoor time';

  @override
  String get duaMomentIftar => 'Breaking the fast';

  @override
  String get duaMomentSleep => 'Before you sleep';

  @override
  String get duaDailyAdhkar => 'Daily adhkar';

  @override
  String get duaTimes => 'Through your day';

  @override
  String get duaGroupWorship => 'Umrah, Quran and Sunnah';

  @override
  String get duaGroupPeople => 'Pray for others';

  @override
  String duaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n duas',
      one: '1 dua',
    );
    return '$_temp0';
  }

  @override
  String get duaContinue => 'Continue where you stopped';

  @override
  String get duaAllSections => 'All duas';

  @override
  String get duaList => 'List';

  @override
  String get duaAbout => 'About this dua';

  @override
  String get duaAboutSource => 'Source';

  @override
  String get duaWasiyyaHint => 'Duas that family and friends asked you to make';

  @override
  String get duaRamadanLink => 'Duas for suhoor and iftar';

  @override
  String get sourceAdapted => 'Adapted';

  @override
  String get sourceWeak => 'weak chain';

  @override
  String get tafsir => 'Tafsir';

  @override
  String get tafsirRead => 'Read the explanation of this ayah';

  @override
  String get tafsirChoose => 'Choose a tafsir';

  @override
  String tafsirOtherLanguage(Object language) {
    return 'There is no tafsir in your language yet that apps may publish. This one is in another language: $language. You can choose a different one.';
  }

  @override
  String tafsirSharedText(Object ayah) {
    return 'This tafsir has no separate text for this ayah. Shown here is its text for $ayah.';
  }

  @override
  String get tafsirMissing => 'The tafsir could not be opened.';

  @override
  String get wordMeanings => 'Word meanings';

  @override
  String get previousAyah => 'Previous ayah';

  @override
  String get nextAyah => 'Next ayah';

  @override
  String sourceVersion(Object site, Object version) {
    return '$site, version $version';
  }

  @override
  String get namesTitle => 'The 99 Names of Allah';

  @override
  String get namesHint => 'What they mean and where they are in the Quran';

  @override
  String get namesListNote =>
      'This list is the one in Jami at-Tirmidhi (3507). Hadith scholars hold that a narrator gathered it, so other lists differ.';

  @override
  String get hadithTitle => 'Hadith library';

  @override
  String get hadithHint => 'Hadiths by topic, with explanations';

  @override
  String get hadithSaved => 'Saved hadiths';

  @override
  String get hadithSave => 'Save hadith';

  @override
  String get hadithUnsave => 'Remove from saved';

  @override
  String get hadithExplanation => 'Explanation';

  @override
  String get hadithLessons => 'Lessons from the hadith';

  @override
  String get hadithOtherLanguage =>
      'This hadith has no translation in your language yet, so it is shown in Arabic.';

  @override
  String get hadithMissing => 'The hadiths could not be opened.';

  @override
  String get nameInAyah => 'In the Quran';

  @override
  String get nameSenseInAyah => 'Its meaning in the Quran';

  @override
  String get nameInHadith => 'In a hadith';

  @override
  String get nameOnlyInList =>
      'We found no ayah for this name; it comes from the list.';

  @override
  String get openAyah => 'Open the ayah';

  @override
  String get learnTitle => 'Read and learn';

  @override
  String get searchApp => 'Search the whole app';

  @override
  String get searchAppHint => 'An ayah, dua, hadith, rite or tool';

  @override
  String get searchInApp => 'In the app';

  @override
  String get searchAyat => 'Ayat';

  @override
  String get searchMeaning => 'Meaning of the Quran';

  @override
  String get searchGuide => 'Rites and guidance';

  @override
  String searchShowAll(Object n) {
    return 'Show all ($n)';
  }

  @override
  String searchNothing(Object query) {
    return 'Nothing found for “$query”';
  }

  @override
  String get searchNothingHint => 'Try a shorter word, or another one.';

  @override
  String get reciterSearch => 'Search by name';

  @override
  String get reciterAll => 'All';

  @override
  String get reciterMurattal => 'Murattal';

  @override
  String get reciterMujawwad => 'Mujawwad';

  @override
  String get reciterTeaching => 'Teaching';

  @override
  String get reciterYours => 'Your reciter';

  @override
  String get reciterFavourite => 'Add to favorites';

  @override
  String get reciterUnfavourite => 'Remove from favorites';

  @override
  String get reciterNoFavourites =>
      'No favorites yet. Touch the star beside a reciter.';

  @override
  String get reciterNotFound => 'No reciter found.';

  @override
  String get reciterNothingSaved => 'Nothing saved yet.';

  @override
  String reciterPlay(String name) {
    return 'Play $name';
  }
}
