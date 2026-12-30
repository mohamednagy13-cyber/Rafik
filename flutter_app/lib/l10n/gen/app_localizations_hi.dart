// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get small => 'छोटा';

  @override
  String get middle => 'मध्य';

  @override
  String get aqabah => 'अक़बा';

  @override
  String get confirmReset => 'रीसेट की पुष्टि करें';

  @override
  String resetTheCurrentCounterOf(Object activeLapCount) {
    return 'मौजूदा गिनती ($activeLapCount / 7) रीसेट करें?';
  }

  @override
  String get cancel => 'रद्द करें';

  @override
  String get reset => 'रीसेट करें';

  @override
  String allahuAkbarPebbleOf7(Object before) {
    return 'अल्लाहु अकबर — कंकड़ी $before / 7';
  }

  @override
  String countedLapOf7(Object before) {
    return 'चक्कर $before / 7 गिना गया';
  }

  @override
  String get gpsLapTitle => 'GPS से चक्कर गिनें';

  @override
  String get gpsLapOptional => 'वैकल्पिक। टैप करके गिनना हमेशा चलता है।';

  @override
  String get gpsLapHowTawaf =>
      'हजर-ए-असवद की सीध में आने पर इसे चालू करें। हर चक्कर गिनने पर फ़ोन कंपन करता है।';

  @override
  String get gpsLapHowSai =>
      'इसे सफ़ा पर, या जिस सिरे से आपका अगला चक्कर शुरू हो वहाँ चालू करें। हर चक्कर गिनने पर फ़ोन कंपन करता है।';

  @override
  String get gpsLapLimit =>
      'हरम के अंदर GPS दसियों मीटर ग़लत हो सकता है और कोई चक्कर छोड़ सकता है या ग़लत गिन सकता है। अपनी गिनती भी रखें।';

  @override
  String get gpsLapSeventh => 'सातवें चक्कर की पुष्टि आप ख़ुद करते हैं।';

  @override
  String get gpsLapScreenOn =>
      'ऐप खुला और स्क्रीन चालू रखें। आपकी लोकेशन इसी फ़ोन में रहती है।';

  @override
  String get gpsLapTurnOn => 'GPS गिनती चालू करें';

  @override
  String get gpsLapNoSignal =>
      'अच्छा GPS सिग्नल खोजा जा रहा है। फ़िलहाल हर चक्कर पर टैप करें।';

  @override
  String get gpsLapAwayTawaf => 'GPS गिनती के लिए आप काबा से बहुत दूर हैं।';

  @override
  String get gpsLapAwaySai =>
      'GPS गिनती के लिए आप सफ़ा और मरवा से बहुत दूर हैं।';

  @override
  String get gpsLapWaitTawaf => 'GPS गिनती हजर-ए-असवद की सीध से शुरू होती है।';

  @override
  String get gpsLapWaitSafa => 'GPS गिनती सफ़ा से शुरू होती है।';

  @override
  String get gpsLapWaitMarwah => 'GPS गिनती मरवा से शुरू होती है।';

  @override
  String gpsLapFollowing(int lap) {
    return 'GPS चक्कर $lap पर नज़र रख रहा है।';
  }

  @override
  String gpsLapCounted(int lap) {
    return 'GPS ने चक्कर $lap गिना। ग़लत हो तो वापस लें।';
  }

  @override
  String get gpsLapUnsure =>
      'GPS को इस चक्कर का यक़ीन नहीं है। पूरा होने पर टैप करें।';

  @override
  String get gpsLapConfirmLast =>
      'चक्कर 7 पूरा लगता है। पूरा कर लेने पर एक बार टैप करें।';

  @override
  String get gpsLapLocationOff =>
      'लोकेशन बंद है। इसे चालू करें, या टैप करते रहें।';

  @override
  String get gpsLapDenied =>
      'इस ऐप को लोकेशन की अनुमति नहीं है। टैप करते रहें।';

  @override
  String get gpsLapUnavailable => 'GPS अभी पढ़ा नहीं जा सकता। टैप करते रहें।';

  @override
  String gpsLapAlready(int lap) {
    return 'GPS ने अभी-अभी चक्कर $lap गिना है।';
  }

  @override
  String get gpsLapCountAnyway => 'एक और गिनें';

  @override
  String get undo => 'पूर्ववत करें';

  @override
  String get tawaf => 'तवाफ़';

  @override
  String get saI => 'सई';

  @override
  String get jamarat => 'जमरात';

  @override
  String get completed => 'पूरा हुआ ✓';

  @override
  String get allahuAkbarTap => 'अल्लाहु अकबर · टैप करें';

  @override
  String get tapAfterEachLap => 'हर चक्कर के बाद टैप करें';

  @override
  String get undo2 => 'पूर्ववत करें';

  @override
  String get favorites => 'पसंदीदा';

  @override
  String get translation => 'अनुवाद';

  @override
  String get nightMode => 'रात मोड';

  @override
  String get duas => 'दुआएँ';

  @override
  String get umrah => 'उमरा';

  @override
  String get counter => 'गिनती';

  @override
  String get qibla => 'क़िबला';

  @override
  String get search => 'खोजें';

  @override
  String saved(Object favoritesCount) {
    return 'सहेजी गई ($favoritesCount)';
  }

  @override
  String get wasiyya => 'वसीयत';

  @override
  String get prayerTimesQiblaUpdatedOffline =>
      'नमाज़ के समय और क़िबला आपके GPS से ऑफ़लाइन अपडेट हुए ✓';

  @override
  String get locationServiceGpsIsOff =>
      'लोकेशन सेवा (GPS) बंद है। इसे चालू करें या सूची से शहर चुनें।';

  @override
  String get locationPermissionDeclinedYouCan =>
      'लोकेशन की अनुमति नहीं मिली। आप कोई भी शहर ख़ुद चुन सकते हैं।';

  @override
  String get locationPermissionIsBlockedIn =>
      'डिवाइस सेटिंग में लोकेशन की अनुमति रोकी गई है। शहर चुनें या सेटिंग में अनुमति दें।';

  @override
  String get gpsTimedOutIndoorsTry =>
      'भवन के अंदर GPS को समय पर संकेत नहीं मिला। खिड़की के पास कोशिश करें या सूची से शहर चुनें।';

  @override
  String get couldNotReadGpsRight =>
      'अभी GPS नहीं पढ़ा जा सका। देखें कि लोकेशन चालू है या कोई शहर चुनें।';

  @override
  String get n100Offline => '100% ऑफ़लाइन';

  @override
  String get locating => 'लोकेशन खोजी जा रही है...';

  @override
  String get useMyGps => 'मेरा GPS इस्तेमाल करें';

  @override
  String get cityMethod => 'शहर और विधि';

  @override
  String get privacyFirstCoordinatesStayStrictly =>
      'निजता सबसे पहले: आपके निर्देशांक केवल आपके डिवाइस पर रहते हैं, किसी सर्वर को नहीं भेजे जाते।';

  @override
  String get nextPrayer => 'अगली नमाज़';

  @override
  String get inLabel => 'बाक़ी';

  @override
  String get qiblaCompass => 'क़िबला कंपास';

  @override
  String get nearTheKaaba => 'काबा के पास';

  @override
  String get youAreInMakkahMay =>
      'आप मक्का में हैं — अल्लाह आपका उमरा क़बूल करे';

  @override
  String get alignedWithTheQibla => 'आप क़िबला रुख़ हैं ✓';

  @override
  String turnRight(Object deltaToQibla) {
    return '$deltaToQibla° दाएँ मुड़ें';
  }

  @override
  String turnLeft(Object deltaToQibla) {
    return '$deltaToQibla° बाएँ मुड़ें';
  }

  @override
  String distanceToKaabaKmMove(Object distanceToKaabaKm) {
    return 'काबा से दूरी: $distanceToKaabaKm किमी · कैलिब्रेट करने के लिए फ़ोन को ∞ आकार में घुमाएँ';
  }

  @override
  String get orientNorth => 'उत्तर की ओर रुख़ करें:';

  @override
  String get liveCompassRotatesAutomaticallyOn =>
      'मैग्नेटोमीटर वाले फ़ोन पर कंपास अपने आप घूमता है।';

  @override
  String get todaySPrayerTimes => 'आज की नमाज़ों के समय';

  @override
  String get next => 'अगला';

  @override
  String get midnight => 'आधी रात';

  @override
  String get last3rdTahajjud => 'आख़िरी तिहाई (तहज्जुद)';

  @override
  String get openMorningAdhkar => 'सुबह के अज़कार खोलें';

  @override
  String get openEveningAdhkar => 'शाम के अज़कार खोलें';

  @override
  String get authenticPropheticRemembranceForThis =>
      'दिन के इस समय के लिए प्रमाणित नबवी अज़कार';

  @override
  String get cityPrayerCalculation => 'शहर और नमाज़ की गणना';

  @override
  String get calculationMethod => 'गणना की विधि';

  @override
  String get asrJuristic => 'अस्र का मसलक:';

  @override
  String get searchCityMakkahCairoJakarta =>
      'शहर खोजें (मक्का, काहिरा, जकार्ता...)';

  @override
  String stepOf(Object stepNumber, Object totalSteps) {
    return 'चरण $stepNumber / $totalSteps';
  }

  @override
  String get counter7 => 'गिनती (7)';

  @override
  String get done => 'हो गया ✓';

  @override
  String get mark => 'चिह्न लगाएँ';

  @override
  String dua(Object i) {
    return 'दुआ $i';
  }

  @override
  String get stopAudio => 'ऑडियो रोकें';

  @override
  String get listenToDua => 'दुआ सुनें';

  @override
  String get jamarat2 => 'जमरात';

  @override
  String get counter2 => 'गिनती';

  @override
  String get addPrayerRequest => 'दुआ का अनुरोध जोड़ें';

  @override
  String get personName => 'व्यक्ति का नाम';

  @override
  String get prayerRequest => 'दुआ का अनुरोध';

  @override
  String get save => 'सहेजें';

  @override
  String get goodnessInThisWorldHereafter => 'दुनिया और आख़िरत की भलाई';

  @override
  String get personalDuaListWasiyya => 'निजी दुआ सूची (वसीयत)';

  @override
  String get saveNamesRequestsToPray =>
      'काबा के पास दुआ करने के लिए नाम और अनुरोध सहेजें — 100% ऑफ़लाइन';

  @override
  String get addPrayerRequest2 => 'दुआ का अनुरोध जोड़ें';

  @override
  String get uncheckAll => 'सभी चिह्न हटाएँ';

  @override
  String all(Object all) {
    return 'सभी ($all)';
  }

  @override
  String pending(Object pendingCount) {
    return 'बाक़ी ($pendingCount)';
  }

  @override
  String prayed(Object doneCount) {
    return 'दुआ हो गई ($doneCount)';
  }

  @override
  String get addYourParentsFamilyAnd =>
      'अपने माता-पिता, परिवार और प्रियजनों को जोड़ें, ताकि काबा के पास उनके लिए दुआ करना न भूलें।';

  @override
  String get noItemsInThisFilter => 'इस फ़िल्टर में कुछ नहीं है';

  @override
  String get delete => 'हटाएँ';

  @override
  String index(Object sectionTitle, Object list) {
    return '$sectionTitle सूची ($list)';
  }

  @override
  String get close => 'बंद करें';

  @override
  String get saved2 => '★ सहेजी गई';

  @override
  String get save2 => '★ सहेजें';

  @override
  String get share => 'साझा करें';

  @override
  String positionOfTotal(Object index, Object total) {
    return '$index / $total';
  }

  @override
  String get listen => 'सुनें';

  @override
  String stop(Object currentRep, Object totalReps) {
    return 'रोकें ($currentRep/$totalReps)';
  }

  @override
  String get stop2 => 'रोकें';

  @override
  String get nextDua => 'अगली दुआ';

  @override
  String get confirmLapReset => 'चक्कर रीसेट की पुष्टि करें';

  @override
  String resetCounterCurrentlyOf7(Object modeName, Object count) {
    return '$modeName की गिनती (अभी $count / 7) रीसेट करें?';
  }

  @override
  String get lap => '+ चक्कर';

  @override
  String get duaTranslationTransliteration => 'दुआ का अनुवाद और उच्चारण';

  @override
  String get translit => 'उच्चारण';

  @override
  String quranTranslationSource(String source) {
    return 'क़ुरआन का अनुवाद: $source';
  }

  @override
  String get autoSystem => 'सिस्टम के अनुसार';

  @override
  String get adhkarRemindersAndroidWidget => 'अज़कार रिमाइंडर और Android विजेट';

  @override
  String get n100OfflineOnDeviceReminders =>
      'डिवाइस पर ही 100% ऑफ़लाइन रिमाइंडर। विजेट जोड़ने के लिए: होम स्क्रीन को देर तक दबाएँ → विजेट → Rafik।';

  @override
  String get scheduledOfflineRemindersTheHome =>
      'तय समय के ऑफ़लाइन रिमाइंडर और होम स्क्रीन विजेट इंस्टॉल किए गए Android ऐप में काम करते हैं।';

  @override
  String get morningAdhkar => 'सुबह के अज़कार';

  @override
  String get eveningAdhkar => 'शाम के अज़कार';

  @override
  String get fridayAlKahfSalawat10 => 'जुमा (अल-कहफ़ और दुरूद · सुबह 10 बजे)';

  @override
  String get homeScreenWidgetUpdatedWith =>
      'होम स्क्रीन विजेट मौजूदा दुआ से अपडेट हुआ ✓';

  @override
  String get addTheWidgetFromYour => 'पहले Android होम स्क्रीन से विजेट जोड़ें';

  @override
  String get syncWidget => 'विजेट सिंक करें';

  @override
  String get testReminderNotificationSent => 'जाँच सूचना भेजी गई ✓';

  @override
  String get testAlert => 'सूचना जाँचें';

  @override
  String get couldNotSaveImage => 'चित्र सहेजा नहीं जा सका';

  @override
  String get formattedDuaCopiedForSharing => 'दुआ साझा करने के लिए कॉपी हुई';

  @override
  String get shareDuaCard => 'दुआ कार्ड साझा करें';

  @override
  String get saveImagePng => 'PNG चित्र सहेजें';

  @override
  String get copyText => 'टेक्स्ट कॉपी करें';

  @override
  String get noMatchingDuasFound => 'कोई मिलती-जुलती दुआ नहीं मिली';

  @override
  String get searchResults => 'खोज के नतीजे';

  @override
  String get tryAnotherArabicKeywordSuch =>
      'कोई और अरबी शब्द आज़माएँ, जैसे मग़फ़िरत, रिज़्क़ या शिफ़ा।';

  @override
  String get clearTheSearchBoxTo =>
      'अपने कार्ड पर लौटने के लिए खोज बॉक्स ख़ाली करें।';

  @override
  String get noFavoritesYet => 'अभी कोई पसंदीदा नहीं';

  @override
  String get tapTheStarButtonOn =>
      'किसी भी दुआ कार्ड पर तारे को टैप करके उसे यहाँ सहेजें।';

  @override
  String get tapTheFavoritesButtonAgain =>
      'लौटने के लिए पसंदीदा बटन फिर से टैप करें।';

  @override
  String opened(Object effectiveAdhkarMode) {
    return '$effectiveAdhkarMode खोले गए';
  }

  @override
  String showingFavorites(Object favoriteKeys) {
    return 'पसंदीदा दिखाए जा रहे हैं ($favoriteKeys)';
  }

  @override
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  ) {
    return 'मौन पाठ — दोहराएँ ($repNum / $totalReps) • $remainingSec से';
  }

  @override
  String silentAutoAdvanceNextIn(Object remainingSec) {
    return 'मौन स्वतः बढ़त — अगली $remainingSec से में';
  }

  @override
  String finishedMovingToNextCard(Object remainingSec) {
    return 'पूरा हुआ — $remainingSec से में अगला कार्ड';
  }

  @override
  String cachingQuranRecitationsOffline0(Object items) {
    return 'क़ुरआन की तिलावत ऑफ़लाइन सहेजी जा रही है (0 / $items)...';
  }

  @override
  String savingOfflineAudio(Object completed, Object total, Object pct) {
    return 'ऑफ़लाइन ऑडियो सहेजा जा रहा है: $completed / $total ($pct%)';
  }

  @override
  String get allQuranRecitationsCachedReady =>
      'क़ुरआन की सारी तिलावत सहेज ली गई! ऑफ़लाइन सुनने के लिए तैयार।';

  @override
  String get darkGold => 'काला और सुनहरा (रात)';

  @override
  String get haramEmerald => 'हरम पन्ना';

  @override
  String get pureDaylight => 'उजली धूप';

  @override
  String get warmParchment => 'काला और सुनहरा (दिन)';

  @override
  String get ummAlQuraMakkah => 'उम्मुल क़ुरा (मक्का)';

  @override
  String get muslimWorldLeague => 'मुस्लिम वर्ल्ड लीग';

  @override
  String get egyptianGeneralAuthority => 'मिस्र का सर्वेक्षण प्राधिकरण';

  @override
  String get univOfIslamicSciencesKarachi =>
      'इस्लामी विज्ञान विश्वविद्यालय, कराची';

  @override
  String get isnaNorthAmerica => 'ISNA (उत्तरी अमेरिका)';

  @override
  String get kemenagIndonesia => 'KEMENAG (इंडोनेशिया)';

  @override
  String get diyanetTurkey => 'दियानत (तुर्की)';

  @override
  String get ummAlQura => 'उम्मुल क़ुरा';

  @override
  String get mwl => 'MWL';

  @override
  String get egypt => 'मिस्र';

  @override
  String get karachi => 'कराची';

  @override
  String get standardShafiIMalikiHanbali => 'मानक (शाफ़ई / मालिकी / हंबली)';

  @override
  String get hanafi => 'हनफ़ी';

  @override
  String get standard => 'मानक';

  @override
  String get fajr => 'फ़ज्र';

  @override
  String get sunrise => 'सूर्योदय';

  @override
  String get dhuhr => 'ज़ुहर';

  @override
  String get asr => 'अस्र';

  @override
  String get maghrib => 'मग़रिब';

  @override
  String get isha => 'इशा';

  @override
  String get zikrUmrahDuas => 'Rafik: रोज़ाना, उमरा और हज';

  @override
  String searchAllDuas(int count) {
    return 'सभी $count दुआओं में खोजें...';
  }

  @override
  String get settingsTheme => 'सेटिंग और थीम';

  @override
  String get language => 'भाषा';

  @override
  String get appearance => 'रूप-रंग';

  @override
  String get duaTypographySize => 'दुआ के अक्षरों का आकार';

  @override
  String get offlineQuranAudio => 'ऑफ़लाइन क़ुरआन ऑडियो';

  @override
  String get cacheMisharyAlafasyQuranRecitations =>
      '100% ऑफ़लाइन सुनने के लिए मिशारी अल-अफ़ासी की तिलावत सहेजें।';

  @override
  String get saveAllQuranAudioOffline => 'सारा क़ुरआन ऑडियो ऑफ़लाइन सहेजें';

  @override
  String get allQuranAudioSavedOffline => 'सारा क़ुरआन ऑडियो ऑफ़लाइन सहेजा गया';

  @override
  String get previous => 'पिछला';

  @override
  String get readySwipeOrTapNext =>
      'तैयार — लगातार तिलावत के लिए स्वाइप करें या अगला टैप करें';

  @override
  String get silentModeAutoAdvancesBy =>
      'मौन मोड — पढ़ने के समय के अनुसार अपने आप आगे बढ़ता है';

  @override
  String get autoAudioEnabled2 => 'स्वतः ऑडियो चालू';

  @override
  String get playbackStopped => 'प्लेबैक रुका';

  @override
  String get recitingHolyQuranVerse => 'क़ुरआन की आयत पढ़ी जा रही है...';

  @override
  String get recitingSupplication => 'दुआ पढ़ी जा रही है...';

  @override
  String get finishedRecitingTapNextTo =>
      'पाठ पूरा हुआ — आगे बढ़ने के लिए अगला टैप करें';

  @override
  String get morning4Am11Am => 'सुबह (4 – 11 बजे)';

  @override
  String get evening4Pm11Pm => 'शाम (4 – 11 बजे)';

  @override
  String get umrahRites => 'उमरा के अरकान';

  @override
  String get holyQuran => 'क़ुरआन करीम';

  @override
  String get sunnahDuas => 'सुन्नत दुआएँ';

  @override
  String get spouseKids => 'जीवनसाथी और बच्चे';

  @override
  String get kinship => 'रिश्तेदार';

  @override
  String get friends => 'दोस्त';

  @override
  String get ummahDeceased => 'उम्मत और मरहूम';

  @override
  String completed2(Object current, Object target) {
    return 'पूरा हुआ ($current / $target)';
  }

  @override
  String repeatCounterTap(Object current, Object target) {
    return 'दोहराव गिनती: $current / $target (टैप करें)';
  }

  @override
  String get completedAllUmrahRitesMay =>
      'उमरा के सभी अरकान पूरे हुए। अल्लाह आपका उमरा क़बूल करे!';

  @override
  String get completedAdhkarMayAllahProtect =>
      'अज़कार पूरे हुए। अल्लाह आपकी हिफ़ाज़त करे।';

  @override
  String get completedAllHolyQuranDuas => 'क़ुरआन की सभी दुआएँ पूरी हुईं।';

  @override
  String get completedAllPropheticSunnahDuas =>
      'सुन्नत की सभी दुआएँ पूरी हुईं।';

  @override
  String get completedAllDuasInThis => 'इस भाग की सभी दुआएँ पूरी हुईं।';

  @override
  String get sectionMorningAdhkar => 'सुबह के अज़कार';

  @override
  String get sectionEveningAdhkar => 'शाम के अज़कार';

  @override
  String get morningAdhkarSwitched => 'सुबह के अज़कार चुने गए';

  @override
  String get eveningAdhkarSwitched => 'शाम के अज़कार चुने गए';

  @override
  String get loopOn => 'याद करने के लिए यह दुआ दोहराई जा रही है';

  @override
  String get loopOff => 'एक दुआ का दोहराव बंद हुआ';

  @override
  String qiblaBearingDistance(Object degrees, Object direction, Object km) {
    return 'क़िबला की दिशा: $degrees° ($direction) · $km किमी';
  }

  @override
  String get duaCardDownloaded => 'दुआ कार्ड PNG डाउनलोड हुआ';

  @override
  String duaCardSaved(Object filename) {
    return 'दुआ कार्ड का चित्र सहेजा गया: $filename';
  }

  @override
  String get shareBrand => 'Rafik · रोज़ाना, उमरा और हज (ऑफ़लाइन)';

  @override
  String get translationOff => 'बंद';

  @override
  String get sourceQuran => 'क़ुरआन';

  @override
  String get sourceHadith => 'हदीस';

  @override
  String get sourceAthar => 'सहाबी का क़ौल (असर)';

  @override
  String get sourceGeneral => 'सामान्य दुआ';

  @override
  String get tagHealing => 'शिफ़ा';

  @override
  String get tagProvision => 'रिज़्क़';

  @override
  String get tagChildren => 'नेक औलाद';

  @override
  String get tagRelief => 'राहत';

  @override
  String get tagMercy => 'रहमत और मग़फ़िरत';

  @override
  String get tagSuccess => 'कामयाबी';

  @override
  String get toolChecklist => 'चेकलिस्ट';

  @override
  String get toolWayBack => 'वापसी';

  @override
  String get toolEmergency => 'आपातकाल';

  @override
  String get checklistTitle => 'तैयारी और सामान';

  @override
  String get checklistResetQuestion => 'सभी चिह्न हटाकर फिर से शुरू करें?';

  @override
  String get checklistDocuments => 'काग़ज़ात';

  @override
  String get checklistClothing => 'एहराम और कपड़े';

  @override
  String get checklistHealth => 'सेहत';

  @override
  String get checklistPhoneMoney => 'फ़ोन और पैसे';

  @override
  String get checklistBeforeTravel => 'सफ़र से पहले';

  @override
  String get itemPassport => 'पासपोर्ट (समाप्ति तिथि देख लें)';

  @override
  String get itemVisa => 'वीज़ा और उमरा या हज परमिट';

  @override
  String get itemCopies => 'पासपोर्ट और वीज़ा की प्रतियाँ';

  @override
  String get itemVaccines => 'टीकाकरण प्रमाणपत्र (मौजूदा नियम देख लें)';

  @override
  String get itemBooking => 'होटल का पता और यात्रा बुकिंग';

  @override
  String get itemIhram => 'एहराम के कपड़े, एक अतिरिक्त जोड़ी के साथ';

  @override
  String get itemClothes => 'आरामदेह और शालीन कपड़े';

  @override
  String get itemFootwear => 'पहले से पहने हुए आरामदेह जूते-चप्पल';

  @override
  String get itemBeltBag => 'फ़ोन और पैसों के लिए कमर बैग';

  @override
  String get itemUnscented => 'बिना ख़ुशबू का साबुन और प्रसाधन सामान';

  @override
  String get itemMedicines => 'आपकी दवाएँ, डॉक्टर के पर्चे के साथ';

  @override
  String get itemFirstAid => 'पट्टियाँ और प्राथमिक उपचार का सामान';

  @override
  String get itemBottle => 'दोबारा भरी जा सकने वाली पानी की बोतल';

  @override
  String get itemSun => 'धूप से बचाव, जैसे छाता';

  @override
  String get itemSim => 'सऊदी SIM कार्ड या रोमिंग';

  @override
  String get itemCharger => 'चार्जर और पावर बैंक';

  @override
  String get itemMoney => 'नक़द और बैंक कार्ड';

  @override
  String get itemOfflineAudio => 'ऑडियो ऑफ़लाइन सहेजें (सेटिंग)';

  @override
  String get itemRawdah => 'Nusuk में रौज़ा की ज़ियारत बुक करें';

  @override
  String get itemLearnSteps => 'गाइड में उमरा के सभी चरण पढ़ लें';

  @override
  String get itemContacts => 'ग्रुप लीडर को आपातकालीन संपर्कों में जोड़ें';

  @override
  String get itemFamily => 'यात्रा की योजना परिवार को बताएँ';

  @override
  String get openNusuk => 'Nusuk खोलें';

  @override
  String get emergencyTitle => 'आपातकालीन नंबर';

  @override
  String get emergencyInsideSaudi =>
      'जहाँ अलग से न लिखा हो, ये नंबर सऊदी अरब के अंदर काम करते हैं।';

  @override
  String get numberUnified =>
      'एकीकृत आपातकाल (मक्का, मदीना, रियाद, पूर्वी प्रांत)';

  @override
  String get numberAmbulance => 'एम्बुलेंस (रेड क्रिसेंट)';

  @override
  String get numberCivilDefense => 'नागरिक सुरक्षा (दमकल और बचाव)';

  @override
  String get numberPolice => 'पुलिस';

  @override
  String get numberHealth => 'स्वास्थ्य मंत्रालय की सलाह लाइन';

  @override
  String get numberPilgrimCare => 'हाजी सेवा केंद्र (हज और उमरा मंत्रालय)';

  @override
  String get numberPilgrimCareAbroad => 'हाजी सेवा केंद्र, विदेश से भी';

  @override
  String get myContacts => 'मेरे संपर्क';

  @override
  String get myContactsHint =>
      'ग्रुप लीडर, परिवार या आपके देश का दूतावास। केवल इसी फ़ोन पर रखे जाते हैं।';

  @override
  String get addContact => 'संपर्क जोड़ें';

  @override
  String get contactName => 'नाम';

  @override
  String get contactPhone => 'फ़ोन नंबर';

  @override
  String contactDeleteQuestion(Object name) {
    return '$name को संपर्कों से हटाएँ?';
  }

  @override
  String get call => 'कॉल करें';

  @override
  String numberCopied(Object number) {
    return 'नंबर कॉपी हुआ: $number';
  }

  @override
  String get wayBackTitle => 'वापसी का रास्ता खोजें';

  @override
  String get wayBackHint =>
      'किसी जगह के दरवाज़े पर खड़े होकर उसे सहेजें। यह बिना इंटरनेट काम करता है और इसी फ़ोन पर रहता है।';

  @override
  String get placeHotel => 'होटल';

  @override
  String get placeTent => 'ख़ेमा या मिलने की जगह';

  @override
  String get saveThisPlace => 'मैं जहाँ हूँ, उसे सहेजें';

  @override
  String get updatePlace => 'इसे मेरी मौजूदा जगह से बदलें';

  @override
  String get placeReplaceQuestion =>
      'सहेजी गई जगह को आपकी मौजूदा जगह से बदलें?';

  @override
  String placeWeakSignalQuestion(Object meters) {
    return 'सिग्नल कमज़ोर है: जगह $meters मीटर तक ग़लत हो सकती है। फिर भी सहेजें?';
  }

  @override
  String get placeDeleteQuestion => 'यह सहेजी गई जगह हटाएँ?';

  @override
  String get placeCopied => 'लोकेशन लिंक कॉपी हुआ';

  @override
  String get placeNearby => 'आप बहुत पास हैं';

  @override
  String metersAway(Object meters) {
    return '$meters मीटर दूर';
  }

  @override
  String kilometersAway(Object km) {
    return '$km किमी दूर';
  }

  @override
  String locationAccuracy(Object meters) {
    return 'आपकी लोकेशन लगभग $meters मीटर तक सटीक है';
  }

  @override
  String noCompassDirection(Object direction) {
    return 'कंपास नहीं है: $direction की ओर जाएँ';
  }

  @override
  String get tryAgain => 'फिर कोशिश करें';

  @override
  String get linkCopied => 'लिंक कॉपी हुआ';

  @override
  String counterDoneTitle(Object name) {
    return '$name पूरा हुआ';
  }

  @override
  String get counterDoneMessage => 'अल्लाह आपसे क़बूल करे।';

  @override
  String nextStepInGuide(Object step) {
    return 'गाइड में अगला: $step';
  }

  @override
  String get openGuideStep => 'यह चरण खोलें';

  @override
  String get startSaiCounter => 'सई की गिनती शुरू करें';

  @override
  String nextPillar(Object pillar) {
    return 'अगला: $pillar';
  }

  @override
  String get counterStartAgain => 'नई गिनती शुरू करें';

  @override
  String get umrahCompleteTitle => 'आपका उमरा पूरा हुआ';

  @override
  String get umrahAcceptMessage => 'अल्लाह आपका उमरा क़बूल करे।';

  @override
  String get hajjCompleteTitle => 'आपका हज पूरा हुआ';

  @override
  String get hajjAcceptMessage => 'अल्लाह आपका हज क़बूल करे।';

  @override
  String get guideClearTicks => 'अगली बार के लिए चिह्न हटाएँ';

  @override
  String get quran => 'क़ुरआन';

  @override
  String get suraList => 'सूरतें';

  @override
  String get juzList => 'पारे';

  @override
  String juzN(Object n) {
    return 'पारा $n';
  }

  @override
  String ayatCount(Object n) {
    return '$n आयतें';
  }

  @override
  String get meccan => 'मक्की';

  @override
  String get medinan => 'मदनी';

  @override
  String get searchQuran => 'सूरत या आयत खोजें';

  @override
  String ayahMatches(Object n) {
    return 'मिली आयतें: $n';
  }

  @override
  String get khatmaTitle => 'ख़त्म';

  @override
  String get khatmaStart => 'ख़त्म शुरू करें';

  @override
  String khatmaToday(Object place) {
    return 'आज $place तक पढ़ें';
  }

  @override
  String khatmaBehind(Object juz) {
    return '$juz पारे पीछे';
  }

  @override
  String khatmaDayOf(Object day, Object days) {
    return 'दिन $day / $days';
  }

  @override
  String khatmaProgress(Object percent) {
    return 'क़ुरआन का $percent% पढ़ लिया';
  }

  @override
  String get continueReading => 'पढ़ना जारी रखें';

  @override
  String get startReading => 'पढ़ना शुरू करें';

  @override
  String get khatmaStop => 'यह ख़त्म रोकें';

  @override
  String get khatmaStopQuestion => 'यह ख़त्म रोकें? आपका बुकमार्क बना रहेगा।';

  @override
  String get khatmaDone => 'ख़त्म पूरा हुआ';

  @override
  String khatmaCompleted(Object n) {
    return 'पूरे किए ख़त्म: $n';
  }

  @override
  String get khatmaNew => 'नया ख़त्म शुरू करें';

  @override
  String get playFromHere => 'इस आयत से सुनें';

  @override
  String get markStoppedHere => 'मैंने यहाँ तक पढ़ा';

  @override
  String get bookmarkHere => 'जहाँ आप रुके थे';

  @override
  String get ayahCopied => 'आयत कॉपी हुई';

  @override
  String get saveAudioFailed =>
      'कुछ ऑडियो नहीं सहेजा जा सका। इंटरनेट देखें और फिर कोशिश करें।';

  @override
  String nextSura(Object name) {
    return 'अगली: $name';
  }

  @override
  String previousSura(Object name) {
    return 'पिछली: $name';
  }

  @override
  String get sajda => 'सजदा';

  @override
  String get quranSource =>
      'क़ुरआन का पाठ: Tanzil Project (tanzil.net), उस्मानी लिपि, बिना बदलाव। तिलावत: मिशारी अल-अफ़ासी (everyayah.com)।';

  @override
  String get readerOptions => 'पढ़ने के विकल्प';

  @override
  String get viewPages => 'मुसहफ़';

  @override
  String get viewPagesHint =>
      'मदीना मुसहफ़ के पृष्ठ, पंक्ति-दर-पंक्ति। अर्थ के लिए किसी आयत को छुएँ। अक्षरों का आकार बाक़ी दो दृश्यों पर लागू होता है।';

  @override
  String get goToPage => 'पृष्ठ पर जाएँ';

  @override
  String get openPage => 'खोलें';

  @override
  String get reciters => 'क़ारी';

  @override
  String get recitationNeedsInternet =>
      'यह आयत इस क़ारी की आवाज़ में सहेजी नहीं गई है। इंटरनेट से जुड़ें, या पहले सूरत सहेजें।';

  @override
  String saveThisSura(String name) {
    return '$name सहेजें';
  }

  @override
  String get saveWholeQuran => 'पूरा क़ुरआन सहेजें';

  @override
  String saveWholeQuranConfirm(String reciter, String size) {
    return '$reciter की आवाज़ में पूरा क़ुरआन लगभग $size लेता है। Wi-Fi सबसे अच्छा है। सहेजते समय Rafik खुला रखें; रुक जाए तो अगली बार वहीं से आगे चलेगा।';
  }

  @override
  String get startSaving => 'सहेजें';

  @override
  String get stopSaving => 'रोकें';

  @override
  String savingAyat(int done, int total) {
    return '$total में से $done आयतें सहेजी गईं';
  }

  @override
  String suraSaved(String name) {
    return '$name सहेज ली गई';
  }

  @override
  String surasSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सूरतें सहेजी गईं',
      one: '1 सूरत सहेजी गई',
      zero: 'इंटरनेट से चलता है',
    );
    return '$_temp0';
  }

  @override
  String get wholeQuranSaved => 'पूरा क़ुरआन सहेजा गया';

  @override
  String get deleteAudio => 'सहेजा गया ऑडियो हटाएँ';

  @override
  String deleteAudioConfirm(String reciter) {
    return '$reciter की सहेजी गई तिलावत इस फ़ोन से हटाएँ?';
  }

  @override
  String get recitersNote =>
      'तिलावत: everyayah.com। सहेजी गई सूरत बिना इंटरनेट चलती है।';

  @override
  String get mushafSource =>
      'पृष्ठ: मदीना मुसहफ़, 1441 हिजरी संस्करण। पाठ और फ़ॉन्ट: DigitalKhatt।';

  @override
  String get viewContinuous => 'लगातार';

  @override
  String get viewByAyah => 'आयत-दर-आयत';

  @override
  String get quranScript => 'लिपि';

  @override
  String get scriptUthmani => 'उस्मानी';

  @override
  String get scriptIndopak => 'इंडो-पाक';

  @override
  String get indopakSource => 'इंडो-पाक पाठ और फ़ॉन्ट: DigitalKhatt।';

  @override
  String get meaning => 'अर्थ';

  @override
  String get meaningOff => 'केवल अरबी';

  @override
  String get meaningMissing => 'अनुवाद नहीं खुल सका। अरबी पाठ पूरा है।';

  @override
  String get textSize => 'अक्षरों का आकार';

  @override
  String editionSource(String title, String site, String version) {
    return '$title। $site से, संस्करण $version, बिना बदलाव।';
  }

  @override
  String pageN(int n) {
    return 'पृष्ठ $n';
  }

  @override
  String get saveAyah => 'आयत सहेजें';

  @override
  String get unsaveAyah => 'सहेजी गई सूची से हटाएँ';

  @override
  String get savedAyat => 'सहेजी गई';

  @override
  String get savedEmpty =>
      'अभी कोई आयत नहीं सहेजी गई। सूरत खोलें, आयत टैप करें और “आयत सहेजें” चुनें।';

  @override
  String get shareAsImage => 'चित्र के रूप में साझा करें';

  @override
  String ayahImageSaved(String filename) {
    return 'चित्र सहेजा गया: $filename';
  }

  @override
  String meaningMatches(String n) {
    return 'अनुवाद में मिला: $n';
  }

  @override
  String get worshipTitle => 'मेरी इबादत के दिन';

  @override
  String get worshipBegin => 'आज एक अमल से शुरू करें';

  @override
  String worshipStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'लगातार $n दिन',
      one: '$n दिन',
    );
    return '$_temp0';
  }

  @override
  String worshipToday(int done, int total) {
    return 'आज: $total में से $done';
  }

  @override
  String worshipCount(int done, int total) {
    return '$total में से $done';
  }

  @override
  String get worshipDeeds => 'दिन के अमल';

  @override
  String get worshipAuto =>
      'ऐप में किया अमल रफ़ीक़ ख़ुद चिह्नित करता है। बाक़ी आप ख़ुद करें।';

  @override
  String get deedPrayers => 'पाँचों नमाज़ें';

  @override
  String get deedPrayersHint => 'आपके नमाज़ रिकॉर्ड से';

  @override
  String get deedQuranHint => 'तिलावत, हिफ़्ज़ या दोहराना';

  @override
  String get deedAdhkar => 'अज़कार';

  @override
  String get deedAdhkarHint => 'सुबह, शाम या नमाज़ के बाद';

  @override
  String get deedTasbihHint => '33 या अधिक';

  @override
  String get deedKindness => 'एक नेकी';

  @override
  String get deedKindnessHint => 'सदक़ा, रिश्तेदारी, अच्छी बात';

  @override
  String get worshipRowNow => 'लगातार';

  @override
  String get worshipLongest => 'सबसे लंबा';

  @override
  String get worshipAllDays => 'कुल दिन';

  @override
  String get worshipRest =>
      'छूटा हुआ दिन खजूर से कुछ कम नहीं करता। जिन दिनों नमाज़ ज़रूरी नहीं, वे सिलसिला नहीं तोड़ते।';

  @override
  String get worshipShowCard => 'आज के पन्ने पर खजूर दिखाएँ';

  @override
  String get palmStage0 => 'बीज';

  @override
  String get palmStage1 => 'अंकुर';

  @override
  String get palmStage2 => 'पौधा';

  @override
  String get palmStage3 => 'छोटा खजूर';

  @override
  String get palmStage4 => 'ऊँचा खजूर';

  @override
  String get palmStage5 => 'फलदार खजूर';

  @override
  String palmGrown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n नेक अमलों से उगा',
      one: '$n नेक अमल से उगा',
      zero: 'अपने पहले नेक अमल से इसे लगाएँ',
    );
    return '$_temp0';
  }

  @override
  String palmGarden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'आपके बाग़ में $n पूरे खजूर',
      one: 'आपके बाग़ में $n पूरा खजूर',
    );
    return '$_temp0';
  }

  @override
  String get palmPicture =>
      'यह सिर्फ़ आपके दिनों की तस्वीर है, इसी फ़ोन में रहती है। अज्र सिर्फ़ अल्लाह के पास है।';

  @override
  String get hifzTitle => 'क़ुरआन हिफ़्ज़';

  @override
  String get hifzHint => 'रोज़ थोड़ा सा सबक़, दोहराने के साथ';

  @override
  String get hifzStart => 'हिफ़्ज़ शुरू करें';

  @override
  String get hifzGoal => 'क्या हिफ़्ज़ करना है';

  @override
  String get hifzWhole => 'पूरा क़ुरआन';

  @override
  String get hifzOneJuz => 'एक पारा';

  @override
  String get hifzOneSura => 'एक सूरह';

  @override
  String get hifzOrder => 'कहाँ से शुरू करें';

  @override
  String get hifzFromStart => 'शुरुआत से';

  @override
  String get hifzFromEnd => 'छोटी सूरतों से';

  @override
  String get hifzEachDay => 'रोज़ नया सबक़';

  @override
  String get hifzQuarterPage => '¼ पन्ना';

  @override
  String get hifzHalfPage => '½ पन्ना';

  @override
  String get hifzOnePage => '1 पन्ना';

  @override
  String get hifzTwoPages => '2 पन्ने';

  @override
  String hifzEstimate(int n, String date) {
    return 'लगभग $n दिन, $date तक। कोई दिन छूट जाए तो योजना आपका इंतज़ार करती है।';
  }

  @override
  String get hifzKnown => 'जो मुझे याद है';

  @override
  String get hifzKnownHint =>
      'जो पहले से याद है उस पर निशान लगाएँ। वह दोहराने में शामिल होगा, नए सबक़ में नहीं।';

  @override
  String hifzAllQuestion(String name) {
    return 'क्या आपको $name पूरा याद है? बाक़ी हिस्सा भी जोड़ दिया जाएगा।';
  }

  @override
  String hifzForgetQuestion(String name) {
    return 'क्या $name को याद किए हुए से हटाएँ? दोहराने की तारीख़ें मिट जाएँगी।';
  }

  @override
  String get hifzRemove => 'हटाएँ';

  @override
  String hifzPages(int n, int total) {
    return '$total में से $n पन्ने याद';
  }

  @override
  String get hifzLessThanPage => 'एक पन्ने से कम याद';

  @override
  String get hifzNew => 'आज का नया सबक़';

  @override
  String get hifzMemorize => 'हिफ़्ज़ करें';

  @override
  String get hifzNewDone => 'आज का नया सबक़ पूरा';

  @override
  String get hifzOneMore => 'एक और लें';

  @override
  String get hifzReview => 'आज का दोहराना';

  @override
  String get hifzNoReview => 'आज कुछ दोहराना नहीं';

  @override
  String hifzWaiting(int n) {
    return '$n और आने वाले दिनों के लिए';
  }

  @override
  String hifzToReview(int n) {
    return '$n दोहराने को';
  }

  @override
  String get hifzTodayDone => 'आज का काम पूरा';

  @override
  String get hifzGoalDone => 'आपको यह सब याद है। दोहराना जारी रहेगा।';

  @override
  String get hifzChange => 'योजना बदलें';

  @override
  String get hifzSave => 'योजना सहेजें';

  @override
  String get hifzStop => 'योजना रोकें';

  @override
  String get hifzStopQuestion => 'योजना रोकें? जो याद है वह दोहराने में रहेगा।';

  @override
  String get hifzRead => 'पढ़ें';

  @override
  String get hifzFirstWords => 'पहले शब्द';

  @override
  String get hifzHidden => 'छिपा हुआ';

  @override
  String get hifzTouchToShow => 'ज़बानी पढ़ें, फिर जाँचने के लिए आयत छुएँ';

  @override
  String hifzAyahHidden(int n) {
    return 'आयत $n छिपी है। दिखाने के लिए छुएँ।';
  }

  @override
  String hifzRepeatTimes(int n) {
    return '$n बार सुनें';
  }

  @override
  String get hifzRepeatOn => 'रोकने तक दोहराएँ';

  @override
  String get hifzLearned => 'मुझे याद हो गया';

  @override
  String get hifzWell => 'अच्छी तरह याद था';

  @override
  String get hifzAgain => 'जल्द फिर चाहिए';

  @override
  String hifzNext(String date) {
    return 'अगली बार दोहराना: $date';
  }

  @override
  String get hifzTeacher =>
      'जब हो सके किसी उस्ताद को सुनाएँ। ऐप ग़लतियाँ नहीं सुन सकता।';

  @override
  String get hifzJuzMap => 'पारा दर पारा आपका हिफ़्ज़';

  @override
  String get khatmaPlan => 'ख़त्म की योजना बनाएँ';

  @override
  String get khatmaPlanHint => '3 से 240 दिनों में क़ुरआन पूरा करें';

  @override
  String khatmaPagesADay(String date, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'रोज़ लगभग $pages पृष्ठ',
      one: 'रोज़ लगभग 1 पृष्ठ',
    );
    return '$_temp0, $date को पूरा';
  }

  @override
  String get khatmaStartsOver =>
      'अल-फ़ातिहा से फिर शुरू होगा। आपकी सहेजी गई आयतें बनी रहेंगी।';

  @override
  String get khatmaWithRamadan => 'रमज़ान के साथ पूरा करें';

  @override
  String get oneDayLess => 'एक दिन कम';

  @override
  String get oneDayMore => 'एक दिन ज़्यादा';

  @override
  String get ramadan => 'रमज़ान';

  @override
  String get ramadanTimetable => 'रमज़ान की समय-सारिणी';

  @override
  String ramadanInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'रमज़ान $n दिन में अपेक्षित है',
      one: 'रमज़ान कल अपेक्षित है',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int n) {
    return 'रमज़ान का दिन $n';
  }

  @override
  String get suhoorEnds => 'सहरी समाप्त';

  @override
  String get iftar => 'इफ़्तार';

  @override
  String get imsak => 'इम्साक';

  @override
  String get showImsakTitle => 'इम्साक दिखाएँ';

  @override
  String get showImsakHint =>
      'एहतियात के लिए फ़ज्र से 10 मिनट पहले। रोज़ा फ़ज्र से ही शुरू होता है।';

  @override
  String ramadanBegins(String date) {
    return 'पहला दिन: $date';
  }

  @override
  String get ramadanMoonHint =>
      'पहले से गणना की गई है। यदि आपका देश कोई और दिन घोषित करे, तो यहाँ बदलें। हिजरी तारीख़ पूरे ऐप में बदल जाएगी।';

  @override
  String get oneDayEarlier => 'एक दिन पहले';

  @override
  String get oneDayLater => 'एक दिन बाद';

  @override
  String get ramadanLastDay => '30वाँ रोज़ा तभी है जब 29 को चाँद न दिखे।';

  @override
  String get ramadanKhatma => 'रोज़ एक पारा पढ़ें';

  @override
  String get ramadanKhatmaHint => 'पढ़ने के लिए समय-सारिणी में पारा टैप करें।';

  @override
  String get dayColumn => 'दिन';

  @override
  String khatmaDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get khatmaTodayDone => 'आज का पाठ पूरा हुआ';

  @override
  String get ramadanPlanTab => 'योजना';

  @override
  String get ramadanTimesTab => 'समय-सारणी';

  @override
  String get ramadanPrepare => 'रमज़ान की तैयारी करें';

  @override
  String ramadanPlanDone(int done, int total) {
    return '$total में से $done पूरे';
  }

  @override
  String get ramadanPlanPrivate =>
      'ये निशान सिर्फ़ आपके लिए हैं। ख़ाली छोड़ा हुआ छूटा नहीं गिना जाता।';

  @override
  String get ramadanEachDay => 'हर दिन थोड़ा';

  @override
  String get ramadanEachDayNote =>
      'अल्लाह को सबसे प्यारा अमल वह है जो हमेशा किया जाए, चाहे थोड़ा हो।';

  @override
  String get ramadanBefore => 'महीने से पहले';

  @override
  String get ramadanPlanAdd => 'अपना जोड़ें';

  @override
  String get ramadanPlanAddHint => 'जैसे: माता-पिता को फ़ोन करना';

  @override
  String get ramadanPlanRemove => 'इसे हर दिन से हटाएँ?';

  @override
  String nightBegins(int n) {
    return 'आज शाम से रात $n शुरू होगी';
  }

  @override
  String get taskFast => 'रोज़ा';

  @override
  String get taskFastNote =>
      'बीमार या सफ़र में हों तो दूसरे दिनों में क़ज़ा करें।';

  @override
  String get taskPrayers => 'पाँचों नमाज़ें वक़्त पर';

  @override
  String taskPrayersMarked(int n) {
    return '5 में से $n पर अदा का निशान';
  }

  @override
  String get taskQuran => 'क़ुरआन की तिलावत';

  @override
  String get taskAdhkar => 'सुबह-शाम के अज़कार';

  @override
  String get taskVoluntary => 'आज नफ़्ल रोज़ा';

  @override
  String get taskVoluntaryNote =>
      'रमज़ान से एक-दो दिन पहले रोज़ा न रखें, सिवाय इसके कि वह आपकी आदत का दिन हो।';

  @override
  String get taskIftarDua => 'इफ़्तार की दुआ';

  @override
  String get taskNight => 'तरावीह या रात की नमाज़';

  @override
  String get taskNightNote =>
      'जो ईमान और सवाब की उम्मीद के साथ रमज़ान में क़ियाम करे, उसके पिछले गुनाह माफ़ कर दिए जाते हैं।';

  @override
  String get taskCharity => 'कुछ सदक़ा दें';

  @override
  String get taskCharityNote =>
      'नबी ﷺ सबसे ज़्यादा सख़ी थे, और रमज़ान में सबसे बढ़कर।';

  @override
  String get taskQadr => 'लैलतुल क़द्र की तलाश';

  @override
  String get taskQadrNote =>
      'इसे आख़िरी दस की ताक़ रातों में तलाश करें, और कहें:';

  @override
  String get taskQadrDua =>
      'ऐ अल्लाह, तू माफ़ करने वाला है, माफ़ी को पसंद करता है, तो मुझे माफ़ कर दे।';

  @override
  String get taskZakat => 'सदक़ा-ए-फ़ित्र';

  @override
  String get taskZakatNote =>
      'ईद की नमाज़ के लिए निकलने से पहले, छोटे-बड़े सबकी तरफ़ से।';

  @override
  String get prepMakeUp => 'पिछले रमज़ान के क़ज़ा रोज़े रखें';

  @override
  String get prepMakeUpNote =>
      'आइशा रज़ियल्लाहु अन्हा अपने क़ज़ा रोज़े शाबान में रखती थीं।';

  @override
  String get prepTimes => 'अपने शहर का समय देख लें';

  @override
  String get prepDoctor => 'दवा और रोज़े के बारे में डॉक्टर से पूछें';

  @override
  String get prepDuas => 'जो दुआएँ माँगनी हैं लिख लें';

  @override
  String get prepCharity => 'सदक़े और इफ़्तार कराने के लिए अलग रखें';

  @override
  String get prepCharityNote =>
      'जो रोज़ेदार को इफ़्तार कराए, उसे उसी के बराबर अज्र मिलता है।';

  @override
  String get ayahImageAction => 'तस्वीर या वॉलपेपर';

  @override
  String get cardSquare => 'चौकोर';

  @override
  String get cardStory => 'स्टोरी';

  @override
  String get cardLock => 'लॉक स्क्रीन';

  @override
  String get cardBackground => 'पृष्ठभूमि';

  @override
  String get cardTextSize => 'अक्षरों का आकार';

  @override
  String get cardMeaning => 'अर्थ दिखाएँ';

  @override
  String get cardMeaningNoRoom => 'लॉक स्क्रीन पर अर्थ के लिए जगह नहीं है।';

  @override
  String get cardTooLong => 'यह आयत लॉक स्क्रीन के लिए बहुत लंबी है।';

  @override
  String get lockSet => 'लॉक स्क्रीन पर लगाएँ';

  @override
  String get lockAsk => 'लॉक स्क्रीन की मौजूदा तस्वीर बदलें?';

  @override
  String get lockDone => 'आपकी लॉक स्क्रीन बदल गई।';

  @override
  String get lockFailed =>
      'फ़ोन ने इजाज़त नहीं दी। तस्वीर सहेजें, फिर फ़ोन की वॉलपेपर सेटिंग में चुनें।';

  @override
  String get lockByHand =>
      'तस्वीर सहेजें, फिर फ़ोन की वॉलपेपर सेटिंग में चुनें।';

  @override
  String get bgCloth => 'काला कपड़ा';

  @override
  String get bgMarble => 'सफ़ेद संगमरमर';

  @override
  String get bgKaaba => 'काबा';

  @override
  String get bgStars => 'रात का आसमान';

  @override
  String get bgLanterns => 'फ़ानूस';

  @override
  String get bgDunes => 'रेत के टीले';

  @override
  String get bgMist => 'धुंध भरी पहाड़ियाँ';

  @override
  String get bgSea => 'समुद्र';

  @override
  String get greetingCards => 'बधाई कार्ड';

  @override
  String get greetingCardsHint => 'रमज़ान, ईद, हज और उमरा के लिए';

  @override
  String get greetingMessage => 'संदेश';

  @override
  String get greetingFrom => 'आपका नाम (वैकल्पिक)';

  @override
  String get greetingOther => 'दूसरा संदेश';

  @override
  String get greetingFriday => 'जुमा';

  @override
  String get greetingThanks => 'शुक्रिया';

  @override
  String get greetRamadan1 =>
      'अल्लाह हमें आफ़ियत के साथ रमज़ान तक पहुँचाए और हमारे रोज़े और नमाज़ें क़बूल करे।';

  @override
  String get greetRamadan2 => 'आपको और आपके घरवालों को रमज़ान मुबारक।';

  @override
  String get greetEid => 'अल्लाह हमसे और आपसे क़बूल फ़रमाए।';

  @override
  String get greetEidFitr2 =>
      'आपको और आपके घरवालों को ईद की ख़ुशियाँ मुबारक। ये ख़ुशियाँ बनी रहें।';

  @override
  String get greetEidAdha2 => 'अल्लाह आपकी क़ुर्बानी और नेक आमाल क़बूल करे।';

  @override
  String get greetHajj1 =>
      'अल्लाह आपका हज क़बूल करे, आपको बख़्श दे और सलामती से घर लाए।';

  @override
  String get greetHajj2 => 'अरफ़ा के दिन अपनी दुआओं में हमें याद रखें।';

  @override
  String get greetUmrah1 => 'अल्लाह आपका उमरा क़बूल करे और फिर अपने घर बुलाए।';

  @override
  String get greetUmrah2 => 'काबा के पास अपनी दुआओं में हमें याद रखें।';

  @override
  String get greetFriday1 => 'आज नबी ﷺ पर ज़्यादा से ज़्यादा दुरूद भेजें।';

  @override
  String get greetFriday2 =>
      'आज दुआ क़बूल होने की एक घड़ी है। दुआ में हमें याद रखें।';

  @override
  String get greetThanks1 => 'अल्लाह आपको बेहतर बदला दे।';

  @override
  String get greetThanks2 =>
      'आपकी मेहरबानी का शुक्रिया। अल्लाह आपको और आपके घरवालों को बरकत दे।';

  @override
  String get azanAlertsTitle => 'अज़ान और नमाज़ की सूचनाएँ';

  @override
  String get azanAlertsSubtitle =>
      '100% ऑफ़लाइन अज़ान और नमाज़ से पहले के रिमाइंडर, डिवाइस पर ही गणना।';

  @override
  String get azanMasterToggle => 'नमाज़ के समय अज़ान चालू करें';

  @override
  String get azanPrayersLabel => 'नमाज़ें';

  @override
  String get prePrayerReminder => 'अगली नमाज़ से पहले याद दिलाएँ';

  @override
  String get prePrayerOff => 'बंद';

  @override
  String prePrayerMins(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get muadhinVoiceLabel => 'अज़ान की आवाज़ (मुअज़्ज़िन)';

  @override
  String get muadhinMakkah => 'मक्का · शैख़ अली मुल्ला';

  @override
  String get muadhinMadinah => 'मदीना · शैख़ इसाम बुख़ारी';

  @override
  String get muadhinAlafasy => 'शैख़ मिशारी अल-अफ़ासी';

  @override
  String get muadhinAbdulBasit => 'शैख़ अब्दुल बासित';

  @override
  String get muadhinRifat => 'शैख़ मुहम्मद रिफ़अत';

  @override
  String get previewAzan => 'सुनें';

  @override
  String get stopAzan => 'रोकें';

  @override
  String get testAzanBtn => 'अज़ान जाँचें';

  @override
  String get azanTestStarted =>
      'अज़ान की जाँच चल रही है… चुप करने के लिए सूचना में रोकें टैप करें।';

  @override
  String get azanTestStartedIphone =>
      'अज़ान का अलर्ट 5 सेकंड में आएगा। असल जैसा आज़माने के लिए फ़ोन लॉक करें।';

  @override
  String get azanIphoneNote =>
      'iPhone पर अलर्ट में अज़ान का शुरुआती हिस्सा बजता है, क्योंकि Apple अलर्ट की आवाज़ 30 सेकंड तक सीमित रखता है। पूरी अज़ान सुनने के लिए अलर्ट पर टैप करें। अलर्ट जारी रखने के लिए हर कुछ दिन में Rafik खोलें।';

  @override
  String get trackerTitle => 'मेरी नमाज़ें';

  @override
  String get trackerHint => 'नमाज़ पढ़ लेने के बाद उसे छुएँ';

  @override
  String get trackerPrivate => 'केवल इसी फ़ोन में रहता है।';

  @override
  String get trackerPrayed => 'पढ़ ली';

  @override
  String get trackerMissed => 'छूट गई';

  @override
  String get trackerNotYet => 'अभी समय नहीं हुआ';

  @override
  String get trackerNotRequired => 'फ़र्ज़ नहीं';

  @override
  String get trackerNotMarked => 'निशान नहीं लगा';

  @override
  String get trackerDayOff => 'इस दिन मुझ पर नमाज़ फ़र्ज़ नहीं है';

  @override
  String get trackerDayOffHint =>
      'जैसे माहवारी के दौरान। दिन की बाक़ी नमाज़ें क़ज़ा में नहीं जुड़तीं।';

  @override
  String get trackerPreviousWeek => 'पिछला हफ़्ता';

  @override
  String get trackerNextWeek => 'अगला हफ़्ता';

  @override
  String get qadaTitle => 'क़ज़ा नमाज़ें';

  @override
  String get qadaEmpty =>
      'अभी कुछ नहीं। जिस नमाज़ को आप छूटी हुई लिखें वह यहाँ जुड़ जाती है।';

  @override
  String get qadaMadeUp => 'एक क़ज़ा पढ़ी';

  @override
  String get qadaAddPeriod => 'अवधि जोड़ें';

  @override
  String get qadaAddPeriodHint =>
      'कितने दिन? हर दिन पाँचों नमाज़ों में से एक-एक जोड़ता है। हिजरी साल में लगभग 354 दिन होते हैं।';

  @override
  String get qadaCorrect => 'संख्या ठीक करें';

  @override
  String get qadaAdvice =>
      'लंबी अवधि की नमाज़ों की क़ज़ा के बारे में उलमा में मतभेद है। अपने मामले में किसी आलिम से पूछें।';

  @override
  String get hijriCalendar => 'हिजरी कैलेंडर';

  @override
  String get calendarToday => 'आज';

  @override
  String get calendarPreviousMonth => 'पिछला महीना';

  @override
  String get calendarNextMonth => 'अगला महीना';

  @override
  String get calendarFast => 'मुस्तहब रोज़ा';

  @override
  String get calendarOccasion => 'ख़ास दिन';

  @override
  String get calendarComingUp => 'आने वाले दिन';

  @override
  String get calendarTomorrow => 'कल';

  @override
  String calendarInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दिन बाद',
      one: '$n दिन बाद',
    );
    return '$_temp0';
  }

  @override
  String get calendarCorrection => 'हिजरी तारीख़ ठीक करें';

  @override
  String get calendarDayForward => 'तारीख़ एक दिन आगे करें';

  @override
  String get calendarDayBack => 'तारीख़ एक दिन पीछे करें';

  @override
  String sourceMuslim(int n) {
    return 'सहीह मुस्लिम $n';
  }

  @override
  String sourceBukhari(int n) {
    return 'सहीह बुख़ारी $n';
  }

  @override
  String sourceTirmidhi(int n) {
    return 'जामेअ तिर्मिज़ी $n';
  }

  @override
  String get dayNewYear => 'हिजरी नया साल';

  @override
  String get dayNewYearNote => 'हिजरी साल का पहला दिन।';

  @override
  String get dayTasua => 'तासूआ';

  @override
  String get dayTasuaNote =>
      'नबी ﷺ ने अगले साल 9 तारीख़ का रोज़ा रखने का इरादा किया था।';

  @override
  String get dayAshura => 'आशूरा';

  @override
  String get dayAshuraNote =>
      'उम्मीद है कि इसका रोज़ा पिछले साल के गुनाहों का कफ़्फ़ारा बने।';

  @override
  String get dayRamadanNote => 'रोज़ों का महीना।';

  @override
  String get dayLastTen => 'रमज़ान की आख़िरी दस रातें';

  @override
  String get dayLastTenNote =>
      'इनमें शब-ए-क़द्र तलाश की जाती है। पहली रात 20 तारीख़ की शाम से शुरू होती है।';

  @override
  String get dayEidFitr => 'ईद-उल-फ़ित्र';

  @override
  String get dayEidNote => 'ईद के दिन रोज़ा रखना जायज़ नहीं है।';

  @override
  String get daySixShawwal => 'शव्वाल के छह रोज़े';

  @override
  String get daySixShawwalNote =>
      'जिसने रमज़ान के रोज़े रखे और उसके बाद शव्वाल के छह रोज़े रखे, उसने मानो हमेशा रोज़े रखे। इनका लगातार होना ज़रूरी नहीं।';

  @override
  String get dayDhulHijjah => 'ज़ुलहिज्जा के पहले दस दिन';

  @override
  String get dayDhulHijjahNote => 'इनमें नेक अमल बाक़ी सभी दिनों से बेहतर हैं।';

  @override
  String get dayTarwiyah => 'यौम-ए-तरविया';

  @override
  String get dayTarwiyahNote => 'हाजी मिना जाते हैं।';

  @override
  String get dayArafah => 'यौम-ए-अरफ़ा';

  @override
  String get dayArafahNote =>
      'उम्मीद है कि इसका रोज़ा पिछले और अगले साल के गुनाहों का कफ़्फ़ारा बने। नबी ﷺ ने अरफ़ात में ठहरने के दौरान यह रोज़ा नहीं रखा।';

  @override
  String get dayEidAdha => 'ईद-उल-अज़हा';

  @override
  String get dayTashriq => 'अय्याम-ए-तशरीक़';

  @override
  String get dayTashriqNote =>
      'खाने-पीने के दिन। इनमें केवल वही हाजी रोज़ा रख सकता है जिसे क़ुर्बानी का जानवर न मिले।';

  @override
  String get fastWeekly => 'सोमवार और जुमेरात';

  @override
  String get fastWeeklyNote =>
      'नबी ﷺ सोमवार और जुमेरात के रोज़े का एहतिमाम करते थे।';

  @override
  String get fastWhite => 'अय्याम-ए-बीज़';

  @override
  String get fastWhiteNote => 'हिजरी महीने की 13, 14 और 15 तारीख़।';

  @override
  String get fastSpecial => 'अरफ़ा, आशूरा और शव्वाल';

  @override
  String get fastSpecialNote =>
      'अरफ़ा, तासूआ और आशूरा से पहले, और छह रोज़ों के लिए ईद-उल-फ़ित्र की शाम।';

  @override
  String get fastReminders => 'रोज़े के रिमाइंडर';

  @override
  String get fastRemindersHint =>
      'एक शाम पहले, ताकि आप नीयत और सहरी की तैयारी कर सकें।';

  @override
  String get fastRemindersPhone => 'रिमाइंडर Android ऐप में आते हैं।';

  @override
  String get fastReminderTime => 'रिमाइंडर का समय';

  @override
  String get khatmaDailyReminder => 'रोज़ाना ख़त्म रिमाइंडर';

  @override
  String get khatmaReminderHint =>
      'आज का क़ुरआन लक्ष्य पूरा न हुआ हो तो याद दिलाता है।';

  @override
  String khatmaRemainingJuz(Object juz) {
    return '$juz पारा';
  }

  @override
  String get shareAppBtn => 'Rafik दूसरों से साझा करें';

  @override
  String get shareAppSubtitle =>
      'यह मुफ़्त, बिना विज्ञापन का ऑफ़लाइन साथी परिवार और दोस्तों से साझा करें।';

  @override
  String shareAppMessage(int count) {
    return 'Rafik आज़माएँ: रोज़ाना, उमरा और हज (100% मुफ़्त और ऑफ़लाइन) — क़ुरआन करीम, ख़त्म, $count दुआएँ, नमाज़ के समय, अज़ान और हाजियों की गाइड:\nAndroid: https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nWeb: https://umrah-duas-companion.web.app';
  }

  @override
  String get shareAppCopied => 'ऐप का न्योता और लिंक कॉपी हुए ✓';

  @override
  String get sectionAfterPrayerAdhkar => 'नमाज़ के बाद के अज़कार';

  @override
  String get afterPrayerPill => 'नमाज़ के बाद';

  @override
  String get afterPrayerSwitched => 'नमाज़ के बाद के अज़कार चुने गए';

  @override
  String get guideNextStop => 'अगला पड़ाव';

  @override
  String get guidePrevStop => 'पिछला';

  @override
  String get guideDoneNext => 'हो गया · अगला पड़ाव';

  @override
  String get navToday => 'आज';

  @override
  String get navPilgrimage => 'हज-उमरा';

  @override
  String get navPrayer => 'नमाज़';

  @override
  String get umrahHajjTitle => 'उमरा और हज';

  @override
  String get prayerQiblaTitle => 'नमाज़ और क़िबला';

  @override
  String get hajjLabel => 'हज';

  @override
  String stepsDone(Object done, Object total) {
    return '$total में से $done पूरे';
  }

  @override
  String inHoursMinutes(Object h, Object m) {
    return '$h घं $m मि में';
  }

  @override
  String inMinutes(Object m) {
    return '$m मि में';
  }

  @override
  String get forRightNow => 'इस समय के लिए';

  @override
  String adhkarCount(Object n) {
    return '$n अज़कार';
  }

  @override
  String get startAdhkar => 'शुरू करें';

  @override
  String get guidePromoTitle => 'उमरा और हज, क़दम-दर-क़दम';

  @override
  String get guidePromoBody => 'हर पड़ाव अपनी दुआ के साथ, ऑफ़लाइन';

  @override
  String get yourNextStep => 'आपका अगला चरण';

  @override
  String get tasbihTitle => 'तस्बीह';

  @override
  String tasbihToday(Object n) {
    return 'आज: $n';
  }

  @override
  String get tasbihTap => 'गिनने के लिए यहाँ कहीं भी टैप करें';

  @override
  String get tasbihTarget => 'एक दौर की गिनती';

  @override
  String get tasbihNoTarget => 'कोई सीमा नहीं';

  @override
  String tasbihRounds(Object n) {
    return 'दौर: $n';
  }

  @override
  String get tasbihResetQuestion => 'इस ज़िक्र की आज की गिनती शून्य करें?';

  @override
  String qiblaBearingShort(Object degrees, Object direction) {
    return '$degrees° $direction';
  }

  @override
  String get adjustTimes => 'समय ठीक करें';

  @override
  String get adjustTimesHint =>
      'किसी नमाज़ को कुछ मिनट आगे या पीछे करके अपनी मस्जिद की समय-सारिणी से मिलाएँ। अज़ान, रिमाइंडर और विजेट इन्हीं समयों पर चलते हैं। यह आपके मौजूदा शहर के लिए सहेजा जाता है।';

  @override
  String get minutesEarlier => '1 मिनट पहले';

  @override
  String get minutesLater => '1 मिनट बाद';

  @override
  String minutesSigned(Object n) {
    return '$n मिनट';
  }

  @override
  String get adjustReset => 'सभी शून्य करें';

  @override
  String get setLocation => 'अपनी लोकेशन चुनें';

  @override
  String get setLocationHint => 'ये मक्का के समय हैं।';

  @override
  String get sebhaCustomize => 'तस्बीह का रूप';

  @override
  String get sebhaShape => 'दाने का आकार';

  @override
  String get sebhaColor => 'रंग';

  @override
  String get sebhaRound => 'गोल';

  @override
  String get sebhaOval => 'अंडाकार';

  @override
  String get sebhaFaceted => 'पहलूदार';

  @override
  String get sebhaWood => 'ज़ैतून की लकड़ी';

  @override
  String get sebhaAmber => 'कहरुवा';

  @override
  String get sebhaCarnelian => 'अक़ीक़';

  @override
  String get sebhaEmerald => 'पन्ना';

  @override
  String get sebhaOnyx => 'गोमेद';

  @override
  String get sebhaPearl => 'मोती';

  @override
  String get findDoor => 'सबसे नज़दीकी दरवाज़ा';

  @override
  String get placesToVisit => 'ज़ियारत की जगहें';

  @override
  String get cityMakkah => 'मक्का';

  @override
  String get cityMadinah => 'मदीना';

  @override
  String get haramName => 'मस्जिद अल-हराम';

  @override
  String get nabawiName => 'मस्जिद नबवी';

  @override
  String gateNumber(Object number) {
    return 'दरवाज़ा $number';
  }

  @override
  String get womenEntrance => 'महिलाओं का प्रवेश द्वार';

  @override
  String get allDoors => 'सभी दरवाज़े';

  @override
  String get otherDoorsNearby => 'आपके पास के अन्य';

  @override
  String get rawdahTitle => 'रौज़ा शरीफ़';

  @override
  String get rawdahHint =>
      'प्रवेश के लिए Nusuk परमिट चाहिए। पुरुषों और महिलाओं के समय और दरवाज़े अलग हैं।';

  @override
  String get farFromMosque => 'आप अभी इस मस्जिद के पास नहीं हैं।';

  @override
  String get noDoorData =>
      'इस मस्जिद के दरवाज़ों की जगहें अभी ऐप में नहीं हैं।';

  @override
  String get weakGpsHint => 'यहाँ GPS कमज़ोर है। दरवाज़े पर लिखा नंबर देखें।';

  @override
  String get doorsHint =>
      'बिना इंटरनेट काम करता है। आपकी लोकेशन इसी फ़ोन पर रहती है।';

  @override
  String get openInMaps => 'Maps में खोलें';

  @override
  String get mapLinkCopied => 'नक़्शे का लिंक कॉपी हुआ';

  @override
  String get placesHint => 'जाने से पहले प्रवेश और समय की जानकारी ले लें।';

  @override
  String get todayDoorDetail => 'दरवाज़े और रौज़ा';

  @override
  String get todayPlacesDetail => 'मक्का और मदीना';

  @override
  String get mapDataCredit =>
      'नक़्शा डेटा © OpenStreetMap योगदानकर्ता, Overture Maps Foundation';

  @override
  String get walkingDirections => 'Maps में पैदल रास्ता';

  @override
  String get courtyardGate => 'सहन का दरवाज़ा';

  @override
  String get lostCard => 'मैं रास्ता भूल गया';

  @override
  String get lostCardHint => 'आपके होटल और संपर्कों वाला अरबी कार्ड';

  @override
  String get lostCardMeaning =>
      'इसमें लिखा है: मैं रास्ता भटक गया हूँ। कृपया मेरी मदद करें।';

  @override
  String get lostCardEmpty =>
      'अपना होटल और एक संपर्क जोड़ें, ताकि मदद करने वाला जान सके कि आपको कहाँ ले जाना है और किसे फ़ोन करना है।';

  @override
  String get lostCardFill => 'कार्ड भरें';

  @override
  String get lostCardEdit => 'कार्ड बदलें';

  @override
  String get lostCardEditHint =>
      'आपकी मदद करने वाले इसे पढ़ेंगे। हो सके तो होटल का नाम और पता उसके अपने कार्ड से अरबी में लिखें। कमरा नंबर न लिखें।';

  @override
  String get lostCardHotel => 'होटल का नाम';

  @override
  String get lostCardAddress => 'होटल का पता या नज़दीकी पहचान';

  @override
  String get lostCardHotelPhone => 'होटल का फ़ोन';

  @override
  String get lostCardGroup => 'ग्रुप या क़ाफ़िले का नाम';

  @override
  String get lostCardName => 'आपका नाम';

  @override
  String get lostCardMapHint =>
      'कार्ड में नक़्शे का बटन जोड़ने के लिए, होटल के दरवाज़े पर रहते हुए उसे वापसी में सहेजें।';

  @override
  String get lostCardShow => 'कार्ड दिखाएँ';

  @override
  String get backupTitle => 'बैकअप फ़ाइल';

  @override
  String get backupHint =>
      'नया फ़ोन ले रहे हैं? अपने संपर्क, होटल, ख़त्म, सहेजी दुआएँ और सेटिंग एक फ़ाइल में सहेजें, फिर नए फ़ोन पर बहाल करें। फ़ाइल जिसके पास हो वह उसे पढ़ सकता है, इसलिए उसे निजी रखें।';

  @override
  String get backupSave => 'बैकअप सहेजें';

  @override
  String get backupRestore => 'बहाल करें';

  @override
  String get backupSaved => 'बैकअप सहेजा गया';

  @override
  String get backupSaveFailed =>
      'बैकअप नहीं सहेजा गया। दूसरा फ़ोल्डर चुनें और फिर कोशिश करें।';

  @override
  String backupRestoreQuestion(String date) {
    return '$date का बैकअप बहाल करें? यह इस फ़ोन के संपर्क, प्रगति और सेटिंग की जगह ले लेगा।';
  }

  @override
  String get backupRestored => 'बैकअप बहाल हुआ';

  @override
  String get backupNotValid =>
      'यह फ़ाइल Rafik का बैकअप नहीं है या ख़राब है। कुछ नहीं बदला गया।';

  @override
  String get backupTooNew =>
      'यह बैकअप Rafik के नए संस्करण का है। ऐप अपडेट करें, फिर इसे बहाल करें।';

  @override
  String get backupRestoreFailed =>
      'बैकअप बहाल नहीं हो सका। आपका डेटा पहले जैसा ही है।';

  @override
  String get guidanceTitle => 'अहकाम और मार्गदर्शन';

  @override
  String get guidanceDraft => 'मसौदा, अभी किसी आलिम ने नहीं जाँचा';

  @override
  String get guidanceDraftBody =>
      'इस पर भरोसा न करें। योग्य समीक्षक की मंज़ूरी तक प्रकाशित ऐप इसे छिपाए रखता है।';

  @override
  String get guidanceAvoid => 'बचें';

  @override
  String get guidanceDiffer => 'उलमा में मतभेद';

  @override
  String get guidanceMistake => 'ग़लती';

  @override
  String get guidanceInstead => 'इसके बजाय';

  @override
  String get guidanceSources => 'स्रोत';

  @override
  String get guidanceAskScholar =>
      'यह सामान्य मार्गदर्शन है। अपने मामले के लिए किसी आलिम या अपने ग्रुप के गाइड से पूछें।';

  @override
  String get guidanceLinkCopied => 'लिंक कॉपी हुआ';

  @override
  String get hajjTypeQuestion => 'आप कौन सा हज कर रहे हैं?';

  @override
  String get hajjTypeCompare => 'तीनों क़िस्मों की तुलना करें';

  @override
  String get drawingReplay => 'रास्ता फिर से देखने के लिए चित्र को छुएँ';

  @override
  String get sectionSleep => 'नींद';

  @override
  String get sectionTravel => 'सफ़र';

  @override
  String get sectionFood => 'खाना';

  @override
  String get sectionFasting => 'सहरी और इफ़्तार';

  @override
  String get duaMomentSuhoor => 'सहरी का समय';

  @override
  String get duaMomentIftar => 'इफ़्तार';

  @override
  String get duaMomentSleep => 'सोने से पहले';

  @override
  String get duaDailyAdhkar => 'रोज़ के अज़कार';

  @override
  String get duaTimes => 'आपके दिन भर में';

  @override
  String get duaGroupWorship => 'उमरा, क़ुरआन और सुन्नत';

  @override
  String get duaGroupPeople => 'दूसरों के लिए दुआ';

  @override
  String duaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दुआएँ',
      one: '$n दुआ',
    );
    return '$_temp0';
  }

  @override
  String get duaContinue => 'जहाँ रुके थे वहाँ से जारी रखें';

  @override
  String get duaAllSections => 'सभी दुआएँ';

  @override
  String get duaList => 'सूची';

  @override
  String get duaAbout => 'इस दुआ के बारे में';

  @override
  String get duaAboutSource => 'स्रोत';

  @override
  String get duaWasiyyaHint =>
      'वे दुआएँ जो परिवार और दोस्तों ने आपसे करने को कहीं';

  @override
  String get duaRamadanLink => 'सहरी और इफ़्तार की दुआएँ';

  @override
  String get sourceAdapted => 'रूपांतरित';

  @override
  String get sourceWeak => 'कमज़ोर सनद';

  @override
  String get tafsir => 'तफ़सीर';

  @override
  String get tafsirRead => 'इस आयत की तफ़सीर पढ़ें';

  @override
  String get tafsirChoose => 'तफ़सीर चुनें';

  @override
  String tafsirOtherLanguage(Object language) {
    return 'आपकी भाषा में अभी ऐसी कोई तफ़सीर नहीं है जिसे ऐप प्रकाशित कर सकें। यह दूसरी भाषा में है: $language। आप कोई और भाषा चुन सकते हैं।';
  }

  @override
  String tafsirSharedText(Object ayah) {
    return 'इस तफ़सीर में इस आयत का अलग पाठ नहीं है। यहाँ $ayah का पाठ दिखाया गया है।';
  }

  @override
  String get tafsirMissing => 'तफ़सीर नहीं खुल सकी।';

  @override
  String get wordMeanings => 'शब्दों के अर्थ';

  @override
  String get previousAyah => 'पिछली आयत';

  @override
  String get nextAyah => 'अगली आयत';

  @override
  String sourceVersion(Object site, Object version) {
    return '$site, संस्करण $version';
  }

  @override
  String get namesTitle => 'अल्लाह के 99 नाम';

  @override
  String get namesHint => 'उनके अर्थ और क़ुरआन में उनके स्थान';

  @override
  String get namesListNote =>
      'यह सूची जामे तिर्मिज़ी (3507) की है। हदीस के विद्वानों के अनुसार इसे एक रावी ने जमा किया, इसलिए दूसरी सूचियाँ अलग हैं।';

  @override
  String get hadithTitle => 'हदीस संग्रह';

  @override
  String get hadithHint => 'विषय के अनुसार हदीसें, व्याख्या सहित';

  @override
  String get hadithSaved => 'सहेजी गई हदीसें';

  @override
  String get hadithSave => 'हदीस सहेजें';

  @override
  String get hadithUnsave => 'सहेजे गए से हटाएँ';

  @override
  String get hadithExplanation => 'व्याख्या';

  @override
  String get hadithLessons => 'हदीस की सीख';

  @override
  String get hadithOtherLanguage =>
      'इस हदीस का अनुवाद अभी आपकी भाषा में नहीं है, इसलिए अरबी में दिखाई गई है।';

  @override
  String get hadithMissing => 'हदीसें नहीं खुल सकीं।';

  @override
  String get nameInAyah => 'क़ुरआन में';

  @override
  String get nameSenseInAyah => 'क़ुरआन में इसका अर्थ';

  @override
  String get nameInHadith => 'हदीस में';

  @override
  String get nameOnlyInList =>
      'इस नाम के लिए हमें कोई आयत नहीं मिली; यह सूची से है।';

  @override
  String get openAyah => 'आयत खोलें';

  @override
  String get learnTitle => 'पढ़ें और सीखें';

  @override
  String get searchApp => 'पूरे ऐप में खोजें';

  @override
  String get searchAppHint => 'आयत, दुआ, हदीस, रस्म या टूल';

  @override
  String get searchInApp => 'ऐप में';

  @override
  String get searchAyat => 'आयतें';

  @override
  String get searchMeaning => 'क़ुरआन का अनुवाद';

  @override
  String get searchGuide => 'रस्में और मार्गदर्शन';

  @override
  String searchShowAll(Object n) {
    return 'सभी दिखाएँ ($n)';
  }

  @override
  String searchNothing(Object query) {
    return '“$query” के लिए कुछ नहीं मिला';
  }

  @override
  String get searchNothingHint => 'छोटा या कोई दूसरा शब्द आज़माएँ।';

  @override
  String get reciterSearch => 'नाम से खोजें';

  @override
  String get reciterAll => 'सभी';

  @override
  String get reciterMurattal => 'मुरत्तल';

  @override
  String get reciterMujawwad => 'मुजव्वद';

  @override
  String get reciterTeaching => 'शिक्षण';

  @override
  String get reciterYours => 'आपके क़ारी';

  @override
  String get reciterFavourite => 'पसंदीदा में जोड़ें';

  @override
  String get reciterUnfavourite => 'पसंदीदा से हटाएँ';

  @override
  String get reciterNoFavourites =>
      'अभी कोई पसंदीदा नहीं। क़ारी के पास वाले तारे को छुएँ।';

  @override
  String get reciterNotFound => 'कोई क़ारी नहीं मिला।';

  @override
  String get reciterNothingSaved => 'अभी कुछ भी सहेजा नहीं गया।';

  @override
  String reciterPlay(String name) {
    return '$name चलाएँ';
  }
}
