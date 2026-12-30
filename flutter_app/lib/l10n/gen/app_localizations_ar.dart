// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get small => 'الصغرى';

  @override
  String get middle => 'الوسطى';

  @override
  String get aqabah => 'العقبة';

  @override
  String get confirmReset => 'تأكيد التصفير';

  @override
  String resetTheCurrentCounterOf(Object activeLapCount) {
    return 'هل تريد تصفير العدّاد الحالي ($activeLapCount من 7)؟';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get reset => 'تصفير';

  @override
  String allahuAkbarPebbleOf7(Object before) {
    return 'الله أكبر — الحصاة $before من 7';
  }

  @override
  String countedLapOf7(Object before) {
    return 'تم احتساب الشوط $before من 7';
  }

  @override
  String get gpsLapTitle => 'عدّ الأشواط بالـ GPS';

  @override
  String get gpsLapOptional => 'اختياري، ويبقى العدّ بالضغط متاحاً دائماً.';

  @override
  String get gpsLapHowTawaf =>
      'شغّله عندما تكون بمحاذاة الحجر الأسود. يهتز الهاتف كلما احتسب شوطاً.';

  @override
  String get gpsLapHowSai =>
      'شغّله عند الصفا، أو عند الطرف الذي يبدأ منه شوطك التالي. يهتز الهاتف كلما احتسب شوطاً.';

  @override
  String get gpsLapLimit =>
      'قد يخطئ الـ GPS بعشرات الأمتار داخل الحرم، وقد يفوته شوط أو يخطئ في احتسابه. فتابع العدّ بنفسك أيضاً.';

  @override
  String get gpsLapSeventh => 'الشوط السابع تؤكده بنفسك.';

  @override
  String get gpsLapScreenOn =>
      'أبقِ التطبيق مفتوحاً والشاشة مضاءة. موقعك لا يغادر هذا الهاتف.';

  @override
  String get gpsLapTurnOn => 'تشغيل العدّ بالـ GPS';

  @override
  String get gpsLapNoSignal =>
      'جارٍ البحث عن إشارة GPS جيدة. اضغط بعد كل شوط الآن.';

  @override
  String get gpsLapAwayTawaf => 'أنت بعيد عن الكعبة، فلا يمكن العدّ بالـ GPS.';

  @override
  String get gpsLapAwaySai =>
      'أنت بعيد عن الصفا والمروة، فلا يمكن العدّ بالـ GPS.';

  @override
  String get gpsLapWaitTawaf => 'يبدأ العدّ بالـ GPS من محاذاة الحجر الأسود.';

  @override
  String get gpsLapWaitSafa => 'يبدأ العدّ بالـ GPS من الصفا.';

  @override
  String get gpsLapWaitMarwah => 'يبدأ العدّ بالـ GPS من المروة.';

  @override
  String gpsLapFollowing(int lap) {
    return 'يتابع الـ GPS الشوط $lap.';
  }

  @override
  String gpsLapCounted(int lap) {
    return 'احتسب الـ GPS الشوط $lap. إن كان خطأً فتراجع عنه.';
  }

  @override
  String get gpsLapUnsure => 'الـ GPS غير متأكد من هذا الشوط. اضغط عند إتمامه.';

  @override
  String get gpsLapConfirmLast =>
      'يبدو أن الشوط السابع اكتمل. اضغط بعد أن تتمّه.';

  @override
  String get gpsLapLocationOff =>
      'خدمة الموقع متوقفة. فعّلها أو تابع العدّ بالضغط.';

  @override
  String get gpsLapDenied => 'لم يُسمح للتطبيق بالموقع. تابع العدّ بالضغط.';

  @override
  String get gpsLapUnavailable =>
      'تعذّرت قراءة الـ GPS الآن. تابع العدّ بالضغط.';

  @override
  String gpsLapAlready(int lap) {
    return 'احتسب الـ GPS الشوط $lap للتو.';
  }

  @override
  String get gpsLapCountAnyway => 'احتسب شوطاً آخر';

  @override
  String get undo => 'تراجع';

  @override
  String get tawaf => 'الطواف';

  @override
  String get saI => 'السعي';

  @override
  String get jamarat => 'الجمرات';

  @override
  String get completed => 'تقبّل الله طاعتك ✓';

  @override
  String get allahuAkbarTap => 'الله أكبر · اضغط هنا';

  @override
  String get tapAfterEachLap => 'اضغط بعد كل شوط';

  @override
  String get undo2 => 'تراجع (-1)';

  @override
  String get favorites => 'المفضلة';

  @override
  String get translation => 'تبديل لغة الترجمة';

  @override
  String get nightMode => 'الوضع الليلي';

  @override
  String get duas => 'الأدعية';

  @override
  String get umrah => 'العمرة';

  @override
  String get counter => 'العدّاد';

  @override
  String get qibla => 'القبلة';

  @override
  String get search => 'بحث';

  @override
  String saved(Object favoritesCount) {
    return 'المفضلة ($favoritesCount)';
  }

  @override
  String get wasiyya => 'الوصايا';

  @override
  String get prayerTimesQiblaUpdatedOffline =>
      'تم تحديث المواقيت والقبلة محلياً بناءً على موقعك ✓';

  @override
  String get locationServiceGpsIsOff =>
      'خدمة الموقع (GPS) متوقفة. يمكنك تفعيلها أو اختيار مدينتك من القائمة.';

  @override
  String get locationPermissionDeclinedYouCan =>
      'لم يتم منح إذن الموقع. يمكنك اختيار مدينتك يدوياً في أي وقت.';

  @override
  String get locationPermissionIsBlockedIn =>
      'إذن الموقع محظور في إعدادات الجهاز. يمكنك تفعيله من الإعدادات أو اختيار مدينة.';

  @override
  String get gpsTimedOutIndoorsTry =>
      'استغرق تحديد الموقع وقتاً طويلاً (جرّب بالقرب من نافذة أو اختر مدينتك من القائمة).';

  @override
  String get couldNotReadGpsRight =>
      'تعذّر قراءة GPS الآن. تأكد من تفعيل الموقع أو اختر مدينتك من القائمة.';

  @override
  String get n100Offline => 'محلي بدون إنترنت';

  @override
  String get locating => 'جاري التحديد...';

  @override
  String get useMyGps => 'تحديد موقعي (GPS)';

  @override
  String get cityMethod => 'المدينة والطريقة';

  @override
  String get privacyFirstCoordinatesStayStrictly =>
      'خصوصية تامة: يُستخدم الموقع محلياً على جهازك فقط لحساب المواقيت والقبلة ولا يُرسل لأي خادم.';

  @override
  String get nextPrayer => 'الصلاة القادمة';

  @override
  String get inLabel => 'متبقي';

  @override
  String get qiblaCompass => 'بوصلة القبلة';

  @override
  String get nearTheKaaba => 'بجوار الكعبة المشرفة';

  @override
  String get youAreInMakkahMay =>
      'أنت داخل مكة المكرمة — تقبّل الله عمرتك وطاعتك';

  @override
  String get alignedWithTheQibla => 'أنت الآن باتجاه القبلة الشريفة ✓';

  @override
  String turnRight(Object deltaToQibla) {
    return 'استدر يميناً بمقدار $deltaToQibla°';
  }

  @override
  String turnLeft(Object deltaToQibla) {
    return 'استدر يساراً بمقدار $deltaToQibla°';
  }

  @override
  String distanceToKaabaKmMove(Object distanceToKaabaKm) {
    return 'المسافة إلى الكعبة: $distanceToKaabaKm كم · حرّك الهاتف على شكل ∞ للمعايرة';
  }

  @override
  String get orientNorth => 'تدوير الشمال:';

  @override
  String get liveCompassRotatesAutomaticallyOn =>
      'البوصلة الحية تعمل تلقائياً على الهواتف المزودة بمستشعر مغناطيسي.';

  @override
  String get todaySPrayerTimes => 'مواقيت الصلاة اليوم';

  @override
  String get next => 'القادمة';

  @override
  String get midnight => 'منتصف الليل';

  @override
  String get last3rdTahajjud => 'الثلث الأخير (التهجد)';

  @override
  String get openMorningAdhkar => 'انتقل إلى أذكار الصباح';

  @override
  String get openEveningAdhkar => 'انتقل إلى أذكار المساء';

  @override
  String get authenticPropheticRemembranceForThis =>
      'الذكر المأثور بعد الصلاة وبداية اليوم ومسائه';

  @override
  String get cityPrayerCalculation => 'المدينة وإعدادات حساب الصلاة';

  @override
  String get calculationMethod => 'طريقة الحساب';

  @override
  String get asrJuristic => 'مذهب العصر:';

  @override
  String get searchCityMakkahCairoJakarta =>
      'ابحث عن مدينة (مكة، القاهرة، جاكرتا...)';

  @override
  String stepOf(Object stepNumber, Object totalSteps) {
    return 'خطوة $stepNumber من $totalSteps';
  }

  @override
  String get counter7 => 'العدّاد (7)';

  @override
  String get done => 'تمّت ✓';

  @override
  String get mark => 'إتمام';

  @override
  String dua(Object i) {
    return 'دعاء $i';
  }

  @override
  String get stopAudio => 'إيقاف الصوت';

  @override
  String get listenToDua => 'استماع للدعاء';

  @override
  String get jamarat2 => 'عدّاد الجمرات';

  @override
  String get counter2 => 'العدّاد (7)';

  @override
  String get addPrayerRequest => 'إضافة وصية دعاء';

  @override
  String get personName => 'الاسم (مثال: الوالدة، أحمد...)';

  @override
  String get prayerRequest => 'الدعاء المطلوب';

  @override
  String get save => 'حفظ';

  @override
  String get goodnessInThisWorldHereafter => 'الدعاء بخيري الدنيا والآخرة';

  @override
  String get personalDuaListWasiyya => 'قائمة الوصايا (أمانات الدعاء)';

  @override
  String get saveNamesRequestsToPray =>
      'احفظ أسماء من أوصاك بالدعاء في الحرم — تعمل 100% أوفلاين';

  @override
  String get addPrayerRequest2 => 'إضافة اسم ووصية دعاء';

  @override
  String get uncheckAll => 'إعادة التحديد لعمرة جديدة';

  @override
  String all(Object all) {
    return 'الكل ($all)';
  }

  @override
  String pending(Object pendingCount) {
    return 'متبقي ($pendingCount)';
  }

  @override
  String prayed(Object doneCount) {
    return 'تم الدعاء ($doneCount)';
  }

  @override
  String get addYourParentsFamilyAnd =>
      'أضف أسماء والديك وأهلك وأحبابك لتدعو لهم بظهر الغيب في الطواف والسعي والملتزم.';

  @override
  String get noItemsInThisFilter => 'لا توجد عناصر في هذا التصنيف';

  @override
  String get delete => 'حذف';

  @override
  String index(Object sectionTitle, Object list) {
    return 'فهرس $sectionTitle ($list)';
  }

  @override
  String get close => 'إغلاق';

  @override
  String get saved2 => '★ محفوظ';

  @override
  String get save2 => '★ حفظ';

  @override
  String get share => 'مشاركة';

  @override
  String positionOfTotal(Object index, Object total) {
    return '$index من $total';
  }

  @override
  String get listen => 'استماع';

  @override
  String stop(Object currentRep, Object totalReps) {
    return 'إيقاف ($currentRep/$totalReps)';
  }

  @override
  String get stop2 => 'إيقاف';

  @override
  String get nextDua => 'الدعاء التالي';

  @override
  String get confirmLapReset => 'تأكيد تصفير الأشواط';

  @override
  String resetCounterCurrentlyOf7(Object modeName, Object count) {
    return 'هل أنت متأكد من تصفير عدّاد $modeName (الحالي: $count من 7)؟';
  }

  @override
  String get lap => '+ شوط';

  @override
  String get duaTranslationTransliteration => 'ترجمة الأدعية والنطق';

  @override
  String get translit => 'نطق لاتيني';

  @override
  String quranTranslationSource(String source) {
    return 'ترجمة القرآن: $source';
  }

  @override
  String get autoSystem => 'تلقائي (النظام)';

  @override
  String get adhkarRemindersAndroidWidget =>
      'تذكيرات الأذكار وويدجت الشاشة الرئيسية';

  @override
  String get n100OfflineOnDeviceReminders =>
      'تذكيرات محلية 100% بدون إنترنت • ولإضافة الويدجت: اضغط مطوّلاً على الشاشة الرئيسية ← الأدوات (Widgets) ← رفيق.';

  @override
  String get scheduledOfflineRemindersTheHome =>
      'تعمل تذكيرات الأذكار وويدجت الشاشة الرئيسية على تطبيق أندرويد المثبّت على جهازك.';

  @override
  String get morningAdhkar => 'أذكار الصباح ☀️';

  @override
  String get eveningAdhkar => 'أذكار المساء 🌙';

  @override
  String get fridayAlKahfSalawat10 => 'الجمعة (الكهف والصلاة على النبي ﷺ)';

  @override
  String get homeScreenWidgetUpdatedWith =>
      'تم تحديث ويدجت الشاشة الرئيسية بالدعاء الحالي ✓';

  @override
  String get addTheWidgetFromYour => 'أضف الويدجت أولاً من شاشة جهازك الرئيسية';

  @override
  String get syncWidget => 'تحديث الويدجت';

  @override
  String get testReminderNotificationSent => 'تم إرسال إشعار تجريبي ✓';

  @override
  String get testAlert => 'إشعار تجريبي';

  @override
  String get couldNotSaveImage => 'تعذر حفظ الصورة، تم نسخ النص بدلاً منها';

  @override
  String get formattedDuaCopiedForSharing => 'تم نسخ الدعاء منسّقاً للمشاركة';

  @override
  String get shareDuaCard => 'مشاركة بطاقة الدعاء';

  @override
  String get saveImagePng => 'حفظ كصورة PNG';

  @override
  String get copyText => 'نسخ منسّق';

  @override
  String get noMatchingDuasFound => 'لا توجد نتائج مطابقة';

  @override
  String get searchResults => 'نتائج البحث';

  @override
  String get tryAnotherArabicKeywordSuch =>
      'جرّب كلمة أخرى مثل: المغفرة، الرزق، الذرية، الإخلاص، الشفاء.';

  @override
  String get clearTheSearchBoxTo => 'امسح مربع البحث للعودة إلى جميع البطاقات.';

  @override
  String get noFavoritesYet => 'قائمة المفضلة فارغة';

  @override
  String get tapTheStarButtonOn =>
      'اضغط على أيقونة النجمة أعلى أي دعاء لحفظه هنا للرجوع السريع أثناء الطواف والسعي.';

  @override
  String get tapTheFavoritesButtonAgain =>
      'اضغط على زر المفضلة مرة أخرى للعودة إلى الأقسام.';

  @override
  String opened(Object effectiveAdhkarMode) {
    return 'تم فتح قسم $effectiveAdhkarMode';
  }

  @override
  String showingFavorites(Object favoriteKeys) {
    return 'عرض الأدعية المفضلة ($favoriteKeys)';
  }

  @override
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  ) {
    return 'قراءة صامتة — تكرار ($repNum / $totalReps) • $remainingSec ث';
  }

  @override
  String silentAutoAdvanceNextIn(Object remainingSec) {
    return 'قراءة صامتة تلقائية — التالي خلال $remainingSec ث';
  }

  @override
  String finishedMovingToNextCard(Object remainingSec) {
    return 'اكتملت التلاوة — الانتقال للبطاقة التالية خلال $remainingSec ث';
  }

  @override
  String cachingQuranRecitationsOffline0(Object items) {
    return 'جاري حفظ تلاوات القرآن أوفلاين (0 / $items)...';
  }

  @override
  String savingOfflineAudio(Object completed, Object total, Object pct) {
    return 'حفظ التلاوات أوفلاين: $completed من $total ($pct%)';
  }

  @override
  String get allQuranRecitationsCachedReady =>
      'تم حفظ جميع التلاوات أوفلاين بنجاح! التطبيق جاهز للعمل بدون إنترنت.';

  @override
  String get darkGold => 'أسود وذهبي (ليلي)';

  @override
  String get haramEmerald => 'أخضر إسلامي';

  @override
  String get pureDaylight => 'نهاري نقي';

  @override
  String get warmParchment => 'أسود وذهبي (نهاري)';

  @override
  String get ummAlQuraMakkah => 'أم القرى (مكة المكرمة)';

  @override
  String get muslimWorldLeague => 'رابطة العالم الإسلامي';

  @override
  String get egyptianGeneralAuthority => 'الهيئة المصرية العامة للمساحة';

  @override
  String get univOfIslamicSciencesKarachi => 'جامعة العلوم الإسلامية (كراتشي)';

  @override
  String get isnaNorthAmerica => 'الجمعية الإسلامية بأمريكا الشمالية (ISNA)';

  @override
  String get kemenagIndonesia => 'وزارة الشؤون الدينية الإندونيسية (KEMENAG)';

  @override
  String get diyanetTurkey => 'رئاسة الشؤون الدينية التركية (Diyanet)';

  @override
  String get ummAlQura => 'أم القرى';

  @override
  String get mwl => 'رابطة العالم';

  @override
  String get egypt => 'المصرية';

  @override
  String get karachi => 'كراتشي';

  @override
  String get standardShafiIMalikiHanbali => 'الجمهور (الشافعي/المالكي/الحنبلي)';

  @override
  String get hanafi => 'الحنفي';

  @override
  String get standard => 'الجمهور';

  @override
  String get fajr => 'الفجر';

  @override
  String get sunrise => 'الشروق';

  @override
  String get dhuhr => 'الظهر';

  @override
  String get asr => 'العصر';

  @override
  String get maghrib => 'المغرب';

  @override
  String get isha => 'العشاء';

  @override
  String get zikrUmrahDuas => 'رفيق · يومي وعمرة وحج';

  @override
  String searchAllDuas(int count) {
    return 'ابحث في جميع الأدعية ($count دعاء)...';
  }

  @override
  String get settingsTheme => 'الإعدادات والمظهر';

  @override
  String get language => 'اللغة';

  @override
  String get appearance => 'اختر المظهر';

  @override
  String get duaTypographySize => 'حجم خط الدعاء';

  @override
  String get offlineQuranAudio => 'التلاوات أوفلاين (للحرم بدون نت)';

  @override
  String get cacheMisharyAlafasyQuranRecitations =>
      'احفظ تلاوات الآيات بصوت الشيخ مشاري العفاسي للاستماع داخل الحرم دون إنترنت.';

  @override
  String get saveAllQuranAudioOffline => 'تحميل وحفظ جميع التلاوات أوفلاين';

  @override
  String get allQuranAudioSavedOffline => 'تم حفظ التلاوات أوفلاين بنجاح';

  @override
  String get previous => 'السابق';

  @override
  String get readySwipeOrTapNext =>
      'جاهز — اسحب البطاقة أو اضغط التالي للاستماع والتنقل التلقائي';

  @override
  String get silentModeAutoAdvancesBy =>
      'الوضع الصامت مفعّل — تنقل تلقائي حسب مدة القراءة';

  @override
  String get autoAudioEnabled2 => 'تم تفعيل التلاوة الصوتية التلقائية';

  @override
  String get playbackStopped => 'تم إيقاف التشغيل والتنقل التلقائي';

  @override
  String get recitingHolyQuranVerse => 'يتلو الآن تلاوة القرآن الكريم...';

  @override
  String get recitingSupplication => 'يتلو الدعاء الآن...';

  @override
  String get finishedRecitingTapNextTo =>
      'اكتملت التلاوة — اضغط التالي للانتقال';

  @override
  String get morning4Am11Am => 'أذكار الصباح (٤ ص – ١١ ص)';

  @override
  String get evening4Pm11Pm => 'أذكار المساء (٤ م – ١١ م)';

  @override
  String get umrahRites => 'مناسك العمرة';

  @override
  String get holyQuran => 'القرآن الكريم';

  @override
  String get sunnahDuas => 'جوامع السنة';

  @override
  String get spouseKids => 'الزوجة والأولاد';

  @override
  String get kinship => 'الأرحام والأقارب';

  @override
  String get friends => 'الأهل والأصدقاء';

  @override
  String get ummahDeceased => 'الأمة والمتوفى';

  @override
  String completed2(Object current, Object target) {
    return 'اكتمل التكرار ($current / $target)';
  }

  @override
  String repeatCounterTap(Object current, Object target) {
    return 'عدّاد التكرار: $current / $target (اضغط للعدّ)';
  }

  @override
  String get completedAllUmrahRitesMay =>
      'أتممت مناسك العمرة كاملة، تقبّل الله منا ومنكم.';

  @override
  String get completedAdhkarMayAllahProtect =>
      'أتممت أذكار الصباح والمساء، حفظك الله بحفظه.';

  @override
  String get completedAllHolyQuranDuas => 'أتممت جميع أدعية القرآن الكريم.';

  @override
  String get completedAllPropheticSunnahDuas => 'أتممت جوامع أدعية النبي ﷺ.';

  @override
  String get completedAllDuasInThis =>
      'أتممت جميع أدعية هذا القسم، تقبّل الله دعاءك.';

  @override
  String get sectionMorningAdhkar => 'أذكار الصباح';

  @override
  String get sectionEveningAdhkar => 'أذكار المساء';

  @override
  String get morningAdhkarSwitched => 'تم تفعيل أذكار الصباح بصيغتها الصحيحة';

  @override
  String get eveningAdhkarSwitched => 'تم تفعيل أذكار المساء بصيغتها الصحيحة';

  @override
  String get loopOn => 'تم تفعيل تكرار الدعاء الحالي للحفظ';

  @override
  String get loopOff => 'تم إيقاف التكرار المستمر للدعاء الحالي';

  @override
  String qiblaBearingDistance(Object degrees, Object direction, Object km) {
    return 'اتجاه القبلة: $degrees° ($direction) · المسافة $km كم';
  }

  @override
  String get duaCardDownloaded => 'تم تحميل بطاقة الدعاء كصورة PNG بنجاح';

  @override
  String duaCardSaved(Object filename) {
    return 'تم حفظ بطاقة الدعاء في: $filename';
  }

  @override
  String get shareBrand => 'رفيق · يومي وعمرة وحج (بدون إنترنت)';

  @override
  String get translationOff => 'بدون ترجمة';

  @override
  String get sourceQuran => 'القرآن الكريم';

  @override
  String get sourceHadith => 'حديث';

  @override
  String get sourceAthar => 'أثر';

  @override
  String get sourceGeneral => 'دعاء عام';

  @override
  String get tagHealing => 'الشفاء والعافية';

  @override
  String get tagProvision => 'الرزق والبركة';

  @override
  String get tagChildren => 'الذرية الصالحة';

  @override
  String get tagRelief => 'تفريج الكرب';

  @override
  String get tagMercy => 'الرحمة والمغفرة';

  @override
  String get tagSuccess => 'النجاح والتوفيق';

  @override
  String get toolChecklist => 'قائمة التجهيز';

  @override
  String get toolWayBack => 'طريق العودة';

  @override
  String get toolEmergency => 'الطوارئ';

  @override
  String get checklistTitle => 'التجهيز وحقيبة السفر';

  @override
  String get checklistResetQuestion => 'مسح جميع العلامات والبدء من جديد؟';

  @override
  String get checklistDocuments => 'الأوراق الرسمية';

  @override
  String get checklistClothing => 'الإحرام والملابس';

  @override
  String get checklistHealth => 'الصحة';

  @override
  String get checklistPhoneMoney => 'الجوال والمال';

  @override
  String get checklistBeforeTravel => 'قبل السفر';

  @override
  String get itemPassport => 'جواز السفر (تأكد من تاريخ انتهائه)';

  @override
  String get itemVisa => 'التأشيرة وتصريح العمرة أو الحج';

  @override
  String get itemCopies => 'صور من الجواز والتأشيرة';

  @override
  String get itemVaccines => 'شهادة التطعيم (راجع الاشتراطات الحالية)';

  @override
  String get itemBooking => 'عنوان الفندق وحجوزات السفر';

  @override
  String get itemIhram => 'ملابس الإحرام مع طقم احتياطي';

  @override
  String get itemClothes => 'ملابس مريحة ومحتشمة';

  @override
  String get itemFootwear => 'نعال مريح سبق استعماله';

  @override
  String get itemBeltBag => 'حزام أو حقيبة صغيرة للجوال والمال';

  @override
  String get itemUnscented => 'صابون وأدوات نظافة بدون عطر';

  @override
  String get itemMedicines => 'أدويتك مع الوصفات الطبية';

  @override
  String get itemFirstAid => 'لاصق طبي وإسعافات أولية';

  @override
  String get itemBottle => 'قارورة ماء قابلة للتعبئة';

  @override
  String get itemSun => 'وقاية من الشمس كالمظلة';

  @override
  String get itemSim => 'شريحة اتصال سعودية أو تجوال';

  @override
  String get itemCharger => 'الشاحن وبطارية متنقلة';

  @override
  String get itemMoney => 'نقود وبطاقة مصرفية';

  @override
  String get itemOfflineAudio =>
      'احفظ الصوتيات للاستماع دون إنترنت (من الإعدادات)';

  @override
  String get itemRawdah => 'احجز زيارة الروضة في تطبيق نسك';

  @override
  String get itemLearnSteps => 'اقرأ خطوات العمرة في الدليل';

  @override
  String get itemContacts => 'أضف مسؤول مجموعتك إلى جهات الطوارئ';

  @override
  String get itemFamily => 'شارك خطة سفرك مع أهلك';

  @override
  String get openNusuk => 'افتح نسك';

  @override
  String get emergencyTitle => 'أرقام الطوارئ';

  @override
  String get emergencyInsideSaudi =>
      'هذه الأرقام تعمل داخل المملكة العربية السعودية ما لم يُذكر غير ذلك.';

  @override
  String get numberUnified => 'الطوارئ الموحد (مكة والمدينة والرياض والشرقية)';

  @override
  String get numberAmbulance => 'الإسعاف (الهلال الأحمر)';

  @override
  String get numberCivilDefense => 'الدفاع المدني (الحريق والإنقاذ)';

  @override
  String get numberPolice => 'الشرطة';

  @override
  String get numberHealth => 'مركز وزارة الصحة';

  @override
  String get numberPilgrimCare =>
      'مركز العناية بضيوف الرحمن (وزارة الحج والعمرة)';

  @override
  String get numberPilgrimCareAbroad =>
      'مركز العناية بضيوف الرحمن (من داخل المملكة وخارجها)';

  @override
  String get myContacts => 'جهاتي الخاصة';

  @override
  String get myContactsHint =>
      'مسؤول المجموعة أو الأهل أو سفارة بلدك. تُحفظ في هذا الجهاز فقط.';

  @override
  String get addContact => 'إضافة جهة اتصال';

  @override
  String get contactName => 'الاسم';

  @override
  String get contactPhone => 'رقم الهاتف';

  @override
  String contactDeleteQuestion(Object name) {
    return 'حذف $name من جهاتك؟';
  }

  @override
  String get call => 'اتصال';

  @override
  String numberCopied(Object number) {
    return 'تم نسخ الرقم: $number';
  }

  @override
  String get wayBackTitle => 'طريق العودة';

  @override
  String get wayBackHint =>
      'احفظ المكان وأنت واقف عند مدخله. يعمل بدون إنترنت ويبقى في جهازك فقط.';

  @override
  String get placeHotel => 'الفندق';

  @override
  String get placeTent => 'الخيمة أو نقطة التجمع';

  @override
  String get saveThisPlace => 'احفظ موقعي الحالي';

  @override
  String get updatePlace => 'استبدله بموقعي الحالي';

  @override
  String get placeReplaceQuestion => 'استبدال المكان المحفوظ بموقعك الحالي؟';

  @override
  String placeWeakSignalQuestion(Object meters) {
    return 'الإشارة ضعيفة وقد يخطئ الموقع بمقدار $meters م. هل تحفظه رغم ذلك؟';
  }

  @override
  String get placeDeleteQuestion => 'حذف هذا المكان المحفوظ؟';

  @override
  String get placeCopied => 'تم نسخ رابط الموقع';

  @override
  String get placeNearby => 'أنت قريب جداً';

  @override
  String metersAway(Object meters) {
    return 'على بعد $meters م';
  }

  @override
  String kilometersAway(Object km) {
    return 'على بعد $km كم';
  }

  @override
  String locationAccuracy(Object meters) {
    return 'دقة موقعك الآن نحو $meters م';
  }

  @override
  String noCompassDirection(Object direction) {
    return 'لا توجد بوصلة: اتجه نحو $direction';
  }

  @override
  String get tryAgain => 'أعد المحاولة';

  @override
  String get linkCopied => 'تم نسخ الرابط';

  @override
  String counterDoneTitle(Object name) {
    return 'اكتمل $name';
  }

  @override
  String get counterDoneMessage => 'تقبّل الله منك.';

  @override
  String nextStepInGuide(Object step) {
    return 'التالي في الدليل: $step';
  }

  @override
  String get openGuideStep => 'افتح هذه الخطوة';

  @override
  String get startSaiCounter => 'ابدأ عدّاد السعي';

  @override
  String nextPillar(Object pillar) {
    return 'التالي: $pillar';
  }

  @override
  String get counterStartAgain => 'ابدأ عدّاً جديداً';

  @override
  String get umrahCompleteTitle => 'اكتملت عمرتك';

  @override
  String get umrahAcceptMessage => 'تقبّل الله عمرتك.';

  @override
  String get hajjCompleteTitle => 'اكتمل حجّك';

  @override
  String get hajjAcceptMessage => 'تقبّل الله حجّك.';

  @override
  String get guideClearTicks => 'امسح العلامات للمرة القادمة';

  @override
  String get quran => 'القرآن';

  @override
  String get suraList => 'السور';

  @override
  String get juzList => 'الأجزاء';

  @override
  String juzN(Object n) {
    return 'الجزء $n';
  }

  @override
  String ayatCount(Object n) {
    return '$n آية';
  }

  @override
  String get meccan => 'مكية';

  @override
  String get medinan => 'مدنية';

  @override
  String get searchQuran => 'ابحث في السور والآيات';

  @override
  String ayahMatches(Object n) {
    return 'آيات مطابقة: $n';
  }

  @override
  String get khatmaTitle => 'الختمة';

  @override
  String get khatmaStart => 'ابدأ الختمة';

  @override
  String khatmaToday(Object place) {
    return 'ورد اليوم حتى $place';
  }

  @override
  String khatmaBehind(Object juz) {
    return 'متأخر بمقدار $juz جزء';
  }

  @override
  String khatmaDayOf(Object day, Object days) {
    return 'اليوم $day من $days';
  }

  @override
  String khatmaProgress(Object percent) {
    return 'قرأت $percent% من القرآن';
  }

  @override
  String get continueReading => 'تابع القراءة';

  @override
  String get startReading => 'ابدأ القراءة';

  @override
  String get khatmaStop => 'إيقاف الختمة';

  @override
  String get khatmaStopQuestion => 'إيقاف هذه الختمة؟ تبقى علامة القراءة.';

  @override
  String get khatmaDone => 'اكتملت الختمة';

  @override
  String khatmaCompleted(Object n) {
    return 'الختمات المكتملة: $n';
  }

  @override
  String get khatmaNew => 'ابدأ ختمة جديدة';

  @override
  String get playFromHere => 'تشغيل من هذه الآية';

  @override
  String get markStoppedHere => 'قرأت إلى هنا';

  @override
  String get bookmarkHere => 'موضع توقفك';

  @override
  String get ayahCopied => 'تم نسخ الآية';

  @override
  String get saveAudioFailed =>
      'تعذّر حفظ بعض الصوت. تحقق من الإنترنت وأعد المحاولة.';

  @override
  String nextSura(Object name) {
    return 'التالي: $name';
  }

  @override
  String previousSura(Object name) {
    return 'السابق: $name';
  }

  @override
  String get sajda => 'سجدة';

  @override
  String get quranSource =>
      'نص القرآن: مشروع تنزيل (tanzil.net) بالرسم العثماني دون تغيير.';

  @override
  String get readerOptions => 'خيارات القراءة';

  @override
  String get viewPages => 'المصحف';

  @override
  String get viewPagesHint =>
      'صفحات مصحف المدينة سطرًا بسطر. المس الآية لقراءة تفسيرها. حجم الخط يخص العرضين الآخرين.';

  @override
  String get goToPage => 'الانتقال إلى صفحة';

  @override
  String get openPage => 'فتح';

  @override
  String get reciters => 'القرّاء';

  @override
  String get recitationNeedsInternet =>
      'هذه الآية غير محفوظة بصوت هذا القارئ. اتصل بالإنترنت، أو احفظ السورة أولًا.';

  @override
  String saveThisSura(String name) {
    return 'حفظ سورة $name';
  }

  @override
  String get saveWholeQuran => 'حفظ القرآن كاملًا';

  @override
  String saveWholeQuranConfirm(String reciter, String size) {
    return 'القرآن كاملًا بصوت $reciter يحتاج نحو $size. يُفضّل الاتصال عبر Wi-Fi. أبقِ رفيق مفتوحًا أثناء الحفظ، وإن توقف فسيكمل من حيث انتهى في المرة القادمة.';
  }

  @override
  String get startSaving => 'حفظ';

  @override
  String get stopSaving => 'إيقاف';

  @override
  String savingAyat(int done, int total) {
    return 'جارٍ الحفظ: $done من $total آية';
  }

  @override
  String suraSaved(String name) {
    return 'سورة $name محفوظة';
  }

  @override
  String surasSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سورة محفوظة',
      few: '$count سور محفوظة',
      two: 'سورتان محفوظتان',
      one: 'سورة واحدة محفوظة',
      zero: 'يعمل عبر الإنترنت',
    );
    return '$_temp0';
  }

  @override
  String get wholeQuranSaved => 'القرآن كامل محفوظ';

  @override
  String get deleteAudio => 'حذف الصوت المحفوظ';

  @override
  String deleteAudioConfirm(String reciter) {
    return 'هل تريد حذف تلاوة $reciter المحفوظة من هذا الهاتف؟';
  }

  @override
  String get recitersNote =>
      'التلاوات من everyayah.com. السورة المحفوظة تعمل دون إنترنت.';

  @override
  String get mushafSource =>
      'الصفحات: مصحف المدينة، طبعة 1441هـ. النص والخط: DigitalKhatt.';

  @override
  String get viewContinuous => 'متصل';

  @override
  String get viewByAyah => 'آية آية';

  @override
  String get quranScript => 'الرسم';

  @override
  String get scriptUthmani => 'عثماني';

  @override
  String get scriptIndopak => 'هندي باكستاني';

  @override
  String get indopakSource => 'نص الرسم الهندي الباكستاني وخطه: DigitalKhatt.';

  @override
  String get meaning => 'المعنى';

  @override
  String get meaningOff => 'النص العربي فقط';

  @override
  String get meaningMissing => 'تعذر فتح التفسير. النص القرآني كامل.';

  @override
  String get textSize => 'حجم الخط';

  @override
  String editionSource(String title, String site, String version) {
    return '$title. من $site، الإصدار $version، دون تغيير.';
  }

  @override
  String pageN(int n) {
    return 'صفحة $n';
  }

  @override
  String get saveAyah => 'احفظ الآية';

  @override
  String get unsaveAyah => 'أزل من المحفوظات';

  @override
  String get savedAyat => 'المحفوظة';

  @override
  String get savedEmpty =>
      'لا توجد آيات محفوظة بعد. افتح سورة والمس آية ثم اختر «احفظ الآية».';

  @override
  String get shareAsImage => 'شارك كصورة';

  @override
  String ayahImageSaved(String filename) {
    return 'حُفظت الصورة: $filename';
  }

  @override
  String meaningMatches(String n) {
    return 'في التفسير: $n';
  }

  @override
  String get worshipTitle => 'أيام عبادتي';

  @override
  String get worshipBegin => 'ابدأ اليوم بعمل واحد';

  @override
  String worshipStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم متتالٍ',
      many: '$n يومًا متتاليًا',
      few: '$n أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String worshipToday(int done, int total) {
    return 'اليوم: $done من $total';
  }

  @override
  String worshipCount(int done, int total) {
    return '$done من $total';
  }

  @override
  String get worshipDeeds => 'أعمال اليوم';

  @override
  String get worshipAuto => 'يعلّم رفيق ما تعمله في التطبيق، وعلّم أنت الباقي.';

  @override
  String get deedPrayers => 'الصلوات الخمس';

  @override
  String get deedPrayersHint => 'من متابعة صلواتك';

  @override
  String get deedQuranHint => 'تلاوة أو حفظ أو مراجعة';

  @override
  String get deedAdhkar => 'الأذكار';

  @override
  String get deedAdhkarHint => 'الصباح أو المساء أو بعد الصلاة';

  @override
  String get deedTasbihHint => '33 أو أكثر';

  @override
  String get deedKindness => 'عمل خير';

  @override
  String get deedKindnessHint => 'صدقة أو صلة رحم أو كلمة طيبة';

  @override
  String get worshipRowNow => 'متتالية';

  @override
  String get worshipLongest => 'أطول مدة';

  @override
  String get worshipAllDays => 'كل الأيام';

  @override
  String get worshipRest =>
      'اليوم الفائت لا ينقص من النخلة شيئًا، والأيام التي لا تجب فيها الصلاة لا تقطع التتابع.';

  @override
  String get worshipShowCard => 'أظهر النخلة في صفحة اليوم';

  @override
  String get palmStage0 => 'بذرة';

  @override
  String get palmStage1 => 'نبتة';

  @override
  String get palmStage2 => 'فسيلة';

  @override
  String get palmStage3 => 'نخلة صغيرة';

  @override
  String get palmStage4 => 'نخلة باسقة';

  @override
  String get palmStage5 => 'نخلة مثمرة';

  @override
  String palmGrown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'نمت من $n عمل صالح',
      many: 'نمت من $n عملًا صالحًا',
      few: 'نمت من $n أعمال صالحة',
      two: 'نمت من عملين صالحين',
      one: 'نمت من عمل صالح واحد',
      zero: 'ازرعها بأول عمل',
    );
    return '$_temp0';
  }

  @override
  String palmGarden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'في بستانك $n نخلة مكتملة',
      many: 'في بستانك $n نخلة مكتملة',
      few: 'في بستانك $n نخلات مكتملة',
      two: 'في بستانك نخلتان مكتملتان',
      one: 'في بستانك نخلة مكتملة',
    );
    return '$_temp0';
  }

  @override
  String get palmPicture =>
      'هذه صورة لأيامك فقط، محفوظة في هاتفك، والأجر عند الله وحده.';

  @override
  String get hifzTitle => 'حفظ القرآن';

  @override
  String get hifzHint => 'قدر يسير كل يوم مع مراجعته';

  @override
  String get hifzStart => 'ابدأ الحفظ';

  @override
  String get hifzGoal => 'ماذا تحفظ';

  @override
  String get hifzWhole => 'القرآن كاملًا';

  @override
  String get hifzOneJuz => 'جزء';

  @override
  String get hifzOneSura => 'سورة';

  @override
  String get hifzOrder => 'ابدأ من';

  @override
  String get hifzFromStart => 'البداية';

  @override
  String get hifzFromEnd => 'قصار السور';

  @override
  String get hifzEachDay => 'الجديد كل يوم';

  @override
  String get hifzQuarterPage => 'ربع صفحة';

  @override
  String get hifzHalfPage => 'نصف صفحة';

  @override
  String get hifzOnePage => 'صفحة';

  @override
  String get hifzTwoPages => 'صفحتان';

  @override
  String hifzEstimate(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'نحو $n يوم، حتى $date.',
      many: 'نحو $n يومًا، حتى $date.',
      few: 'نحو $n أيام، حتى $date.',
      two: 'نحو يومين، حتى $date.',
      one: 'نحو يوم واحد، حتى $date.',
    );
    return '$_temp0 وإن فاتك يوم فالخطة تنتظرك.';
  }

  @override
  String get hifzKnown => 'ما أحفظه';

  @override
  String get hifzKnownHint =>
      'علّم ما تحفظه من قبل: يدخل في مراجعتك ولا يُعطى لك جديدًا.';

  @override
  String hifzAllQuestion(String name) {
    return 'هل تحفظ $name كاملًا؟ سيُضاف ما لم تحفظه هنا بعد.';
  }

  @override
  String hifzForgetQuestion(String name) {
    return 'هل تزيل $name مما تحفظه؟ ستضيع مواعيد مراجعتها.';
  }

  @override
  String get hifzRemove => 'أزِل';

  @override
  String hifzPages(int n, int total) {
    return '$n من $total صفحة محفوظة';
  }

  @override
  String get hifzLessThanPage => 'أقل من صفحة محفوظة';

  @override
  String get hifzNew => 'جديد اليوم';

  @override
  String get hifzMemorize => 'احفظ';

  @override
  String get hifzNewDone => 'أتممت جديد اليوم';

  @override
  String get hifzOneMore => 'زد مقطعًا آخر';

  @override
  String get hifzReview => 'مراجعة اليوم';

  @override
  String get hifzNoReview => 'لا مراجعة اليوم';

  @override
  String hifzWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مقطع آخر ينتظر الأيام القادمة',
      many: '$n مقطعًا آخر ينتظر الأيام القادمة',
      few: '$n مقاطع أخرى تنتظر الأيام القادمة',
      two: 'مقطعان آخران ينتظران الأيام القادمة',
      one: 'مقطع آخر ينتظر الأيام القادمة',
    );
    return '$_temp0';
  }

  @override
  String hifzToReview(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مقطع للمراجعة',
      many: '$n مقطعًا للمراجعة',
      few: '$n مقاطع للمراجعة',
      two: 'مقطعان للمراجعة',
      one: 'مقطع للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String get hifzTodayDone => 'تم عمل اليوم';

  @override
  String get hifzGoalDone => 'حفظته كله، وتستمر المراجعة.';

  @override
  String get hifzChange => 'غيّر الخطة';

  @override
  String get hifzSave => 'احفظ الخطة';

  @override
  String get hifzStop => 'أوقف الخطة';

  @override
  String get hifzStopQuestion => 'هل توقف الخطة؟ يبقى ما حفظته في مراجعتك.';

  @override
  String get hifzRead => 'اقرأ';

  @override
  String get hifzFirstWords => 'أول الكلمات';

  @override
  String get hifzHidden => 'مخفي';

  @override
  String get hifzTouchToShow => 'اقرأ من حفظك ثم المس الآية لتتحقق';

  @override
  String hifzAyahHidden(int n) {
    return 'الآية $n مخفية. المس لإظهارها.';
  }

  @override
  String hifzRepeatTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مرة',
      many: '$n مرة',
      few: '$n مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get hifzRepeatOn => 'كرر حتى أوقفه';

  @override
  String get hifzLearned => 'حفظته';

  @override
  String get hifzWell => 'أتقنته';

  @override
  String get hifzAgain => 'أحتاج إعادته قريبًا';

  @override
  String hifzNext(String date) {
    return 'المراجعة القادمة: $date';
  }

  @override
  String get hifzTeacher =>
      'اعرض حفظك على شيخ متى استطعت، فالتطبيق لا يسمع الأخطاء.';

  @override
  String get hifzJuzMap => 'ما تحفظه جزءًا جزءًا';

  @override
  String get khatmaPlan => 'خطط لختمة';

  @override
  String get khatmaPlanHint => 'اختم القرآن في 3 إلى 240 يوماً';

  @override
  String khatmaPagesADay(String date, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'نحو $pages صفحة',
      few: 'نحو $pages صفحات',
      two: 'نحو صفحتين',
      one: 'نحو صفحة واحدة',
    );
    return '$_temp0 في اليوم، وتنتهي في $date';
  }

  @override
  String get khatmaStartsOver =>
      'تبدأ من الفاتحة من جديد. وتبقى آياتك المحفوظة.';

  @override
  String get khatmaWithRamadan => 'اختم مع نهاية رمضان';

  @override
  String get oneDayLess => 'أقل بيوم';

  @override
  String get oneDayMore => 'أكثر بيوم';

  @override
  String get ramadan => 'رمضان';

  @override
  String get ramadanTimetable => 'إمساكية رمضان';

  @override
  String ramadanInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'رمضان متوقع بعد $n يوماً',
      few: 'رمضان متوقع بعد $n أيام',
      two: 'رمضان متوقع بعد يومين',
      one: 'رمضان متوقع غداً',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int n) {
    return '$n رمضان';
  }

  @override
  String get suhoorEnds => 'ينتهي السحور';

  @override
  String get iftar => 'الإفطار';

  @override
  String get imsak => 'الإمساك';

  @override
  String get showImsakTitle => 'أظهر وقت الإمساك';

  @override
  String get showImsakHint =>
      'قبل الفجر بعشر دقائق احتياطاً. ويبدأ الصيام عند الفجر.';

  @override
  String ramadanBegins(String date) {
    return 'أول يوم: $date';
  }

  @override
  String get ramadanMoonHint =>
      'محسوب مسبقاً. إذا أعلن بلدك يوماً آخر فعدّله هنا، ويتغير التاريخ الهجري في التطبيق كله.';

  @override
  String get oneDayEarlier => 'قبل بيوم';

  @override
  String get oneDayLater => 'بعد بيوم';

  @override
  String get ramadanLastDay =>
      'يُصام اليوم الثلاثون إذا لم يُرَ الهلال ليلة الثلاثين.';

  @override
  String get ramadanKhatma => 'اقرأ جزءاً كل يوم';

  @override
  String get ramadanKhatmaHint => 'المس الجزء في الجدول لقراءته.';

  @override
  String get dayColumn => 'اليوم';

  @override
  String khatmaDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يوماً',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String get khatmaTodayDone => 'أتممت ورد اليوم';

  @override
  String get ramadanPlanTab => 'الخطة';

  @override
  String get ramadanTimesTab => 'الإمساكية';

  @override
  String get ramadanPrepare => 'استعد لرمضان';

  @override
  String ramadanPlanDone(int done, int total) {
    return 'تم $done من $total';
  }

  @override
  String get ramadanPlanPrivate =>
      'هذه العلامات لك وحدك، وما تتركه فارغًا لا يُعد فائتًا.';

  @override
  String get ramadanEachDay => 'قليل كل يوم';

  @override
  String get ramadanEachDayNote => 'أحب الأعمال إلى الله أدومها وإن قل.';

  @override
  String get ramadanBefore => 'قبل دخول الشهر';

  @override
  String get ramadanPlanAdd => 'أضف عملًا من عندك';

  @override
  String get ramadanPlanAddHint => 'مثلًا: الاتصال بوالديّ';

  @override
  String get ramadanPlanRemove => 'حذف هذا العمل من كل الأيام؟';

  @override
  String nightBegins(int n) {
    return 'مساء هذا اليوم تبدأ الليلة $n';
  }

  @override
  String get taskFast => 'الصيام';

  @override
  String get taskFastNote => 'من كان مريضًا أو على سفر قضى من أيام أخر.';

  @override
  String get taskPrayers => 'الصلوات الخمس في وقتها';

  @override
  String taskPrayersMarked(int n) {
    return 'سجّلت $n من 5';
  }

  @override
  String get taskQuran => 'ورد القرآن';

  @override
  String get taskAdhkar => 'أذكار الصباح والمساء';

  @override
  String get taskVoluntary => 'صيام تطوع اليوم';

  @override
  String get taskVoluntaryNote =>
      'لا يُتقدَّم رمضان بصوم يوم أو يومين، إلا من كان يصوم صومًا فليصمه.';

  @override
  String get taskIftarDua => 'الدعاء عند الإفطار';

  @override
  String get taskNight => 'التراويح أو قيام الليل';

  @override
  String get taskNightNote =>
      'من قام رمضان إيمانًا واحتسابًا غُفر له ما تقدم من ذنبه.';

  @override
  String get taskCharity => 'الصدقة ولو بالقليل';

  @override
  String get taskCharityNote =>
      'كان النبي ﷺ أجود الناس، وكان أجود ما يكون في رمضان.';

  @override
  String get taskQadr => 'تحري ليلة القدر';

  @override
  String get taskQadrNote => 'تحرَّوها في الوتر من العشر الأواخر، وقل:';

  @override
  String get taskQadrDua => 'اللهم إنك عفو تحب العفو فاعف عني.';

  @override
  String get taskZakat => 'زكاة الفطر';

  @override
  String get taskZakatNote =>
      'تؤدى قبل خروج الناس إلى صلاة العيد، عن الصغير والكبير.';

  @override
  String get prepMakeUp => 'قضاء ما فات من رمضان الماضي';

  @override
  String get prepMakeUpNote =>
      'كانت عائشة رضي الله عنها تقضي ما عليها في شعبان.';

  @override
  String get prepTimes => 'راجع مواقيت مدينتك';

  @override
  String get prepDoctor => 'اسأل طبيبك عن الدواء والصيام';

  @override
  String get prepDuas => 'اكتب الأدعية التي تريد أن تدعو بها';

  @override
  String get prepCharity => 'خصص مالًا للصدقة وتفطير الصائمين';

  @override
  String get prepCharityNote => 'من فطّر صائمًا كان له مثل أجره.';

  @override
  String get ayahImageAction => 'صورة أو خلفية';

  @override
  String get cardSquare => 'مربع';

  @override
  String get cardStory => 'قصة';

  @override
  String get cardLock => 'شاشة القفل';

  @override
  String get cardBackground => 'الخلفية';

  @override
  String get cardTextSize => 'حجم النص';

  @override
  String get cardMeaning => 'إظهار التفسير';

  @override
  String get cardMeaningNoRoom => 'لا يتسع التفسير لشاشة القفل.';

  @override
  String get cardTooLong => 'هذه الآية أطول من أن تتسع لها شاشة القفل.';

  @override
  String get lockSet => 'تعيين لشاشة القفل';

  @override
  String get lockAsk => 'استبدال صورة شاشة القفل الحالية؟';

  @override
  String get lockDone => 'تغيّرت شاشة القفل.';

  @override
  String get lockFailed =>
      'لم يسمح الهاتف بذلك. احفظ الصورة ثم اخترها من إعدادات الخلفية.';

  @override
  String get lockByHand => 'احفظ الصورة ثم اخترها من إعدادات الخلفية في هاتفك.';

  @override
  String get bgCloth => 'قماش أسود';

  @override
  String get bgMarble => 'رخام أبيض';

  @override
  String get bgKaaba => 'الكعبة';

  @override
  String get bgStars => 'سماء الليل';

  @override
  String get bgLanterns => 'فوانيس';

  @override
  String get bgDunes => 'كثبان';

  @override
  String get bgMist => 'تلال وضباب';

  @override
  String get bgSea => 'بحر';

  @override
  String get greetingCards => 'بطاقات التهنئة';

  @override
  String get greetingCardsHint => 'لرمضان والعيد والحج والعمرة';

  @override
  String get greetingMessage => 'الرسالة';

  @override
  String get greetingFrom => 'اسمك (اختياري)';

  @override
  String get greetingOther => 'رسالة أخرى';

  @override
  String get greetingFriday => 'الجمعة';

  @override
  String get greetingThanks => 'شكر';

  @override
  String get greetRamadan1 =>
      'بلّغنا الله رمضان ونحن في عافية، وتقبّل منا الصيام والقيام.';

  @override
  String get greetRamadan2 => 'شهر مبارك عليك وعلى أهلك.';

  @override
  String get greetEid => 'تقبل الله منا ومنكم.';

  @override
  String get greetEidFitr2 => 'عيد سعيد عليك وعلى أهلك، أدام الله أفراحكم.';

  @override
  String get greetEidAdha2 => 'تقبل الله أضحيتكم وصالح أعمالكم.';

  @override
  String get greetHajj1 => 'تقبل الله حجك وغفر ذنبك وردك إلى أهلك سالمًا.';

  @override
  String get greetHajj2 => 'لا تنسنا من دعائك يوم عرفة.';

  @override
  String get greetUmrah1 => 'تقبل الله عمرتك ورزقك العودة إلى بيته.';

  @override
  String get greetUmrah2 => 'لا تنسنا من دعائك عند الكعبة.';

  @override
  String get greetFriday1 => 'أكثروا اليوم من الصلاة على النبي ﷺ.';

  @override
  String get greetFriday2 => 'في هذا اليوم ساعة إجابة، فلا تنسنا من دعائك.';

  @override
  String get greetThanks1 => 'أحسن الله إليك وبارك فيك.';

  @override
  String get greetThanks2 => 'شكرًا على لطفك، بارك الله لك في أهلك.';

  @override
  String get azanAlertsTitle => 'الأذان وتنبيهات الصلاة';

  @override
  String get azanAlertsSubtitle =>
      'تنبيهات الأذان وقبل الصلاة تعمل 100% أوفلاين من مواقيت جهازك.';

  @override
  String get azanMasterToggle => 'تفعيل الأذان عند دخول وقت الصلاة';

  @override
  String get azanPrayersLabel => 'الصلوات';

  @override
  String get prePrayerReminder => 'التنبيه قبل الصلاة القادمة';

  @override
  String get prePrayerOff => 'إيقاف';

  @override
  String prePrayerMins(int minutes) {
    return '$minutes د';
  }

  @override
  String get muadhinVoiceLabel => 'صوت المؤذن (الأذان)';

  @override
  String get muadhinMakkah => 'الحرم المكي · الشيخ علي ملا';

  @override
  String get muadhinMadinah => 'الحرم المدني · الشيخ عصام بخاري';

  @override
  String get muadhinAlafasy => 'الشيخ مشاري العفاسي';

  @override
  String get muadhinAbdulBasit => 'الشيخ عبد الباسط عبد الصمد';

  @override
  String get muadhinRifat => 'الشيخ محمد رفعت';

  @override
  String get previewAzan => 'استماع';

  @override
  String get stopAzan => 'إيقاف';

  @override
  String get testAzanBtn => 'تجربة الأذان';

  @override
  String get azanTestStarted =>
      'جاري تجربة الأذان… اضغط إيقاف من الإشعار للإسكات.';

  @override
  String get azanTestStartedIphone =>
      'يصل تنبيه الأذان بعد 5 ثوانٍ. اقفل الشاشة لتجربته كما سيكون.';

  @override
  String get azanIphoneNote =>
      'على الآيفون يُسمَع أول الأذان مع التنبيه، لأن آبل تحدد صوت التنبيهات بـ30 ثانية. اضغط على التنبيه لسماع الأذان كاملًا، وافتح رفيق كل بضعة أيام لتستمر التنبيهات.';

  @override
  String get trackerTitle => 'صلواتي';

  @override
  String get trackerHint => 'المس الصلاة بعد أن تصليها';

  @override
  String get trackerPrivate => 'يُحفظ على هذا الهاتف فقط.';

  @override
  String get trackerPrayed => 'صليتها';

  @override
  String get trackerMissed => 'فاتتني';

  @override
  String get trackerNotYet => 'لم يحن وقتها';

  @override
  String get trackerNotRequired => 'غير واجبة';

  @override
  String get trackerNotMarked => 'غير مسجلة';

  @override
  String get trackerDayOff => 'الصلاة غير واجبة عليّ في هذا اليوم';

  @override
  String get trackerDayOffHint =>
      'كأيام الحيض مثلاً. لا تُضاف بقية صلوات اليوم إلى القضاء.';

  @override
  String get trackerPreviousWeek => 'الأسبوع السابق';

  @override
  String get trackerNextWeek => 'الأسبوع التالي';

  @override
  String get qadaTitle => 'صلوات للقضاء';

  @override
  String get qadaEmpty => 'لا شيء الآن. تُضاف هنا كل صلاة تسجلها فائتة.';

  @override
  String get qadaMadeUp => 'قضيت واحدة';

  @override
  String get qadaAddPeriod => 'إضافة مدة';

  @override
  String get qadaAddPeriodHint =>
      'كم يوماً؟ يضيف كل يوم صلاة من كل من الصلوات الخمس. السنة الهجرية نحو 354 يوماً.';

  @override
  String get qadaCorrect => 'تعديل العدد';

  @override
  String get qadaAdvice =>
      'يختلف العلماء في قضاء صلوات مدة طويلة. اسأل عالماً عن حالتك.';

  @override
  String get hijriCalendar => 'التقويم الهجري';

  @override
  String get calendarToday => 'اليوم';

  @override
  String get calendarPreviousMonth => 'الشهر السابق';

  @override
  String get calendarNextMonth => 'الشهر التالي';

  @override
  String get calendarFast => 'صيام مستحب';

  @override
  String get calendarOccasion => 'مناسبة';

  @override
  String get calendarComingUp => 'قريباً';

  @override
  String get calendarTomorrow => 'غداً';

  @override
  String calendarInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بعد $n يوماً',
      few: 'بعد $n أيام',
      two: 'بعد يومين',
    );
    return '$_temp0';
  }

  @override
  String get calendarCorrection => 'تصحيح التاريخ الهجري';

  @override
  String get calendarDayForward => 'تقديم التاريخ يوماً';

  @override
  String get calendarDayBack => 'تأخير التاريخ يوماً';

  @override
  String sourceMuslim(int n) {
    return 'صحيح مسلم $n';
  }

  @override
  String sourceBukhari(int n) {
    return 'صحيح البخاري $n';
  }

  @override
  String sourceTirmidhi(int n) {
    return 'جامع الترمذي $n';
  }

  @override
  String get dayNewYear => 'رأس السنة الهجرية';

  @override
  String get dayNewYearNote => 'أول أيام السنة الهجرية.';

  @override
  String get dayTasua => 'تاسوعاء';

  @override
  String get dayTasuaNote => 'عزم النبي ﷺ على صيام التاسع في العام التالي.';

  @override
  String get dayAshura => 'عاشوراء';

  @override
  String get dayAshuraNote => 'يُرجى أن يكفّر صيامه ذنوب السنة التي قبله.';

  @override
  String get dayRamadanNote => 'شهر الصيام.';

  @override
  String get dayLastTen => 'العشر الأواخر من رمضان';

  @override
  String get dayLastTenNote =>
      'تُتحرّى فيها ليلة القدر. تبدأ أولى لياليها مساء يوم العشرين.';

  @override
  String get dayEidFitr => 'عيد الفطر';

  @override
  String get dayEidNote => 'لا يجوز صيام يوم العيد.';

  @override
  String get daySixShawwal => 'ست من شوال';

  @override
  String get daySixShawwalNote =>
      'من صام رمضان ثم أتبعه ستاً من شوال كان كصيام الدهر. لا يلزم أن تكون متتابعة.';

  @override
  String get dayDhulHijjah => 'عشر ذي الحجة';

  @override
  String get dayDhulHijjahNote => 'العمل الصالح فيها أفضل منه في سائر الأيام.';

  @override
  String get dayTarwiyah => 'يوم التروية';

  @override
  String get dayTarwiyahNote => 'يتوجه الحجاج إلى منى.';

  @override
  String get dayArafah => 'يوم عرفة';

  @override
  String get dayArafahNote =>
      'يُرجى أن يكفّر صيامه ذنوب السنة التي قبله والتي بعده. ولم يصمه النبي ﷺ وهو واقف بعرفة.';

  @override
  String get dayEidAdha => 'عيد الأضحى';

  @override
  String get dayTashriq => 'أيام التشريق';

  @override
  String get dayTashriqNote =>
      'أيام أكل وشرب. لم يُرخَّص في صيامها إلا للحاج الذي لم يجد الهدي.';

  @override
  String get fastWeekly => 'الاثنين والخميس';

  @override
  String get fastWeeklyNote => 'كان النبي ﷺ يتحرى صيام الاثنين والخميس.';

  @override
  String get fastWhite => 'الأيام البيض';

  @override
  String get fastWhiteNote =>
      'الثالث عشر والرابع عشر والخامس عشر من الشهر الهجري.';

  @override
  String get fastSpecial => 'عرفة وعاشوراء وست شوال';

  @override
  String get fastSpecialNote =>
      'قبل عرفة وتاسوعاء وعاشوراء، ومساء عيد الفطر لست شوال.';

  @override
  String get fastReminders => 'التذكير بالصيام';

  @override
  String get fastRemindersHint => 'في المساء السابق، لتنوي وتستعد للسحور.';

  @override
  String get fastRemindersPhone => 'تصل التذكيرات في تطبيق أندرويد.';

  @override
  String get fastReminderTime => 'وقت التذكير';

  @override
  String get khatmaDailyReminder => 'تذكير يومي بورد الختمة';

  @override
  String get khatmaReminderHint =>
      'يذكّرك بورد اليوم والمتبقي إذا لم تُتمه بعد.';

  @override
  String khatmaRemainingJuz(Object juz) {
    return '$juz جزء';
  }

  @override
  String get shareAppBtn => 'شارك تطبيق رفيق مع الآخرين';

  @override
  String get shareAppSubtitle =>
      'الدال على الخير كفاعله — شارك التطبيق المجاني بدون إعلانات.';

  @override
  String shareAppMessage(int count) {
    return 'جرّب تطبيق «رفيق: يومي وعمرة وحج» (مجاني وبدون إنترنت أو إعلانات) — المصحف والختمة، الأذان، $count من الأدعية والأذكار، ودليل العمرة والحج:\nأندرويد: https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nالويب: https://umrah-duas-companion.web.app';
  }

  @override
  String get shareAppCopied => 'تم نسخ رسالة وروابط مشاركة التطبيق ✓';

  @override
  String get sectionAfterPrayerAdhkar => 'خاتمة الصلاة';

  @override
  String get afterPrayerPill => 'بعد الصلاة';

  @override
  String get afterPrayerSwitched => 'تم تفعيل أذكار بعد الصلاة (خاتمة الصلاة)';

  @override
  String get guideNextStop => 'المحطة التالية';

  @override
  String get guidePrevStop => 'السابقة';

  @override
  String get guideDoneNext => 'تمت · المحطة التالية';

  @override
  String get navToday => 'اليوم';

  @override
  String get navPilgrimage => 'المناسك';

  @override
  String get navPrayer => 'الصلاة';

  @override
  String get umrahHajjTitle => 'العمرة والحج';

  @override
  String get prayerQiblaTitle => 'الصلاة والقبلة';

  @override
  String get hajjLabel => 'الحج';

  @override
  String stepsDone(Object done, Object total) {
    return 'تم $done من $total';
  }

  @override
  String inHoursMinutes(Object h, Object m) {
    return 'بعد $h س $m د';
  }

  @override
  String inMinutes(Object m) {
    return 'بعد $m د';
  }

  @override
  String get forRightNow => 'الآن';

  @override
  String adhkarCount(Object n) {
    return 'عدد الأذكار: $n';
  }

  @override
  String get startAdhkar => 'ابدأ';

  @override
  String get guidePromoTitle => 'العمرة والحج خطوة بخطوة';

  @override
  String get guidePromoBody => 'كل محطة مع دعائها، بلا إنترنت';

  @override
  String get yourNextStep => 'خطوتك التالية';

  @override
  String get tasbihTitle => 'المسبحة';

  @override
  String tasbihToday(Object n) {
    return 'اليوم: $n';
  }

  @override
  String get tasbihTap => 'المس هنا للعد';

  @override
  String get tasbihTarget => 'عدد الجولة';

  @override
  String get tasbihNoTarget => 'بلا حد';

  @override
  String tasbihRounds(Object n) {
    return 'الجولات: $n';
  }

  @override
  String get tasbihResetQuestion => 'هل تريد تصفير عدّ هذا الذكر لليوم؟';

  @override
  String qiblaBearingShort(Object degrees, Object direction) {
    return '$degrees° $direction';
  }

  @override
  String get adjustTimes => 'ضبط الأوقات';

  @override
  String get adjustTimesHint =>
      'قدّم أو أخّر أي صلاة بضع دقائق لتوافق توقيت مسجدك. يتبع الأذان والتنبيهات والأداة هذه الأوقات. ويُحفظ التعديل لمدينتك الحالية.';

  @override
  String get minutesEarlier => 'تقديم دقيقة';

  @override
  String get minutesLater => 'تأخير دقيقة';

  @override
  String minutesSigned(Object n) {
    return '$n د';
  }

  @override
  String get adjustReset => 'تصفير الكل';

  @override
  String get setLocation => 'حدّد موقعك';

  @override
  String get setLocationHint => 'الأوقات المعروضة لمكة المكرمة.';

  @override
  String get sebhaCustomize => 'شكل السبحة';

  @override
  String get sebhaShape => 'شكل الحبات';

  @override
  String get sebhaColor => 'اللون';

  @override
  String get sebhaRound => 'دائرية';

  @override
  String get sebhaOval => 'بيضاوية';

  @override
  String get sebhaFaceted => 'مضلّعة';

  @override
  String get sebhaWood => 'خشب الزيتون';

  @override
  String get sebhaAmber => 'كهرمان';

  @override
  String get sebhaCarnelian => 'عقيق';

  @override
  String get sebhaEmerald => 'زمرد';

  @override
  String get sebhaOnyx => 'عقيق أسود';

  @override
  String get sebhaPearl => 'لؤلؤ';

  @override
  String get findDoor => 'أقرب باب';

  @override
  String get placesToVisit => 'مزارات للزيارة';

  @override
  String get cityMakkah => 'مكة المكرمة';

  @override
  String get cityMadinah => 'المدينة المنورة';

  @override
  String get haramName => 'المسجد الحرام';

  @override
  String get nabawiName => 'المسجد النبوي';

  @override
  String gateNumber(Object number) {
    return 'باب $number';
  }

  @override
  String get womenEntrance => 'مدخل النساء';

  @override
  String get allDoors => 'كل الأبواب';

  @override
  String get otherDoorsNearby => 'قريبة منك أيضاً';

  @override
  String get rawdahTitle => 'الروضة الشريفة';

  @override
  String get rawdahHint =>
      'الدخول بتصريح من تطبيق نسك، وللرجال والنساء أوقات ومداخل مستقلة.';

  @override
  String get farFromMosque => 'لست قريباً من هذا المسجد بعد.';

  @override
  String get noDoorData => 'مواقع أبواب هذا المسجد لم تُضف إلى التطبيق بعد.';

  @override
  String get weakGpsHint => 'إشارة تحديد الموقع ضعيفة هنا. تأكد من رقم الباب.';

  @override
  String get doorsHint => 'يعمل بدون إنترنت، وموقعك لا يغادر هاتفك.';

  @override
  String get openInMaps => 'افتح في الخرائط';

  @override
  String get mapLinkCopied => 'تم نسخ رابط الخريطة';

  @override
  String get placesHint => 'تأكد من أوقات الزيارة وإمكانية الوصول قبل الذهاب.';

  @override
  String get todayDoorDetail => 'الأبواب والروضة';

  @override
  String get todayPlacesDetail => 'مكة والمدينة';

  @override
  String get mapDataCredit =>
      'بيانات الخرائط © مساهمو OpenStreetMap ومؤسسة Overture Maps';

  @override
  String get walkingDirections => 'اتجاهات المشي في الخرائط';

  @override
  String get courtyardGate => 'باب الساحة';

  @override
  String get lostCard => 'ضللت الطريق';

  @override
  String get lostCardHint => 'اعرض بطاقة فيها فندقك وأرقام من معك';

  @override
  String get lostCardMeaning => 'اعرض هذه البطاقة على من حولك.';

  @override
  String get lostCardEmpty =>
      'أضف فندقك وجهة اتصال ليعرف من يساعدك إلى أين يوصلك وبمن يتصل.';

  @override
  String get lostCardFill => 'املأ البطاقة';

  @override
  String get lostCardEdit => 'تعديل البطاقة';

  @override
  String get lostCardEditHint =>
      'سيقرأ هذه البيانات من يساعدك. انقل اسم الفندق وعنوانه من بطاقة الفندق، ولا تكتب رقم غرفتك.';

  @override
  String get lostCardHotel => 'اسم الفندق';

  @override
  String get lostCardAddress => 'عنوان الفندق أو أقرب معلم';

  @override
  String get lostCardHotelPhone => 'هاتف الفندق';

  @override
  String get lostCardGroup => 'اسم الحملة أو المجموعة';

  @override
  String get lostCardName => 'اسمك';

  @override
  String get lostCardMapHint =>
      'لإضافة زر الخريطة إلى البطاقة، احفظ فندقك في «طريق العودة» وأنت عند مدخله.';

  @override
  String get lostCardShow => 'عرض البطاقة';

  @override
  String get backupTitle => 'نسخة احتياطية';

  @override
  String get backupHint =>
      'هل ستنتقل إلى هاتف جديد؟ احفظ جهاتك وفندقك وختمتك وأدعيتك المفضلة وإعداداتك في ملف ثم استعده هناك. يستطيع من لديه الملف قراءته، فاحتفظ به لنفسك.';

  @override
  String get backupSave => 'حفظ نسخة';

  @override
  String get backupRestore => 'استعادة';

  @override
  String get backupSaved => 'تم حفظ النسخة الاحتياطية';

  @override
  String get backupSaveFailed =>
      'لم تُحفظ النسخة. اختر مجلداً آخر وأعد المحاولة.';

  @override
  String backupRestoreQuestion(String date) {
    return 'هل تستعيد نسخة $date؟ ستحل محل جهاتك وتقدمك وإعداداتك في هذا الهاتف.';
  }

  @override
  String get backupRestored => 'تمت استعادة النسخة الاحتياطية';

  @override
  String get backupNotValid =>
      'هذا الملف ليس نسخة احتياطية من رفيق أو أنه تالف. لم يتغير شيء.';

  @override
  String get backupTooNew =>
      'هذه النسخة من إصدار أحدث من رفيق. حدّث التطبيق ثم استعدها.';

  @override
  String get backupRestoreFailed => 'تعذّرت استعادة النسخة. بياناتك كما كانت.';

  @override
  String get guidanceTitle => 'أحكام وإرشادات';

  @override
  String get guidanceDraft => 'مسودة لم يراجعها عالم بعد';

  @override
  String get guidanceDraftBody =>
      'لا تعتمد عليها. لا تظهر في النسخة المنشورة حتى يعتمدها مراجع مؤهل.';

  @override
  String get guidanceAvoid => 'تجنب';

  @override
  String get guidanceDiffer => 'اختلف العلماء';

  @override
  String get guidanceMistake => 'خطأ';

  @override
  String get guidanceInstead => 'الصواب';

  @override
  String get guidanceSources => 'المصادر';

  @override
  String get guidanceAskScholar =>
      'إرشاد عام. لحالتك الخاصة اسأل عالماً أو مرشد حملتك.';

  @override
  String get guidanceLinkCopied => 'نُسخ الرابط';

  @override
  String get hajjTypeQuestion => 'أي حج تؤدي؟';

  @override
  String get hajjTypeCompare => 'قارن بين الأنواع الثلاثة';

  @override
  String get drawingReplay => 'المس الرسم لإعادة الحركة';

  @override
  String get sectionSleep => 'أذكار النوم';

  @override
  String get sectionTravel => 'أدعية السفر';

  @override
  String get sectionFood => 'أدعية الطعام';

  @override
  String get sectionFasting => 'السحور والإفطار';

  @override
  String get duaMomentSuhoor => 'وقت السحور';

  @override
  String get duaMomentIftar => 'عند الإفطار';

  @override
  String get duaMomentSleep => 'قبل أن تنام';

  @override
  String get duaDailyAdhkar => 'أذكار اليوم';

  @override
  String get duaTimes => 'أذكار الأوقات';

  @override
  String get duaGroupWorship => 'العمرة والقرآن والسنة';

  @override
  String get duaGroupPeople => 'ادعُ لمن تحب';

  @override
  String duaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دعاء',
      many: '$n دعاءً',
      few: '$n أدعية',
      two: 'دعاءان',
      one: 'دعاء واحد',
    );
    return '$_temp0';
  }

  @override
  String get duaContinue => 'تابع من حيث توقفت';

  @override
  String get duaAllSections => 'كل الأدعية';

  @override
  String get duaList => 'الفهرس';

  @override
  String get duaAbout => 'عن هذا الدعاء';

  @override
  String get duaAboutSource => 'المصدر';

  @override
  String get duaWasiyyaHint => 'أدعية وصاك بها أهلك وأصحابك';

  @override
  String get duaRamadanLink => 'أدعية السحور والإفطار';

  @override
  String get sourceAdapted => 'مقتبس';

  @override
  String get sourceWeak => 'إسناده ضعيف';

  @override
  String get tafsir => 'التفسير';

  @override
  String get tafsirRead => 'اقرأ تفسير الآية';

  @override
  String get tafsirChoose => 'اختر التفسير';

  @override
  String tafsirOtherLanguage(Object language) {
    return 'لا يوجد بعد تفسير بلغتك يُسمح بنشره في التطبيقات. هذا التفسير بلغة أخرى: $language. ويمكنك اختيار غيرها.';
  }

  @override
  String tafsirSharedText(Object ayah) {
    return 'ليس لهذه الآية نص مستقل في هذا التفسير. المعروض هو نصه عند $ayah.';
  }

  @override
  String get tafsirMissing => 'تعذّر فتح التفسير.';

  @override
  String get wordMeanings => 'معاني الكلمات';

  @override
  String get previousAyah => 'الآية السابقة';

  @override
  String get nextAyah => 'الآية التالية';

  @override
  String sourceVersion(Object site, Object version) {
    return '$site، الإصدار $version';
  }

  @override
  String get namesTitle => 'أسماء الله الحسنى';

  @override
  String get namesHint => 'معانيها ومواضعها في القرآن';

  @override
  String get namesListNote =>
      'هذا السرد من جامع الترمذي (3507). ويرى أهل الحديث أن الأسماء جمعها بعض الرواة، ولذلك تختلف القوائم.';

  @override
  String get hadithTitle => 'مكتبة الحديث';

  @override
  String get hadithHint => 'أحاديث حسب الموضوع مع شرحها';

  @override
  String get hadithSaved => 'الأحاديث المحفوظة';

  @override
  String get hadithSave => 'حفظ الحديث';

  @override
  String get hadithUnsave => 'إزالة من المحفوظات';

  @override
  String get hadithExplanation => 'الشرح';

  @override
  String get hadithLessons => 'من فوائد الحديث';

  @override
  String get hadithOtherLanguage => 'هذا الحديث معروض بالعربية.';

  @override
  String get hadithMissing => 'تعذّر فتح الأحاديث.';

  @override
  String get nameInAyah => 'ورد في القرآن';

  @override
  String get nameSenseInAyah => 'معناه في القرآن';

  @override
  String get nameInHadith => 'في الحديث';

  @override
  String get nameOnlyInList => 'لم نجد له آية؛ مصدره هذا السرد.';

  @override
  String get openAyah => 'افتح الآية';

  @override
  String get learnTitle => 'للقراءة والتعلّم';

  @override
  String get searchApp => 'ابحث في التطبيق كله';

  @override
  String get searchAppHint => 'آية، دعاء، حديث، منسك، أو أداة';

  @override
  String get searchInApp => 'في التطبيق';

  @override
  String get searchAyat => 'الآيات';

  @override
  String get searchMeaning => 'التفسير الميسر';

  @override
  String get searchGuide => 'المناسك والإرشادات';

  @override
  String searchShowAll(Object n) {
    return 'عرض الكل ($n)';
  }

  @override
  String searchNothing(Object query) {
    return 'لا نتائج عن «$query»';
  }

  @override
  String get searchNothingHint => 'جرّب كلمة أقصر أو كلمة أخرى.';

  @override
  String get reciterSearch => 'ابحث بالاسم';

  @override
  String get reciterAll => 'الكل';

  @override
  String get reciterMurattal => 'مرتّل';

  @override
  String get reciterMujawwad => 'مجوّد';

  @override
  String get reciterTeaching => 'معلّم';

  @override
  String get reciterYours => 'قارئك';

  @override
  String get reciterFavourite => 'إضافة إلى المفضلة';

  @override
  String get reciterUnfavourite => 'إزالة من المفضلة';

  @override
  String get reciterNoFavourites =>
      'لا توجد مفضلة بعد. المس النجمة بجانب القارئ.';

  @override
  String get reciterNotFound => 'لا يوجد قارئ بهذا الاسم.';

  @override
  String get reciterNothingSaved => 'لا يوجد شيء محفوظ بعد.';

  @override
  String reciterPlay(String name) {
    return 'تشغيل $name';
  }
}
