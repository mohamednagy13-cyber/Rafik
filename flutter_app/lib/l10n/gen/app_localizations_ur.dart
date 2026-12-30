// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get small => 'چھوٹا';

  @override
  String get middle => 'درمیانہ';

  @override
  String get aqabah => 'عقبہ';

  @override
  String get confirmReset => 'ری سیٹ کی تصدیق';

  @override
  String resetTheCurrentCounterOf(Object activeLapCount) {
    return 'موجودہ کاؤنٹر ($activeLapCount از 7) ری سیٹ کریں؟';
  }

  @override
  String get cancel => 'منسوخ';

  @override
  String get reset => 'ری سیٹ';

  @override
  String allahuAkbarPebbleOf7(Object before) {
    return 'اللہ اکبر — کنکری $before از 7';
  }

  @override
  String countedLapOf7(Object before) {
    return 'چکر $before از 7 شمار ہوا';
  }

  @override
  String get gpsLapTitle => 'GPS سے چکر گنیں';

  @override
  String get gpsLapOptional => 'اختیاری ہے۔ دبا کر گننا ہمیشہ کام کرتا ہے۔';

  @override
  String get gpsLapHowTawaf =>
      'اسے حجرِ اسود کی سیدھ میں پہنچ کر آن کریں۔ ہر چکر گننے پر فون تھرتھرائے گا۔';

  @override
  String get gpsLapHowSai =>
      'اسے صفا پر، یا جہاں سے آپ کا اگلا چکر شروع ہو وہاں آن کریں۔ ہر چکر گننے پر فون تھرتھرائے گا۔';

  @override
  String get gpsLapLimit =>
      'حرم کے اندر GPS میں دسیوں میٹر کا فرق آ سکتا ہے اور کوئی چکر چھوٹ یا غلط گنا جا سکتا ہے۔ خود بھی گنتی یاد رکھیں۔';

  @override
  String get gpsLapSeventh => 'ساتویں چکر کی تصدیق آپ خود کریں گے۔';

  @override
  String get gpsLapScreenOn =>
      'ایپ کھلی اور اسکرین روشن رکھیں۔ آپ کا مقام اسی فون میں رہتا ہے۔';

  @override
  String get gpsLapTurnOn => 'GPS گنتی آن کریں';

  @override
  String get gpsLapNoSignal =>
      'اچھے GPS سگنل کی تلاش ہے۔ فی الحال ہر چکر پر دبائیں۔';

  @override
  String get gpsLapAwayTawaf => 'آپ کعبہ سے دور ہیں، GPS گنتی ممکن نہیں۔';

  @override
  String get gpsLapAwaySai => 'آپ صفا و مروہ سے دور ہیں، GPS گنتی ممکن نہیں۔';

  @override
  String get gpsLapWaitTawaf => 'GPS گنتی حجرِ اسود کی سیدھ سے شروع ہوگی۔';

  @override
  String get gpsLapWaitSafa => 'GPS گنتی صفا سے شروع ہوگی۔';

  @override
  String get gpsLapWaitMarwah => 'GPS گنتی مروہ سے شروع ہوگی۔';

  @override
  String gpsLapFollowing(int lap) {
    return 'GPS چکر $lap کو دیکھ رہا ہے۔';
  }

  @override
  String gpsLapCounted(int lap) {
    return 'GPS نے چکر $lap گن لیا۔ غلط ہو تو واپس کریں۔';
  }

  @override
  String get gpsLapUnsure => 'GPS کو اس چکر کا یقین نہیں۔ مکمل ہونے پر دبائیں۔';

  @override
  String get gpsLapConfirmLast =>
      'ساتواں چکر مکمل لگتا ہے۔ پورا کر لینے کے بعد دبائیں۔';

  @override
  String get gpsLapLocationOff =>
      'لوکیشن بند ہے۔ اسے آن کریں یا دبا کر گنتے رہیں۔';

  @override
  String get gpsLapDenied =>
      'اس ایپ کو لوکیشن کی اجازت نہیں۔ دبا کر گنتے رہیں۔';

  @override
  String get gpsLapUnavailable =>
      'اس وقت GPS نہیں پڑھا جا سکا۔ دبا کر گنتے رہیں۔';

  @override
  String gpsLapAlready(int lap) {
    return 'GPS نے ابھی چکر $lap گنا ہے۔';
  }

  @override
  String get gpsLapCountAnyway => 'ایک اور گنیں';

  @override
  String get undo => 'واپس';

  @override
  String get tawaf => 'طواف';

  @override
  String get saI => 'سعی';

  @override
  String get jamarat => 'جمرات';

  @override
  String get completed => 'مکمل ✓';

  @override
  String get allahuAkbarTap => 'اللہ اکبر · دبائیں';

  @override
  String get tapAfterEachLap => 'ہر چکر کے بعد دبائیں';

  @override
  String get undo2 => 'واپس (-1)';

  @override
  String get favorites => 'پسندیدہ';

  @override
  String get translation => 'ترجمہ';

  @override
  String get nightMode => 'نائٹ موڈ';

  @override
  String get duas => 'دعائیں';

  @override
  String get umrah => 'عمرہ';

  @override
  String get counter => 'کاؤنٹر';

  @override
  String get qibla => 'قبلہ';

  @override
  String get search => 'تلاش';

  @override
  String saved(Object favoritesCount) {
    return 'پسندیدہ ($favoritesCount)';
  }

  @override
  String get wasiyya => 'دعا کی فرمائشیں';

  @override
  String get prayerTimesQiblaUpdatedOffline =>
      'آپ کے GPS سے نماز کے اوقات اور قبلہ تازہ ہو گئے ✓';

  @override
  String get locationServiceGpsIsOff =>
      'لوکیشن (GPS) بند ہے۔ اسے آن کریں یا فہرست سے شہر منتخب کریں۔';

  @override
  String get locationPermissionDeclinedYouCan =>
      'لوکیشن کی اجازت نہیں دی گئی۔ آپ کوئی بھی شہر خود منتخب کر سکتے ہیں۔';

  @override
  String get locationPermissionIsBlockedIn =>
      'فون کی سیٹنگز میں لوکیشن کی اجازت بند ہے۔ شہر منتخب کریں یا سیٹنگز میں اجازت دیں۔';

  @override
  String get gpsTimedOutIndoorsTry =>
      'عمارت کے اندر GPS دستیاب نہ ہو سکا۔ کھڑکی کے قریب کوشش کریں یا فہرست سے شہر منتخب کریں۔';

  @override
  String get couldNotReadGpsRight =>
      'اس وقت GPS نہیں پڑھا جا سکا۔ لوکیشن آن رکھیں یا شہر منتخب کریں۔';

  @override
  String get n100Offline => '100% آف لائن';

  @override
  String get locating => 'مقام معلوم کیا جا رہا ہے...';

  @override
  String get useMyGps => 'میرا GPS استعمال کریں';

  @override
  String get cityMethod => 'شہر اور طریقہ';

  @override
  String get privacyFirstCoordinatesStayStrictly =>
      'رازداری اولین: آپ کا مقام صرف آپ کے فون میں رہتا ہے — کسی سرور کو نہیں بھیجا جاتا۔';

  @override
  String get nextPrayer => 'اگلی نماز';

  @override
  String get inLabel => 'باقی';

  @override
  String get qiblaCompass => 'قبلہ نما';

  @override
  String get nearTheKaaba => 'کعبہ کے قریب';

  @override
  String get youAreInMakkahMay =>
      'آپ مکہ مکرمہ میں ہیں — اللہ آپ کا عمرہ قبول فرمائے';

  @override
  String get alignedWithTheQibla => 'آپ کا رخ قبلہ کی طرف ہے ✓';

  @override
  String turnRight(Object deltaToQibla) {
    return 'دائیں مڑیں $deltaToQibla°';
  }

  @override
  String turnLeft(Object deltaToQibla) {
    return 'بائیں مڑیں $deltaToQibla°';
  }

  @override
  String distanceToKaabaKmMove(Object distanceToKaabaKm) {
    return 'کعبہ تک فاصلہ: $distanceToKaabaKm کلومیٹر · درستگی کے لیے فون کو ∞ کی شکل میں گھمائیں';
  }

  @override
  String get orientNorth => 'شمال کا رخ:';

  @override
  String get liveCompassRotatesAutomaticallyOn =>
      'مقناطیسی سینسر والے فونز پر قطب نما خود گھومتا ہے۔';

  @override
  String get todaySPrayerTimes => 'آج کے نماز کے اوقات';

  @override
  String get next => 'اگلی';

  @override
  String get midnight => 'آدھی رات';

  @override
  String get last3rdTahajjud => 'رات کا آخری تہائی (تہجد)';

  @override
  String get openMorningAdhkar => 'صبح کے اذکار کھولیں';

  @override
  String get openEveningAdhkar => 'شام کے اذکار کھولیں';

  @override
  String get authenticPropheticRemembranceForThis => 'اس وقت کے مسنون اذکار';

  @override
  String get cityPrayerCalculation => 'شہر اور نماز کا حساب';

  @override
  String get calculationMethod => 'حساب کا طریقہ';

  @override
  String get asrJuristic => 'عصر کا فقہی طریقہ:';

  @override
  String get searchCityMakkahCairoJakarta =>
      'شہر تلاش کریں (مکہ، قاہرہ، جکارتہ...)';

  @override
  String stepOf(Object stepNumber, Object totalSteps) {
    return 'مرحلہ $stepNumber از $totalSteps';
  }

  @override
  String get counter7 => 'کاؤنٹر (7)';

  @override
  String get done => 'مکمل ✓';

  @override
  String get mark => 'مکمل کریں';

  @override
  String dua(Object i) {
    return 'دعا $i';
  }

  @override
  String get stopAudio => 'آواز روکیں';

  @override
  String get listenToDua => 'دعا سنیں';

  @override
  String get jamarat2 => 'جمرات';

  @override
  String get counter2 => 'کاؤنٹر';

  @override
  String get addPrayerRequest => 'دعا کی فرمائش شامل کریں';

  @override
  String get personName => 'شخص کا نام';

  @override
  String get prayerRequest => 'مطلوبہ دعا';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get goodnessInThisWorldHereafter => 'دنیا و آخرت کی بھلائی';

  @override
  String get personalDuaListWasiyya => 'میری دعا کی فہرست';

  @override
  String get saveNamesRequestsToPray =>
      'کعبہ کے پاس دعا کے لیے نام اور فرمائشیں محفوظ کریں — 100% آف لائن';

  @override
  String get addPrayerRequest2 => 'نام اور دعا شامل کریں';

  @override
  String get uncheckAll => 'سب نشان ہٹائیں';

  @override
  String all(Object all) {
    return 'سب ($all)';
  }

  @override
  String pending(Object pendingCount) {
    return 'باقی ($pendingCount)';
  }

  @override
  String prayed(Object doneCount) {
    return 'دعا ہو گئی ($doneCount)';
  }

  @override
  String get addYourParentsFamilyAnd =>
      'اپنے والدین، گھر والوں اور پیاروں کے نام شامل کریں تاکہ کعبہ کے پاس ان کے لیے دعا کرنا نہ بھولیں۔';

  @override
  String get noItemsInThisFilter => 'اس فہرست میں کچھ نہیں';

  @override
  String get delete => 'حذف کریں';

  @override
  String index(Object sectionTitle, Object list) {
    return '$sectionTitle کی فہرست ($list)';
  }

  @override
  String get close => 'بند کریں';

  @override
  String get saved2 => '★ محفوظ';

  @override
  String get save2 => '★ محفوظ کریں';

  @override
  String get share => 'شیئر';

  @override
  String positionOfTotal(Object index, Object total) {
    return '$index از $total';
  }

  @override
  String get listen => 'سنیں';

  @override
  String stop(Object currentRep, Object totalReps) {
    return 'روکیں ($currentRep/$totalReps)';
  }

  @override
  String get stop2 => 'روکیں';

  @override
  String get nextDua => 'اگلی دعا';

  @override
  String get confirmLapReset => 'چکر ری سیٹ کی تصدیق';

  @override
  String resetCounterCurrentlyOf7(Object modeName, Object count) {
    return '$modeName کاؤنٹر ری سیٹ کریں (موجودہ $count از 7)؟';
  }

  @override
  String get lap => '+ چکر';

  @override
  String get duaTranslationTransliteration => 'دعا کا ترجمہ اور تلفظ';

  @override
  String get translit => 'رومن تلفظ';

  @override
  String quranTranslationSource(String source) {
    return 'قرآن کا ترجمہ: $source';
  }

  @override
  String get autoSystem => 'سسٹم کے مطابق';

  @override
  String get adhkarRemindersAndroidWidget => 'اذکار کی یاد دہانی اور ویجیٹ';

  @override
  String get n100OfflineOnDeviceReminders =>
      'یاد دہانیاں مکمل آف لائن ہیں۔ ویجیٹ لگانے کے لیے: ہوم اسکرین کو دیر تک دبائیں ← Widgets ← رفیق۔';

  @override
  String get scheduledOfflineRemindersTheHome =>
      'آف لائن یاد دہانیاں اور ہوم اسکرین ویجیٹ انسٹال شدہ اینڈرائیڈ ایپ میں کام کرتے ہیں۔';

  @override
  String get morningAdhkar => 'صبح کے اذکار ☀️';

  @override
  String get eveningAdhkar => 'شام کے اذکار 🌙';

  @override
  String get fridayAlKahfSalawat10 => 'جمعہ (سورۃ الکہف اور درود · صبح 10 بجے)';

  @override
  String get homeScreenWidgetUpdatedWith => 'ویجیٹ موجودہ دعا سے تازہ ہو گیا ✓';

  @override
  String get addTheWidgetFromYour => 'پہلے اپنی ہوم اسکرین پر ویجیٹ لگائیں';

  @override
  String get syncWidget => 'ویجیٹ تازہ کریں';

  @override
  String get testReminderNotificationSent => 'آزمائشی اطلاع بھیج دی گئی ✓';

  @override
  String get testAlert => 'آزمائشی اطلاع';

  @override
  String get couldNotSaveImage => 'تصویر محفوظ نہ ہو سکی';

  @override
  String get formattedDuaCopiedForSharing => 'دعا شیئر کرنے کے لیے کاپی ہو گئی';

  @override
  String get shareDuaCard => 'دعا کارڈ شیئر کریں';

  @override
  String get saveImagePng => 'تصویر محفوظ کریں (PNG)';

  @override
  String get copyText => 'متن کاپی کریں';

  @override
  String get noMatchingDuasFound => 'کوئی دعا نہیں ملی';

  @override
  String get searchResults => 'تلاش کے نتائج';

  @override
  String get tryAnotherArabicKeywordSuch =>
      'کوئی اور لفظ آزمائیں، مثلاً مغفرت، رزق یا شفا۔';

  @override
  String get clearTheSearchBoxTo =>
      'تمام کارڈز پر واپس جانے کے لیے تلاش صاف کریں۔';

  @override
  String get noFavoritesYet => 'ابھی کوئی پسندیدہ دعا نہیں';

  @override
  String get tapTheStarButtonOn =>
      'کسی بھی دعا کو یہاں محفوظ کرنے کے لیے ستارے کا بٹن دبائیں۔';

  @override
  String get tapTheFavoritesButtonAgain =>
      'واپس جانے کے لیے پسندیدہ کا بٹن دوبارہ دبائیں۔';

  @override
  String opened(Object effectiveAdhkarMode) {
    return '$effectiveAdhkarMode کھل گیا';
  }

  @override
  String showingFavorites(Object favoriteKeys) {
    return 'پسندیدہ دعائیں ($favoriteKeys)';
  }

  @override
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  ) {
    return 'خاموش مطالعہ — تکرار ($repNum / $totalReps) • $remainingSec سیکنڈ';
  }

  @override
  String silentAutoAdvanceNextIn(Object remainingSec) {
    return 'خاموش خودکار — اگلی دعا $remainingSec سیکنڈ میں';
  }

  @override
  String finishedMovingToNextCard(Object remainingSec) {
    return 'مکمل — اگلا کارڈ $remainingSec سیکنڈ میں';
  }

  @override
  String cachingQuranRecitationsOffline0(Object items) {
    return 'تلاوتیں آف لائن محفوظ ہو رہی ہیں (0 / $items)...';
  }

  @override
  String savingOfflineAudio(Object completed, Object total, Object pct) {
    return 'آڈیو محفوظ ہو رہی ہے: $completed / $total ($pct%)';
  }

  @override
  String get allQuranRecitationsCachedReady =>
      'تمام تلاوتیں محفوظ ہو گئیں! آف لائن سننے کے لیے تیار۔';

  @override
  String get darkGold => 'سیاہ و سنہری (رات)';

  @override
  String get haramEmerald => 'حرم سبز';

  @override
  String get pureDaylight => 'روشن سفید';

  @override
  String get warmParchment => 'سیاہ و سنہری (دن)';

  @override
  String get ummAlQuraMakkah => 'ام القریٰ (مکہ مکرمہ)';

  @override
  String get muslimWorldLeague => 'رابطہ عالم اسلامی';

  @override
  String get egyptianGeneralAuthority => 'مصری جنرل اتھارٹی';

  @override
  String get univOfIslamicSciencesKarachi => 'جامعہ علوم اسلامیہ، کراچی';

  @override
  String get isnaNorthAmerica => 'ISNA (شمالی امریکہ)';

  @override
  String get kemenagIndonesia => 'KEMENAG (انڈونیشیا)';

  @override
  String get diyanetTurkey => 'دیانت (ترکی)';

  @override
  String get ummAlQura => 'ام القریٰ';

  @override
  String get mwl => 'رابطہ';

  @override
  String get egypt => 'مصر';

  @override
  String get karachi => 'کراچی';

  @override
  String get standardShafiIMalikiHanbali => 'جمہور (شافعی / مالکی / حنبلی)';

  @override
  String get hanafi => 'حنفی';

  @override
  String get standard => 'جمہور';

  @override
  String get fajr => 'فجر';

  @override
  String get sunrise => 'طلوع آفتاب';

  @override
  String get dhuhr => 'ظہر';

  @override
  String get asr => 'عصر';

  @override
  String get maghrib => 'مغرب';

  @override
  String get isha => 'عشاء';

  @override
  String get zikrUmrahDuas => 'رفیق · روزانہ، عمرہ اور حج';

  @override
  String searchAllDuas(int count) {
    return 'تمام $count دعاؤں میں تلاش کریں...';
  }

  @override
  String get settingsTheme => 'سیٹنگز اور تھیم';

  @override
  String get language => 'زبان';

  @override
  String get appearance => 'ظاہری انداز';

  @override
  String get duaTypographySize => 'دعا کے حروف کا سائز';

  @override
  String get offlineQuranAudio => 'آف لائن قرآنی آڈیو';

  @override
  String get cacheMisharyAlafasyQuranRecitations =>
      'مشاری العفاسی کی تلاوتیں محفوظ کریں تاکہ انٹرنیٹ کے بغیر سن سکیں۔';

  @override
  String get saveAllQuranAudioOffline => 'تمام تلاوتیں آف لائن محفوظ کریں';

  @override
  String get allQuranAudioSavedOffline => 'تمام تلاوتیں محفوظ ہیں';

  @override
  String get previous => 'پچھلی';

  @override
  String get readySwipeOrTapNext =>
      'تیار — مسلسل تلاوت کے لیے سوائپ کریں یا اگلا دبائیں';

  @override
  String get silentModeAutoAdvancesBy =>
      'خاموش موڈ — پڑھنے کے وقت کے مطابق خود آگے بڑھتا ہے';

  @override
  String get autoAudioEnabled2 => 'خودکار آواز آن ہے';

  @override
  String get playbackStopped => 'آواز روک دی گئی';

  @override
  String get recitingHolyQuranVerse => 'قرآنی آیت کی تلاوت ہو رہی ہے...';

  @override
  String get recitingSupplication => 'دعا پڑھی جا رہی ہے...';

  @override
  String get finishedRecitingTapNextTo =>
      'تلاوت مکمل — آگے بڑھنے کے لیے اگلا دبائیں';

  @override
  String get morning4Am11Am => 'صبح (4 تا 11 بجے)';

  @override
  String get evening4Pm11Pm => 'شام (4 تا 11 بجے)';

  @override
  String get umrahRites => 'مناسک عمرہ';

  @override
  String get holyQuran => 'قرآن کریم';

  @override
  String get sunnahDuas => 'مسنون دعائیں';

  @override
  String get spouseKids => 'شریک حیات اور اولاد';

  @override
  String get kinship => 'رشتہ دار';

  @override
  String get friends => 'دوست احباب';

  @override
  String get ummahDeceased => 'امت اور مرحومین';

  @override
  String completed2(Object current, Object target) {
    return 'مکمل ($current / $target)';
  }

  @override
  String repeatCounterTap(Object current, Object target) {
    return 'تکرار: $current / $target (دبائیں)';
  }

  @override
  String get completedAllUmrahRitesMay =>
      'آپ نے عمرہ کی تمام دعائیں مکمل کر لیں۔ اللہ آپ کا عمرہ قبول فرمائے!';

  @override
  String get completedAdhkarMayAllahProtect =>
      'اذکار مکمل ہوئے۔ اللہ آپ کی حفاظت فرمائے۔';

  @override
  String get completedAllHolyQuranDuas => 'تمام قرآنی دعائیں مکمل ہوئیں۔';

  @override
  String get completedAllPropheticSunnahDuas => 'تمام مسنون دعائیں مکمل ہوئیں۔';

  @override
  String get completedAllDuasInThis => 'اس حصے کی تمام دعائیں مکمل ہوئیں۔';

  @override
  String get sectionMorningAdhkar => 'صبح کے اذکار';

  @override
  String get sectionEveningAdhkar => 'شام کے اذکار';

  @override
  String get morningAdhkarSwitched => 'صبح کے اذکار منتخب ہوئے';

  @override
  String get eveningAdhkarSwitched => 'شام کے اذکار منتخب ہوئے';

  @override
  String get loopOn => 'یاد کرنے کے لیے موجودہ دعا دہرائی جا رہی ہے';

  @override
  String get loopOff => 'دعا کا دہرانا بند ہو گیا';

  @override
  String qiblaBearingDistance(Object degrees, Object direction, Object km) {
    return 'قبلہ کا زاویہ: $degrees° ($direction) · $km کلومیٹر';
  }

  @override
  String get duaCardDownloaded => 'دعا کارڈ ڈاؤن لوڈ ہو گیا';

  @override
  String duaCardSaved(Object filename) {
    return 'دعا کارڈ محفوظ ہو گیا: $filename';
  }

  @override
  String get shareBrand => 'رفیق · روزانہ، عمرہ اور حج (آف لائن)';

  @override
  String get translationOff => 'بند';

  @override
  String get sourceQuran => 'قرآن';

  @override
  String get sourceHadith => 'حدیث';

  @override
  String get sourceAthar => 'اثر';

  @override
  String get sourceGeneral => 'عام دعا';

  @override
  String get tagHealing => 'شفا اور عافیت';

  @override
  String get tagProvision => 'رزق اور برکت';

  @override
  String get tagChildren => 'نیک اولاد';

  @override
  String get tagRelief => 'پریشانی سے نجات';

  @override
  String get tagMercy => 'رحمت اور مغفرت';

  @override
  String get tagSuccess => 'کامیابی';

  @override
  String get toolChecklist => 'چیک لسٹ';

  @override
  String get toolWayBack => 'واپسی کا راستہ';

  @override
  String get toolEmergency => 'ہنگامی';

  @override
  String get checklistTitle => 'تیاری اور سامان';

  @override
  String get checklistResetQuestion => 'تمام نشانات ہٹا کر دوبارہ شروع کریں؟';

  @override
  String get checklistDocuments => 'دستاویزات';

  @override
  String get checklistClothing => 'احرام اور لباس';

  @override
  String get checklistHealth => 'صحت';

  @override
  String get checklistPhoneMoney => 'فون اور رقم';

  @override
  String get checklistBeforeTravel => 'سفر سے پہلے';

  @override
  String get itemPassport => 'پاسپورٹ (میعاد کی تاریخ دیکھ لیں)';

  @override
  String get itemVisa => 'ویزا اور عمرہ یا حج کا پرمٹ';

  @override
  String get itemCopies => 'پاسپورٹ اور ویزا کی نقول';

  @override
  String get itemVaccines => 'ویکسین سرٹیفکیٹ (موجودہ شرائط دیکھیں)';

  @override
  String get itemBooking => 'ہوٹل کا پتہ اور سفری بکنگ';

  @override
  String get itemIhram => 'احرام کی چادریں، ایک اضافی جوڑا';

  @override
  String get itemClothes => 'آرام دہ اور باپردہ لباس';

  @override
  String get itemFootwear => 'آرام دہ، استعمال شدہ جوتے چپل';

  @override
  String get itemBeltBag => 'فون اور رقم کے لیے کمر بیگ';

  @override
  String get itemUnscented => 'بغیر خوشبو صابن اور ضروری اشیاء';

  @override
  String get itemMedicines => 'اپنی دوائیں، نسخے کے ساتھ';

  @override
  String get itemFirstAid => 'پلاسٹر اور ابتدائی طبی سامان';

  @override
  String get itemBottle => 'دوبارہ بھرنے والی پانی کی بوتل';

  @override
  String get itemSun => 'دھوپ سے بچاؤ، جیسے چھتری';

  @override
  String get itemSim => 'سعودی سم یا رومنگ';

  @override
  String get itemCharger => 'چارجر اور پاور بینک';

  @override
  String get itemMoney => 'نقدی اور بینک کارڈ';

  @override
  String get itemOfflineAudio => 'آڈیو آف لائن محفوظ کریں (سیٹنگز سے)';

  @override
  String get itemRawdah => 'نسک ایپ میں ریاض الجنہ کی بکنگ کریں';

  @override
  String get itemLearnSteps => 'گائیڈ میں عمرے کے مراحل پڑھیں';

  @override
  String get itemContacts => 'گروپ لیڈر کو ہنگامی رابطوں میں شامل کریں';

  @override
  String get itemFamily => 'سفر کا پروگرام گھر والوں کو بتائیں';

  @override
  String get openNusuk => 'نسک کھولیں';

  @override
  String get emergencyTitle => 'ہنگامی نمبر';

  @override
  String get emergencyInsideSaudi =>
      'یہ نمبر سعودی عرب کے اندر کام کرتے ہیں، الا یہ کہ کچھ اور لکھا ہو۔';

  @override
  String get numberUnified =>
      'مشترکہ ہنگامی نمبر (مکہ، مدینہ، ریاض، مشرقی صوبہ)';

  @override
  String get numberAmbulance => 'ایمبولینس (ہلال احمر)';

  @override
  String get numberCivilDefense => 'سول ڈیفنس (آگ اور ریسکیو)';

  @override
  String get numberPolice => 'پولیس';

  @override
  String get numberHealth => 'وزارتِ صحت ہیلپ لائن';

  @override
  String get numberPilgrimCare =>
      'حجاج و معتمرین ہیلپ سینٹر (وزارتِ حج و عمرہ)';

  @override
  String get numberPilgrimCareAbroad => 'حجاج ہیلپ سینٹر، بیرونِ ملک سے بھی';

  @override
  String get myContacts => 'میرے رابطے';

  @override
  String get myContactsHint =>
      'گروپ لیڈر، گھر والے یا اپنے ملک کا سفارت خانہ۔ صرف اسی فون میں محفوظ۔';

  @override
  String get addContact => 'رابطہ شامل کریں';

  @override
  String get contactName => 'نام';

  @override
  String get contactPhone => 'فون نمبر';

  @override
  String contactDeleteQuestion(Object name) {
    return '$name کو رابطوں سے ہٹائیں؟';
  }

  @override
  String get call => 'کال کریں';

  @override
  String numberCopied(Object number) {
    return 'نمبر کاپی ہو گیا: $number';
  }

  @override
  String get wayBackTitle => 'واپسی کا راستہ';

  @override
  String get wayBackHint =>
      'جگہ کے دروازے پر کھڑے ہو کر محفوظ کریں۔ انٹرنیٹ کے بغیر کام کرتا ہے اور صرف آپ کے فون میں رہتا ہے۔';

  @override
  String get placeHotel => 'ہوٹل';

  @override
  String get placeTent => 'خیمہ یا ملنے کی جگہ';

  @override
  String get saveThisPlace => 'میری موجودہ جگہ محفوظ کریں';

  @override
  String get updatePlace => 'موجودہ جگہ سے تبدیل کریں';

  @override
  String get placeReplaceQuestion => 'محفوظ جگہ کو موجودہ مقام سے تبدیل کریں؟';

  @override
  String placeWeakSignalQuestion(Object meters) {
    return 'سگنل کمزور ہے، مقام میں $meters میٹر تک غلطی ہو سکتی ہے۔ پھر بھی محفوظ کریں؟';
  }

  @override
  String get placeDeleteQuestion => 'یہ محفوظ جگہ حذف کریں؟';

  @override
  String get placeCopied => 'مقام کا لنک کاپی ہو گیا';

  @override
  String get placeNearby => 'آپ بہت قریب ہیں';

  @override
  String metersAway(Object meters) {
    return '$meters میٹر دور';
  }

  @override
  String kilometersAway(Object km) {
    return '$km کلومیٹر دور';
  }

  @override
  String locationAccuracy(Object meters) {
    return 'آپ کے مقام کی درستگی تقریباً $meters میٹر ہے';
  }

  @override
  String noCompassDirection(Object direction) {
    return 'قطب نما دستیاب نہیں: $direction کی طرف چلیں';
  }

  @override
  String get tryAgain => 'دوبارہ کوشش کریں';

  @override
  String get linkCopied => 'لنک کاپی ہو گیا';

  @override
  String counterDoneTitle(Object name) {
    return '$name مکمل';
  }

  @override
  String get counterDoneMessage => 'اللہ آپ سے قبول فرمائے۔';

  @override
  String nextStepInGuide(Object step) {
    return 'گائیڈ میں اگلا مرحلہ: $step';
  }

  @override
  String get openGuideStep => 'یہ مرحلہ کھولیں';

  @override
  String get startSaiCounter => 'سعی کا کاؤنٹر شروع کریں';

  @override
  String nextPillar(Object pillar) {
    return 'اگلا: $pillar';
  }

  @override
  String get counterStartAgain => 'نئی گنتی شروع کریں';

  @override
  String get umrahCompleteTitle => 'آپ کا عمرہ مکمل ہوا';

  @override
  String get umrahAcceptMessage => 'اللہ آپ کا عمرہ قبول فرمائے۔';

  @override
  String get hajjCompleteTitle => 'آپ کا حج مکمل ہوا';

  @override
  String get hajjAcceptMessage => 'اللہ آپ کا حج قبول فرمائے۔';

  @override
  String get guideClearTicks => 'اگلی بار کے لیے نشانات صاف کریں';

  @override
  String get quran => 'قرآن';

  @override
  String get suraList => 'سورتیں';

  @override
  String get juzList => 'پارے';

  @override
  String juzN(Object n) {
    return 'پارہ $n';
  }

  @override
  String ayatCount(Object n) {
    return '$n آیات';
  }

  @override
  String get meccan => 'مکی';

  @override
  String get medinan => 'مدنی';

  @override
  String get searchQuran => 'سورتیں یا آیات تلاش کریں';

  @override
  String ayahMatches(Object n) {
    return 'ملنے والی آیات: $n';
  }

  @override
  String get khatmaTitle => 'ختمِ قرآن';

  @override
  String get khatmaStart => 'ختم شروع کریں';

  @override
  String khatmaToday(Object place) {
    return 'آج $place تک پڑھیں';
  }

  @override
  String khatmaBehind(Object juz) {
    return '$juz پارے پیچھے';
  }

  @override
  String khatmaDayOf(Object day, Object days) {
    return 'دن $day از $days';
  }

  @override
  String khatmaProgress(Object percent) {
    return '$percent% قرآن پڑھا';
  }

  @override
  String get continueReading => 'پڑھنا جاری رکھیں';

  @override
  String get startReading => 'پڑھنا شروع کریں';

  @override
  String get khatmaStop => 'یہ ختم روکیں';

  @override
  String get khatmaStopQuestion => 'یہ ختم روکیں؟ آپ کا نشان محفوظ رہے گا۔';

  @override
  String get khatmaDone => 'ختمِ قرآن مکمل';

  @override
  String khatmaCompleted(Object n) {
    return 'مکمل ختم: $n';
  }

  @override
  String get khatmaNew => 'نیا ختم شروع کریں';

  @override
  String get playFromHere => 'اس آیت سے سنیں';

  @override
  String get markStoppedHere => 'یہاں تک پڑھ لیا';

  @override
  String get bookmarkHere => 'جہاں آپ رکے';

  @override
  String get ayahCopied => 'آیت کاپی ہو گئی';

  @override
  String get saveAudioFailed =>
      'کچھ آڈیو محفوظ نہ ہو سکی۔ انٹرنیٹ دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String nextSura(Object name) {
    return 'اگلی: $name';
  }

  @override
  String previousSura(Object name) {
    return 'پچھلی: $name';
  }

  @override
  String get sajda => 'سجدہ';

  @override
  String get quranSource =>
      'قرآن کا متن: تنزیل پروجیکٹ (tanzil.net)، رسمِ عثمانی، بغیر تبدیلی۔';

  @override
  String get readerOptions => 'پڑھنے کے اختیارات';

  @override
  String get viewPages => 'مصحف';

  @override
  String get viewPagesHint =>
      'مدینہ مصحف کے صفحات، سطر بہ سطر۔ ترجمے کے لیے آیت کو چھوئیں۔ متن کا سائز باقی دو طریقوں کے لیے ہے۔';

  @override
  String get goToPage => 'صفحے پر جائیں';

  @override
  String get openPage => 'کھولیں';

  @override
  String get reciters => 'قراء';

  @override
  String get recitationNeedsInternet =>
      'یہ آیت اس قاری کی آواز میں محفوظ نہیں۔ انٹرنیٹ سے جڑیں، یا پہلے سورت محفوظ کریں۔';

  @override
  String saveThisSura(String name) {
    return 'سورۃ $name محفوظ کریں';
  }

  @override
  String get saveWholeQuran => 'پورا قرآن محفوظ کریں';

  @override
  String saveWholeQuranConfirm(String reciter, String size) {
    return '$reciter کی آواز میں پورا قرآن تقریباً $size لیتا ہے۔ Wi-Fi بہتر ہے۔ محفوظ ہونے تک رفیق کھلا رکھیں؛ رک جائے تو اگلی بار وہیں سے جاری ہوگا۔';
  }

  @override
  String get startSaving => 'محفوظ کریں';

  @override
  String get stopSaving => 'روکیں';

  @override
  String savingAyat(int done, int total) {
    return 'محفوظ ہو رہا ہے: $total میں سے $done آیات';
  }

  @override
  String suraSaved(String name) {
    return 'سورۃ $name محفوظ ہے';
  }

  @override
  String surasSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سورتیں محفوظ',
      one: '1 سورت محفوظ',
      zero: 'انٹرنیٹ سے چلتا ہے',
    );
    return '$_temp0';
  }

  @override
  String get wholeQuranSaved => 'پورا قرآن محفوظ ہے';

  @override
  String get deleteAudio => 'محفوظ آڈیو حذف کریں';

  @override
  String deleteAudioConfirm(String reciter) {
    return 'کیا $reciter کی محفوظ تلاوت اس فون سے حذف کر دیں؟';
  }

  @override
  String get recitersNote =>
      'تلاوتیں: everyayah.com۔ محفوظ سورت انٹرنیٹ کے بغیر چلتی ہے۔';

  @override
  String get mushafSource =>
      'صفحات: مدینہ مصحف، طباعت 1441ھ۔ متن اور خط: DigitalKhatt۔';

  @override
  String get viewContinuous => 'مسلسل';

  @override
  String get viewByAyah => 'آیت بہ آیت';

  @override
  String get quranScript => 'رسم الخط';

  @override
  String get scriptUthmani => 'عثمانی';

  @override
  String get scriptIndopak => 'انڈو پاک';

  @override
  String get indopakSource => 'انڈو پاک متن اور فونٹ: DigitalKhatt۔';

  @override
  String get meaning => 'معنی';

  @override
  String get meaningOff => 'صرف عربی';

  @override
  String get meaningMissing => 'ترجمہ نہیں کھل سکا۔ عربی متن مکمل ہے۔';

  @override
  String get textSize => 'حروف کا سائز';

  @override
  String editionSource(String title, String site, String version) {
    return '$title۔ $site سے، ورژن $version، بغیر تبدیلی۔';
  }

  @override
  String pageN(int n) {
    return 'صفحہ $n';
  }

  @override
  String get saveAyah => 'آیت محفوظ کریں';

  @override
  String get unsaveAyah => 'محفوظات سے ہٹائیں';

  @override
  String get savedAyat => 'محفوظ';

  @override
  String get savedEmpty =>
      'ابھی کوئی آیت محفوظ نہیں۔ کوئی سورت کھولیں، آیت کو چھوئیں اور ”آیت محفوظ کریں“ چنیں۔';

  @override
  String get shareAsImage => 'تصویر کے طور پر بھیجیں';

  @override
  String ayahImageSaved(String filename) {
    return 'تصویر محفوظ ہو گئی: $filename';
  }

  @override
  String meaningMatches(String n) {
    return 'ترجمے میں ملا: $n';
  }

  @override
  String get worshipTitle => 'میری عبادت کے دن';

  @override
  String get worshipBegin => 'آج ایک عمل سے شروع کریں';

  @override
  String worshipStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'مسلسل $n دن',
      one: '$n دن',
    );
    return '$_temp0';
  }

  @override
  String worshipToday(int done, int total) {
    return 'آج: $total میں سے $done';
  }

  @override
  String worshipCount(int done, int total) {
    return '$total میں سے $done';
  }

  @override
  String get worshipDeeds => 'دن کے اعمال';

  @override
  String get worshipAuto =>
      'ایپ میں کیا گیا عمل رفیق خود نشان زد کرتا ہے، باقی آپ خود کریں۔';

  @override
  String get deedPrayers => 'پانچوں نمازیں';

  @override
  String get deedPrayersHint => 'آپ کے نماز ریکارڈ سے';

  @override
  String get deedQuranHint => 'تلاوت، حفظ یا دہرائی';

  @override
  String get deedAdhkar => 'اذکار';

  @override
  String get deedAdhkarHint => 'صبح، شام یا نماز کے بعد';

  @override
  String get deedTasbihHint => '33 یا زیادہ';

  @override
  String get deedKindness => 'ایک نیکی';

  @override
  String get deedKindnessHint => 'صدقہ، صلہ رحمی، اچھی بات';

  @override
  String get worshipRowNow => 'مسلسل';

  @override
  String get worshipLongest => 'سب سے طویل';

  @override
  String get worshipAllDays => 'کل دن';

  @override
  String get worshipRest =>
      'چھوٹا ہوا دن کھجور سے کچھ کم نہیں کرتا۔ جن دنوں نماز لازم نہیں وہ تسلسل نہیں توڑتے۔';

  @override
  String get worshipShowCard => 'آج کے صفحے پر کھجور دکھائیں';

  @override
  String get palmStage0 => 'بیج';

  @override
  String get palmStage1 => 'کونپل';

  @override
  String get palmStage2 => 'پودا';

  @override
  String get palmStage3 => 'چھوٹی کھجور';

  @override
  String get palmStage4 => 'اونچی کھجور';

  @override
  String get palmStage5 => 'پھل دار کھجور';

  @override
  String palmGrown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n نیک اعمال سے اُگی',
      one: '$n نیک عمل سے اُگی',
      zero: 'اپنے پہلے نیک عمل سے اسے لگائیں',
    );
    return '$_temp0';
  }

  @override
  String palmGarden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'آپ کے باغ میں $n مکمل کھجوریں',
      one: 'آپ کے باغ میں $n مکمل کھجور',
    );
    return '$_temp0';
  }

  @override
  String get palmPicture =>
      'یہ صرف آپ کے دنوں کی تصویر ہے جو اسی فون پر رہتی ہے۔ اجر صرف اللہ کے پاس ہے۔';

  @override
  String get hifzTitle => 'حفظِ قرآن';

  @override
  String get hifzHint => 'روز تھوڑا سا سبق، دہرائی کے ساتھ';

  @override
  String get hifzStart => 'حفظ شروع کریں';

  @override
  String get hifzGoal => 'کیا حفظ کرنا ہے';

  @override
  String get hifzWhole => 'پورا قرآن';

  @override
  String get hifzOneJuz => 'ایک پارہ';

  @override
  String get hifzOneSura => 'ایک سورت';

  @override
  String get hifzOrder => 'کہاں سے شروع کریں';

  @override
  String get hifzFromStart => 'شروع سے';

  @override
  String get hifzFromEnd => 'چھوٹی سورتوں سے';

  @override
  String get hifzEachDay => 'روزانہ نیا سبق';

  @override
  String get hifzQuarterPage => '¼ صفحہ';

  @override
  String get hifzHalfPage => '½ صفحہ';

  @override
  String get hifzOnePage => '1 صفحہ';

  @override
  String get hifzTwoPages => '2 صفحے';

  @override
  String hifzEstimate(int n, String date) {
    return 'تقریباً $n دن، $date تک۔ کوئی دن رہ جائے تو منصوبہ آپ کا انتظار کرتا ہے۔';
  }

  @override
  String get hifzKnown => 'جو مجھے یاد ہے';

  @override
  String get hifzKnownHint =>
      'جو پہلے سے یاد ہے اس پر نشان لگائیں۔ وہ دہرائی میں شامل ہو گا، نئے سبق میں نہیں۔';

  @override
  String hifzAllQuestion(String name) {
    return 'کیا آپ کو $name پورا یاد ہے؟ باقی حصہ بھی شامل ہو جائے گا۔';
  }

  @override
  String hifzForgetQuestion(String name) {
    return 'کیا $name کو یاد کیے ہوئے حصے سے نکال دیں؟ دہرائی کی تاریخیں ختم ہو جائیں گی۔';
  }

  @override
  String get hifzRemove => 'نکال دیں';

  @override
  String hifzPages(int n, int total) {
    return '$total میں سے $n صفحے یاد';
  }

  @override
  String get hifzLessThanPage => 'ایک صفحے سے کم یاد';

  @override
  String get hifzNew => 'آج کا نیا سبق';

  @override
  String get hifzMemorize => 'حفظ کریں';

  @override
  String get hifzNewDone => 'آج کا نیا سبق مکمل';

  @override
  String get hifzOneMore => 'ایک اور لیں';

  @override
  String get hifzReview => 'آج کی دہرائی';

  @override
  String get hifzNoReview => 'آج کوئی دہرائی نہیں';

  @override
  String hifzWaiting(int n) {
    return 'مزید $n آنے والے دنوں کے لیے';
  }

  @override
  String hifzToReview(int n) {
    return '$n کی دہرائی';
  }

  @override
  String get hifzTodayDone => 'آج کا کام مکمل';

  @override
  String get hifzGoalDone => 'آپ کو یہ سارا یاد ہے۔ دہرائی جاری رہے گی۔';

  @override
  String get hifzChange => 'منصوبہ بدلیں';

  @override
  String get hifzSave => 'منصوبہ محفوظ کریں';

  @override
  String get hifzStop => 'منصوبہ روکیں';

  @override
  String get hifzStopQuestion =>
      'کیا منصوبہ روک دیں؟ جو یاد ہے وہ دہرائی میں رہے گا۔';

  @override
  String get hifzRead => 'پڑھیں';

  @override
  String get hifzFirstWords => 'پہلے الفاظ';

  @override
  String get hifzHidden => 'پوشیدہ';

  @override
  String get hifzTouchToShow => 'زبانی پڑھیں، پھر جانچنے کے لیے آیت چھوئیں';

  @override
  String hifzAyahHidden(int n) {
    return 'آیت $n پوشیدہ ہے۔ دکھانے کے لیے چھوئیں۔';
  }

  @override
  String hifzRepeatTimes(int n) {
    return '$n بار سنیں';
  }

  @override
  String get hifzRepeatOn => 'روکنے تک دہرائیں';

  @override
  String get hifzLearned => 'مجھے یاد ہو گیا';

  @override
  String get hifzWell => 'اچھی طرح یاد تھا';

  @override
  String get hifzAgain => 'جلد دوبارہ چاہیے';

  @override
  String hifzNext(String date) {
    return 'اگلی دہرائی: $date';
  }

  @override
  String get hifzTeacher =>
      'جب ممکن ہو کسی استاد کو سنائیں۔ ایپ غلطیاں نہیں سن سکتی۔';

  @override
  String get hifzJuzMap => 'آپ کا حفظ، پارہ بہ پارہ';

  @override
  String get khatmaPlan => 'ختم قرآن کا منصوبہ بنائیں';

  @override
  String get khatmaPlanHint => '3 سے 240 دن میں قرآن مکمل کریں';

  @override
  String khatmaPagesADay(String date, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'روزانہ تقریباً $pages صفحات',
      one: 'روزانہ تقریباً 1 صفحہ',
    );
    return '$_temp0، $date کو مکمل';
  }

  @override
  String get khatmaStartsOver =>
      'الفاتحہ سے دوبارہ شروع ہوگا۔ آپ کی محفوظ آیات باقی رہیں گی۔';

  @override
  String get khatmaWithRamadan => 'رمضان کے ساتھ مکمل کریں';

  @override
  String get oneDayLess => 'ایک دن کم';

  @override
  String get oneDayMore => 'ایک دن زیادہ';

  @override
  String get ramadan => 'رمضان';

  @override
  String get ramadanTimetable => 'رمضان کا نقشۂ اوقات';

  @override
  String ramadanInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'رمضان $n دن میں متوقع ہے',
      one: 'رمضان کل متوقع ہے',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int n) {
    return '$n رمضان';
  }

  @override
  String get suhoorEnds => 'سحری ختم';

  @override
  String get iftar => 'افطار';

  @override
  String get imsak => 'امساک';

  @override
  String get showImsakTitle => 'امساک کا وقت دکھائیں';

  @override
  String get showImsakHint =>
      'احتیاطاً فجر سے 10 منٹ پہلے۔ روزہ فجر سے شروع ہوتا ہے۔';

  @override
  String ramadanBegins(String date) {
    return 'پہلا دن: $date';
  }

  @override
  String get ramadanMoonHint =>
      'یہ پہلے سے حساب شدہ ہے۔ اگر آپ کا ملک کسی اور دن کا اعلان کرے تو یہاں بدل لیں۔ پوری ایپ میں ہجری تاریخ بدل جائے گی۔';

  @override
  String get oneDayEarlier => 'ایک دن پہلے';

  @override
  String get oneDayLater => 'ایک دن بعد';

  @override
  String get ramadanLastDay => '30واں روزہ تبھی ہے جب 29 کو چاند نظر نہ آئے۔';

  @override
  String get ramadanKhatma => 'روزانہ ایک پارہ پڑھیں';

  @override
  String get ramadanKhatmaHint => 'پڑھنے کے لیے جدول میں پارہ چھوئیں۔';

  @override
  String get dayColumn => 'دن';

  @override
  String khatmaDays(int count) {
    return '$count دن';
  }

  @override
  String get khatmaTodayDone => 'آج کا ورد مکمل ہو گیا';

  @override
  String get ramadanPlanTab => 'منصوبہ';

  @override
  String get ramadanTimesTab => 'اوقات';

  @override
  String get ramadanPrepare => 'رمضان کی تیاری کریں';

  @override
  String ramadanPlanDone(int done, int total) {
    return '$total میں سے $done مکمل';
  }

  @override
  String get ramadanPlanPrivate =>
      'یہ نشان صرف آپ کے لیے ہیں۔ خالی چھوڑا ہوا قضا شمار نہیں ہوتا۔';

  @override
  String get ramadanEachDay => 'ہر روز تھوڑا سا';

  @override
  String get ramadanEachDayNote =>
      'اللہ کو سب سے زیادہ پسند وہ عمل ہے جو ہمیشہ کیا جائے، اگرچہ تھوڑا ہو۔';

  @override
  String get ramadanBefore => 'مہینے سے پہلے';

  @override
  String get ramadanPlanAdd => 'اپنا کام شامل کریں';

  @override
  String get ramadanPlanAddHint => 'مثلاً: والدین کو فون کرنا';

  @override
  String get ramadanPlanRemove => 'یہ کام تمام دنوں سے ہٹا دیں؟';

  @override
  String nightBegins(int n) {
    return 'آج شام سے رات نمبر $n شروع ہوگی';
  }

  @override
  String get taskFast => 'روزہ';

  @override
  String get taskFastNote => 'بیمار یا مسافر ہوں تو دوسرے دنوں میں قضا کریں۔';

  @override
  String get taskPrayers => 'پانچوں نمازیں وقت پر';

  @override
  String taskPrayersMarked(int n) {
    return '5 میں سے $n ادا نشان زد';
  }

  @override
  String get taskQuran => 'تلاوتِ قرآن';

  @override
  String get taskAdhkar => 'صبح و شام کے اذکار';

  @override
  String get taskVoluntary => 'آج نفلی روزہ';

  @override
  String get taskVoluntaryNote =>
      'رمضان سے ایک دو دن پہلے روزہ نہ رکھیں، سوائے اس کے جو عادتاً رکھتا ہو۔';

  @override
  String get taskIftarDua => 'افطار کی دعا';

  @override
  String get taskNight => 'تراویح یا قیام اللیل';

  @override
  String get taskNightNote =>
      'جو ایمان اور ثواب کی نیت سے رمضان میں قیام کرے، اس کے پچھلے گناہ معاف کر دیے جاتے ہیں۔';

  @override
  String get taskCharity => 'کچھ صدقہ';

  @override
  String get taskCharityNote =>
      'نبی ﷺ سب سے زیادہ سخی تھے، اور رمضان میں سب سے بڑھ کر۔';

  @override
  String get taskQadr => 'لیلۃ القدر کی تلاش';

  @override
  String get taskQadrNote =>
      'اسے آخری عشرے کی طاق راتوں میں تلاش کریں، اور کہیں:';

  @override
  String get taskQadrDua =>
      'اے اللہ! تو معاف کرنے والا ہے، معافی کو پسند کرتا ہے، پس مجھے معاف فرما۔';

  @override
  String get taskZakat => 'صدقۂ فطر';

  @override
  String get taskZakatNote =>
      'نمازِ عید کے لیے نکلنے سے پہلے، چھوٹے بڑے سب کی طرف سے۔';

  @override
  String get prepMakeUp => 'پچھلے رمضان کے قضا روزے رکھ لیں';

  @override
  String get prepMakeUpNote =>
      'عائشہ رضی اللہ عنہا اپنے قضا روزے شعبان میں رکھتی تھیں۔';

  @override
  String get prepTimes => 'اپنے شہر کے اوقات دیکھ لیں';

  @override
  String get prepDoctor => 'دوا اور روزے کے بارے میں ڈاکٹر سے پوچھیں';

  @override
  String get prepDuas => 'جو دعائیں مانگنی ہیں لکھ لیں';

  @override
  String get prepCharity => 'صدقہ اور افطار کرانے کے لیے رقم الگ کریں';

  @override
  String get prepCharityNote =>
      'جو کسی روزہ دار کو افطار کرائے اسے اسی جیسا اجر ملتا ہے۔';

  @override
  String get ayahImageAction => 'تصویر یا وال پیپر';

  @override
  String get cardSquare => 'مربع';

  @override
  String get cardStory => 'اسٹوری';

  @override
  String get cardLock => 'لاک اسکرین';

  @override
  String get cardBackground => 'پس منظر';

  @override
  String get cardTextSize => 'متن کا سائز';

  @override
  String get cardMeaning => 'ترجمہ دکھائیں';

  @override
  String get cardMeaningNoRoom => 'لاک اسکرین پر ترجمے کی جگہ نہیں ہے۔';

  @override
  String get cardTooLong => 'یہ آیت لاک اسکرین کے لیے بہت طویل ہے۔';

  @override
  String get lockSet => 'لاک اسکرین پر لگائیں';

  @override
  String get lockAsk => 'لاک اسکرین کی موجودہ تصویر بدل دیں؟';

  @override
  String get lockDone => 'لاک اسکرین بدل گئی۔';

  @override
  String get lockFailed =>
      'فون نے اجازت نہیں دی۔ تصویر محفوظ کریں، پھر فون کی وال پیپر سیٹنگ میں اسے چنیں۔';

  @override
  String get lockByHand =>
      'تصویر محفوظ کریں، پھر فون کی وال پیپر سیٹنگ میں اسے چنیں۔';

  @override
  String get bgCloth => 'سیاہ کپڑا';

  @override
  String get bgMarble => 'سفید سنگ مرمر';

  @override
  String get bgKaaba => 'کعبہ';

  @override
  String get bgStars => 'رات کا آسمان';

  @override
  String get bgLanterns => 'فانوس';

  @override
  String get bgDunes => 'ریت کے ٹیلے';

  @override
  String get bgMist => 'دھند میں پہاڑیاں';

  @override
  String get bgSea => 'سمندر';

  @override
  String get greetingCards => 'مبارک باد کے کارڈ';

  @override
  String get greetingCardsHint => 'رمضان، عید، حج اور عمرہ کے لیے';

  @override
  String get greetingMessage => 'پیغام';

  @override
  String get greetingFrom => 'آپ کا نام (اختیاری)';

  @override
  String get greetingOther => 'دوسرا پیغام';

  @override
  String get greetingFriday => 'جمعہ';

  @override
  String get greetingThanks => 'شکریہ';

  @override
  String get greetRamadan1 =>
      'اللہ ہمیں عافیت کے ساتھ رمضان نصیب کرے، اور ہمارے روزے اور نمازیں قبول فرمائے۔';

  @override
  String get greetRamadan2 => 'آپ اور آپ کے گھر والوں کو رمضان مبارک۔';

  @override
  String get greetEid => 'اللہ ہم سے اور آپ سے قبول فرمائے۔';

  @override
  String get greetEidFitr2 =>
      'آپ اور آپ کے گھر والوں کو عید مبارک۔ اللہ آپ کی خوشیاں قائم رکھے۔';

  @override
  String get greetEidAdha2 => 'اللہ آپ کی قربانی اور نیک اعمال قبول فرمائے۔';

  @override
  String get greetHajj1 =>
      'اللہ آپ کا حج قبول کرے، آپ کو بخش دے اور سلامتی سے گھر لائے۔';

  @override
  String get greetHajj2 => 'عرفہ کے دن ہمیں اپنی دعاؤں میں یاد رکھیں۔';

  @override
  String get greetUmrah1 =>
      'اللہ آپ کا عمرہ قبول کرے اور پھر اپنے گھر کی حاضری نصیب فرمائے۔';

  @override
  String get greetUmrah2 => 'کعبہ کے پاس ہمیں اپنی دعاؤں میں یاد رکھیں۔';

  @override
  String get greetFriday1 => 'آج نبی ﷺ پر کثرت سے درود بھیجیں۔';

  @override
  String get greetFriday2 =>
      'آج قبولیت کی ایک گھڑی ہے۔ ہمیں دعا میں یاد رکھیں۔';

  @override
  String get greetThanks1 => 'اللہ آپ کو بہترین بدلہ دے۔';

  @override
  String get greetThanks2 =>
      'آپ کی مہربانی کا شکریہ۔ اللہ آپ کو اور آپ کے گھر والوں کو برکت دے۔';

  @override
  String get azanAlertsTitle => 'اذان اور نماز کے الرٹس';

  @override
  String get azanAlertsSubtitle =>
      'نماز کے وقت مکمل آف لائن اذان اور نماز سے پہلے یاد دہانی۔';

  @override
  String get azanMasterToggle => 'نماز کے وقت اذان فعال کریں';

  @override
  String get azanPrayersLabel => 'نمازیں';

  @override
  String get prePrayerReminder => 'اگلی نماز سے پہلے یاد دہانی';

  @override
  String get prePrayerOff => 'بند';

  @override
  String prePrayerMins(int minutes) {
    return '$minutes منٹ';
  }

  @override
  String get muadhinVoiceLabel => 'اذان کی آواز (مؤذن)';

  @override
  String get muadhinMakkah => 'مسجد الحرام · شیخ علی ملا';

  @override
  String get muadhinMadinah => 'مسجد نبوی · شیخ عصام بخاری';

  @override
  String get muadhinAlafasy => 'شیخ مشاری العفاسی';

  @override
  String get muadhinAbdulBasit => 'شیخ عبدالباسط عبدالصمد';

  @override
  String get muadhinRifat => 'شیخ محمد رفعت';

  @override
  String get previewAzan => 'سنیں';

  @override
  String get stopAzan => 'روکیں';

  @override
  String get testAzanBtn => 'اذان چیک کریں';

  @override
  String get azanTestStarted =>
      'اذان چل رہی ہے… روکنے کے لیے نوٹیفکیشن میں روکیں دبائیں۔';

  @override
  String get azanTestStartedIphone =>
      'اذان کا الرٹ 5 سیکنڈ میں آئے گا۔ اصل کی طرح آزمانے کے لیے فون لاک کریں۔';

  @override
  String get azanIphoneNote =>
      'آئی فون پر الرٹ کے ساتھ اذان کا ابتدائی حصہ چلتا ہے، کیونکہ ایپل الرٹ کی آواز 30 سیکنڈ تک محدود رکھتا ہے۔ مکمل اذان سننے کے لیے الرٹ پر ٹیپ کریں، اور الرٹ جاری رکھنے کے لیے ہر چند دن بعد رفیق کھولیں۔';

  @override
  String get trackerTitle => 'میری نمازیں';

  @override
  String get trackerHint => 'نماز پڑھنے کے بعد اسے چھوئیں';

  @override
  String get trackerPrivate => 'صرف اسی فون پر محفوظ رہتا ہے۔';

  @override
  String get trackerPrayed => 'پڑھ لی';

  @override
  String get trackerMissed => 'رہ گئی';

  @override
  String get trackerNotYet => 'ابھی وقت نہیں ہوا';

  @override
  String get trackerNotRequired => 'واجب نہیں';

  @override
  String get trackerNotMarked => 'نشان نہیں لگا';

  @override
  String get trackerDayOff => 'اس دن مجھ پر نماز واجب نہیں';

  @override
  String get trackerDayOffHint =>
      'مثلاً ایامِ حیض میں۔ دن کی باقی نمازیں قضا میں شامل نہیں ہوتیں۔';

  @override
  String get trackerPreviousWeek => 'پچھلا ہفتہ';

  @override
  String get trackerNextWeek => 'اگلا ہفتہ';

  @override
  String get qadaTitle => 'قضا نمازیں';

  @override
  String get qadaEmpty =>
      'ابھی کوئی نہیں۔ جس نماز کو آپ رہ گئی لکھیں وہ یہاں شامل ہو جاتی ہے۔';

  @override
  String get qadaMadeUp => 'ایک قضا پڑھی';

  @override
  String get qadaAddPeriod => 'مدت شامل کریں';

  @override
  String get qadaAddPeriodHint =>
      'کتنے دن؟ ہر دن پانچوں نمازوں میں سے ایک ایک شامل کرتا ہے۔ ہجری سال میں تقریباً 354 دن ہوتے ہیں۔';

  @override
  String get qadaCorrect => 'تعداد درست کریں';

  @override
  String get qadaAdvice =>
      'لمبی مدت کی نمازوں کی قضا میں علماء کا اختلاف ہے۔ اپنے معاملے میں کسی عالم سے پوچھیں۔';

  @override
  String get hijriCalendar => 'ہجری کیلنڈر';

  @override
  String get calendarToday => 'آج';

  @override
  String get calendarPreviousMonth => 'پچھلا مہینہ';

  @override
  String get calendarNextMonth => 'اگلا مہینہ';

  @override
  String get calendarFast => 'مستحب روزہ';

  @override
  String get calendarOccasion => 'خاص دن';

  @override
  String get calendarComingUp => 'آنے والے دن';

  @override
  String get calendarTomorrow => 'کل';

  @override
  String calendarInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دن بعد',
    );
    return '$_temp0';
  }

  @override
  String get calendarCorrection => 'ہجری تاریخ درست کریں';

  @override
  String get calendarDayForward => 'تاریخ ایک دن آگے کریں';

  @override
  String get calendarDayBack => 'تاریخ ایک دن پیچھے کریں';

  @override
  String sourceMuslim(int n) {
    return 'صحیح مسلم $n';
  }

  @override
  String sourceBukhari(int n) {
    return 'صحیح بخاری $n';
  }

  @override
  String sourceTirmidhi(int n) {
    return 'جامع ترمذی $n';
  }

  @override
  String get dayNewYear => 'نیا ہجری سال';

  @override
  String get dayNewYearNote => 'ہجری سال کا پہلا دن۔';

  @override
  String get dayTasua => 'تاسوعا';

  @override
  String get dayTasuaNote =>
      'نبی ﷺ نے اگلے سال نویں کا روزہ رکھنے کا ارادہ فرمایا تھا۔';

  @override
  String get dayAshura => 'عاشورا';

  @override
  String get dayAshuraNote =>
      'امید ہے کہ اس کا روزہ پچھلے سال کے گناہوں کا کفارہ بنے۔';

  @override
  String get dayRamadanNote => 'روزوں کا مہینہ۔';

  @override
  String get dayLastTen => 'رمضان کا آخری عشرہ';

  @override
  String get dayLastTenNote =>
      'ان میں شبِ قدر تلاش کی جاتی ہے۔ پہلی رات 20 تاریخ کی شام سے شروع ہوتی ہے۔';

  @override
  String get dayEidFitr => 'عید الفطر';

  @override
  String get dayEidNote => 'عید کے دن روزہ جائز نہیں۔';

  @override
  String get daySixShawwal => 'شوال کے چھ روزے';

  @override
  String get daySixShawwalNote =>
      'جس نے رمضان کے روزے رکھے پھر شوال کے چھ روزے رکھے، گویا اس نے ہمیشہ روزے رکھے۔ ان کا لگاتار ہونا ضروری نہیں۔';

  @override
  String get dayDhulHijjah => 'عشرۂ ذوالحجہ';

  @override
  String get dayDhulHijjahNote => 'ان میں نیک عمل باقی دنوں سے افضل ہے۔';

  @override
  String get dayTarwiyah => 'یومِ ترویہ';

  @override
  String get dayTarwiyahNote => 'حجاج منیٰ جاتے ہیں۔';

  @override
  String get dayArafah => 'یومِ عرفہ';

  @override
  String get dayArafahNote =>
      'امید ہے کہ اس کا روزہ پچھلے اور اگلے سال کے گناہوں کا کفارہ بنے۔ نبی ﷺ نے عرفات میں وقوف کے دوران یہ روزہ نہیں رکھا۔';

  @override
  String get dayEidAdha => 'عید الاضحیٰ';

  @override
  String get dayTashriq => 'ایامِ تشریق';

  @override
  String get dayTashriqNote =>
      'کھانے پینے کے دن۔ ان میں روزے کی اجازت صرف اس حاجی کو ہے جسے قربانی میسر نہ ہو۔';

  @override
  String get fastWeekly => 'پیر اور جمعرات';

  @override
  String get fastWeeklyNote =>
      'نبی ﷺ پیر اور جمعرات کے روزے کا اہتمام فرماتے تھے۔';

  @override
  String get fastWhite => 'ایامِ بیض';

  @override
  String get fastWhiteNote => 'ہجری مہینے کی 13، 14 اور 15 تاریخ۔';

  @override
  String get fastSpecial => 'عرفہ، عاشورا اور شوال';

  @override
  String get fastSpecialNote =>
      'عرفہ، تاسوعا اور عاشورا سے پہلے، اور شوال کے چھ روزوں کے لیے عید الفطر کی شام۔';

  @override
  String get fastReminders => 'روزے کی یاد دہانی';

  @override
  String get fastRemindersHint =>
      'ایک شام پہلے، تاکہ آپ نیت اور سحری کی تیاری کر سکیں۔';

  @override
  String get fastRemindersPhone => 'یاد دہانیاں اینڈرائیڈ ایپ میں آتی ہیں۔';

  @override
  String get fastReminderTime => 'یاد دہانی کا وقت';

  @override
  String get khatmaDailyReminder => 'روزانہ ختمِ قرآن یاد دہانی';

  @override
  String get khatmaReminderHint =>
      'اگر آج کا ورد باقی ہو تو روزانہ یاد دہانی بھیجتا ہے۔';

  @override
  String khatmaRemainingJuz(Object juz) {
    return '$juz پارہ';
  }

  @override
  String get shareAppBtn => 'رفیق ایپ دوسروں کے ساتھ شیئر کریں';

  @override
  String get shareAppSubtitle =>
      'نیکی کی دعوت دیں — مفت اور اشتہارات سے پاک آف لائن ایپ شیئر کریں۔';

  @override
  String shareAppMessage(int count) {
    return '«رفیق: روزانہ، عمرہ اور حج» (مفت اور آف لائن) — قرآن و ختم پلان، اذان، $count دعائیں اور عمرہ و حج گائیڈ:\nاینڈرائیڈ: https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nویب: https://umrah-duas-companion.web.app';
  }

  @override
  String get shareAppCopied => 'ایپ کا پیغام اور لنکس کاپی ہو گئے ✓';

  @override
  String get sectionAfterPrayerAdhkar => 'نماز کے بعد کے اذکار';

  @override
  String get afterPrayerPill => 'بعد نماز';

  @override
  String get afterPrayerSwitched => 'نماز کے بعد کے اذکار منتخب ہو گئے';

  @override
  String get guideNextStop => 'اگلا مرحلہ';

  @override
  String get guidePrevStop => 'پچھلا';

  @override
  String get guideDoneNext => 'مکمل · اگلا مرحلہ';

  @override
  String get navToday => 'آج';

  @override
  String get navPilgrimage => 'حج و عمرہ';

  @override
  String get navPrayer => 'نماز';

  @override
  String get umrahHajjTitle => 'عمرہ و حج';

  @override
  String get prayerQiblaTitle => 'نماز اور قبلہ';

  @override
  String get hajjLabel => 'حج';

  @override
  String stepsDone(Object done, Object total) {
    return '$total میں سے $done مکمل';
  }

  @override
  String inHoursMinutes(Object h, Object m) {
    return '$h گھنٹے $m منٹ میں';
  }

  @override
  String inMinutes(Object m) {
    return '$m منٹ میں';
  }

  @override
  String get forRightNow => 'اس وقت کے لیے';

  @override
  String adhkarCount(Object n) {
    return '$n اذکار';
  }

  @override
  String get startAdhkar => 'شروع کریں';

  @override
  String get guidePromoTitle => 'عمرہ و حج، قدم بہ قدم';

  @override
  String get guidePromoBody => 'ہر مرحلہ اپنی دعا کے ساتھ، بغیر انٹرنیٹ';

  @override
  String get yourNextStep => 'آپ کا اگلا قدم';

  @override
  String get tasbihTitle => 'تسبیح';

  @override
  String tasbihToday(Object n) {
    return 'آج: $n';
  }

  @override
  String get tasbihTap => 'گننے کے لیے یہاں چھوئیں';

  @override
  String get tasbihTarget => 'دور کی تعداد';

  @override
  String get tasbihNoTarget => 'بلا حد';

  @override
  String tasbihRounds(Object n) {
    return 'دور: $n';
  }

  @override
  String get tasbihResetQuestion => 'کیا آج کے لیے اس ذکر کی گنتی صفر کر دیں؟';

  @override
  String qiblaBearingShort(Object degrees, Object direction) {
    return '$degrees° $direction';
  }

  @override
  String get adjustTimes => 'اوقات درست کریں';

  @override
  String get adjustTimesHint =>
      'اپنی مسجد کے اوقات کے مطابق کسی نماز کو چند منٹ آگے یا پیچھے کریں۔ اذان، یاد دہانیاں اور ویجیٹ انہی اوقات پر چلیں گے۔ یہ تبدیلی آپ کے موجودہ شہر کے لیے محفوظ رہتی ہے۔';

  @override
  String get minutesEarlier => 'ایک منٹ پہلے';

  @override
  String get minutesLater => 'ایک منٹ بعد';

  @override
  String minutesSigned(Object n) {
    return '$n منٹ';
  }

  @override
  String get adjustReset => 'سب صفر کریں';

  @override
  String get setLocation => 'اپنا مقام منتخب کریں';

  @override
  String get setLocationHint => 'یہ مکہ مکرمہ کے اوقات ہیں۔';

  @override
  String get sebhaCustomize => 'تسبیح کا انداز';

  @override
  String get sebhaShape => 'دانوں کی شکل';

  @override
  String get sebhaColor => 'رنگ';

  @override
  String get sebhaRound => 'گول';

  @override
  String get sebhaOval => 'بیضوی';

  @override
  String get sebhaFaceted => 'تراشیدہ';

  @override
  String get sebhaWood => 'زیتون کی لکڑی';

  @override
  String get sebhaAmber => 'عنبر';

  @override
  String get sebhaCarnelian => 'عقیق';

  @override
  String get sebhaEmerald => 'زمرد';

  @override
  String get sebhaOnyx => 'سیاہ عقیق';

  @override
  String get sebhaPearl => 'موتی';

  @override
  String get findDoor => 'قریب ترین دروازہ';

  @override
  String get placesToVisit => 'زیارت کے مقامات';

  @override
  String get cityMakkah => 'مکہ مکرمہ';

  @override
  String get cityMadinah => 'مدینہ منورہ';

  @override
  String get haramName => 'مسجد الحرام';

  @override
  String get nabawiName => 'مسجد نبوی';

  @override
  String gateNumber(Object number) {
    return 'دروازہ $number';
  }

  @override
  String get womenEntrance => 'خواتین کا داخلی راستہ';

  @override
  String get allDoors => 'تمام دروازے';

  @override
  String get otherDoorsNearby => 'آپ کے قریب مزید';

  @override
  String get rawdahTitle => 'ریاض الجنۃ';

  @override
  String get rawdahHint =>
      'داخلے کے لیے نسک ایپ کا اجازت نامہ ضروری ہے۔ مردوں اور خواتین کے اوقات اور راستے الگ ہیں۔';

  @override
  String get farFromMosque => 'آپ ابھی اس مسجد کے قریب نہیں ہیں۔';

  @override
  String get noDoorData =>
      'اس مسجد کے دروازوں کے مقامات ابھی ایپ میں شامل نہیں ہیں۔';

  @override
  String get weakGpsHint =>
      'یہاں جی پی ایس کمزور ہے۔ دروازے پر لکھا نمبر دیکھ لیں۔';

  @override
  String get doorsHint =>
      'انٹرنیٹ کے بغیر کام کرتا ہے۔ آپ کا مقام اسی فون میں رہتا ہے۔';

  @override
  String get openInMaps => 'نقشے میں کھولیں';

  @override
  String get mapLinkCopied => 'نقشے کا لنک کاپی ہو گیا';

  @override
  String get placesHint => 'جانے سے پہلے اوقات اور رسائی معلوم کر لیں۔';

  @override
  String get todayDoorDetail => 'دروازے اور ریاض الجنۃ';

  @override
  String get todayPlacesDetail => 'مکہ اور مدینہ';

  @override
  String get mapDataCredit =>
      'نقشے کا ڈیٹا © OpenStreetMap معاونین، Overture Maps Foundation';

  @override
  String get walkingDirections => 'نقشے میں پیدل راستہ';

  @override
  String get courtyardGate => 'صحن کا دروازہ';

  @override
  String get lostCard => 'راستہ بھول گئے؟';

  @override
  String get lostCardHint => 'عربی کارڈ جس میں آپ کا ہوٹل اور رابطے ہیں';

  @override
  String get lostCardMeaning =>
      'اس میں لکھا ہے: مجھے راستہ نہیں مل رہا، براہِ کرم میری مدد کریں۔';

  @override
  String get lostCardEmpty =>
      'اپنا ہوٹل اور ایک رابطہ شامل کریں تاکہ مدد کرنے والا جان سکے کہ آپ کو کہاں پہنچانا ہے اور کس کو کال کرنی ہے۔';

  @override
  String get lostCardFill => 'کارڈ مکمل کریں';

  @override
  String get lostCardEdit => 'کارڈ میں ترمیم کریں';

  @override
  String get lostCardEditHint =>
      'یہ معلومات آپ کی مدد کرنے والے پڑھیں گے۔ ہو سکے تو ہوٹل کا نام اور پتہ اس کے اپنے کارڈ سے عربی میں لکھیں۔ کمرہ نمبر نہ لکھیں۔';

  @override
  String get lostCardHotel => 'ہوٹل کا نام';

  @override
  String get lostCardAddress => 'ہوٹل کا پتہ یا قریبی مشہور جگہ';

  @override
  String get lostCardHotelPhone => 'ہوٹل کا فون';

  @override
  String get lostCardGroup => 'گروپ یا کاروان کا نام';

  @override
  String get lostCardName => 'آپ کا نام';

  @override
  String get lostCardMapHint =>
      'کارڈ پر نقشے کا بٹن لانے کے لیے ہوٹل کے دروازے پر کھڑے ہو کر اسے ”واپسی کا راستہ“ میں محفوظ کریں۔';

  @override
  String get lostCardShow => 'کارڈ دکھائیں';

  @override
  String get backupTitle => 'بیک اپ فائل';

  @override
  String get backupHint =>
      'نیا فون لے رہے ہیں؟ اپنے رابطے، ہوٹل، ختم، محفوظ دعائیں اور ترتیبات فائل میں محفوظ کریں اور وہاں بحال کریں۔ جس کے پاس فائل ہو وہ اسے پڑھ سکتا ہے، اس لیے اسے اپنے پاس رکھیں۔';

  @override
  String get backupSave => 'بیک اپ محفوظ کریں';

  @override
  String get backupRestore => 'بحال کریں';

  @override
  String get backupSaved => 'بیک اپ محفوظ ہو گیا';

  @override
  String get backupSaveFailed =>
      'بیک اپ محفوظ نہیں ہوا۔ کوئی اور فولڈر چن کر دوبارہ کوشش کریں۔';

  @override
  String backupRestoreQuestion(String date) {
    return 'کیا $date کا بیک اپ بحال کریں؟ یہ اس فون میں موجود آپ کے رابطوں، پیش رفت اور ترتیبات کی جگہ لے لے گا۔';
  }

  @override
  String get backupRestored => 'بیک اپ بحال ہو گیا';

  @override
  String get backupNotValid =>
      'یہ فائل رفیق کا بیک اپ نہیں یا خراب ہے۔ کچھ تبدیل نہیں ہوا۔';

  @override
  String get backupTooNew =>
      'یہ بیک اپ رفیق کے نئے ورژن کا ہے۔ پہلے ایپ اپ ڈیٹ کریں، پھر بحال کریں۔';

  @override
  String get backupRestoreFailed =>
      'بیک اپ بحال نہیں ہو سکا۔ آپ کا ڈیٹا ویسا ہی ہے۔';

  @override
  String get guidanceTitle => 'احکام اور رہنمائی';

  @override
  String get guidanceDraft => 'مسودہ، ابھی کسی عالم نے نہیں دیکھا';

  @override
  String get guidanceDraftBody =>
      'اس پر اعتماد نہ کریں۔ شائع شدہ ایپ میں یہ تب تک نہیں دکھے گا جب تک کوئی اہل عالم اس کی منظوری نہ دے۔';

  @override
  String get guidanceAvoid => 'اس سے بچیں';

  @override
  String get guidanceDiffer => 'علماء کا اختلاف ہے';

  @override
  String get guidanceMistake => 'غلطی';

  @override
  String get guidanceInstead => 'درست';

  @override
  String get guidanceSources => 'حوالہ جات';

  @override
  String get guidanceAskScholar =>
      'یہ عمومی رہنمائی ہے۔ اپنے خاص معاملے کے لیے کسی عالم یا اپنے گروپ کے رہنما سے پوچھیں۔';

  @override
  String get guidanceLinkCopied => 'لنک کاپی ہو گیا';

  @override
  String get hajjTypeQuestion => 'آپ کون سا حج کر رہے ہیں؟';

  @override
  String get hajjTypeCompare => 'تینوں قسموں کا موازنہ';

  @override
  String get drawingReplay => 'حرکت دوبارہ دیکھنے کے لیے تصویر کو چھوئیں';

  @override
  String get sectionSleep => 'سونے کے اذکار';

  @override
  String get sectionTravel => 'سفر کی دعائیں';

  @override
  String get sectionFood => 'کھانے کی دعائیں';

  @override
  String get sectionFasting => 'سحری اور افطار';

  @override
  String get duaMomentSuhoor => 'سحری کا وقت';

  @override
  String get duaMomentIftar => 'افطار کے وقت';

  @override
  String get duaMomentSleep => 'سونے سے پہلے';

  @override
  String get duaDailyAdhkar => 'روزانہ کے اذکار';

  @override
  String get duaTimes => 'موقع کے اذکار';

  @override
  String get duaGroupWorship => 'عمرہ، قرآن اور سنت';

  @override
  String get duaGroupPeople => 'دوسروں کے لیے دعا';

  @override
  String duaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دعائیں',
      one: '1 دعا',
    );
    return '$_temp0';
  }

  @override
  String get duaContinue => 'جہاں رکے تھے وہیں سے جاری رکھیں';

  @override
  String get duaAllSections => 'تمام دعائیں';

  @override
  String get duaList => 'فہرست';

  @override
  String get duaAbout => 'اس دعا کے بارے میں';

  @override
  String get duaAboutSource => 'ماخذ';

  @override
  String get duaWasiyyaHint =>
      'وہ دعائیں جن کی گھر والوں اور دوستوں نے آپ سے درخواست کی';

  @override
  String get duaRamadanLink => 'سحری اور افطار کی دعائیں';

  @override
  String get sourceAdapted => 'ماخوذ';

  @override
  String get sourceWeak => 'سند ضعیف';

  @override
  String get tafsir => 'تفسیر';

  @override
  String get tafsirRead => 'اس آیت کی تفسیر پڑھیں';

  @override
  String get tafsirChoose => 'تفسیر منتخب کریں';

  @override
  String tafsirOtherLanguage(Object language) {
    return 'آپ کی زبان میں ابھی ایسی کوئی تفسیر نہیں جسے ایپس شائع کر سکیں۔ یہ تفسیر دوسری زبان میں ہے: $language۔ آپ کوئی اور زبان منتخب کر سکتے ہیں۔';
  }

  @override
  String tafsirSharedText(Object ayah) {
    return 'اس تفسیر میں اس آیت کا الگ متن نہیں۔ یہاں $ayah کا متن دکھایا گیا ہے۔';
  }

  @override
  String get tafsirMissing => 'تفسیر نہیں کھل سکی۔';

  @override
  String get wordMeanings => 'الفاظ کے معانی';

  @override
  String get previousAyah => 'پچھلی آیت';

  @override
  String get nextAyah => 'اگلی آیت';

  @override
  String sourceVersion(Object site, Object version) {
    return '$site، ورژن $version';
  }

  @override
  String get namesTitle => 'اللہ کے ننانوے نام';

  @override
  String get namesHint => 'ان کے معانی اور قرآن میں ان کے مقامات';

  @override
  String get namesListNote =>
      'یہ فہرست جامع ترمذی (3507) کی ہے۔ محدثین کے نزدیک اسے کسی راوی نے جمع کیا، اس لیے دوسری فہرستیں مختلف ہیں۔';

  @override
  String get hadithTitle => 'حدیث لائبریری';

  @override
  String get hadithHint => 'موضوع کے لحاظ سے احادیث، شرح کے ساتھ';

  @override
  String get hadithSaved => 'محفوظ احادیث';

  @override
  String get hadithSave => 'حدیث محفوظ کریں';

  @override
  String get hadithUnsave => 'محفوظ سے ہٹائیں';

  @override
  String get hadithExplanation => 'شرح';

  @override
  String get hadithLessons => 'حدیث کے فوائد';

  @override
  String get hadithOtherLanguage =>
      'اس حدیث کا آپ کی زبان میں ترجمہ ابھی نہیں، اس لیے عربی میں دکھائی گئی ہے۔';

  @override
  String get hadithMissing => 'احادیث نہیں کھل سکیں۔';

  @override
  String get nameInAyah => 'قرآن میں';

  @override
  String get nameSenseInAyah => 'قرآن میں اس کا مفہوم';

  @override
  String get nameInHadith => 'حدیث میں';

  @override
  String get nameOnlyInList => 'اس نام کی کوئی آیت نہیں ملی؛ یہ فہرست سے ہے۔';

  @override
  String get openAyah => 'آیت کھولیں';

  @override
  String get learnTitle => 'پڑھیں اور سیکھیں';

  @override
  String get searchApp => 'پوری ایپ میں تلاش کریں';

  @override
  String get searchAppHint => 'آیت، دعا، حدیث، منسک یا ٹول';

  @override
  String get searchInApp => 'ایپ میں';

  @override
  String get searchAyat => 'آیات';

  @override
  String get searchMeaning => 'قرآن کا ترجمہ';

  @override
  String get searchGuide => 'مناسک اور رہنمائی';

  @override
  String searchShowAll(Object n) {
    return 'سب دکھائیں ($n)';
  }

  @override
  String searchNothing(Object query) {
    return '“$query” کے لیے کچھ نہیں ملا';
  }

  @override
  String get searchNothingHint => 'چھوٹا یا کوئی دوسرا لفظ آزمائیں۔';

  @override
  String get reciterSearch => 'نام سے تلاش کریں';

  @override
  String get reciterAll => 'سب';

  @override
  String get reciterMurattal => 'مرتل';

  @override
  String get reciterMujawwad => 'مجوّد';

  @override
  String get reciterTeaching => 'تعلیمی';

  @override
  String get reciterYours => 'آپ کے قاری';

  @override
  String get reciterFavourite => 'پسندیدہ میں شامل کریں';

  @override
  String get reciterUnfavourite => 'پسندیدہ سے ہٹائیں';

  @override
  String get reciterNoFavourites =>
      'ابھی کوئی پسندیدہ نہیں۔ قاری کے ساتھ ستارے کو چھوئیں۔';

  @override
  String get reciterNotFound => 'کوئی قاری نہیں ملا۔';

  @override
  String get reciterNothingSaved => 'ابھی کچھ محفوظ نہیں۔';

  @override
  String reciterPlay(String name) {
    return '$name چلائیں';
  }
}
