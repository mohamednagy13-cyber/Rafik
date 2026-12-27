// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get small => 'ছোট';

  @override
  String get middle => 'মধ্যম';

  @override
  String get aqabah => 'আকাবা';

  @override
  String get confirmReset => 'রিসেট নিশ্চিত করুন';

  @override
  String resetTheCurrentCounterOf(Object activeLapCount) {
    return 'বর্তমান গণনা ($activeLapCount / 7) রিসেট করবেন?';
  }

  @override
  String get cancel => 'বাতিল';

  @override
  String get reset => 'রিসেট';

  @override
  String allahuAkbarPebbleOf7(Object before) {
    return 'আল্লাহু আকবার — কঙ্কর $before / 7';
  }

  @override
  String countedLapOf7(Object before) {
    return 'চক্কর $before / 7 গণনা হয়েছে';
  }

  @override
  String get undo => 'ফিরিয়ে নিন';

  @override
  String get tawaf => 'তাওয়াফ';

  @override
  String get saI => 'সাঈ';

  @override
  String get jamarat => 'জামারাত';

  @override
  String get completed => 'সম্পন্ন ✓';

  @override
  String get allahuAkbarTap => 'আল্লাহু আকবার · চাপুন';

  @override
  String get tapAfterEachLap => 'প্রতি চক্করের পর চাপুন';

  @override
  String get undo2 => 'ফিরিয়ে নিন';

  @override
  String get favorites => 'প্রিয়';

  @override
  String get translation => 'অনুবাদ';

  @override
  String get nightMode => 'রাতের মোড';

  @override
  String get duas => 'দোয়া';

  @override
  String get umrah => 'উমরাহ';

  @override
  String get counter => 'গণনা';

  @override
  String get qibla => 'কিবলা';

  @override
  String chooseDuaSection(int count) {
    return 'দোয়ার বিভাগ বাছুন ($count)';
  }

  @override
  String get search => 'খুঁজুন';

  @override
  String saved(Object favoritesCount) {
    return 'সংরক্ষিত ($favoritesCount)';
  }

  @override
  String get wasiyya => 'অসিয়ত';

  @override
  String get prayerTimesQiblaUpdatedOffline =>
      'আপনার GPS থেকে নামাজের সময় ও কিবলা অফলাইনে হালনাগাদ হয়েছে ✓';

  @override
  String get locationServiceGpsIsOff =>
      'লোকেশন সেবা (GPS) বন্ধ। চালু করুন অথবা তালিকা থেকে শহর বাছুন।';

  @override
  String get locationPermissionDeclinedYouCan =>
      'লোকেশনের অনুমতি দেওয়া হয়নি। আপনি নিজে যেকোনো শহর বাছতে পারেন।';

  @override
  String get locationPermissionIsBlockedIn =>
      'ডিভাইস সেটিংসে লোকেশনের অনুমতি বন্ধ। শহর বাছুন অথবা সেটিংসে অনুমতি দিন।';

  @override
  String get gpsTimedOutIndoorsTry =>
      'ঘরের ভেতরে GPS সাড়া দেয়নি। জানালার কাছে চেষ্টা করুন অথবা তালিকা থেকে শহর বাছুন।';

  @override
  String get couldNotReadGpsRight =>
      'এখন GPS পড়া যাচ্ছে না। লোকেশন চালু আছে কি না দেখুন অথবা শহর বাছুন।';

  @override
  String get n100Offline => '100% অফলাইন';

  @override
  String get locating => 'অবস্থান খোঁজা হচ্ছে...';

  @override
  String get useMyGps => 'আমার GPS ব্যবহার করুন';

  @override
  String get cityMethod => 'শহর ও পদ্ধতি';

  @override
  String get privacyFirstCoordinatesStayStrictly =>
      'গোপনীয়তা আগে: আপনার অবস্থান শুধু আপনার ডিভাইসেই থাকে, কোনো সার্ভারে পাঠানো হয় না।';

  @override
  String get nextPrayer => 'পরবর্তী নামাজ';

  @override
  String get inLabel => 'বাকি';

  @override
  String get qiblaCompass => 'কিবলা কম্পাস';

  @override
  String get nearTheKaaba => 'কাবার কাছে';

  @override
  String get youAreInMakkahMay =>
      'আপনি মক্কায় আছেন — আল্লাহ আপনার উমরাহ কবুল করুন';

  @override
  String get alignedWithTheQibla => 'আপনি কিবলামুখী ✓';

  @override
  String turnRight(Object deltaToQibla) {
    return 'ডানে $deltaToQibla° ঘুরুন';
  }

  @override
  String turnLeft(Object deltaToQibla) {
    return 'বামে $deltaToQibla° ঘুরুন';
  }

  @override
  String distanceToKaabaKmMove(Object distanceToKaabaKm) {
    return 'কাবার দূরত্ব: $distanceToKaabaKm কিমি · ঠিক করতে ফোনটি ∞ আকারে ঘোরান';
  }

  @override
  String get orientNorth => 'উত্তরমুখী হোন:';

  @override
  String get liveCompassRotatesAutomaticallyOn =>
      'ম্যাগনেটোমিটারযুক্ত ফোনে কম্পাস নিজেই ঘোরে।';

  @override
  String get todaySPrayerTimes => 'আজকের নামাজের সময়';

  @override
  String get next => 'পরবর্তী';

  @override
  String get midnight => 'মধ্যরাত';

  @override
  String get last3rdTahajjud => 'শেষ তৃতীয়াংশ (তাহাজ্জুদ)';

  @override
  String get openMorningAdhkar => 'সকালের যিকির খুলুন';

  @override
  String get openEveningAdhkar => 'সন্ধ্যার যিকির খুলুন';

  @override
  String get authenticPropheticRemembranceForThis =>
      'দিনের এই সময়ের জন্য সহীহ নববী যিকির';

  @override
  String get cityPrayerCalculation => 'শহর ও নামাজের হিসাব';

  @override
  String get calculationMethod => 'হিসাবের পদ্ধতি';

  @override
  String get asrJuristic => 'আসরের মাযহাব:';

  @override
  String get searchCityMakkahCairoJakarta =>
      'শহর খুঁজুন (মক্কা, কায়রো, জাকার্তা...)';

  @override
  String stepOf(Object stepNumber, Object totalSteps) {
    return 'ধাপ $stepNumber / $totalSteps';
  }

  @override
  String get counter7 => 'গণনা (7)';

  @override
  String get done => 'হয়েছে ✓';

  @override
  String get mark => 'চিহ্ন দিন';

  @override
  String dua(Object i) {
    return 'দোয়া $i';
  }

  @override
  String get stopAudio => 'অডিও থামান';

  @override
  String get listenToDua => 'দোয়া শুনুন';

  @override
  String get jamarat2 => 'জামারাত';

  @override
  String get counter2 => 'গণনা';

  @override
  String get addPrayerRequest => 'দোয়ার অনুরোধ যোগ করুন';

  @override
  String get personName => 'ব্যক্তির নাম';

  @override
  String get prayerRequest => 'দোয়ার অনুরোধ';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get goodnessInThisWorldHereafter => 'দুনিয়া ও আখেরাতের কল্যাণ';

  @override
  String get personalDuaListWasiyya => 'ব্যক্তিগত দোয়ার তালিকা (অসিয়ত)';

  @override
  String get saveNamesRequestsToPray =>
      'কাবায় দোয়া করার জন্য নাম ও অনুরোধ লিখে রাখুন — 100% অফলাইন';

  @override
  String get addPrayerRequest2 => 'দোয়ার অনুরোধ যোগ করুন';

  @override
  String get uncheckAll => 'সব চিহ্ন তুলে দিন';

  @override
  String all(Object all) {
    return 'সব ($all)';
  }

  @override
  String pending(Object pendingCount) {
    return 'বাকি ($pendingCount)';
  }

  @override
  String prayed(Object doneCount) {
    return 'দোয়া হয়েছে ($doneCount)';
  }

  @override
  String get addYourParentsFamilyAnd =>
      'বাবা-মা, পরিবার ও প্রিয়জনদের যোগ করুন, যেন কাবায় তাঁদের জন্য দোয়া করতে না ভোলেন।';

  @override
  String get noItemsInThisFilter => 'এই ফিল্টারে কিছু নেই';

  @override
  String get delete => 'মুছুন';

  @override
  String index(Object sectionTitle, Object list) {
    return '$sectionTitle সূচি ($list)';
  }

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get saved2 => '★ সংরক্ষিত';

  @override
  String get save2 => '★ সংরক্ষণ';

  @override
  String get share => 'শেয়ার';

  @override
  String positionOfTotal(Object index, Object total) {
    return '$index / $total';
  }

  @override
  String get listen => 'শুনুন';

  @override
  String stop(Object currentRep, Object totalReps) {
    return 'থামান ($currentRep/$totalReps)';
  }

  @override
  String get stop2 => 'থামান';

  @override
  String get nextDua => 'পরের দোয়া';

  @override
  String get confirmLapReset => 'চক্কর রিসেট নিশ্চিত করুন';

  @override
  String resetCounterCurrentlyOf7(Object modeName, Object count) {
    return '$modeName গণনা (এখন $count / 7) রিসেট করবেন?';
  }

  @override
  String get lap => '+ চক্কর';

  @override
  String get duaTranslationTransliteration => 'দোয়ার অনুবাদ ও উচ্চারণ';

  @override
  String get translit => 'উচ্চারণ';

  @override
  String quranTranslationSource(String source) {
    return 'কুরআনের অনুবাদ: $source';
  }

  @override
  String get autoSystem => 'সিস্টেম অনুযায়ী';

  @override
  String get adhkarRemindersAndroidWidget =>
      'যিকিরের রিমাইন্ডার ও Android উইজেট';

  @override
  String get n100OfflineOnDeviceReminders =>
      'ডিভাইসেই 100% অফলাইন রিমাইন্ডার। উইজেট যোগ করতে: হোম স্ক্রিনে চেপে ধরুন → উইজেট → Rafik।';

  @override
  String get scheduledOfflineRemindersTheHome =>
      'নির্ধারিত অফলাইন রিমাইন্ডার ও হোম স্ক্রিন উইজেট ইনস্টল করা Android অ্যাপে কাজ করে।';

  @override
  String get morningAdhkar => 'সকালের যিকির';

  @override
  String get eveningAdhkar => 'সন্ধ্যার যিকির';

  @override
  String get fridayAlKahfSalawat10 => 'শুক্রবার (আল-কাহফ ও দরূদ · সকাল 10টা)';

  @override
  String get homeScreenWidgetUpdatedWith =>
      'হোম স্ক্রিন উইজেট বর্তমান দোয়া দিয়ে হালনাগাদ হয়েছে ✓';

  @override
  String get addTheWidgetFromYour =>
      'আগে Android হোম স্ক্রিন থেকে উইজেটটি যোগ করুন';

  @override
  String get syncWidget => 'উইজেট সিঙ্ক করুন';

  @override
  String get testReminderNotificationSent =>
      'পরীক্ষামূলক বিজ্ঞপ্তি পাঠানো হয়েছে ✓';

  @override
  String get testAlert => 'বিজ্ঞপ্তি পরীক্ষা';

  @override
  String get couldNotSaveImage => 'ছবি সংরক্ষণ করা যায়নি';

  @override
  String get formattedDuaCopiedForSharing => 'শেয়ারের জন্য দোয়া কপি হয়েছে';

  @override
  String get shareDuaCard => 'দোয়ার কার্ড শেয়ার করুন';

  @override
  String get saveImagePng => 'PNG ছবি সংরক্ষণ করুন';

  @override
  String get copyText => 'লেখা কপি করুন';

  @override
  String get noMatchingDuasFound => 'মিল আছে এমন দোয়া পাওয়া যায়নি';

  @override
  String get searchResults => 'খোঁজার ফল';

  @override
  String get tryAnotherArabicKeywordSuch =>
      'অন্য আরবি শব্দ দিয়ে চেষ্টা করুন, যেমন মাগফিরাত, রিযিক বা শিফা।';

  @override
  String get clearTheSearchBoxTo => 'কার্ডে ফিরতে খোঁজার ঘরটি খালি করুন।';

  @override
  String get noFavoritesYet => 'এখনো কোনো প্রিয় নেই';

  @override
  String get tapTheStarButtonOn =>
      'দ্রুত পেতে যেকোনো দোয়ার কার্ডে তারকা চেপে এখানে রাখুন।';

  @override
  String get tapTheFavoritesButtonAgain => 'ফিরতে প্রিয় বোতামটি আবার চাপুন।';

  @override
  String opened(Object effectiveAdhkarMode) {
    return '$effectiveAdhkarMode খোলা হয়েছে';
  }

  @override
  String showingFavorites(Object favoriteKeys) {
    return 'প্রিয়গুলো দেখানো হচ্ছে ($favoriteKeys)';
  }

  @override
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  ) {
    return 'নীরব পাঠ — আবার পড়ুন ($repNum / $totalReps) • $remainingSec সে';
  }

  @override
  String silentAutoAdvanceNextIn(Object remainingSec) {
    return 'নীরবে নিজে এগোয় — পরেরটি $remainingSec সেকেন্ডে';
  }

  @override
  String finishedMovingToNextCard(Object remainingSec) {
    return 'শেষ — $remainingSec সেকেন্ডে পরের কার্ড';
  }

  @override
  String cachingQuranRecitationsOffline0(Object items) {
    return 'কুরআন তিলাওয়াত অফলাইনে রাখা হচ্ছে (0 / $items)...';
  }

  @override
  String savingOfflineAudio(Object completed, Object total, Object pct) {
    return 'অফলাইন অডিও সংরক্ষণ হচ্ছে: $completed / $total ($pct%)';
  }

  @override
  String get allQuranRecitationsCachedReady =>
      'সব কুরআন তিলাওয়াত সংরক্ষিত! অফলাইনে শোনার জন্য প্রস্তুত।';

  @override
  String get darkGold => 'গাঢ় সোনালি';

  @override
  String get haramEmerald => 'হারাম পান্না';

  @override
  String get pureDaylight => 'উজ্জ্বল দিন';

  @override
  String get warmParchment => 'উষ্ণ পার্চমেন্ট';

  @override
  String get ummAlQuraMakkah => 'উম্মুল কুরা (মক্কা)';

  @override
  String get muslimWorldLeague => 'মুসলিম ওয়ার্ল্ড লীগ';

  @override
  String get egyptianGeneralAuthority => 'মিশরীয় সাধারণ কর্তৃপক্ষ';

  @override
  String get univOfIslamicSciencesKarachi =>
      'ইসলামি বিজ্ঞান বিশ্ববিদ্যালয়, করাচি';

  @override
  String get isnaNorthAmerica => 'ISNA (উত্তর আমেরিকা)';

  @override
  String get kemenagIndonesia => 'KEMENAG (ইন্দোনেশিয়া)';

  @override
  String get diyanetTurkey => 'দিয়ানাত (তুরস্ক)';

  @override
  String get ummAlQura => 'উম্মুল কুরা';

  @override
  String get mwl => 'MWL';

  @override
  String get egypt => 'মিশর';

  @override
  String get karachi => 'করাচি';

  @override
  String get standardShafiIMalikiHanbali =>
      'সাধারণ (শাফেয়ী / মালেকী / হাম্বলী)';

  @override
  String get hanafi => 'হানাফী';

  @override
  String get standard => 'সাধারণ';

  @override
  String get fajr => 'ফজর';

  @override
  String get sunrise => 'সূর্যোদয়';

  @override
  String get dhuhr => 'যোহর';

  @override
  String get asr => 'আসর';

  @override
  String get maghrib => 'মাগরিব';

  @override
  String get isha => 'এশা';

  @override
  String get zikrUmrahDuas => 'Rafik: প্রতিদিন, উমরাহ ও হজ';

  @override
  String searchAllDuas(int count) {
    return '$countটি দোয়ার মধ্যে খুঁজুন...';
  }

  @override
  String get settingsTheme => 'সেটিংস ও থিম';

  @override
  String get language => 'ভাষা';

  @override
  String get appearance => 'চেহারা';

  @override
  String get duaTypographySize => 'দোয়ার অক্ষরের আকার';

  @override
  String get offlineQuranAudio => 'অফলাইন কুরআন অডিও';

  @override
  String get cacheMisharyAlafasyQuranRecitations =>
      '100% অফলাইনে শুনতে মিশারি আল-আফাসির তিলাওয়াত সংরক্ষণ করুন।';

  @override
  String get saveAllQuranAudioOffline => 'সব কুরআন অডিও অফলাইনে রাখুন';

  @override
  String get allQuranAudioSavedOffline => 'সব কুরআন অডিও অফলাইনে সংরক্ষিত';

  @override
  String get previous => 'আগের';

  @override
  String get readySwipeOrTapNext =>
      'প্রস্তুত — একটানা শুনতে সোয়াইপ করুন বা পরবর্তী চাপুন';

  @override
  String get silentModeAutoAdvancesBy =>
      'নীরব মোড — পড়ার সময় অনুযায়ী নিজে এগোয়';

  @override
  String get autoAudioEnabled2 => 'স্বয়ংক্রিয় অডিও চালু';

  @override
  String get playbackStopped => 'বাজানো থেমেছে';

  @override
  String get recitingHolyQuranVerse => 'কুরআনের আয়াত তিলাওয়াত হচ্ছে...';

  @override
  String get recitingSupplication => 'দোয়া পড়া হচ্ছে...';

  @override
  String get finishedRecitingTapNextTo => 'পড়া শেষ — এগোতে পরবর্তী চাপুন';

  @override
  String get morning4Am11Am => 'সকাল (4টা – 11টা)';

  @override
  String get evening4Pm11Pm => 'সন্ধ্যা (বিকাল 4টা – রাত 11টা)';

  @override
  String get umrahRites => 'উমরাহর আমল';

  @override
  String get holyQuran => 'পবিত্র কুরআন';

  @override
  String get sunnahDuas => 'সুন্নাহর দোয়া';

  @override
  String get spouseKids => 'স্বামী-স্ত্রী ও সন্তান';

  @override
  String get kinship => 'আত্মীয়স্বজন';

  @override
  String get friends => 'বন্ধু';

  @override
  String get ummahDeceased => 'উম্মাহ ও মৃতরা';

  @override
  String completed2(Object current, Object target) {
    return 'সম্পন্ন ($current / $target)';
  }

  @override
  String repeatCounterTap(Object current, Object target) {
    return 'পুনরাবৃত্তি: $current / $target (চাপুন)';
  }

  @override
  String get completedAllUmrahRitesMay =>
      'উমরাহর সব আমল সম্পন্ন। আল্লাহ আপনার উমরাহ কবুল করুন!';

  @override
  String get completedAdhkarMayAllahProtect =>
      'যিকির সম্পন্ন। আল্লাহ আপনাকে হেফাজত করুন।';

  @override
  String get completedAllHolyQuranDuas => 'কুরআনের সব দোয়া সম্পন্ন।';

  @override
  String get completedAllPropheticSunnahDuas => 'সুন্নাহর সব দোয়া সম্পন্ন।';

  @override
  String get completedAllDuasInThis => 'এই বিভাগের সব দোয়া সম্পন্ন।';

  @override
  String get sectionMorningAdhkar => 'সকালের যিকির';

  @override
  String get sectionEveningAdhkar => 'সন্ধ্যার যিকির';

  @override
  String get morningAdhkarSwitched => 'সকালের যিকির চালু হয়েছে';

  @override
  String get eveningAdhkarSwitched => 'সন্ধ্যার যিকির চালু হয়েছে';

  @override
  String get loopOn => 'মুখস্থের জন্য এই দোয়াটি বারবার চলছে';

  @override
  String get loopOff => 'এক দোয়ার পুনরাবৃত্তি বন্ধ হয়েছে';

  @override
  String qiblaBearingDistance(Object degrees, Object direction, Object km) {
    return 'কিবলার দিক: $degrees° ($direction) · $km কিমি';
  }

  @override
  String get duaCardDownloaded => 'দোয়ার কার্ড PNG ডাউনলোড হয়েছে';

  @override
  String duaCardSaved(Object filename) {
    return 'দোয়ার কার্ডের ছবি সংরক্ষিত: $filename';
  }

  @override
  String get shareBrand => 'Rafik · প্রতিদিন, উমরাহ ও হজ (অফলাইন)';

  @override
  String get translationOff => 'বন্ধ';

  @override
  String get sourceQuran => 'কুরআন';

  @override
  String get sourceHadith => 'হাদিস';

  @override
  String get sourceAthar => 'সাহাবির বাণী (আসার)';

  @override
  String get sourceGeneral => 'সাধারণ দোয়া';

  @override
  String get tagHealing => 'আরোগ্য';

  @override
  String get tagProvision => 'রিযিক';

  @override
  String get tagChildren => 'নেক সন্তান';

  @override
  String get tagRelief => 'স্বস্তি';

  @override
  String get tagMercy => 'রহমত ও মাগফিরাত';

  @override
  String get tagSuccess => 'সফলতা';

  @override
  String get toolChecklist => 'প্রস্তুতি';

  @override
  String get toolWayBack => 'ফেরার পথ';

  @override
  String get toolEmergency => 'জরুরি';

  @override
  String get checklistTitle => 'প্রস্তুতি ও গোছগাছ';

  @override
  String get checklistResetQuestion => 'সব চিহ্ন তুলে আবার শুরু করবেন?';

  @override
  String get checklistDocuments => 'কাগজপত্র';

  @override
  String get checklistClothing => 'ইহরাম ও পোশাক';

  @override
  String get checklistHealth => 'স্বাস্থ্য';

  @override
  String get checklistPhoneMoney => 'ফোন ও টাকা';

  @override
  String get checklistBeforeTravel => 'সফরের আগে';

  @override
  String get itemPassport => 'পাসপোর্ট (মেয়াদ দেখে নিন)';

  @override
  String get itemVisa => 'ভিসা এবং উমরাহ বা হজের অনুমতিপত্র';

  @override
  String get itemCopies => 'পাসপোর্ট ও ভিসার ফটোকপি';

  @override
  String get itemVaccines => 'টিকার সনদ (বর্তমান নিয়ম দেখে নিন)';

  @override
  String get itemBooking => 'হোটেলের ঠিকানা ও সফরের বুকিং';

  @override
  String get itemIhram => 'ইহরামের কাপড়, বাড়তি এক সেটসহ';

  @override
  String get itemClothes => 'আরামদায়ক ও শালীন পোশাক';

  @override
  String get itemFootwear => 'আগে পরা আরামদায়ক জুতা-স্যান্ডেল';

  @override
  String get itemBeltBag => 'ফোন ও টাকার জন্য কোমরের ব্যাগ';

  @override
  String get itemUnscented => 'সুগন্ধিহীন সাবান ও প্রসাধনী';

  @override
  String get itemMedicines => 'আপনার ওষুধ, প্রেসক্রিপশনসহ';

  @override
  String get itemFirstAid => 'ব্যান্ডেজ ও প্রাথমিক চিকিৎসার জিনিস';

  @override
  String get itemBottle => 'বারবার ভরা যায় এমন পানির বোতল';

  @override
  String get itemSun => 'রোদ থেকে সুরক্ষা, যেমন ছাতা';

  @override
  String get itemSim => 'সৌদি SIM কার্ড বা রোমিং';

  @override
  String get itemCharger => 'চার্জার ও পাওয়ার ব্যাংক';

  @override
  String get itemMoney => 'নগদ টাকা ও ব্যাংক কার্ড';

  @override
  String get itemOfflineAudio => 'অফলাইনের জন্য অডিও রাখুন (সেটিংস)';

  @override
  String get itemRawdah => 'Nusuk অ্যাপে রওজা যিয়ারত বুক করুন';

  @override
  String get itemLearnSteps => 'গাইডে উমরাহর ধাপগুলো পড়ে নিন';

  @override
  String get itemContacts => 'দলনেতাকে জরুরি যোগাযোগে যোগ করুন';

  @override
  String get itemFamily => 'সফরের পরিকল্পনা পরিবারকে জানান';

  @override
  String get openNusuk => 'Nusuk খুলুন';

  @override
  String get emergencyTitle => 'জরুরি নম্বর';

  @override
  String get emergencyInsideSaudi =>
      'আলাদা করে বলা না থাকলে নম্বরগুলো সৌদি আরবের ভেতরে কাজ করে।';

  @override
  String get numberUnified =>
      'একীভূত জরুরি সেবা (মক্কা, মদিনা, রিয়াদ, পূর্বাঞ্চল)';

  @override
  String get numberAmbulance => 'অ্যাম্বুলেন্স (রেড ক্রিসেন্ট)';

  @override
  String get numberCivilDefense => 'সিভিল ডিফেন্স (অগ্নিনির্বাপণ ও উদ্ধার)';

  @override
  String get numberPolice => 'পুলিশ';

  @override
  String get numberHealth => 'স্বাস্থ্য মন্ত্রণালয়ের পরামর্শ লাইন';

  @override
  String get numberPilgrimCare => 'হাজি সেবা কেন্দ্র (হজ ও উমরাহ মন্ত্রণালয়)';

  @override
  String get numberPilgrimCareAbroad => 'হাজি সেবা কেন্দ্র, বিদেশ থেকেও';

  @override
  String get myContacts => 'আমার যোগাযোগ';

  @override
  String get myContactsHint =>
      'দলনেতা, পরিবার বা আপনার দেশের দূতাবাস। শুধু এই ফোনেই থাকে।';

  @override
  String get addContact => 'যোগাযোগ যোগ করুন';

  @override
  String get contactName => 'নাম';

  @override
  String get contactPhone => 'ফোন নম্বর';

  @override
  String contactDeleteQuestion(Object name) {
    return '$name-কে যোগাযোগ থেকে সরাবেন?';
  }

  @override
  String get call => 'কল করুন';

  @override
  String numberCopied(Object number) {
    return 'নম্বর কপি হয়েছে: $number';
  }

  @override
  String get wayBackTitle => 'ফেরার পথ খুঁজুন';

  @override
  String get wayBackHint =>
      'কোনো জায়গার প্রবেশপথে দাঁড়িয়ে সেটি সংরক্ষণ করুন। ইন্টারনেট ছাড়াই কাজ করে এবং এই ফোনেই থাকে।';

  @override
  String get placeHotel => 'হোটেল';

  @override
  String get placeTent => 'তাঁবু বা মিলনস্থল';

  @override
  String get saveThisPlace => 'আমি যেখানে আছি তা রাখুন';

  @override
  String get updatePlace => 'আমার বর্তমান জায়গা দিয়ে বদলান';

  @override
  String get placeReplaceQuestion =>
      'সংরক্ষিত জায়গাটি আপনার বর্তমান জায়গা দিয়ে বদলাবেন?';

  @override
  String placeWeakSignalQuestion(Object meters) {
    return 'সিগন্যাল দুর্বল: অবস্থান $meters মি পর্যন্ত ভুল হতে পারে। তবু সংরক্ষণ করবেন?';
  }

  @override
  String get placeDeleteQuestion => 'এই সংরক্ষিত জায়গা মুছবেন?';

  @override
  String get placeCopied => 'অবস্থানের লিংক কপি হয়েছে';

  @override
  String get placeNearby => 'আপনি খুব কাছে';

  @override
  String metersAway(Object meters) {
    return '$meters মি দূরে';
  }

  @override
  String kilometersAway(Object km) {
    return '$km কিমি দূরে';
  }

  @override
  String locationAccuracy(Object meters) {
    return 'আপনার অবস্থান প্রায় $meters মি পর্যন্ত সঠিক';
  }

  @override
  String noCompassDirection(Object direction) {
    return 'কম্পাস নেই: $direction দিকে যান';
  }

  @override
  String get tryAgain => 'আবার চেষ্টা করুন';

  @override
  String get linkCopied => 'লিংক কপি হয়েছে';

  @override
  String counterDoneTitle(Object name) {
    return '$name সম্পন্ন';
  }

  @override
  String get counterDoneMessage => 'আল্লাহ আপনার পক্ষ থেকে কবুল করুন।';

  @override
  String nextStepInGuide(Object step) {
    return 'গাইডে পরবর্তী: $step';
  }

  @override
  String get openGuideStep => 'এই ধাপটি খুলুন';

  @override
  String get startSaiCounter => 'সাঈর গণনা শুরু করুন';

  @override
  String nextPillar(Object pillar) {
    return 'পরবর্তী: $pillar';
  }

  @override
  String get counterStartAgain => 'নতুন গণনা শুরু করুন';

  @override
  String get umrahCompleteTitle => 'আপনার উমরাহ সম্পন্ন';

  @override
  String get umrahAcceptMessage => 'আল্লাহ আপনার উমরাহ কবুল করুন।';

  @override
  String get hajjCompleteTitle => 'আপনার হজ সম্পন্ন';

  @override
  String get hajjAcceptMessage => 'আল্লাহ আপনার হজ কবুল করুন।';

  @override
  String get guideClearTicks => 'পরের বারের জন্য চিহ্ন তুলে দিন';

  @override
  String get quran => 'কুরআন';

  @override
  String get suraList => 'সূরা';

  @override
  String get juzList => 'পারা';

  @override
  String juzN(Object n) {
    return 'পারা $n';
  }

  @override
  String ayatCount(Object n) {
    return '$n আয়াত';
  }

  @override
  String get meccan => 'মাক্কী';

  @override
  String get medinan => 'মাদানী';

  @override
  String get searchQuran => 'সূরা বা আয়াত খুঁজুন';

  @override
  String ayahMatches(Object n) {
    return 'পাওয়া আয়াত: $n';
  }

  @override
  String get khatmaTitle => 'খতম';

  @override
  String get khatmaStart => 'খতম শুরু করুন';

  @override
  String khatmaToday(Object place) {
    return 'আজ $place পর্যন্ত পড়ুন';
  }

  @override
  String khatmaBehind(Object juz) {
    return '$juz পারা পিছিয়ে';
  }

  @override
  String khatmaDayOf(Object day, Object days) {
    return 'দিন $day / $days';
  }

  @override
  String khatmaProgress(Object percent) {
    return 'কুরআনের $percent% পড়া হয়েছে';
  }

  @override
  String get continueReading => 'পড়া চালিয়ে যান';

  @override
  String get startReading => 'পড়া শুরু করুন';

  @override
  String get khatmaStop => 'এই খতম বন্ধ করুন';

  @override
  String get khatmaStopQuestion => 'এই খতম বন্ধ করবেন? আপনার বুকমার্ক থাকবে।';

  @override
  String get khatmaDone => 'খতম সম্পন্ন';

  @override
  String khatmaCompleted(Object n) {
    return 'সম্পন্ন খতম: $n';
  }

  @override
  String get khatmaNew => 'নতুন খতম শুরু করুন';

  @override
  String get playFromHere => 'এই আয়াত থেকে শুনুন';

  @override
  String get markStoppedHere => 'আমি এ পর্যন্ত পড়েছি';

  @override
  String get bookmarkHere => 'যেখানে থেমেছিলেন';

  @override
  String get ayahCopied => 'আয়াত কপি হয়েছে';

  @override
  String get saveSuraAudio => 'এই সূরার অডিও সংরক্ষণ করুন';

  @override
  String get suraAudioSaved => 'অডিও সংরক্ষিত: ইন্টারনেট ছাড়াই চলে';

  @override
  String get saveAudioFailed =>
      'কিছু অডিও সংরক্ষণ করা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String nextSura(Object name) {
    return 'পরবর্তী: $name';
  }

  @override
  String previousSura(Object name) {
    return 'আগের: $name';
  }

  @override
  String get sajda => 'সিজদা';

  @override
  String get quranSource =>
      'কুরআনের পাঠ: Tanzil Project (tanzil.net), উসমানী লিপি, অপরিবর্তিত। তিলাওয়াত: মিশারি আল-আফাসি (everyayah.com)।';

  @override
  String get readerOptions => 'পড়ার বিকল্প';

  @override
  String get viewContinuous => 'একটানা';

  @override
  String get viewByAyah => 'আয়াত ধরে ধরে';

  @override
  String get quranScript => 'লিপি';

  @override
  String get scriptUthmani => 'উসমানী';

  @override
  String get scriptIndopak => 'ইন্দো-পাক';

  @override
  String get indopakSource => 'ইন্দো-পাক পাঠ ও ফন্ট: DigitalKhatt।';

  @override
  String get meaning => 'অর্থ';

  @override
  String get meaningOff => 'শুধু আরবি';

  @override
  String get meaningMissing => 'অনুবাদটি খোলা যায়নি। আরবি পাঠ সম্পূর্ণ আছে।';

  @override
  String get textSize => 'অক্ষরের আকার';

  @override
  String editionSource(String title, String site, String version) {
    return '$title। $site থেকে, সংস্করণ $version, অপরিবর্তিত।';
  }

  @override
  String pageN(int n) {
    return 'পৃষ্ঠা $n';
  }

  @override
  String get saveAyah => 'আয়াত সংরক্ষণ করুন';

  @override
  String get unsaveAyah => 'সংরক্ষিত থেকে সরান';

  @override
  String get savedAyat => 'সংরক্ষিত';

  @override
  String get savedEmpty =>
      'এখনো কোনো আয়াত সংরক্ষিত নেই। একটি সূরা খুলুন, আয়াত চাপুন এবং “আয়াত সংরক্ষণ করুন” বাছুন।';

  @override
  String get shareAsImage => 'ছবি হিসেবে শেয়ার করুন';

  @override
  String ayahImageSaved(String filename) {
    return 'ছবি সংরক্ষিত: $filename';
  }

  @override
  String meaningMatches(String n) {
    return 'অনুবাদে পাওয়া গেছে: $n';
  }

  @override
  String get khatmaPlan => 'খতমের পরিকল্পনা করুন';

  @override
  String get khatmaPlanHint => '3 থেকে 240 দিনে কুরআন শেষ করুন';

  @override
  String khatmaPagesADay(String date, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'দিনে প্রায় $pages পৃষ্ঠা',
      one: 'দিনে প্রায় 1 পৃষ্ঠা',
    );
    return '$_temp0, শেষ হবে $date';
  }

  @override
  String get khatmaStartsOver =>
      'আল-ফাতিহা থেকে আবার শুরু হবে। আপনার সংরক্ষিত আয়াত থাকবে।';

  @override
  String get khatmaWithRamadan => 'রমজানের সঙ্গে শেষ করুন';

  @override
  String get oneDayLess => 'এক দিন কম';

  @override
  String get oneDayMore => 'এক দিন বেশি';

  @override
  String get ramadan => 'রমজান';

  @override
  String get ramadanTimetable => 'রমজানের সময়সূচি';

  @override
  String ramadanInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n দিন পর রমজান শুরু হওয়ার কথা',
      one: 'আগামীকাল রমজান শুরু হওয়ার কথা',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int n) {
    return 'রমজানের দিন $n';
  }

  @override
  String get suhoorEnds => 'সাহরি শেষ';

  @override
  String get iftar => 'ইফতার';

  @override
  String get imsak => 'ইমসাক';

  @override
  String get showImsakTitle => 'ইমসাক দেখান';

  @override
  String get showImsakHint =>
      'সতর্কতার জন্য ফজরের 10 মিনিট আগে। রোজা শুরু হয় ফজরেই।';

  @override
  String ramadanBegins(String date) {
    return 'প্রথম দিন: $date';
  }

  @override
  String get ramadanMoonHint =>
      'আগে থেকে হিসাব করা। আপনার দেশ অন্য দিন ঘোষণা করলে এখানে বদলান। পুরো অ্যাপে হিজরি তারিখ বদলে যাবে।';

  @override
  String get oneDayEarlier => 'এক দিন আগে';

  @override
  String get oneDayLater => 'এক দিন পরে';

  @override
  String get ramadanLastDay =>
      '29 তারিখে নতুন চাঁদ দেখা না গেলেই 30তম রোজা রাখা হয়।';

  @override
  String get ramadanKhatma => 'দিনে এক পারা পড়ুন';

  @override
  String get ramadanKhatmaHint => 'পড়তে সময়সূচির কোনো পারা চাপুন।';

  @override
  String get dayColumn => 'দিন';

  @override
  String khatmaDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন',
      one: '1 দিন',
    );
    return '$_temp0';
  }

  @override
  String get khatmaTodayDone => 'আজকের পড়া শেষ';

  @override
  String get azanAlertsTitle => 'আযান ও নামাজের বিজ্ঞপ্তি';

  @override
  String get azanAlertsSubtitle =>
      '100% অফলাইন আযান ও নামাজের আগের রিমাইন্ডার, ডিভাইসেই হিসাব করা।';

  @override
  String get azanMasterToggle => 'নামাজের সময় আযান চালু করুন';

  @override
  String get azanPrayersLabel => 'নামাজ';

  @override
  String get prePrayerReminder => 'পরবর্তী নামাজের আগে মনে করান';

  @override
  String get prePrayerOff => 'বন্ধ';

  @override
  String prePrayerMins(int minutes) {
    return '$minutes মিনিট';
  }

  @override
  String get muadhinVoiceLabel => 'আযানের কণ্ঠ (মুয়াজ্জিন)';

  @override
  String get muadhinMakkah => 'মক্কা · শায়খ আলী মোল্লা';

  @override
  String get muadhinMadinah => 'মদিনা · শায়খ ইসাম বুখারি';

  @override
  String get muadhinAlafasy => 'শায়খ মিশারি আল-আফাসি';

  @override
  String get muadhinAbdulBasit => 'শায়খ আব্দুল বাসিত';

  @override
  String get muadhinRifat => 'শায়খ মুহাম্মাদ রিফাত';

  @override
  String get previewAzan => 'শুনুন';

  @override
  String get stopAzan => 'থামান';

  @override
  String get testAzanBtn => 'আযান পরীক্ষা';

  @override
  String get azanTestStarted =>
      'আযানের পরীক্ষা চলছে… থামাতে বিজ্ঞপ্তিতে থামান চাপুন।';

  @override
  String get khatmaDailyReminder => 'প্রতিদিনের খতম রিমাইন্ডার';

  @override
  String get khatmaReminderHint =>
      'আজকের কুরআন পড়া শেষ না হলে মনে করিয়ে দেয়।';

  @override
  String khatmaRemainingJuz(Object juz) {
    return '$juz পারা';
  }

  @override
  String get shareAppBtn => 'অন্যদের সঙ্গে Rafik শেয়ার করুন';

  @override
  String get shareAppSubtitle =>
      'বিনামূল্যের, বিজ্ঞাপনহীন ও অফলাইন এই সঙ্গীকে পরিবার ও বন্ধুদের সঙ্গে শেয়ার করুন।';

  @override
  String shareAppMessage(int count) {
    return 'Rafik ব্যবহার করে দেখুন: প্রতিদিন, উমরাহ ও হজ (100% বিনামূল্যে ও অফলাইন) — পবিত্র কুরআন, খতম, $countটি দোয়া, নামাজের সময়, আযান ও হাজিদের গাইড:\nAndroid: https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nWeb: https://umrah-duas-companion.web.app';
  }

  @override
  String get shareAppCopied => 'অ্যাপের আমন্ত্রণ ও লিংক কপি হয়েছে ✓';

  @override
  String get sectionAfterPrayerAdhkar => 'নামাজের পরের যিকির';

  @override
  String get afterPrayerPill => 'নামাজের পর';

  @override
  String get afterPrayerSwitched => 'নামাজের পরের যিকির বাছা হয়েছে';

  @override
  String get guideNextStop => 'পরের ধাপ';

  @override
  String get guidePrevStop => 'আগের';

  @override
  String get guideDoneNext => 'হয়েছে · পরের ধাপ';

  @override
  String get navToday => 'আজ';

  @override
  String get navPilgrimage => 'হজ-উমরাহ';

  @override
  String get navPrayer => 'নামাজ';

  @override
  String get umrahHajjTitle => 'উমরাহ ও হজ';

  @override
  String get prayerQiblaTitle => 'নামাজ ও কিবলা';

  @override
  String get hajjLabel => 'হজ';

  @override
  String stepsDone(Object done, Object total) {
    return '$totalটির মধ্যে $doneটি সম্পন্ন';
  }

  @override
  String inHoursMinutes(Object h, Object m) {
    return '$h ঘ $m মি পর';
  }

  @override
  String inMinutes(Object m) {
    return '$m মি পর';
  }

  @override
  String get forRightNow => 'এই মুহূর্তের জন্য';

  @override
  String adhkarCount(Object n) {
    return '$nটি যিকির';
  }

  @override
  String get startAdhkar => 'শুরু করুন';

  @override
  String get guidePromoTitle => 'ধাপে ধাপে উমরাহ ও হজ';

  @override
  String get guidePromoBody => 'প্রতিটি ধাপ তার দোয়াসহ, অফলাইনে';

  @override
  String get yourNextStep => 'আপনার পরবর্তী ধাপ';

  @override
  String get tasbihTitle => 'তাসবিহ';

  @override
  String tasbihToday(Object n) {
    return 'আজ: $n';
  }

  @override
  String get tasbihTap => 'গুনতে এখানে যেকোনো জায়গায় চাপুন';

  @override
  String get tasbihTarget => 'প্রতি দফায়';

  @override
  String get tasbihNoTarget => 'সীমা নেই';

  @override
  String tasbihRounds(Object n) {
    return 'দফা: $n';
  }

  @override
  String get tasbihResetQuestion => 'এই যিকিরের আজকের গণনা শূন্য করবেন?';

  @override
  String qiblaBearingShort(Object degrees, Object direction) {
    return '$degrees° $direction';
  }

  @override
  String get adjustTimes => 'সময় সমন্বয়';

  @override
  String get adjustTimesHint =>
      'কোনো নামাজ কয়েক মিনিট এগিয়ে বা পিছিয়ে আপনার মসজিদের সময়সূচির সঙ্গে মেলান। আযান, রিমাইন্ডার ও উইজেট এই সময় অনুসরণ করে। আপনার বর্তমান শহরের জন্য রাখা হয়।';

  @override
  String get minutesEarlier => '1 মিনিট আগে';

  @override
  String get minutesLater => '1 মিনিট পরে';

  @override
  String minutesSigned(Object n) {
    return '$n মিনিট';
  }

  @override
  String get adjustReset => 'সব শূন্য করুন';

  @override
  String get setLocation => 'আপনার অবস্থান ঠিক করুন';

  @override
  String get setLocationHint => 'এগুলো মক্কার সময়।';

  @override
  String get sebhaCustomize => 'তাসবিহর ধরন';

  @override
  String get sebhaShape => 'দানার আকৃতি';

  @override
  String get sebhaColor => 'রং';

  @override
  String get sebhaRound => 'গোল';

  @override
  String get sebhaOval => 'ডিম্বাকার';

  @override
  String get sebhaFaceted => 'পলকাটা';

  @override
  String get sebhaWood => 'জলপাই কাঠ';

  @override
  String get sebhaAmber => 'অম্বর';

  @override
  String get sebhaCarnelian => 'আকিক';

  @override
  String get sebhaEmerald => 'পান্না';

  @override
  String get sebhaOnyx => 'অনিক্স';

  @override
  String get sebhaPearl => 'মুক্তা';

  @override
  String get findDoor => 'নিকটতম দরজা';

  @override
  String get placesToVisit => 'যিয়ারতের স্থান';

  @override
  String get cityMakkah => 'মক্কা';

  @override
  String get cityMadinah => 'মদিনা';

  @override
  String get haramName => 'মসজিদুল হারাম';

  @override
  String get nabawiName => 'মসজিদে নববী';

  @override
  String gateNumber(Object number) {
    return 'গেট $number';
  }

  @override
  String get womenEntrance => 'নারীদের প্রবেশপথ';

  @override
  String get allDoors => 'সব দরজা';

  @override
  String get otherDoorsNearby => 'আপনার কাছের অন্যগুলো';

  @override
  String get rawdahTitle => 'রওজা শরিফ';

  @override
  String get rawdahHint =>
      'প্রবেশে Nusuk অনুমতি লাগে। পুরুষ ও নারীদের সময় ও প্রবেশপথ আলাদা।';

  @override
  String get farFromMosque => 'আপনি এখনো এই মসজিদের কাছে নন।';

  @override
  String get noDoorData => 'এই মসজিদের দরজার অবস্থান এখনো অ্যাপে নেই।';

  @override
  String get weakGpsHint => 'এখানে GPS দুর্বল। দরজার নম্বর দেখে নিন।';

  @override
  String get doorsHint =>
      'ইন্টারনেট ছাড়াই কাজ করে। আপনার অবস্থান এই ফোনেই থাকে।';

  @override
  String get openInMaps => 'Maps-এ খুলুন';

  @override
  String get mapLinkCopied => 'মানচিত্রের লিংক কপি হয়েছে';

  @override
  String get placesHint => 'যাওয়ার আগে প্রবেশ ও যিয়ারতের সময় জেনে নিন।';

  @override
  String get todayDoorDetail => 'গেট ও রওজা';

  @override
  String get todayPlacesDetail => 'মক্কা ও মদিনা';

  @override
  String get mapDataCredit =>
      'মানচিত্রের তথ্য © OpenStreetMap অবদানকারীরা, Overture Maps Foundation';

  @override
  String get walkingDirections => 'Maps-এ হাঁটার পথ';

  @override
  String get courtyardGate => 'চত্বরের গেট';

  @override
  String get lostCard => 'আমি পথ হারিয়েছি';

  @override
  String get lostCardHint => 'আপনার হোটেল ও যোগাযোগসহ আরবি কার্ড';

  @override
  String get lostCardMeaning =>
      'এতে লেখা আছে: আমি পথ হারিয়ে ফেলেছি। দয়া করে আমাকে সাহায্য করুন।';

  @override
  String get lostCardEmpty =>
      'আপনার হোটেল ও একজনের নম্বর যোগ করুন, যেন সাহায্যকারী জানেন আপনাকে কোথায় নেবেন এবং কাকে ফোন করবেন।';

  @override
  String get lostCardFill => 'কার্ড পূরণ করুন';

  @override
  String get lostCardEdit => 'কার্ড সম্পাদনা';

  @override
  String get lostCardEditHint =>
      'যাঁরা আপনাকে সাহায্য করবেন তাঁরা এটি পড়বেন। সম্ভব হলে হোটেলের নিজস্ব কার্ড থেকে নাম ও ঠিকানা আরবিতে লিখুন। রুম নম্বর লিখবেন না।';

  @override
  String get lostCardHotel => 'হোটেলের নাম';

  @override
  String get lostCardAddress => 'হোটেলের ঠিকানা বা কাছের পরিচিত স্থান';

  @override
  String get lostCardHotelPhone => 'হোটেলের ফোন';

  @override
  String get lostCardGroup => 'দল বা কাফেলার নাম';

  @override
  String get lostCardName => 'আপনার নাম';

  @override
  String get lostCardMapHint =>
      'কার্ডে মানচিত্রের বোতাম যোগ করতে হোটেলের প্রবেশপথে থাকা অবস্থায় ফেরার পথ-এ হোটেলটি সংরক্ষণ করুন।';

  @override
  String get lostCardShow => 'কার্ড দেখান';

  @override
  String get backupTitle => 'ব্যাকআপ ফাইল';

  @override
  String get backupHint =>
      'নতুন ফোন নিচ্ছেন? যোগাযোগ, হোটেল, খতম, সংরক্ষিত দোয়া ও সেটিংস একটি ফাইলে রেখে নতুন ফোনে ফিরিয়ে আনুন। ফাইলটি যার কাছে থাকবে সে-ই পড়তে পারবে, তাই গোপন রাখুন।';

  @override
  String get backupSave => 'ব্যাকআপ রাখুন';

  @override
  String get backupRestore => 'ফিরিয়ে আনুন';

  @override
  String get backupSaved => 'ব্যাকআপ রাখা হয়েছে';

  @override
  String get backupSaveFailed =>
      'ব্যাকআপ রাখা যায়নি। অন্য ফোল্ডার বেছে আবার চেষ্টা করুন।';

  @override
  String backupRestoreQuestion(String date) {
    return '$date তারিখের ব্যাকআপ ফিরিয়ে আনবেন? এটি এই ফোনের যোগাযোগ, অগ্রগতি ও সেটিংসের জায়গা নেবে।';
  }

  @override
  String get backupRestored => 'ব্যাকআপ ফিরিয়ে আনা হয়েছে';

  @override
  String get backupNotValid =>
      'এই ফাইলটি Rafik-এর ব্যাকআপ নয়, অথবা নষ্ট। কিছুই বদলানো হয়নি।';

  @override
  String get backupTooNew =>
      'এই ব্যাকআপটি Rafik-এর নতুনতর সংস্করণের। অ্যাপ হালনাগাদ করে তারপর ফিরিয়ে আনুন।';

  @override
  String get backupRestoreFailed =>
      'ব্যাকআপ ফিরিয়ে আনা যায়নি। আপনার তথ্য আগের মতোই আছে।';

  @override
  String get guidanceTitle => 'বিধান ও নির্দেশনা';

  @override
  String get guidanceDraft => 'খসড়া, এখনো কোনো আলেম যাচাই করেননি';

  @override
  String get guidanceDraftBody =>
      'এর ওপর নির্ভর করবেন না। যোগ্য পর্যালোচক অনুমোদন না করা পর্যন্ত প্রকাশিত অ্যাপে এটি লুকানো থাকে।';

  @override
  String get guidanceAvoid => 'এড়িয়ে চলুন';

  @override
  String get guidanceDiffer => 'আলেমদের মতভেদ আছে';

  @override
  String get guidanceMistake => 'ভুল';

  @override
  String get guidanceInstead => 'এর বদলে';

  @override
  String get guidanceSources => 'সূত্র';

  @override
  String get guidanceAskScholar =>
      'এটি সাধারণ নির্দেশনা। নিজের বিষয়ে কোনো আলেম বা আপনার দলের গাইডকে জিজ্ঞাসা করুন।';

  @override
  String get guidanceLinkCopied => 'লিংক কপি হয়েছে';

  @override
  String get hajjTypeQuestion => 'আপনি কোন হজ করছেন?';

  @override
  String get hajjTypeCompare => 'তিন প্রকারের তুলনা করুন';

  @override
  String get drawingReplay => 'পথটি আবার দেখতে ছবিতে স্পর্শ করুন';
}
