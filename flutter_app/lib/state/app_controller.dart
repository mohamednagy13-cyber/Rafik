import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../l10n/app_lang.dart';
import '../l10n/app_strings.dart';
import '../l10n/card_labels.dart';
import '../l10n/translations.dart';
import '../models/mosque_times.dart';
import '../models/azan_settings.dart';
import '../models/dua_about.dart';
import '../models/divine_names.dart';
import '../models/dua_card.dart';
import '../models/guidance.dart';
import '../models/hajj_step.dart';
import '../models/quran.dart';
import '../models/reciter.dart';
import '../models/wasiyya_item.dart';
import '../services/android_widget_reminder_service.dart';
import '../services/audio_service.dart';
import '../services/lap_tracker.dart';
import '../services/location_service.dart';
import '../services/prayer_calculator.dart';
import '../services/dua_moment.dart';
import '../services/ramadan.dart';
import 'fasting_reminders.dart';
import 'hifz_plan.dart';
import 'prayer_log.dart';
import 'ramadan_plan.dart';
import 'hadith_library.dart';
import 'quran_library.dart';
import 'recitations.dart';
import 'quran_progress.dart';
import 'tasbih_counter.dart';
import 'worship_log.dart';
import '../theme/app_themes.dart';

class AppController extends ChangeNotifier {
  final DuaAudioService _audioService = DuaAudioService();

  /// Quran bookmark and khatma plan.
  final QuranProgress quranProgress = QuranProgress();

  /// The reader's view, translation and saved ayat.
  final QuranLibrary quranLibrary = QuranLibrary();
  final HadithLibrary hadiths = HadithLibrary();
  late final Recitations recitations = Recitations(
    _audioService.store,
    keep: () => {for (final item in _collectAllQuranAudioItems()) item.key},
  );

  /// Free tasbih, counted by the day.
  final TasbihCounter tasbih = TasbihCounter();

  /// Optional GPS help for the Tawaf and Sa'i counter; off until asked for.
  late final LapTracker lapTracker = LapTracker(this);
  /// The five prayers of each day, and those to make up.
  final PrayerLog prayerLog = PrayerLog();

  /// Ticks in the Ramadan plan.
  final RamadanPlan ramadanPlan = RamadanPlan();

  final FastingReminders fastingReminders = FastingReminders();

  /// The plan to memorize the Quran and its reviews.
  final HifzPlan hifz = HifzPlan();

  /// The deeds of each day and the palm they grow.
  late final WorshipLog worship = WorshipLog(prayerLog);

  Map<DuaSection, List<DuaCard>> _sections = {};
  bool _isLoaded = false;

  DuaSection _currentSection = DuaSection.umrah;
  String _currentSubFilter = 'all';
  int _currentIndex = 0;

  AppLang _lang = AppLang.ar;
  bool _needsLanguageChoice = false;
  TranslationLang _translationLang = TranslationLang.off;
  bool _showTransliteration = false;
  AppThemeId _themeId = AppThemeId.warmParchment;
  bool _followSystemTheme = false;
  double _duaFontSize = 26.0;

  bool _isFavoritesMode = false;
  String _searchQuery = '';
  Set<String> _favoriteKeys = {};

  // Tawaf / Sa'i 7-lap tracker & Jamarat 7-pebble tracker
  String _lapMode = 'tawaf'; // 'tawaf', 'sai', or 'jamarat'
  int _tawafLaps = 0;
  int _saiLaps = 0;
  String _jamaratPillar = 'aqabah'; // 'sughra', 'wusta', 'aqabah'
  int _jamaratSughra = 0;
  int _jamaratWusta = 0;
  int _jamaratAqabah = 0;
  DateTime? _lastLapTime;

  // Guided Umrah, Guided Hajj & Wasiyya personal dua list
  String _guideMode = 'umrah'; // 'umrah' or 'hajj'
  Set<String> _completedUmrahSteps = {};
  Set<String> _completedHajjSteps = {};
  HajjType? _hajjType;
  Guidance _guidance = const Guidance.empty();
  DivineNames _divineNames = const DivineNames.empty();
  List<WasiyyaItem> _wasiyyaItems = [];

  // Offline Prayer Times & Qibla (default: Makkah al-Mukarramah)
  String _prayerCityId = 'makkah';
  double _prayerLat = 21.4225;
  double _prayerLng = 39.8262;
  String _prayerLabelAr = 'مكة المكرمة · السعودية';
  String _prayerLabelEn = 'Makkah, Saudi Arabia';
  double? _prayerUtcOffsetHours = 3.0; // null => device local UTC offset (GPS)
  PrayerMethod _prayerMethod = PrayerMethod.ummAlQura;
  AsrMadhab _asrMadhab = AsrMadhab.shafi;
  List<MosqueTimes> _mosqueTimes = const [];
  bool _isLocating = false;
  bool _hasManualCitySelection = false;
  bool _hasAttemptedAutoGps = false;

  // Offline Android Adhkar Reminders
  bool _morningReminderEnabled = false;
  int _morningReminderHour = 6;
  int _morningReminderMinute = 0;
  bool _eveningReminderEnabled = false;
  int _eveningReminderHour = 17;
  int _eveningReminderMinute = 0;
  bool _fridayReminderEnabled = false;

  // Offline Azan, Pre-Prayer & Khatma Daily Reminders
  bool _azanEnabled = false;
  List<bool> _azanPrayers = [true, true, true, true, true];
  int _prePrayerMinutes = 0;
  MuadhinVoice _muadhin = MuadhinVoice.makkah;
  MuadhinVoice? _previewingMuadhin;
  bool _testingAzan = false;
  bool _khatmaReminderEnabled = true;
  int _khatmaReminderHour = 20;
  int _khatmaReminderMinute = 0;
  void Function(String tab)? onNavigateToTab;

  // Adhkar Morning / Evening override (null = auto clock)
  AdhkarTimeMode? _adhkarOverride;
  bool _adhkarHeld = false; // the override came from openAdhkarForNow
  Timer? _clockTimer;

  // Tasbih & Playback state
  int _tasbihCount = 0;
  int _currentRep = 0;
  int _totalReps = 1;
  bool _isMuted = false;
  bool _isAutoAdvance = false;
  bool _isPlaying = false;
  bool _loopCurrent = false;
  double _playbackSpeed = 1.0;
  int _playbackSessionId = 0;
  Timer? _autoTimer;
  Timer? _countdownTimer;
  String _statusMessage = '';
  bool _haramWakelockActive = false;
  bool _disposed = false;
  VoidCallback? onNavigateToDuasTab;

  // Offline audio caching
  bool _isDownloadingAudio = false;
  bool _isAudioCached = false;
  int _cachedAudioCount = 0;
  int _totalAudioCount = 0;
  double _downloadProgress = 0.0;

  // Getters
  bool get isLoaded => _isLoaded;
  DuaSection get currentSection => _currentSection;
  String get currentSubFilter => _currentSubFilter;
  int get currentIndex => _currentIndex;
  AppLang get lang => _lang;
  bool get isArabic => _lang == AppLang.ar;
  AppLocalizations get l10n => _lang.l10n;
  TranslationLang get translationLang => _translationLang;
  bool get showTransliteration => _showTransliteration;
  AppStrings get strings => AppStrings(l10n);
  AppThemeId get themeId => _themeId;
  bool get followSystemTheme => _followSystemTheme;
  double get duaFontSize => _duaFontSize;
  bool get isFavoritesMode => _isFavoritesMode;
  String get searchQuery => _searchQuery;
  int get favoritesCount => _favoriteKeys.length;
  String get lapMode => _lapMode;
  int get tawafLaps => _tawafLaps;
  int get saiLaps => _saiLaps;
  String get jamaratPillar => _jamaratPillar;
  int get jamaratSughra => _jamaratSughra;
  int get jamaratWusta => _jamaratWusta;
  int get jamaratAqabah => _jamaratAqabah;
  int get totalJamaratPebbles =>
      _jamaratSughra + _jamaratWusta + _jamaratAqabah;
  int get activeJamaratCount {
    switch (_jamaratPillar) {
      case 'sughra':
        return _jamaratSughra;
      case 'wusta':
        return _jamaratWusta;
      default:
        return _jamaratAqabah;
    }
  }

  int get activeLapCount {
    if (_lapMode == 'tawaf') return _tawafLaps;
    if (_lapMode == 'sai') return _saiLaps;
    return activeJamaratCount;
  }

  DateTime? get lastLapTime => _lastLapTime;
  String get guideMode => _guideMode;
  Set<String> get completedUmrahSteps => Set.unmodifiable(_completedUmrahSteps);
  Set<String> get completedHajjSteps => Set.unmodifiable(_completedHajjSteps);
  Guidance get guidance => _guidance;
  DivineNames get divineNames => _divineNames;

  /// The chosen kind of Hajj with its steps. Null until one is chosen, and
  /// while that guidance is not approved for the language in use.
  HajjPath? get hajjPath => _guidance
      .hajjPaths(guideLang(_lang, _translationLang))
      .where((p) => p.type == _hajjType)
      .firstOrNull;

  List<HajjGuideStep> get hajjSteps => hajjPath?.steps ?? kHajjGuideSteps;

  /// Ticks on steps of another kind of Hajj are kept but not counted.
  int get hajjStepsDone =>
      hajjSteps.where((s) => _completedHajjSteps.contains(s.id)).length;
  List<WasiyyaItem> get wasiyyaItems => List.unmodifiable(_wasiyyaItems);
  int get pendingWasiyyaCount =>
      _wasiyyaItems.where((i) => !i.isPrayed).length;
  String get prayerCityId => _prayerCityId;
  double get prayerLat => _prayerLat;
  double get prayerLng => _prayerLng;
  String get prayerLocationLabel {
    for (final city in kCityPresets) {
      if (city.id == _prayerCityId) return city.label(_lang);
    }
    return _lang.isRtl ? _prayerLabelAr : _prayerLabelEn;
  }
  bool get isUsingGpsLocation => _prayerCityId == 'gps';
  bool get isLocating => _isLocating;
  PrayerMethod get prayerMethod => _prayerMethod;
  AsrMadhab get asrMadhab => _asrMadhab;

  /// Minutes added to Fajr, Dhuhr, Asr, Maghrib and Isha.
  /// The minutes added to the five prayers where the user is now.
  List<int> get prayerAdjustments =>
      MosqueTimes.near(_mosqueTimes, _prayerLat, _prayerLng)?.minutes ??
      MosqueTimes.none;

  /// False until the user picks a city or the phone finds its position. Until
  /// then the times are those of Makkah.
  bool get hasPrayerLocation =>
      _hasManualCitySelection || _prayerCityId != 'makkah';
  double get effectiveUtcOffsetHours =>
      _prayerUtcOffsetHours ?? (DateTime.now().timeZoneOffset.inMinutes / 60.0);
  String get effectiveTimezoneLabel =>
      OfflineLocationService.formatUtcOffset(effectiveUtcOffsetHours);
  bool get morningReminderEnabled => _morningReminderEnabled;
  int get morningReminderHour => _morningReminderHour;
  int get morningReminderMinute => _morningReminderMinute;
  bool get eveningReminderEnabled => _eveningReminderEnabled;
  int get eveningReminderHour => _eveningReminderHour;
  int get eveningReminderMinute => _eveningReminderMinute;
  bool get fridayReminderEnabled => _fridayReminderEnabled;
  bool get azanEnabled => _azanEnabled;
  List<bool> get azanPrayers => List.unmodifiable(_azanPrayers);
  int get prePrayerMinutes => _prePrayerMinutes;
  MuadhinVoice get muadhin => _muadhin;
  MuadhinVoice? get previewingMuadhin => _previewingMuadhin;

  /// Whether the full azan is playing as a test (Android only).
  bool get testingAzan => _testingAzan;
  bool get khatmaReminderEnabled => _khatmaReminderEnabled;
  int get khatmaReminderHour => _khatmaReminderHour;
  int get khatmaReminderMinute => _khatmaReminderMinute;

  /// Current wall-clock DateTime in the selected city's timezone (or device local time if GPS).
  DateTime get selectedCityNow {
    final nowLocal = DateTime.now();
    if (_prayerUtcOffsetHours == null) return nowLocal;
    final utcNow = nowLocal.toUtc();
    final offsetMins = (_prayerUtcOffsetHours! * 60.0).round();
    final shifted = utcNow.add(Duration(minutes: offsetMins));
    return DateTime(
      shifted.year,
      shifted.month,
      shifted.day,
      shifted.hour,
      shifted.minute,
      shifted.second,
    );
  }

  PrayerSchedule get todayPrayerSchedule =>
      PrayerCalculator.activeSchedule(selectedCityNow, prayerScheduleFor);

  /// The chosen city's times on the calendar day of [date].
  PrayerSchedule prayerScheduleFor(DateTime date) {
    return PrayerCalculator.calculate(
      date: DateTime(date.year, date.month, date.day),
      lat: _prayerLat,
      lng: _prayerLng,
      // On the phone's own clock, summer time may start before [date].
      utcOffsetHours: _prayerUtcOffsetHours ??
          DateTime(date.year, date.month, date.day, 12)
                  .timeZoneOffset
                  .inMinutes /
              60.0,
      method: _prayerMethod,
      madhab: _asrMadhab,
      adjustments: prayerAdjustments,
      hijriAdjustment: _hijriAdjustment,
    );
  }

  /// The day whose prayers are being prayed: from Fajr to the next Fajr, so
  /// that Isha can still be marked after midnight.
  DateTime get prayerDay {
    final now = selectedCityNow;
    DateTime day(int offset) =>
        DateTime(now.year, now.month, now.day + offset);
    // In a northern summer Fajr can come just before midnight.
    if (!now.isBefore(prayerScheduleFor(day(1)).fajr)) return day(1);
    return now.isBefore(prayerScheduleFor(day(0)).fajr) ? day(-1) : day(0);
  }

  /// Whether [prayer] (0 to 4) of [day] can have been prayed by now. Asr
  /// counts from Dhuhr and Isha from Maghrib, since travellers combine them.
  bool canMarkPrayer(DateTime day, int prayer) {
    final today = prayerDay;
    if (day != today) return day.isBefore(today);
    final opens = switch (prayer) { 2 => 1, 4 => 3, _ => prayer };
    return !selectedCityNow.isBefore(
      prayerScheduleFor(day).fivePrayers[opens].$2,
    );
  }

  /// The Hijri date of the calendar day in the chosen city.
  HijriDate get hijriToday => PrayerCalculator.gregorianToHijri(
        selectedCityNow,
        adjustment: _hijriAdjustment,
      );

  int get tasbihCount => _tasbihCount;
  int get currentRep => _currentRep;
  int get totalReps => _totalReps;
  bool get isMuted => _isMuted;
  bool get isAutoAdvance => _isAutoAdvance;
  bool get isPlaying => _isPlaying;
  bool get loopCurrent => _loopCurrent;
  double get playbackSpeed => _playbackSpeed;
  String get statusMessage => _statusMessage;
  bool get isDownloadingAudio => _isDownloadingAudio;
  bool get isAudioCached => _isAudioCached;
  int get cachedAudioCount => _cachedAudioCount;
  int get totalAudioCount => _totalAudioCount;
  double get downloadProgress => _downloadProgress;

  DuaCard? get activeRoundDua {
    final umrah = _sections[DuaSection.umrah] ?? const [];
    if (umrah.isEmpty) return null;
    if (_lapMode == 'tawaf') {
      // Card 5 (index 5): Rabbana atina fid-dunya hasanah (between Yemeni Corner & Black Stone)
      return umrah.length > 5 ? umrah[5] : umrah.first;
    } else {
      // Card 9 (index 9): Dhikr on Safa & Marwa
      return umrah.length > 9 ? umrah[9] : umrah.last;
    }
  }

  /// Computes the active Adhkar collection from the 5 calculated prayer times:
  ///  - 0..25 min after any prayer -> After-Prayer Adhkar (خاتمة الصلاة)
  ///  - Between Fajr and Dhuhr -> Morning Adhkar (أذكار الصباح)
  ///  - After Isha (or before Fajr) -> Evening Adhkar (أذكار المساء)
  ///  - Between Dhuhr and Isha -> After-Prayer Adhkar
  static AdhkarTimeMode computeAutoAdhkarMode(
    DateTime now,
    PrayerSchedule schedule,
  ) {
    for (final (_, time) in schedule.fivePrayers) {
      if (!now.isBefore(time) &&
          now.isBefore(time.add(PrayerCalculator.afterPrayerWindow))) {
        return AdhkarTimeMode.afterPrayer;
      }
    }
    if (now.isBefore(schedule.fajr) || !now.isBefore(schedule.isha)) {
      return AdhkarTimeMode.evening;
    }
    if (now.isBefore(schedule.dhuhr)) return AdhkarTimeMode.morning;
    return AdhkarTimeMode.afterPrayer;
  }

  AdhkarTimeMode get autoAdhkarMode =>
      computeAutoAdhkarMode(selectedCityNow, todayPrayerSchedule);

  bool get isInAdhkarPeakWindow {
    final h = DateTime.now().hour;
    return (h >= 4 && h < 11) || (h >= 16 && h < 23);
  }

  AdhkarTimeMode get effectiveAdhkarMode => _adhkarOverride ?? autoAdhkarMode;

  /// What the Duas home offers first.
  DuaMoment get duaMoment {
    final now = selectedCityNow;
    final today = todayPrayerSchedule;
    return DuaMoment.at(
      now,
      schedule: today,
      fajr: now.isBefore(today.fajr)
          ? today.fajr
          : prayerScheduleFor(DateTime(now.year, now.month, now.day + 1)).fajr,
      fasting: ramadan.contains(now),
      has: (section) => sectionCount(section) > 0,
    );
  }

  /// Opens the cards of [moment], at the first one that fits it.
  void openDuaMoment(DuaMoment moment) {
    if (moment == DuaMoment.adhkar) return openAdhkarForNow();
    final index = moment == DuaMoment.iftar
        ? sectionCards(moment.section).indexWhere((c) => c.subCat == 'iftar')
        : 0;
    openSectionAndCard(moment.section, index < 0 ? 0 : index);
  }

  Future<void> init() async {
    await _loadData();
    await _loadPreferences();
    await Translations.load(_lang);
    if (_translationLang.appLang case final from?) await Translations.load(from);
    await quranProgress.load();
    await quranLibrary.load();
    await hadiths.load();
    await recitations.load();
    await tasbih.load();
    await prayerLog.load();
    await ramadanPlan.load();
    await fastingReminders.load();
    await hifz.load();
    await worship.load();
    quranProgress.addListener(_onQuranProgressChanged);
    _watchWorship();
    _totalAudioCount = _collectAllQuranAudioItems().length;
    _statusMessage = _isMuted ? strings.mutedStatus : strings.readyStatus;
    _isLoaded = true;
    notifyListeners();

    unawaited(_syncNativeLanguage());
    unawaited(AndroidWidgetReminderService.setWidgetFontSize(_duaFontSize));
    unawaited(_syncAzanReminders());
    unawaited(syncKhatmaReminder());
    unawaited(_scheduleFasting());
    AndroidWidgetReminderService.setWidgetHandoffListener(applyWidgetHandoff);
    AndroidWidgetReminderService.setOpenTabListener(
      (tab) => onNavigateToTab?.call(tab),
    );
    final pendingTab =
        await AndroidWidgetReminderService.consumePendingOpenTab();
    if (pendingTab != null && pendingTab.isNotEmpty) {
      onNavigateToTab?.call(pendingTab);
    }
    final pendingHandoff =
        await AndroidWidgetReminderService.consumePendingWidgetHandoff();
    if (pendingHandoff != null) {
      applyWidgetHandoff(pendingHandoff);
    }

    unawaited(_checkExistingOfflineCache());
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (_adhkarOverride == null && _currentSection == DuaSection.adhkar) {
        notifyListeners();
      }
    });
  }

  /// The day that worship and memorizing belong to, from Fajr to Fajr.
  DateTime get worshipDay => prayerDay;

  /// Ticks the deeds of the day that can be seen here.
  void _watchWorship() {
    void quran() => unawaited(worship.record(worshipDay, Deed.quran));
    quranProgress.onRead = quran;
    hifz.onPractised = quran;
    tasbih.onCount = () => unawaited(worship.countTasbih(worshipDay));
  }

  void _sectionDone() {
    _statusMessage = strings.doneSectionMessage(_currentSection);
    if (_currentSection == DuaSection.adhkar &&
        !_isFavoritesMode &&
        _searchQuery.isEmpty) {
      unawaited(worship.record(worshipDay, Deed.adhkar));
    }
  }

  /// Reads everything again after a backup was restored, and brings the
  /// widgets, azan and reminders in line with it.
  Future<void> reloadFromStorage() async {
    stopAllPlayback(silentStatus: true);
    await _loadPreferences();
    await Translations.load(_lang);
    if (_translationLang.appLang case final from?) await Translations.load(from);
    await quranProgress.load();
    await quranLibrary.load();
    await hadiths.load();
    await recitations.load();
    await tasbih.load();
    await prayerLog.load();
    await ramadanPlan.load();
    await fastingReminders.load();
    await hifz.load();
    await worship.load();
    notifyListeners();
    unawaited(_syncNativeLanguage());
    unawaited(AndroidWidgetReminderService.setWidgetFontSize(_duaFontSize));
    unawaited(_syncAzanReminders());
    unawaited(_scheduleReminders());
    unawaited(_scheduleFasting());
  }

  Future<void> _loadData() async {
    final labels = CardLabels.load();
    final guidance = rootBundle.loadString('assets/data/guidance.json');
    final names = rootBundle.loadString('assets/data/names.json');
    final parts = await Future.wait([
      for (final name in ['duas', 'daily_duas', 'dua_notes'])
        rootBundle.loadString('assets/data/$name.json'),
    ]);
    final [duas, daily, notes] = [
      for (final part in parts) jsonDecode(part) as Map<String, dynamic>,
    ];
    final decoded = {...duas, ...daily};
    DuaAbout.loadCollections(notes['collections'] as Map<String, dynamic>);
    final about = notes['cards'] as Map<String, dynamic>;
    // The approvals are checked against the translated titles too.
    await labels;
    final map = <DuaSection, List<DuaCard>>{};
    for (final section in DuaSection.values) {
      final list = (decoded[section.jsonKey] as List<dynamic>? ?? []);
      map[section] = [
        for (final (i, card) in list.indexed)
          DuaCard.fromJson(
            card as Map<String, dynamic>,
            section,
            about: switch (about[
                '${section.jsonKey}-${'${i + 1}'.padLeft(2, '0')}']) {
              final Map<String, dynamic> json => DuaAbout.fromJson(json),
              _ => null,
            },
          ),
      ];
    }
    _sections = map;
    _guidance = Guidance.fromJson(
      jsonDecode(await guidance) as Map<String, dynamic>,
    );
    _divineNames = DivineNames.parse(await names);
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _lang = AppLang.fromCode(prefs.getString('umrah_app_lang'));
      _needsLanguageChoice = !prefs.containsKey('umrah_app_lang');
      _translationLang =
          TranslationLangMeta.fromCode(prefs.getString('umrah_trans_lang_v1'));
      _showTransliteration = prefs.getBool('umrah_show_translit_v1') ?? false;
      _themeId = AppThemeIdMeta.fromKey(prefs.getString('umrah_app_theme'));
      _followSystemTheme = prefs.getBool('umrah_follow_system_theme') ?? false;
      _playbackSpeed =
          (prefs.getDouble('umrah_playback_speed') ?? 1.0).clamp(0.75, 1.25);
      _duaFontSize =
          (prefs.getDouble('umrah_font_size') ?? 23.0).clamp(18.0, 34.0);

      final favList = prefs.getStringList('umrah_favorites_v1') ?? [];
      _favoriteKeys = favList.toSet();
      await _migrateFavoriteKeys(prefs);

      _lapMode = prefs.getString('umrah_lap_mode') ?? 'tawaf';
      _tawafLaps = (prefs.getInt('umrah_lap_tawaf') ?? 0).clamp(0, 7);
      _saiLaps = (prefs.getInt('umrah_lap_sai') ?? 0).clamp(0, 7);
      _jamaratPillar = prefs.getString('hajj_jamarat_pillar') ?? 'aqabah';
      _jamaratSughra = (prefs.getInt('hajj_jamarat_sughra') ?? 0).clamp(0, 7);
      _jamaratWusta = (prefs.getInt('hajj_jamarat_wusta') ?? 0).clamp(0, 7);
      _jamaratAqabah = (prefs.getInt('hajj_jamarat_aqabah') ?? 0).clamp(0, 7);

      _guideMode = prefs.getString('umrah_guide_mode_v1') ?? 'umrah';
      _completedUmrahSteps =
          (prefs.getStringList('umrah_completed_steps_v1') ?? []).toSet();
      _completedHajjSteps =
          (prefs.getStringList('hajj_completed_steps_v1') ?? []).toSet();
      _hajjType = HajjType.fromKey(prefs.getString('hajj_type_v1'));

      _wasiyyaItems = [];
      final rawWasiyya = prefs.getString('umrah_wasiyya_v1');
      if (rawWasiyya != null && rawWasiyya.isNotEmpty) {
        final decoded = jsonDecode(rawWasiyya) as List<dynamic>;
        _wasiyyaItems = decoded
            .map((e) => WasiyyaItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      _prayerCityId = prefs.getString('umrah_prayer_city_id') ?? 'makkah';
      _prayerLat = prefs.getDouble('umrah_prayer_lat') ?? 21.4225;
      _prayerLng = prefs.getDouble('umrah_prayer_lng') ?? 39.8262;
      _prayerLabelAr =
          prefs.getString('umrah_prayer_label_ar') ?? 'مكة المكرمة · السعودية';
      _prayerLabelEn =
          prefs.getString('umrah_prayer_label_en') ?? 'Makkah, Saudi Arabia';
      if (prefs.containsKey('umrah_prayer_utc_offset')) {
        final v = prefs.getDouble('umrah_prayer_utc_offset');
        _prayerUtcOffsetHours = (v != null && v > -90) ? v : null;
      } else {
        _prayerUtcOffsetHours = _prayerCityId == 'gps' ? null : 3.0;
      }
      _prayerMethod =
          PrayerMethodMeta.fromKey(prefs.getString('umrah_prayer_method'));
      _asrMadhab =
          AsrMadhabMeta.fromKey(prefs.getString('umrah_asr_madhab'));
      _mosqueTimes = MosqueTimes.decode(prefs.getString(MosqueTimes.prefsKey));
      _hijriAdjustment = (prefs.getInt('rafik_hijri_adjust_v1') ?? 0).clamp(
        -PrayerCalculator.maxHijriAdjustment,
        PrayerCalculator.maxHijriAdjustment,
      );
      _showImsak = prefs.getBool('rafik_show_imsak_v1') ?? false;
      _hasManualCitySelection =
          prefs.getBool('umrah_prayer_manual_city') ?? false;

      _morningReminderEnabled =
          prefs.getBool('umrah_rem_morning_on') ?? false;
      _morningReminderHour = prefs.getInt('umrah_rem_morning_h') ?? 6;
      _morningReminderMinute = prefs.getInt('umrah_rem_morning_m') ?? 0;
      _eveningReminderEnabled =
          prefs.getBool('umrah_rem_evening_on') ?? false;
      _eveningReminderHour = prefs.getInt('umrah_rem_evening_h') ?? 17;
      _eveningReminderMinute = prefs.getInt('umrah_rem_evening_m') ?? 0;
      _fridayReminderEnabled = prefs.getBool('umrah_rem_friday_on') ?? false;

      _azanEnabled = prefs.getBool('rafik_azan_enabled_v1') ?? false;
      final savedPrayers = prefs.getStringList('rafik_azan_prayers_v1');
      _azanPrayers = savedPrayers != null && savedPrayers.length == 5
          ? savedPrayers.map((s) => s != '0').toList()
          : List.filled(5, true);
      _prePrayerMinutes =
          (prefs.getInt('rafik_pre_prayer_min_v1') ?? 0).clamp(0, 60);
      _muadhin = MuadhinVoice.fromId(prefs.getString('rafik_muadhin_v1'));
      _khatmaReminderEnabled =
          prefs.getBool('rafik_khatma_rem_on_v1') ?? true;
      _khatmaReminderHour =
          (prefs.getInt('rafik_khatma_rem_h_v1') ?? 20).clamp(0, 23);
      _khatmaReminderMinute =
          (prefs.getInt('rafik_khatma_rem_m_v1') ?? 0).clamp(0, 59);

      final savedSec =
          DuaSectionMeta.fromKey(prefs.getString('umrah_last_section'));
      if (savedSec != null) {
        _currentSection = savedSec;
        _currentSubFilter = prefs.getString('umrah_last_subfilter') ?? 'all';
        _currentIndex = prefs.getInt('umrah_last_index') ?? 0;
        final list = activeList;
        if (_currentIndex >= list.length) _currentIndex = 0;
      }
    } catch (_) {}
  }

  /// An old id shared by several cards showed all of them as saved, so keep all
  /// of them saved; the user can now remove them one by one.
  Future<void> _migrateFavoriteKeys(SharedPreferences prefs) async {
    final cards = _sections.values.expand((list) => list).toList();
    final current = {for (final c in cards) c.keyId};
    final old = _favoriteKeys.difference(current);
    if (old.isEmpty) return;
    for (final card in cards) {
      if (old.contains(card.legacyKeyId)) {
        _favoriteKeys.add(card.keyId);
        _favoriteKeys.remove(card.legacyKeyId);
      }
    }
    await prefs.setStringList('umrah_favorites_v1', _favoriteKeys.toList());
  }

  Future<void> _saveLastPosition() async {
    if (_isFavoritesMode || _searchQuery.trim().isNotEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('umrah_last_section', _currentSection.jsonKey);
      await prefs.setString('umrah_last_subfilter', _currentSubFilter);
      await prefs.setInt('umrah_last_index', _currentIndex);
    } catch (_) {}
  }

  static String stripArabicDiacritics(String input) {
    return input
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]'), '')
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .toLowerCase();
  }

  /// Every dua and dhikr in the app, whatever the time of day.
  int get totalDuaCount => DuaSection.values
      .fold(0, (sum, section) => sum + sectionCards(section).length);

  int adhkarCount(AdhkarTimeMode mode) => _filterAdhkarForMode(
        _sections[DuaSection.adhkar] ?? const [],
        mode,
      ).length;

  /// Opens the adhkar for this time of day, or [mode], dropping an earlier
  /// manual choice. The list then stays as it is while it is being read, even
  /// if a prayer comes in; [releaseAdhkarMode] lets it follow the day again.
  void openAdhkarForNow([AdhkarTimeMode? mode]) {
    _adhkarOverride = mode ?? autoAdhkarMode;
    _adhkarHeld = true;
    switchSection(DuaSection.adhkar);
  }

  /// Called when the reader leaves the adhkar opened by [openAdhkarForNow].
  void releaseAdhkarMode() {
    if (!_adhkarHeld) return;
    _adhkarHeld = false;
    _adhkarOverride = null;
    notifyListeners();
  }

  int sectionCount(DuaSection section) {
    final raw = sectionCards(section);
    if (section == DuaSection.adhkar) {
      return _filterAdhkarForMode(raw, effectiveAdhkarMode).length;
    }
    return raw.length;
  }

  List<DuaCard> _filterAdhkarForMode(
    List<DuaCard> raw,
    AdhkarTimeMode mode,
  ) {
    if (mode == AdhkarTimeMode.afterPrayer) {
      return raw.where((c) => c.timeOfDay == 'afterPrayer').toList();
    }
    final modeStr = mode == AdhkarTimeMode.morning ? 'morning' : 'evening';
    return raw
        .where((c) =>
            c.timeOfDay == null ||
            c.timeOfDay == 'both' ||
            c.timeOfDay == modeStr)
        .toList();
  }

  /// The cards of [section] shown in the app's language. New ones stay out of
  /// release builds until they are reviewed.
  List<DuaCard> sectionCards(DuaSection section) => List.unmodifiable(
        (_sections[section] ?? const <DuaCard>[])
            .where((c) => c.visibleIn(_lang)),
      );

  List<DuaCard> _allResolvedCards() {
    final all = <DuaCard>[];
    final mode = effectiveAdhkarMode;
    for (final sec in DuaSection.values) {
      for (final card in sectionCards(sec)) {
        all.add(sec == DuaSection.adhkar ? card.resolveForTime(mode) : card);
      }
    }
    return all;
  }

  /// The duas of all sections that contain [query].
  List<DuaCard> findDuas(String query) {
    final q = stripArabicDiacritics(query.trim());
    if (q.isEmpty) return const [];
    return _allResolvedCards().where((item) {
      final hay = stripArabicDiacritics(
        '${item.title} ${item.badge} ${item.dua} ${item.hint} '
        '${item.noteIn(_lang).$1} ${strings.sectionLabel(item.section)} '
        '${CardLabels.title(item.title, _lang)} '
        '${CardLabels.badge(item.badge, _lang)} '
        '${item.en ?? ""} ${item.ur ?? ""} ${item.idTrans ?? ""} ${item.tr ?? ""}',
      );
      return hay.contains(q);
    }).toList();
  }

  /// Opens [card] in its own section on the Duas tab.
  void openDua(DuaCard card) {
    if (card.section == DuaSection.adhkar) {
      // The list of this time of day may not have it.
      openAdhkarForNow(switch (card.timeOfDay) {
        'morning' => AdhkarTimeMode.morning,
        'evening' => AdhkarTimeMode.evening,
        'afterPrayer' => AdhkarTimeMode.afterPrayer,
        _ => null,
      });
    } else {
      switchSection(card.section);
    }
    final at = activeList.indexWhere((c) => c.keyId == card.keyId);
    openSectionAndCard(card.section, at < 0 ? 0 : at);
    onNavigateToDuasTab?.call();
  }

  List<DuaCard> get activeList {
    if (_searchQuery.trim().isNotEmpty) {
      final matches = findDuas(_searchQuery);
      if (matches.isNotEmpty) return matches;
      return [
        DuaCard(
          keyId: '__empty_search__',
          section: _currentSection,
          title: l10n.noMatchingDuasFound,
          badge: l10n.searchResults,
          dua: l10n.tryAnotherArabicKeywordSuch,
          speech: '',
          hint: l10n.clearTheSearchBoxTo,
          isEmptyPlaceholder: true,
        ),
      ];
    }

    if (_isFavoritesMode) {
      final favs = _allResolvedCards()
          .where((c) => _favoriteKeys.contains(c.keyId))
          .toList();
      if (favs.isNotEmpty) return favs;
      return [
        DuaCard(
          keyId: '__empty_fav__',
          section: _currentSection,
          title: l10n.noFavoritesYet,
          badge: strings.favorites,
          dua: l10n.tapTheStarButtonOn,
          speech: '',
          hint: l10n.tapTheFavoritesButtonAgain,
          isEmptyPlaceholder: true,
        ),
      ];
    }

    final raw = sectionCards(_currentSection);
    if (_currentSection == DuaSection.adhkar) {
      final mode = effectiveAdhkarMode;
      return _filterAdhkarForMode(raw, mode)
          .map((c) => c.resolveForTime(mode))
          .toList();
    }

    final hasSub = kSectionSubFilters.containsKey(_currentSection);
    if (!hasSub || _currentSubFilter == 'all') {
      return raw;
    }
    return raw.where((c) => c.subCat == _currentSubFilter).toList();
  }

  DuaCard? get currentCard {
    final list = activeList;
    if (list.isEmpty) return null;
    final idx = _currentIndex.clamp(0, list.length - 1);
    return list[idx];
  }

  bool isFavorite(DuaCard card) => _favoriteKeys.contains(card.keyId);

  void switchSection(DuaSection section) {
    stopAllPlayback(silentStatus: true);
    _isFavoritesMode = false;
    _searchQuery = '';
    _currentSection = section;
    _currentSubFilter = 'all';
    _currentIndex = 0;
    _tasbihCount = 0;
    _statusMessage = l10n.opened(strings.sectionLabel(section, adhkarMode: effectiveAdhkarMode));
    HapticFeedback.selectionClick();
    unawaited(_saveLastPosition());
    notifyListeners();
  }

  void setSubFilter(String subId) {
    stopAllPlayback(silentStatus: true);
    _currentSubFilter = subId;
    _currentIndex = 0;
    _tasbihCount = 0;
    HapticFeedback.selectionClick();
    unawaited(_saveLastPosition());
    notifyListeners();
  }

  void setAdhkarTimeMode(AdhkarTimeMode mode) {
    stopAllPlayback(silentStatus: true);
    _adhkarOverride = mode;
    _adhkarHeld = false;
    _currentIndex = 0;
    _tasbihCount = 0;
    _statusMessage = switch (mode) {
      AdhkarTimeMode.morning => l10n.morningAdhkarSwitched,
      AdhkarTimeMode.afterPrayer => l10n.afterPrayerSwitched,
      AdhkarTimeMode.evening => l10n.eveningAdhkarSwitched,
    };
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    stopAllPlayback(silentStatus: true);
    _searchQuery = value;
    _currentIndex = 0;
    _tasbihCount = 0;
    notifyListeners();
  }

  void toggleFavoritesMode() {
    stopAllPlayback(silentStatus: true);
    _isFavoritesMode = !_isFavoritesMode;
    _currentIndex = 0;
    _tasbihCount = 0;
    _statusMessage = _isFavoritesMode
        ? (l10n.showingFavorites(_favoriteKeys.length))
        : strings.readyStatus;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  Future<void> toggleCurrentFavorite() async {
    final card = currentCard;
    if (card == null || card.isEmptyPlaceholder) return;
    if (_favoriteKeys.contains(card.keyId)) {
      _favoriteKeys.remove(card.keyId);
    } else {
      _favoriteKeys.add(card.keyId);
    }
    HapticFeedback.lightImpact();
    if (_isFavoritesMode && _currentIndex >= activeList.length) {
      _currentIndex = (activeList.length - 1).clamp(0, activeList.length);
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('umrah_favorites_v1', _favoriteKeys.toList());
    } catch (_) {}
  }

  /// True on first launch, until the user picks a language.
  bool get needsLanguageChoice => _needsLanguageChoice;

  Future<void> chooseFirstLanguage(AppLang lang) async {
    _needsLanguageChoice = false;
    await setLanguage(lang); // does nothing if already this language
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('umrah_app_lang', lang.code);
    } catch (_) {}
  }

  Future<void> setLanguage(AppLang lang) async {
    if (_lang == lang) return;
    if (Translations.uses(lang)) await Translations.load(lang);
    // The dua translation follows the interface language, unless the user has
    // picked a different one.
    final previous = TranslationLang.matching(_lang);
    final wanted = TranslationLang.matching(lang);
    _lang = lang;
    if (wanted != TranslationLang.off &&
        (_translationLang == TranslationLang.off ||
            _translationLang == previous)) {
      _translationLang = wanted;
      if (lang != AppLang.ur) _showTransliteration = true;
    }
    _statusMessage = _isMuted ? strings.mutedStatus : strings.readyStatus;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('umrah_app_lang', _lang.code);
      await prefs.setString('umrah_trans_lang_v1', _translationLang.code);
      await prefs.setBool('umrah_show_translit_v1', _showTransliteration);
    } catch (_) {}
    await _syncNativeLanguage();
  }

  Future<void> setTranslationLang(TranslationLang lang) async {
    if (_translationLang == lang) return;
    final from = lang.appLang;
    if (from != null && Translations.uses(from)) await Translations.load(from);
    _translationLang = lang;
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('umrah_trans_lang_v1', lang.code);
    } catch (_) {}
  }

  Future<void> setShowTransliteration(bool show) async {
    if (_showTransliteration == show) return;
    _showTransliteration = show;
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('umrah_show_translit_v1', show);
    } catch (_) {}
  }

  Future<void> setTheme(AppThemeId id) async {
    _followSystemTheme = false;
    if (_themeId == id) {
      notifyListeners();
      return;
    }
    _themeId = id;
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('umrah_follow_system_theme', false);
      await prefs.setString('umrah_app_theme', id.storageKey);
    } catch (_) {}
  }

  Future<void> toggleSakinaNightMode() async {
    final isCurrentlyDark = _themeId == AppThemeId.darkGold ||
        _themeId == AppThemeId.islamicGreen;
    await setTheme(
      isCurrentlyDark ? AppThemeId.warmParchment : AppThemeId.darkGold,
    );
  }

  Future<void> setFollowSystemTheme(bool follow) async {
    _followSystemTheme = follow;
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('umrah_follow_system_theme', follow);
    } catch (_) {}
  }

  Future<void> cyclePlaybackSpeed() async {
    const speeds = [0.75, 1.0, 1.25];
    final idx = speeds.indexWhere((s) => (s - _playbackSpeed).abs() < 0.05);
    _playbackSpeed = speeds[(idx + 1) % speeds.length];
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('umrah_playback_speed', _playbackSpeed);
    } catch (_) {}
  }

  void toggleLoopCurrent() {
    _loopCurrent = !_loopCurrent;
    HapticFeedback.selectionClick();
    _statusMessage = _loopCurrent ? l10n.loopOn : l10n.loopOff;
    notifyListeners();
  }

  void jumpToIndex(int index) {
    final list = activeList;
    if (list.isEmpty) return;
    stopAllPlayback(silentStatus: true);
    _currentIndex = index.clamp(0, list.length - 1);
    _tasbihCount = 0;
    HapticFeedback.selectionClick();
    unawaited(_saveLastPosition());
    notifyListeners();
  }

  void openSectionAndCard(
    DuaSection section,
    int index, {
    bool autoPlay = false,
  }) {
    stopAllPlayback(silentStatus: true);
    _isFavoritesMode = false;
    _searchQuery = '';
    _currentSection = section;
    _currentSubFilter = 'all';
    final list = activeList;
    _currentIndex = list.isEmpty ? 0 : index.clamp(0, list.length - 1);
    _tasbihCount = 0;
    unawaited(_saveLastPosition());
    notifyListeners();
    if (autoPlay) {
      unawaited(playCurrent(forceAudio: true));
    }
  }

  Future<void> setGuideMode(String mode) async {
    if (_guideMode == mode) return;
    _guideMode = mode;
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('umrah_guide_mode_v1', mode);
    } catch (_) {}
  }

  Future<void> setHajjType(HajjType type) async {
    if (_hajjType == type) return;
    _hajjType = type;
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('hajj_type_v1', type.name);
    } catch (_) {}
  }

  // Guided Hajj Checklist
  Future<void> toggleHajjStep(String stepId) async {
    if (_completedHajjSteps.contains(stepId)) {
      _completedHajjSteps.remove(stepId);
    } else {
      _completedHajjSteps.add(stepId);
    }
    HapticFeedback.lightImpact();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'hajj_completed_steps_v1',
        _completedHajjSteps.toList(),
      );
    } catch (_) {}
  }

  Future<void> resetHajjSteps() async {
    _completedHajjSteps.clear();
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('hajj_completed_steps_v1');
    } catch (_) {}
  }

  // Guided Umrah Checklist
  Future<void> toggleUmrahStep(String stepId) async {
    if (_completedUmrahSteps.contains(stepId)) {
      _completedUmrahSteps.remove(stepId);
    } else {
      _completedUmrahSteps.add(stepId);
    }
    HapticFeedback.lightImpact();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'umrah_completed_steps_v1',
        _completedUmrahSteps.toList(),
      );
    } catch (_) {}
  }

  Future<void> resetUmrahSteps() async {
    _completedUmrahSteps.clear();
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('umrah_completed_steps_v1');
    } catch (_) {}
  }

  // Wasiyya Personal Dua List
  Future<void> _saveWasiyya() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_wasiyyaItems.map((e) => e.toJson()).toList());
      await prefs.setString('umrah_wasiyya_v1', encoded);
    } catch (_) {}
  }

  Future<void> addWasiyya({
    required String personName,
    required String requestText,
  }) async {
    final item = WasiyyaItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      personName: personName,
      requestText: requestText,
      createdAtIso: DateTime.now().toIso8601String(),
    );
    _wasiyyaItems.insert(0, item);
    HapticFeedback.lightImpact();
    notifyListeners();
    await _saveWasiyya();
  }

  Future<void> toggleWasiyya(String id) async {
    final idx = _wasiyyaItems.indexWhere((i) => i.id == id);
    if (idx < 0) return;
    final next = !_wasiyyaItems[idx].isPrayed;
    _wasiyyaItems[idx] = _wasiyyaItems[idx].copyWith(isPrayed: next);
    if (next) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    notifyListeners();
    await _saveWasiyya();
  }

  Future<void> deleteWasiyya(String id) async {
    _wasiyyaItems.removeWhere((i) => i.id == id);
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveWasiyya();
  }

  Future<void> resetAllWasiyyaStatus() async {
    _wasiyyaItems =
        _wasiyyaItems.map((i) => i.copyWith(isPrayed: false)).toList();
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveWasiyya();
  }

  void setHaramWakelock(bool enable) {
    _haramWakelockActive = enable;
    unawaited(_setWakelock(enable || _isPlaying));
  }

  // Offline Prayer Times & Qibla Controls
  Future<void> _savePrayerPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('umrah_prayer_city_id', _prayerCityId);
      await prefs.setDouble('umrah_prayer_lat', _prayerLat);
      await prefs.setDouble('umrah_prayer_lng', _prayerLng);
      await prefs.setString('umrah_prayer_label_ar', _prayerLabelAr);
      await prefs.setString('umrah_prayer_label_en', _prayerLabelEn);
      await prefs.setDouble(
        'umrah_prayer_utc_offset',
        _prayerUtcOffsetHours ?? -999.0,
      );
      await prefs.setString('umrah_prayer_method', _prayerMethod.key);
      await prefs.setString('umrah_asr_madhab', _asrMadhab.key);
      await prefs.setString(
        MosqueTimes.prefsKey,
        MosqueTimes.encode(_mosqueTimes),
      );
      await prefs.setBool('umrah_prayer_manual_city', _hasManualCitySelection);
    } catch (_) {}
    unawaited(
      _updatePrayerWidget(),
    );
  }

  Future<void> selectCityPreset(CityPreset city) async {
    _prayerCityId = city.id;
    _prayerLat = city.lat;
    _prayerLng = city.lng;
    _prayerLabelAr = city.label(AppLang.ar);
    _prayerLabelEn = city.label(AppLang.en);
    _prayerUtcOffsetHours = city.utcOffsetHours;
    _prayerMethod = city.defaultMethod;
    _hasManualCitySelection = true;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _savePrayerPrefs();
  }

  /// Automatically detects GPS location & local timezone when the Qibla/Prayer tab
  /// opens, unless the user explicitly selected a manual city preset.
  Future<void> autoDetectLocationIfNeeded() async {
    if (_hasAttemptedAutoGps || _isLocating) return;
    if (_hasManualCitySelection && _prayerCityId != 'gps') return;
    _hasAttemptedAutoGps = true;
    await useGpsLocation();
  }

  Future<LocationResultStatus> useGpsLocation() async {
    if (_isLocating) return LocationResultStatus.failed;
    _isLocating = true;
    notifyListeners();
    try {
      final res = await OfflineLocationService.fetchCurrentLocation();
      if (res.status == LocationResultStatus.success &&
          res.lat != null &&
          res.lng != null) {
        _prayerCityId = 'gps';
        _prayerLat = res.lat!;
        _prayerLng = res.lng!;
        _prayerLabelAr = res.labelAr ?? 'موقعك الحالي (GPS)';
        _prayerLabelEn = res.labelEn ?? 'Current Location (GPS)';
        _prayerUtcOffsetHours = null; // use device local timezone automatically
        _hasManualCitySelection = false;
        if (res.recommendedMethod != null) {
          _prayerMethod = res.recommendedMethod!;
        }
        HapticFeedback.mediumImpact();
        await _savePrayerPrefs();
      }
      return res.status;
    } finally {
      _isLocating = false;
      notifyListeners();
    }
  }

  Future<void> setPrayerMethod(PrayerMethod method) async {
    if (_prayerMethod == method) return;
    _prayerMethod = method;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _savePrayerPrefs();
  }

  Future<void> setAsrMadhab(AsrMadhab madhab) async {
    if (_asrMadhab == madhab) return;
    _asrMadhab = madhab;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _savePrayerPrefs();
  }

  /// Moves one of the five prayers (0 Fajr … 4 Isha) to match a local mosque.
  Future<void> setPrayerAdjustment(int prayer, int minutes) async {
    final value = minutes.clamp(
      -PrayerCalculator.maxAdjustment,
      PrayerCalculator.maxAdjustment,
    );
    if (prayerAdjustments[prayer] == value) return;
    await _setAdjustments([...prayerAdjustments]..[prayer] = value);
  }

  Future<void> resetPrayerAdjustments() => _setAdjustments(MosqueTimes.none);

  Future<void> _setAdjustments(List<int> minutes) async {
    _mosqueTimes =
        MosqueTimes.put(_mosqueTimes, _prayerLat, _prayerLng, minutes);
    HapticFeedback.selectionClick();
    notifyListeners();
    await _savePrayerPrefs();
  }

  /// Short place name for the prayer widget, in the app's language.
  int _hijriAdjustment = 0;
  bool _showImsak = false;

  /// Days added to the calculated Hijri date to match the country's own.
  int get hijriAdjustment => _hijriAdjustment;

  /// Whether the Ramadan timetable adds imsak, 10 minutes before Fajr.
  bool get showImsak => _showImsak;

  /// The Ramadan the city is in, or the next one.
  RamadanMonth get ramadan => RamadanMonth.around(
        selectedCityNow,
        hijriAdjustment: _hijriAdjustment,
      );

  Future<void> setHijriAdjustment(int days) async {
    _hijriAdjustment = days.clamp(
      -PrayerCalculator.maxHijriAdjustment,
      PrayerCalculator.maxHijriAdjustment,
    );
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('rafik_hijri_adjust_v1', _hijriAdjustment);
    } catch (_) {}
    // Isha moves with Ramadan (Umm al-Qura), so the alarms do too.
    await _updatePrayerWidget();
    await _syncAzanReminders();
    await _scheduleFasting();
  }

  Future<void> _scheduleFasting() =>
      fastingReminders.schedule(hijriAdjustment: _hijriAdjustment);

  Future<void> setShowImsak(bool show) async {
    _showImsak = show;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('rafik_show_imsak_v1', show);
    } catch (_) {}
  }

  String get prayerWidgetCity {
    for (final city in kCityPresets) {
      if (city.id == _prayerCityId) {
        return city.name(_lang);
      }
    }
    return prayerLocationLabel;
  }

  Future<bool> _updatePrayerWidget() =>
      AndroidWidgetReminderService.updatePrayerWidget(
        lat: _prayerLat,
        lng: _prayerLng,
        utcOffset: effectiveUtcOffsetHours,
        useDeviceTz: _prayerUtcOffsetHours == null,
        cityLabel: prayerWidgetCity,
        methodKey: _prayerMethod.key,
        madhabKey: _asrMadhab.key,
        adjustments: prayerAdjustments,
        hijriAdjustment: _hijriAdjustment,
      );

  Future<void> _syncNativeLanguage() async {
    await AndroidWidgetReminderService.setLanguage(_lang.code);
    await _updatePrayerWidget();
    await syncKhatmaReminder();
  }

  // Offline Android Reminders & Home-Screen Widget Sync
  Future<void> _saveAndScheduleReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('umrah_rem_morning_on', _morningReminderEnabled);
      await prefs.setInt('umrah_rem_morning_h', _morningReminderHour);
      await prefs.setInt('umrah_rem_morning_m', _morningReminderMinute);
      await prefs.setBool('umrah_rem_evening_on', _eveningReminderEnabled);
      await prefs.setInt('umrah_rem_evening_h', _eveningReminderHour);
      await prefs.setInt('umrah_rem_evening_m', _eveningReminderMinute);
      await prefs.setBool('umrah_rem_friday_on', _fridayReminderEnabled);
    } catch (_) {}
    await _scheduleReminders();
  }

  Future<void> _scheduleReminders() =>
      AndroidWidgetReminderService.scheduleReminders(
        morningEnabled: _morningReminderEnabled,
        morningHour: _morningReminderHour,
        morningMinute: _morningReminderMinute,
        eveningEnabled: _eveningReminderEnabled,
        eveningHour: _eveningReminderHour,
        eveningMinute: _eveningReminderMinute,
        fridayEnabled: _fridayReminderEnabled,
      );

  Future<void> setMorningReminder({bool? enabled, int? hour, int? minute}) async {
    if (enabled != null) _morningReminderEnabled = enabled;
    if (hour != null) _morningReminderHour = hour;
    if (minute != null) _morningReminderMinute = minute;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveAndScheduleReminders();
  }

  Future<void> setEveningReminder({bool? enabled, int? hour, int? minute}) async {
    if (enabled != null) _eveningReminderEnabled = enabled;
    if (hour != null) _eveningReminderHour = hour;
    if (minute != null) _eveningReminderMinute = minute;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveAndScheduleReminders();
  }

  Future<void> setFridayReminder(bool enabled) async {
    _fridayReminderEnabled = enabled;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveAndScheduleReminders();
  }

  Future<bool> sendTestReminder() async {
    HapticFeedback.lightImpact();
    return AndroidWidgetReminderService.sendTestNotification();
  }

  Future<void> _saveAzanPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('rafik_azan_enabled_v1', _azanEnabled);
      await prefs.setStringList(
        'rafik_azan_prayers_v1',
        _azanPrayers.map((b) => b ? '1' : '0').toList(),
      );
      await prefs.setInt('rafik_pre_prayer_min_v1', _prePrayerMinutes);
      await prefs.setString('rafik_muadhin_v1', _muadhin.id);
    } catch (_) {}
  }

  Future<void> _syncAzanReminders() =>
      AndroidWidgetReminderService.scheduleAzanReminders(
        enabled: _azanEnabled,
        prayers: _azanPrayers,
        preMinutes: _prePrayerMinutes,
        muadhinId: _muadhin.id,
      );

  Future<void> setAzanEnabled(bool enabled) async {
    _azanEnabled = enabled;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveAzanPrefs();
    await _syncAzanReminders();
  }

  Future<void> setAzanPrayerEnabled(int index, bool enabled) async {
    if (index < 0 || index >= 5) return;
    _azanPrayers[index] = enabled;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveAzanPrefs();
    await _syncAzanReminders();
  }

  Future<void> setPrePrayerMinutes(int minutes) async {
    _prePrayerMinutes = minutes.clamp(0, 60);
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveAzanPrefs();
    await _syncAzanReminders();
  }

  Future<void> setMuadhin(MuadhinVoice voice) async {
    if (_muadhin == voice) return;
    _muadhin = voice;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveAzanPrefs();
    await _syncAzanReminders();
  }

  Future<void> toggleAzanPreview(MuadhinVoice voice) async {
    if (_previewingMuadhin == voice) {
      stopAllPlayback(silentStatus: true);
      return;
    }
    _stopMediaOnly();
    unawaited(AndroidWidgetReminderService.stopWidgetAutoplay());
    unawaited(AndroidWidgetReminderService.stopAzan());
    final sessionId = _playbackSessionId;
    _previewingMuadhin = voice;
    _isPlaying = true;
    notifyListeners();
    await _audioService.playAsset(
      assetPath: voice.assetPath,
      isCancelled: () => sessionId != _playbackSessionId,
    );
    if (sessionId != _playbackSessionId) return;
    _previewingMuadhin = null;
    _isPlaying = false;
    notifyListeners();
  }

  /// Plays the azan as it will sound. On Android this ends when the azan does;
  /// on iPhone the alert is only set, and comes a few seconds later.
  Future<bool> testAzan() async {
    HapticFeedback.mediumImpact();
    stopAllPlayback(silentStatus: true);
    if (AndroidWidgetReminderService.isIPhone) {
      return AndroidWidgetReminderService.testAzan(_muadhin.id);
    }
    _testingAzan = true;
    notifyListeners();
    final ok = await AndroidWidgetReminderService.testAzan(_muadhin.id);
    if (_disposed) return ok;
    _testingAzan = false;
    notifyListeners();
    return ok;
  }

  Future<bool> stopNativeAzan() => AndroidWidgetReminderService.stopAzan();

  void _onQuranProgressChanged() {
    unawaited(syncKhatmaReminder());
  }

  Future<void> setKhatmaReminder({
    bool? enabled,
    int? hour,
    int? minute,
  }) async {
    if (enabled != null) _khatmaReminderEnabled = enabled;
    if (hour != null) _khatmaReminderHour = hour.clamp(0, 23);
    if (minute != null) _khatmaReminderMinute = minute.clamp(0, 59);
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('rafik_khatma_rem_on_v1', _khatmaReminderEnabled);
      await prefs.setInt('rafik_khatma_rem_h_v1', _khatmaReminderHour);
      await prefs.setInt('rafik_khatma_rem_m_v1', _khatmaReminderMinute);
    } catch (_) {}
    await syncKhatmaReminder();
  }

  Future<void> syncKhatmaReminder({Quran? quran}) async {
    if (quranProgress.khatma == null) {
      await AndroidWidgetReminderService.scheduleKhatmaReminder(
        active: false,
        enabled: false,
        hour: _khatmaReminderHour,
        minute: _khatmaReminderMinute,
        dayNumber: 1,
        totalDays: 30,
        targetPlace: '',
        remainingJuzText: '',
        todayDone: false,
      );
      return;
    }
    try {
      final q = quran ?? await Quran.load();
      final snap = KhatmaReminderSnapshot.compute(
        quran: q,
        progress: quranProgress,
        lang: _lang,
      );
      await AndroidWidgetReminderService.scheduleKhatmaReminder(
        active: snap.active,
        enabled: _khatmaReminderEnabled,
        hour: _khatmaReminderHour,
        minute: _khatmaReminderMinute,
        dayNumber: snap.dayNumber,
        totalDays: snap.totalDays,
        targetPlace: snap.targetPlace,
        remainingJuzText: snap.remainingJuzText,
        todayDone: snap.todayDone,
      );
    } catch (_) {}
  }

  Future<bool> pinCurrentDuaToHomeWidget() async {
    HapticFeedback.mediumImpact();
    final a = await AndroidWidgetReminderService.updateHomeWidget();
    final b = await _updatePrayerWidget();
    return a || b;
  }

  Future<void> setFontSize(double size) async {
    final clamped = size.clamp(18.0, 34.0);
    if ((clamped - _duaFontSize).abs() < 0.1) return;
    _duaFontSize = clamped;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('umrah_font_size', _duaFontSize);
    } catch (_) {}
    await AndroidWidgetReminderService.setWidgetFontSize(_duaFontSize);
  }

  void adjustFontSize(double delta) {
    HapticFeedback.selectionClick();
    unawaited(setFontSize(_duaFontSize + delta));
  }

  // Ritual 7-Lap & Jamarat Pebble Tracker
  Future<void> setLapMode(String mode) async {
    _lapMode = mode;
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('umrah_lap_mode', mode);
    } catch (_) {}
  }

  Future<void> setJamaratPillar(String pillar) async {
    _jamaratPillar = pillar;
    HapticFeedback.selectionClick();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('hajj_jamarat_pillar', pillar);
    } catch (_) {}
  }

  Future<void> _saveLapPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('umrah_lap_tawaf', _tawafLaps);
      await prefs.setInt('umrah_lap_sai', _saiLaps);
      await prefs.setInt('hajj_jamarat_sughra', _jamaratSughra);
      await prefs.setInt('hajj_jamarat_wusta', _jamaratWusta);
      await prefs.setInt('hajj_jamarat_aqabah', _jamaratAqabah);
    } catch (_) {}
  }

  Future<void> incrementLap() async {
    int? updated;
    if (_lapMode == 'tawaf' && _tawafLaps < 7) {
      _tawafLaps++;
      updated = _tawafLaps;
    } else if (_lapMode == 'sai' && _saiLaps < 7) {
      _saiLaps++;
      updated = _saiLaps;
    } else if (_lapMode == 'jamarat') {
      if (_jamaratPillar == 'sughra' && _jamaratSughra < 7) {
        _jamaratSughra++;
        updated = _jamaratSughra;
      } else if (_jamaratPillar == 'wusta' && _jamaratWusta < 7) {
        _jamaratWusta++;
        updated = _jamaratWusta;
      } else if (_jamaratPillar == 'aqabah' && _jamaratAqabah < 7) {
        _jamaratAqabah++;
        updated = _jamaratAqabah;
      }
    }
    if (updated != null) {
      _lastLapTime = DateTime.now();
      if (updated == 7) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
      notifyListeners();
      await _saveLapPrefs();
    }
  }

  Future<void> decrementLap() async {
    if (_lapMode == 'tawaf' && _tawafLaps > 0) {
      _tawafLaps--;
    } else if (_lapMode == 'sai' && _saiLaps > 0) {
      _saiLaps--;
    } else if (_lapMode == 'jamarat') {
      if (_jamaratPillar == 'sughra' && _jamaratSughra > 0) {
        _jamaratSughra--;
      } else if (_jamaratPillar == 'wusta' && _jamaratWusta > 0) {
        _jamaratWusta--;
      } else if (_jamaratPillar == 'aqabah' && _jamaratAqabah > 0) {
        _jamaratAqabah--;
      }
    }
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveLapPrefs();
  }

  Future<void> resetLap() async {
    if (_lapMode == 'tawaf') {
      _tawafLaps = 0;
    } else if (_lapMode == 'sai') {
      _saiLaps = 0;
    } else if (_lapMode == 'jamarat') {
      if (_jamaratPillar == 'sughra') {
        _jamaratSughra = 0;
      } else if (_jamaratPillar == 'wusta') {
        _jamaratWusta = 0;
      } else {
        _jamaratAqabah = 0;
      }
    }
    _lastLapTime = null;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveLapPrefs();
  }

  Future<void> resetAllJamarat() async {
    _jamaratSughra = 0;
    _jamaratWusta = 0;
    _jamaratAqabah = 0;
    _lastLapTime = null;
    HapticFeedback.selectionClick();
    notifyListeners();
    await _saveLapPrefs();
  }

  void incrementTasbih() {
    final card = currentCard;
    if (card == null || card.repeat <= 1) return;
    if (_tasbihCount < card.repeat) {
      _tasbihCount++;
      if (_tasbihCount >= card.repeat) {
        HapticFeedback.heavyImpact();
      } else {
        HapticFeedback.lightImpact();
      }
      notifyListeners();
    }
  }

  // Navigation & Playback
  void _preloadNextCardAudio() {
    final list = activeList;
    if (_currentIndex + 1 >= list.length) return;
    final next = list[_currentIndex + 1];
    if (next.isEmptyPlaceholder) return;
    if (next.hasQuranAudio && next.surahNum != null && next.startAyah != null) {
      _audioService.preloadAyah(next.surahNum!, next.startAyah!);
    } else if (next.hasDuaAudio) {
      _audioService.preloadDua(next.audioId!);
    }
  }

  void nextCard({bool autoPlay = true}) {
    final list = activeList;
    if (list.isEmpty) return;
    _isAutoAdvance = autoPlay;
    if (_currentIndex < list.length - 1) {
      _currentIndex++;
      _tasbihCount = 0;
      HapticFeedback.selectionClick();
      unawaited(_saveLastPosition());
      _preloadNextCardAudio();
      notifyListeners();
      if (autoPlay) {
        unawaited(playCurrent());
      } else {
        _stopMediaOnly();
      }
    } else {
      _isAutoAdvance = false;
      _stopMediaOnly();
      _sectionDone();
      HapticFeedback.mediumImpact();
      notifyListeners();
    }
  }

  void prevCard({bool autoPlay = false}) {
    _stopMediaOnly();
    if (_currentIndex > 0) {
      _currentIndex--;
      _tasbihCount = 0;
      HapticFeedback.selectionClick();
      unawaited(_saveLastPosition());
      notifyListeners();
      if (autoPlay) {
        unawaited(playCurrent());
      }
    }
  }

  void toggleMute() {
    final wasAuto = _isAutoAdvance;
    _isMuted = !_isMuted;
    _stopMediaOnly();
    HapticFeedback.selectionClick();
    if (_isMuted) {
      _statusMessage = strings.mutedStatus;
      notifyListeners();
      if (wasAuto) {
        _isAutoAdvance = true;
        unawaited(playCurrent());
      }
    } else {
      _statusMessage = strings.unmutedStatus;
      notifyListeners();
      if (wasAuto) _isAutoAdvance = true;
      unawaited(playCurrent());
    }
  }

  void _clearTimers() {
    _autoTimer?.cancel();
    _autoTimer = null;
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  void _stopMediaOnly() {
    _playbackSessionId++;
    _clearTimers();
    _isPlaying = false;
    _currentRep = 0;
    _totalReps = 1;
    _quranAyah = null;
    _previewingMuadhin = null;
    _audioService.stopSync();
  }

  /// Seamlessly continues playback from the Adhkar Home-Screen Widget
  /// at the exact Morning/Evening card and repetition where the widget left off.
  void applyWidgetHandoff(WidgetHandoff handoff) {
    if (!_isLoaded) return;
    stopAllPlayback(silentStatus: true);
    _isFavoritesMode = false;
    _searchQuery = '';
    _currentSection = DuaSection.adhkar;
    _currentSubFilter = 'all';
    _adhkarHeld = false;
    _adhkarOverride = switch (handoff.mode) {
      'afterPrayer' => AdhkarTimeMode.afterPrayer,
      'evening' => AdhkarTimeMode.evening,
      _ => AdhkarTimeMode.morning,
    };
    final list = activeList;
    _currentIndex = list.isEmpty ? 0 : handoff.index.clamp(0, list.length - 1);
    final card = currentCard;
    final startRep =
        card != null ? handoff.currentRep.clamp(1, card.repeat.clamp(1, 1000)) : 1;
    _tasbihCount = (startRep - 1).clamp(0, card?.repeat ?? 1);
    onNavigateToDuasTab?.call();
    unawaited(_saveLastPosition());
    notifyListeners();

    if (handoff.wasPlaying && card != null && !card.isEmptyPlaceholder) {
      _isAutoAdvance = true;
      unawaited(
        _playCard(
          card,
          forceAudio: true,
          allowAutoAdvance: true,
          startRep: startRep,
        ),
      );
    }
  }

  void stopAllPlayback({bool silentStatus = false}) {
    _isAutoAdvance = false;
    _stopMediaOnly();
    unawaited(_setWakelock(_haramWakelockActive));
    if (!silentStatus) {
      _statusMessage = strings.stoppedStatus;
    }
    notifyListeners();
  }

  Future<void> _setWakelock(bool enable) async {
    try {
      if (enable) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {}
  }

  int _estimateReadingMs(DuaCard card) {
    final cleanLen = stripArabicDiacritics(card.speech.isNotEmpty ? card.speech : card.dua).length;
    if (card.repeat >= 10 && cleanLen <= 40) {
      return (cleanLen * 75).clamp(1500, 5000);
    }
    return (cleanLen * 95).clamp(3500, 26000);
  }

  Future<void> playSpecificCard(DuaCard card) async {
    await _playCard(card, forceAudio: true, allowAutoAdvance: false);
  }

  /// Changes with every sound that starts or stops, so that a screen can tell
  /// whether the one it started is still the one playing.
  int get playbackSession => _playbackSessionId;

  // Quran reader: recitation ayah by ayah in the chosen reciter's voice.
  AyahRef? _quranAyah;
  AyahRef? get quranPlayingAyah => _quranAyah;

  /// Returns false when an ayah could not be played: not on this phone, and no
  /// internet to fetch it.
  Future<bool> playQuranFrom(int sura, int fromAya, int toAya) async {
    _stopMediaOnly();
    unawaited(AndroidWidgetReminderService.stopWidgetAutoplay());
    final session = _playbackSessionId;
    final reciter = recitations.reciter;
    var complete = true;
    _isPlaying = true;
    unawaited(_setWakelock(true));
    for (var aya = fromAya; aya <= toAya; aya++) {
      if (session != _playbackSessionId) return true;
      _quranAyah = AyahRef(sura, aya);
      notifyListeners();
      if (aya < toAya) _audioService.preloadAyah(sura, aya + 1, reciter);
      final played = await _audioService.playAyah(
        surah: sura,
        ayah: aya,
        reciter: reciter,
        playbackSpeed: _playbackSpeed,
        isCancelled: () => session != _playbackSessionId,
      );
      if (!played) {
        complete = false;
        break;
      }
    }
    if (session != _playbackSessionId) return true;
    _isPlaying = false;
    _quranAyah = null;
    unawaited(_setWakelock(_haramWakelockActive));
    notifyListeners();
    return complete;
  }

  Future<void> playCurrent({bool forceAudio = false}) async {
    final card = currentCard;
    if (card == null || card.isEmptyPlaceholder) return;
    await _playCard(card, forceAudio: forceAudio, allowAutoAdvance: true);
  }

  Future<void> _playCard(
    DuaCard card, {
    required bool forceAudio,
    required bool allowAutoAdvance,
    int startRep = 1,
  }) async {
    _stopMediaOnly();
    // Ensure native Android widget autoplay is stopped so audio never overlaps
    unawaited(AndroidWidgetReminderService.stopWidgetAutoplay());
    final sessionId = _playbackSessionId;
    final totalReps = card.repeat > 1 ? card.repeat : 1;
    final initialRep = startRep.clamp(1, totalReps);
    _tasbihCount = (initialRep - 1).clamp(0, totalReps);
    _currentRep = initialRep;
    _totalReps = totalReps;
    _isPlaying = true;
    unawaited(_setWakelock(true));
    notifyListeners();

    if (_isMuted && !forceAudio) {
      if (_isAutoAdvance && allowAutoAdvance) {
        _runSilentRepeatCycle(card, sessionId, initialRep, totalReps);
      } else {
        _isPlaying = false;
        _currentRep = 0;
        notifyListeners();
      }
      return;
    }

    if (card.hasQuranAudio) {
      final start = card.startAyah!;
      final end = card.endAyah ?? start;
      for (var rep = initialRep; rep <= totalReps; rep++) {
        if (sessionId != _playbackSessionId) return;
        _currentRep = rep;
        for (var ayah = start; ayah <= end; ayah++) {
          if (sessionId != _playbackSessionId) return;
          final repLabel = totalReps > 1 ? ' ($rep / $totalReps)' : '';
          _statusMessage = '${strings.playingQuran}$repLabel';
          notifyListeners();

          final ok = await _audioService.playAyah(
            surah: card.surahNum!,
            ayah: ayah,
            playbackSpeed: _playbackSpeed,
            isCancelled: () => sessionId != _playbackSessionId,
          );
          if (sessionId != _playbackSessionId) return;
          if (!ok) {
            await _audioService.speakArabic(
              text: card.speech,
              isCancelled: () => sessionId != _playbackSessionId,
            );
            break;
          }
        }
        if (sessionId != _playbackSessionId) return;
        _tasbihCount = rep;
        notifyListeners();
        if (rep < totalReps) {
          await Future<void>.delayed(const Duration(milliseconds: 350));
          if (sessionId != _playbackSessionId) return;
        }
      }
    } else {
      for (var rep = initialRep; rep <= totalReps; rep++) {
        if (sessionId != _playbackSessionId) return;
        _currentRep = rep;
        final repLabel = totalReps > 1 ? ' ($rep / $totalReps)' : '';
        _statusMessage = '${strings.playingDua}$repLabel';
        notifyListeners();

        final startedAt = DateTime.now();
        var ok = false;

        // 1. Primary: Stream/cached neural Arabic MP3 for this Dua
        if (card.hasDuaAudio) {
          ok = await _audioService.playDuaAudio(
            audioId: card.audioId!,
            playbackSpeed: _playbackSpeed,
            isCancelled: () => sessionId != _playbackSessionId,
          );
          if (sessionId != _playbackSessionId) return;
        }

        // 2. Fallback: Native device TTS (offline fallback if MP3 not cached yet)
        if (!ok) {
          ok = await _audioService.speakArabic(
            text: card.speech,
            isCancelled: () => sessionId != _playbackSessionId,
          );
          if (sessionId != _playbackSessionId) return;
        }

        // 3. Minimum-reading-duration guard so cards never skip rapidly
        final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
        if (!ok) {
          final remainingMs =
              (_estimateReadingMs(card) - elapsedMs).clamp(0, 26000);
          if (remainingMs > 0) {
            await Future<void>.delayed(Duration(milliseconds: remainingMs));
            if (sessionId != _playbackSessionId) return;
          }
        }
        _tasbihCount = rep;
        notifyListeners();
        if (rep < totalReps) {
          await Future<void>.delayed(const Duration(milliseconds: 350));
          if (sessionId != _playbackSessionId) return;
        }
      }
    }

    if (sessionId != _playbackSessionId) return;
    if (_loopCurrent && allowAutoAdvance) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (sessionId == _playbackSessionId && _loopCurrent) {
        unawaited(_playCard(card, forceAudio: forceAudio, allowAutoAdvance: true));
      }
      return;
    }

    if (_isAutoAdvance && allowAutoAdvance) {
      _scheduleAutoNext(1200, sessionId);
    } else {
      _isPlaying = false;
      _currentRep = 0;
      _statusMessage = strings.doneCard;
      if (!_haramWakelockActive) {
        unawaited(_setWakelock(_haramWakelockActive));
      }
      notifyListeners();
    }
  }

  void _runSilentRepeatCycle(
    DuaCard card,
    int sessionId,
    int repNum,
    int totalReps,
  ) {
    if (sessionId != _playbackSessionId || !_isAutoAdvance) return;
    final singleMs = _estimateReadingMs(card);
    if (totalReps <= 1) {
      _scheduleAutoNext(singleMs, sessionId);
      return;
    }

    var remainingSec = (singleMs / 1000).ceil().clamp(1, 60);
    void updateMsg() {
      _statusMessage = l10n.silentReadingRepeatS(repNum, totalReps, remainingSec);
      notifyListeners();
    }

    updateMsg();
    _clearTimers();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (sessionId != _playbackSessionId || !_isAutoAdvance) {
        timer.cancel();
        return;
      }
      remainingSec--;
      if (remainingSec > 0) {
        updateMsg();
      } else {
        timer.cancel();
      }
    });

    _autoTimer = Timer(Duration(milliseconds: singleMs), () {
      _clearTimers();
      if (sessionId != _playbackSessionId || !_isAutoAdvance) return;
      _tasbihCount = repNum;
      notifyListeners();
      if (repNum < totalReps) {
        _runSilentRepeatCycle(card, sessionId, repNum + 1, totalReps);
      } else {
        _scheduleAutoNext(1200, sessionId);
      }
    });
  }

  void _scheduleAutoNext(int delayMs, int sessionId) {
    if (sessionId != _playbackSessionId || !_isAutoAdvance) return;
    _clearTimers();
    final list = activeList;
    if (_currentIndex >= list.length - 1) {
      _isAutoAdvance = false;
      _isPlaying = false;
      _sectionDone();
      unawaited(_setWakelock(_haramWakelockActive));
      notifyListeners();
      return;
    }

    var remainingSec = (delayMs / 1000).ceil().clamp(1, 60);
    void updateMsg() {
      _statusMessage = _isMuted
          ? (l10n.silentAutoAdvanceNextIn(remainingSec))
          : (l10n.finishedMovingToNextCard(remainingSec));
      notifyListeners();
    }

    updateMsg();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (sessionId != _playbackSessionId || !_isAutoAdvance) {
        timer.cancel();
        return;
      }
      remainingSec--;
      if (remainingSec > 0) {
        updateMsg();
      } else {
        timer.cancel();
      }
    });

    _autoTimer = Timer(Duration(milliseconds: delayMs), () {
      _clearTimers();
      if (sessionId != _playbackSessionId || !_isAutoAdvance) return;
      if (_currentIndex < activeList.length - 1) {
        _currentIndex++;
        _tasbihCount = 0;
        unawaited(_saveLastPosition());
        notifyListeners();
        unawaited(playCurrent());
      } else {
        _isAutoAdvance = false;
        _isPlaying = false;
        notifyListeners();
      }
    });
  }

  // Offline Audio Downloader (Quran recitations + Neural Arabic Dua MP3s)
  List<AudioItem> _collectAllQuranAudioItems() {
    final seen = <String>{};
    final items = <AudioItem>[];
    for (final list in _sections.values) {
      for (final c in list) {
        if (c.hasQuranAudio) {
          final end = c.endAyah ?? c.startAyah!;
          for (var a = c.startAyah!; a <= end; a++) {
            final key = '${c.surahNum}_$a';
            if (seen.add(key)) {
              items.add(AudioItem(
                key: key,
                url: Reciter.alafasy.url(c.surahNum!, a),
              ));
            }
          }
        } else {
          for (final aid in [c.audioId, c.audioIdMorning, c.audioIdEvening]) {
            if (aid != null && aid.isNotEmpty) {
              final key = 'dua_$aid';
              if (seen.add(key)) {
                items.add(AudioItem(
                  key: key,
                  url: DuaAudioService.duaAudioUrl(aid),
                ));
              }
            }
          }
        }
      }
    }
    return items;
  }

  Future<void> _checkExistingOfflineCache() async {
    // Count only the duas' own files: saved surahs share the same folder.
    var count = 0;
    for (final item in _collectAllQuranAudioItems()) {
      if (_disposed) return;
      if (await _audioService.isCached(item.key)) count++;
    }
    if (_disposed) return;
    _cachedAudioCount = count;
    if (_totalAudioCount > 0 && count >= (_totalAudioCount * 0.9).floor()) {
      _isAudioCached = true;
    }
    notifyListeners();
  }

  Future<void> downloadAllQuranAudio() async {
    if (_isDownloadingAudio) return;
    final items = _collectAllQuranAudioItems();
    if (items.isEmpty) return;

    _isDownloadingAudio = true;
    _downloadProgress = 0.0;
    _totalAudioCount = items.length;
    _statusMessage = l10n.cachingQuranRecitationsOffline0(items.length);
    notifyListeners();

    await _audioService.downloadBatch(
      items,
      onProgress: (completed, total) {
        _cachedAudioCount = completed;
        _downloadProgress = total > 0 ? completed / total : 1.0;
        final pct = (_downloadProgress * 100).round();
        _statusMessage = l10n.savingOfflineAudio(completed, total, pct);
        notifyListeners();
      },
    );

    _isDownloadingAudio = false;
    _isAudioCached = true;
    _downloadProgress = 1.0;
    _statusMessage = l10n.allQuranRecitationsCachedReady;
    HapticFeedback.heavyImpact();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    quranProgress.removeListener(_onQuranProgressChanged);
    AndroidWidgetReminderService.setWidgetHandoffListener(null);
    AndroidWidgetReminderService.setOpenTabListener(null);
    _clockTimer?.cancel();
    _clearTimers();
    unawaited(_setWakelock(false));
    unawaited(_audioService.dispose());
    quranProgress.dispose();
    quranLibrary.dispose();
    hadiths.dispose();
    recitations.dispose();
    tasbih.dispose();
    lapTracker.dispose();
    hifz.dispose();
    worship.dispose();
    prayerLog.dispose();
    ramadanPlan.dispose();
    fastingReminders.dispose();
    super.dispose();
  }
}
