import 'dart:math' as math;

import '../l10n/app_lang.dart';
import 'umm_al_qura.dart';

enum PrayerMethod {
  ummAlQura,
  mwl,
  egypt,
  karachi,
  isna,
  kemenag,
  diyanet,
}

extension PrayerMethodMeta on PrayerMethod {
  String get key => name;

  double get fajrAngle {
    switch (this) {
      case PrayerMethod.ummAlQura:
        return 18.5;
      case PrayerMethod.mwl:
        return 18.0;
      case PrayerMethod.egypt:
        return 19.5;
      case PrayerMethod.karachi:
        return 18.0;
      case PrayerMethod.isna:
        return 15.0;
      case PrayerMethod.kemenag:
        return 20.0;
      case PrayerMethod.diyanet:
        return 18.0;
    }
  }

  /// Null means fixed minutes after Maghrib (Umm al-Qura).
  double? get ishaAngle {
    switch (this) {
      case PrayerMethod.ummAlQura:
        return null;
      case PrayerMethod.mwl:
        return 17.0;
      case PrayerMethod.egypt:
        return 17.5;
      case PrayerMethod.karachi:
        return 18.0;
      case PrayerMethod.isna:
        return 15.0;
      case PrayerMethod.kemenag:
        return 18.0;
      case PrayerMethod.diyanet:
        return 17.0;
    }
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case PrayerMethod.ummAlQura:
        return l10n.ummAlQuraMakkah;
      case PrayerMethod.mwl:
        return l10n.muslimWorldLeague;
      case PrayerMethod.egypt:
        return l10n.egyptianGeneralAuthority;
      case PrayerMethod.karachi:
        return l10n.univOfIslamicSciencesKarachi;
      case PrayerMethod.isna:
        return l10n.isnaNorthAmerica;
      case PrayerMethod.kemenag:
        return l10n.kemenagIndonesia;
      case PrayerMethod.diyanet:
        return l10n.diyanetTurkey;
    }
  }

  String shortLabel(AppLocalizations l10n) {
    switch (this) {
      case PrayerMethod.ummAlQura:
        return l10n.ummAlQura;
      case PrayerMethod.mwl:
        return l10n.mwl;
      case PrayerMethod.egypt:
        return l10n.egypt;
      case PrayerMethod.karachi:
        return l10n.karachi;
      case PrayerMethod.isna:
        return 'ISNA';
      case PrayerMethod.kemenag:
        return 'KEMENAG';
      case PrayerMethod.diyanet:
        return 'Diyanet';
    }
  }

  static PrayerMethod fromKey(String? key) {
    for (final m in PrayerMethod.values) {
      if (m.key == key) return m;
    }
    return PrayerMethod.ummAlQura;
  }
}

enum AsrMadhab {
  shafi,
  hanafi,
}

extension AsrMadhabMeta on AsrMadhab {
  String get key => name;

  int get shadowFactor => this == AsrMadhab.hanafi ? 2 : 1;

  String label(AppLocalizations l10n) {
    switch (this) {
      case AsrMadhab.shafi:
        return l10n.standardShafiIMalikiHanbali;
      case AsrMadhab.hanafi:
        return l10n.hanafi;
    }
  }

  String shortLabel(AppLocalizations l10n) {
    switch (this) {
      case AsrMadhab.shafi:
        return l10n.standard;
      case AsrMadhab.hanafi:
        return l10n.hanafi;
    }
  }

  static AsrMadhab fromKey(String? key) {
    return key == 'hanafi' ? AsrMadhab.hanafi : AsrMadhab.shafi;
  }
}

enum PrayerName {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha,
}

extension PrayerNameMeta on PrayerName {
  String label(AppLocalizations l10n) {
    switch (this) {
      case PrayerName.fajr:
        return l10n.fajr;
      case PrayerName.sunrise:
        return l10n.sunrise;
      case PrayerName.dhuhr:
        return l10n.dhuhr;
      case PrayerName.asr:
        return l10n.asr;
      case PrayerName.maghrib:
        return l10n.maghrib;
      case PrayerName.isha:
        return l10n.isha;
    }
  }
}

class CityPreset {
  final String id;
  final String nameAr;
  final String nameEn;
  final String countryAr;
  final String countryEn;
  final double lat;
  final double lng;
  final double utcOffsetHours;
  final PrayerMethod defaultMethod;

  const CityPreset({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.countryAr,
    required this.countryEn,
    required this.lat,
    required this.lng,
    required this.utcOffsetHours,
    required this.defaultMethod,
  });

  String get nameUr => _cityNamesUr[id] ?? nameAr;
  String get nameId => _cityNamesId[id] ?? nameEn;

  String name(AppLang lang) =>
      lang.pick(ar: nameAr, en: nameEn, ur: nameUr, id: nameId);

  String country(AppLang lang) => lang.pick(
        ar: countryAr,
        en: countryEn,
        ur: _countryNamesUr[countryEn] ?? countryAr,
        id: _countryNamesId[countryEn] ?? countryEn,
      );

  String label(AppLang lang) =>
      '${name(lang)}${lang.isRtl ? ' ·' : ','} ${country(lang)}';
}

const Map<String, String> _cityNamesUr = {
  'makkah': 'مکہ مکرمہ',
  'madinah': 'مدینہ منورہ',
  'jeddah': 'جدہ',
  'riyadh': 'ریاض',
  'cairo': 'قاہرہ',
  'alexandria': 'اسکندریہ',
  'amman': 'عمان',
  'dubai': 'دبئی',
  'kuwait': 'کویت سٹی',
  'doha': 'دوحہ',
  'istanbul': 'استنبول',
  'jakarta': 'جکارتہ',
  'surabaya': 'سورابایا',
  'kuala_lumpur': 'کوالالمپور',
  'karachi': 'کراچی',
  'lahore': 'لاہور',
  'islamabad': 'اسلام آباد',
  'london': 'لندن',
  'paris': 'پیرس',
  'new_york': 'نیویارک',
};

const Map<String, String> _cityNamesId = {
  'cairo': 'Kairo',
  'alexandria': 'Aleksandria',
  'kuwait': 'Kota Kuwait',
};

const Map<String, String> _countryNamesUr = {
  'Saudi Arabia': 'سعودی عرب',
  'Egypt': 'مصر',
  'France': 'فرانس',
  'Indonesia': 'انڈونیشیا',
  'Jordan': 'اردن',
  'Kuwait': 'کویت',
  'Malaysia': 'ملائیشیا',
  'Pakistan': 'پاکستان',
  'Qatar': 'قطر',
  'Turkey': 'ترکی',
  'UAE': 'متحدہ عرب امارات',
  'United Kingdom': 'برطانیہ',
  'United States': 'امریکہ',
};

const Map<String, String> _countryNamesId = {
  'Saudi Arabia': 'Arab Saudi',
  'Egypt': 'Mesir',
  'France': 'Prancis',
  'Jordan': 'Yordania',
  'Turkey': 'Turki',
  'UAE': 'Uni Emirat Arab',
  'United Kingdom': 'Inggris Raya',
  'United States': 'Amerika Serikat',
};

const List<CityPreset> kCityPresets = [
  CityPreset(
    id: 'makkah',
    nameAr: 'مكة المكرمة',
    nameEn: 'Makkah',
    countryAr: 'السعودية',
    countryEn: 'Saudi Arabia',
    lat: 21.4225,
    lng: 39.8262,
    utcOffsetHours: 3.0,
    defaultMethod: PrayerMethod.ummAlQura,
  ),
  CityPreset(
    id: 'madinah',
    nameAr: 'المدينة المنورة',
    nameEn: 'Madinah',
    countryAr: 'السعودية',
    countryEn: 'Saudi Arabia',
    lat: 24.4672,
    lng: 39.6111,
    utcOffsetHours: 3.0,
    defaultMethod: PrayerMethod.ummAlQura,
  ),
  CityPreset(
    id: 'jeddah',
    nameAr: 'جدة',
    nameEn: 'Jeddah',
    countryAr: 'السعودية',
    countryEn: 'Saudi Arabia',
    lat: 21.4858,
    lng: 39.1925,
    utcOffsetHours: 3.0,
    defaultMethod: PrayerMethod.ummAlQura,
  ),
  CityPreset(
    id: 'riyadh',
    nameAr: 'الرياض',
    nameEn: 'Riyadh',
    countryAr: 'السعودية',
    countryEn: 'Saudi Arabia',
    lat: 24.7136,
    lng: 46.6753,
    utcOffsetHours: 3.0,
    defaultMethod: PrayerMethod.ummAlQura,
  ),
  CityPreset(
    id: 'cairo',
    nameAr: 'القاهرة',
    nameEn: 'Cairo',
    countryAr: 'مصر',
    countryEn: 'Egypt',
    lat: 30.0444,
    lng: 31.2357,
    utcOffsetHours: 2.0,
    defaultMethod: PrayerMethod.egypt,
  ),
  CityPreset(
    id: 'alexandria',
    nameAr: 'الإسكندرية',
    nameEn: 'Alexandria',
    countryAr: 'مصر',
    countryEn: 'Egypt',
    lat: 31.2001,
    lng: 29.9187,
    utcOffsetHours: 2.0,
    defaultMethod: PrayerMethod.egypt,
  ),
  CityPreset(
    id: 'amman',
    nameAr: 'عمّان',
    nameEn: 'Amman',
    countryAr: 'الأردن',
    countryEn: 'Jordan',
    lat: 31.9454,
    lng: 35.9284,
    utcOffsetHours: 3.0,
    defaultMethod: PrayerMethod.mwl,
  ),
  CityPreset(
    id: 'dubai',
    nameAr: 'دبي',
    nameEn: 'Dubai',
    countryAr: 'الإمارات',
    countryEn: 'UAE',
    lat: 25.2048,
    lng: 55.2708,
    utcOffsetHours: 4.0,
    defaultMethod: PrayerMethod.ummAlQura,
  ),
  CityPreset(
    id: 'kuwait',
    nameAr: 'الكويت',
    nameEn: 'Kuwait City',
    countryAr: 'الكويت',
    countryEn: 'Kuwait',
    lat: 29.3759,
    lng: 47.9774,
    utcOffsetHours: 3.0,
    defaultMethod: PrayerMethod.ummAlQura,
  ),
  CityPreset(
    id: 'doha',
    nameAr: 'الدوحة',
    nameEn: 'Doha',
    countryAr: 'قطر',
    countryEn: 'Qatar',
    lat: 25.2854,
    lng: 51.5310,
    utcOffsetHours: 3.0,
    defaultMethod: PrayerMethod.ummAlQura,
  ),
  CityPreset(
    id: 'istanbul',
    nameAr: 'إسطنبول',
    nameEn: 'Istanbul',
    countryAr: 'تركيا',
    countryEn: 'Turkey',
    lat: 41.0082,
    lng: 28.9784,
    utcOffsetHours: 3.0,
    defaultMethod: PrayerMethod.diyanet,
  ),
  CityPreset(
    id: 'jakarta',
    nameAr: 'جاكرتا',
    nameEn: 'Jakarta',
    countryAr: 'إندونيسيا',
    countryEn: 'Indonesia',
    lat: -6.2088,
    lng: 106.8456,
    utcOffsetHours: 7.0,
    defaultMethod: PrayerMethod.kemenag,
  ),
  CityPreset(
    id: 'surabaya',
    nameAr: 'سورابايا',
    nameEn: 'Surabaya',
    countryAr: 'إندونيسيا',
    countryEn: 'Indonesia',
    lat: -7.2575,
    lng: 112.7521,
    utcOffsetHours: 7.0,
    defaultMethod: PrayerMethod.kemenag,
  ),
  CityPreset(
    id: 'kuala_lumpur',
    nameAr: 'كوالالمبور',
    nameEn: 'Kuala Lumpur',
    countryAr: 'ماليزيا',
    countryEn: 'Malaysia',
    lat: 3.1390,
    lng: 101.6869,
    utcOffsetHours: 8.0,
    defaultMethod: PrayerMethod.kemenag,
  ),
  CityPreset(
    id: 'karachi',
    nameAr: 'كراتشي',
    nameEn: 'Karachi',
    countryAr: 'باكستان',
    countryEn: 'Pakistan',
    lat: 24.8607,
    lng: 67.0011,
    utcOffsetHours: 5.0,
    defaultMethod: PrayerMethod.karachi,
  ),
  CityPreset(
    id: 'lahore',
    nameAr: 'لاهور',
    nameEn: 'Lahore',
    countryAr: 'باكستان',
    countryEn: 'Pakistan',
    lat: 31.5204,
    lng: 74.3587,
    utcOffsetHours: 5.0,
    defaultMethod: PrayerMethod.karachi,
  ),
  CityPreset(
    id: 'islamabad',
    nameAr: 'إسلام آباد',
    nameEn: 'Islamabad',
    countryAr: 'باكستان',
    countryEn: 'Pakistan',
    lat: 33.6844,
    lng: 73.0479,
    utcOffsetHours: 5.0,
    defaultMethod: PrayerMethod.karachi,
  ),
  CityPreset(
    id: 'london',
    nameAr: 'لندن',
    nameEn: 'London',
    countryAr: 'بريطانيا',
    countryEn: 'United Kingdom',
    lat: 51.5072,
    lng: -0.1276,
    utcOffsetHours: 0.0,
    defaultMethod: PrayerMethod.mwl,
  ),
  CityPreset(
    id: 'paris',
    nameAr: 'باريس',
    nameEn: 'Paris',
    countryAr: 'فرنسا',
    countryEn: 'France',
    lat: 48.8566,
    lng: 2.3522,
    utcOffsetHours: 1.0,
    defaultMethod: PrayerMethod.mwl,
  ),
  CityPreset(
    id: 'new_york',
    nameAr: 'نيويورك',
    nameEn: 'New York',
    countryAr: 'أمريكا',
    countryEn: 'United States',
    lat: 40.7128,
    lng: -74.0060,
    utcOffsetHours: -5.0,
    defaultMethod: PrayerMethod.isna,
  ),
];

class HijriDate {
  final int year;
  final int month;
  final int day;

  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
  });

  static const List<String> _monthsAr = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> _monthsEn = [
    'Muharram',
    'Safar',
    'Rabi\' al-Awwal',
    'Rabi\' al-Thani',
    'Jumada al-Ula',
    'Jumada al-Akhirah',
    'Rajab',
    'Sha\'ban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qi\'dah',
    'Dhu al-Hijjah',
  ];

  static const List<String> _monthsUr = [
    'محرم',
    'صفر',
    'ربیع الاول',
    'ربیع الثانی',
    'جمادی الاول',
    'جمادی الثانی',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذوالقعدہ',
    'ذوالحجہ',
  ];

  static const List<String> _monthsId = [
    'Muharram',
    'Safar',
    'Rabiulawal',
    'Rabiulakhir',
    'Jumadilawal',
    'Jumadilakhir',
    'Rajab',
    'Syakban',
    'Ramadan',
    'Syawal',
    'Zulkaidah',
    'Zulhijah',
  ];

  /// "Rajab 1448 AH"
  String monthName(AppLang lang) {
    final name = lang.pick(
      ar: _monthsAr,
      en: _monthsEn,
      ur: _monthsUr,
      id: _monthsId,
    )[(month - 1).clamp(0, 11)];
    return '$name $year ${lang.pick(ar: 'هـ', en: 'AH', ur: 'ھ', id: 'H')}';
  }

  String format(AppLang lang) {
    final idx = (month - 1).clamp(0, 11);
    final name = lang.pick(
      ar: _monthsAr[idx],
      en: _monthsEn[idx],
      ur: _monthsUr[idx],
      id: _monthsId[idx],
    );
    final era = lang.pick(ar: 'هـ', en: 'AH', ur: 'ھ', id: 'H');
    return '$day $name $year $era';
  }
}

class PrayerSchedule {
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime middleOfNight;
  final DateTime lastThirdOfNight;
  final double qiblaBearing;
  final double distanceToKaabaKm;
  final HijriDate hijriDate;

  const PrayerSchedule({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.middleOfNight,
    required this.lastThirdOfNight,
    required this.qiblaBearing,
    required this.distanceToKaabaKm,
    required this.hijriDate,
  });

  Map<PrayerName, DateTime> get entries => {
        PrayerName.fajr: fajr,
        PrayerName.sunrise: sunrise,
        PrayerName.dhuhr: dhuhr,
        PrayerName.asr: asr,
        PrayerName.maghrib: maghrib,
        PrayerName.isha: isha,
      };

  /// The five prayers in order. Sunrise is a time to know, not a prayer.
  List<(PrayerName, DateTime)> get fivePrayers => [
        (PrayerName.fajr, fajr),
        (PrayerName.dhuhr, dhuhr),
        (PrayerName.asr, asr),
        (PrayerName.maghrib, maghrib),
        (PrayerName.isha, isha),
      ];

  /// Returns (nextPrayer, nextTime, previousTime, progress 0..1) relative to
  /// [cityNow]. Skips sunrise, like the home-screen widget.
  ({
    PrayerName nextPrayer,
    DateTime nextTime,
    Duration remaining,
    double progress,
  }) nextPrayerStatus(DateTime cityNow) {
    final ordered = fivePrayers;

    for (var i = 0; i < ordered.length; i++) {
      if (cityNow.isBefore(ordered[i].$2)) {
        final nextTime = ordered[i].$2;
        final prevTime = i == 0
            ? isha.subtract(const Duration(days: 1))
            : ordered[i - 1].$2;
        final totalSecs = nextTime.difference(prevTime).inSeconds;
        final elapsedSecs = cityNow.difference(prevTime).inSeconds;
        final prog = totalSecs > 0
            ? (elapsedSecs / totalSecs).clamp(0.0, 1.0)
            : 0.0;
        return (
          nextPrayer: ordered[i].$1,
          nextTime: nextTime,
          remaining: nextTime.difference(cityNow),
          progress: prog,
        );
      }
    }

    // After Isha → next is tomorrow's Fajr
    final tomorrowFajr = fajr.add(const Duration(days: 1));
    final totalSecs = tomorrowFajr.difference(isha).inSeconds;
    final elapsedSecs = cityNow.difference(isha).inSeconds;
    final prog =
        totalSecs > 0 ? (elapsedSecs / totalSecs).clamp(0.0, 1.0) : 0.0;
    return (
      nextPrayer: PrayerName.fajr,
      nextTime: tomorrowFajr,
      remaining: tomorrowFajr.difference(cityNow),
      progress: prog,
    );
  }
}

/// 100% Offline Astronomical Prayer Times, Qibla Azimuth & Hijri Calculator.
/// No network requests, zero third-party APIs; computed entirely on-device.
class PrayerCalculator {
  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;

  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;

  static double _fixAngle(double a) {
    var r = a % 360.0;
    if (r < 0) r += 360.0;
    return r;
  }

  static double _fixHour(double h) {
    var r = h % 24.0;
    if (r < 0) r += 24.0;
    return r;
  }

  /// Great-circle forward azimuth from (lat, lng) to the Kaaba in degrees [0, 360).
  static double calculateQiblaBearing(double lat, double lng) {
    final phi1 = _degToRad(lat);
    final phi2 = _degToRad(kaabaLat);
    final deltaLambda = _degToRad(kaabaLng - lng);

    final y = math.sin(deltaLambda);
    final x = math.cos(phi1) * math.tan(phi2) -
        math.sin(phi1) * math.cos(deltaLambda);
    return _fixAngle(_radToDeg(math.atan2(y, x)));
  }

  /// Great-circle Haversine distance to the Kaaba in kilometers.
  static double distanceToKaabaKm(double lat, double lng) {
    const earthRadiusKm = 6371.0088;
    final dLat = _degToRad(kaabaLat - lat);
    final dLng = _degToRad(kaabaLng - lng);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_degToRad(lat)) *
            math.cos(_degToRad(kaabaLat)) *
            math.pow(math.sin(dLng / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  /// Cardinal direction label (e.g. "SE" / "جنوب شرق") for a bearing in degrees.
  static String cardinalLabel(double bearing, AppLang lang) {
    const dirsAr = [
      'شمال',
      'شمال شرق',
      'شرق',
      'جنوب شرق',
      'جنوب',
      'جنوب غرب',
      'غرب',
      'شمال غرب',
    ];
    const dirsEn = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final idx = ((_fixAngle(bearing) + 22.5) ~/ 45) % 8;
    const dirsUr = [
      'شمال',
      'شمال مشرق',
      'مشرق',
      'جنوب مشرق',
      'جنوب',
      'جنوب مغرب',
      'مغرب',
      'شمال مغرب',
    ];
    const dirsId = ['U', 'TL', 'T', 'TG', 'S', 'BD', 'B', 'BL'];
    return lang.pick(ar: dirsAr, en: dirsEn, ur: dirsUr, id: dirsId)[idx];
  }

  /// Signed shortest angular difference (qibla - heading) in [-180, 180].
  static double signedAngularDelta(double headingDeg, double targetDeg) {
    var diff = (targetDeg - headingDeg) % 360.0;
    if (diff > 180.0) diff -= 360.0;
    if (diff < -180.0) diff += 360.0;
    return diff;
  }

  /// Largest correction of the calculated Hijri date, in days either way.
  static const int maxHijriAdjustment = 2;

  /// The Umm al-Qura date of a civil Gregorian date. Outside the years that
  /// [UmmAlQura] lists it is the arithmetic (tabular) one.
  /// [adjustment] days are added, for countries that sight the moon earlier or
  /// later than the calculation.
  static HijriDate gregorianToHijri(DateTime date, {int adjustment = 0}) {
    final y = date.year;
    final m = date.month;
    final d = date.day;

    var jd = ((1461 * (y + 4800 + ((m - 14) ~/ 12))) ~/ 4) +
        ((367 * (m - 2 - 12 * ((m - 14) ~/ 12))) ~/ 12) -
        ((3 * ((y + 4900 + ((m - 14) ~/ 12)) ~/ 100)) ~/ 4) +
        d -
        32075 +
        adjustment;

    final listed = UmmAlQura.dateOf(jd);
    if (listed != null) {
      return HijriDate(
        year: listed.year,
        month: listed.month,
        day: listed.day,
      );
    }

    var l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    l = l - 10631 * n + 354;
    final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
        (l ~/ 5670) * ((43 * l) ~/ 15238);
    l = l -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final hMonth = (24 * l) ~/ 709;
    final hDay = l - (709 * hMonth) ~/ 24;
    final hYear = 30 * n + j - 30;
    return HijriDate(year: hYear, month: hMonth, day: hDay);
  }

  static double _julianDate(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100.0).floor();
    final b = 2 - a + (a / 4.0).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static ({double decl, double eqt}) _solarPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
      q + 1.915 * math.sin(_degToRad(g)) + 0.020 * math.sin(_degToRad(2 * g)),
    );
    final e = 23.439 - 0.00000036 * d;
    final ra = _radToDeg(
          math.atan2(
            math.cos(_degToRad(e)) * math.sin(_degToRad(l)),
            math.cos(_degToRad(l)),
          ),
        ) /
        15.0;
    final decl = _radToDeg(
      math.asin(math.sin(_degToRad(e)) * math.sin(_degToRad(l))),
    );
    var eqt = q / 15.0 - _fixHour(ra);
    if (eqt > 12.0) eqt -= 24.0;
    if (eqt < -12.0) eqt += 24.0;
    return (decl: decl, eqt: eqt);
  }

  static double _solarNoonHours(
    double jdBase,
    double approxHour,
    double lng,
    double tzOffsetHours,
  ) {
    final jd = jdBase + (approxHour - tzOffsetHours) / 24.0;
    final pos = _solarPosition(jd);
    return 12.0 + tzOffsetHours - (lng / 15.0) - pos.eqt;
  }

  /// Computes solar hour angle in hours for altitude [altitudeDeg], or null if sun never reaches it.
  static double? _hourAngleHours(
    double jdBase,
    double approxHour,
    double lat,
    double tzOffsetHours,
    double altitudeDeg,
  ) {
    final jd = jdBase + (approxHour - tzOffsetHours) / 24.0;
    final pos = _solarPosition(jd);
    final latRad = _degToRad(lat);
    final declRad = _degToRad(pos.decl);
    final altRad = _degToRad(altitudeDeg);

    final denom = math.cos(latRad) * math.cos(declRad);
    if (denom.abs() < 1e-9) return null;
    final cosH = (math.sin(altRad) - math.sin(latRad) * math.sin(declRad)) /
        denom;
    if (cosH < -1.0 || cosH > 1.0) return null;
    return _radToDeg(math.acos(cosH)) / 15.0;
  }

  static double _asrTimeHours(
    double jdBase,
    double approxHour,
    double lat,
    double lng,
    double tzOffsetHours,
    int shadowFactor,
  ) {
    final jd = jdBase + (approxHour - tzOffsetHours) / 24.0;
    final pos = _solarPosition(jd);
    final latRad = _degToRad(lat);
    final declRad = _degToRad(pos.decl);
    final altRad =
        math.atan(1.0 / (shadowFactor + math.tan((latRad - declRad).abs())));
    final altDeg = _radToDeg(altRad);
    final noon = _solarNoonHours(jdBase, approxHour, lng, tzOffsetHours);
    final ha = _hourAngleHours(jdBase, approxHour, lat, tzOffsetHours, altDeg);
    return noon + (ha ?? 3.5);
  }

  static DateTime _hoursToDateTime(DateTime baseDate, double hours) {
    final totalMinutes = (hours * 60.0).round();
    return DateTime(baseDate.year, baseDate.month, baseDate.day)
        .add(Duration(minutes: totalMinutes));
  }

  /// How long the after-prayer adhkar show after each prayer.
  static const Duration afterPrayerWindow = Duration(minutes: 25);

  /// The prayer day that [cityNow] belongs to. It is the calendar day, except
  /// that in northern summers Isha can fall after midnight and Fajr just before
  /// it: yesterday lasts until its Isha is over, and tomorrow starts at its Fajr.
  /// [on] gives the schedule of a calendar day. Android follows the same rule.
  static PrayerSchedule activeSchedule(
    DateTime cityNow,
    PrayerSchedule Function(DateTime day) on,
  ) {
    DateTime day(int offset) =>
        DateTime(cityNow.year, cityNow.month, cityNow.day + offset);
    if (cityNow.hour < 4) {
      final yesterday = on(day(-1));
      if (cityNow.isBefore(yesterday.isha.add(afterPrayerWindow))) {
        return yesterday;
      }
    } else if (cityNow.hour >= 20) {
      final tomorrow = on(day(1));
      if (!cityNow.isBefore(tomorrow.fajr)) return tomorrow;
    }
    return on(day(0));
  }

  /// The furthest a prayer can be moved, in minutes either way.
  static const int maxAdjustment = 30;

  /// Calculates full daily prayer schedule for [date] at ([lat], [lng]) in [utcOffsetHours].
  ///
  /// [adjustments] moves Fajr, Dhuhr, Asr, Maghrib and Isha by whole minutes.
  /// Sunrise, midnight and the last third stay as calculated.
  static PrayerSchedule calculate({
    required DateTime date,
    required double lat,
    required double lng,
    required double utcOffsetHours,
    required PrayerMethod method,
    required AsrMadhab madhab,
    List<int> adjustments = const [0, 0, 0, 0, 0],
    int hijriAdjustment = 0,
  }) {
    final jdBase = _julianDate(date.year, date.month, date.day);
    final hijri = gregorianToHijri(date, adjustment: hijriAdjustment);

    // 2-pass refinement for astronomical precision (<30s accuracy)
    double fajrH = 5.0;
    double sunriseH = 6.0;
    double dhuhrH = 12.0;
    double asrH = 15.0;
    double maghribH = 18.0;
    double ishaH = 19.5;

    for (var pass = 0; pass < 2; pass++) {
      dhuhrH = _solarNoonHours(jdBase, dhuhrH, lng, utcOffsetHours);

      final sunriseHa =
          _hourAngleHours(jdBase, sunriseH, lat, utcOffsetHours, -0.8333) ??
              6.0;
      sunriseH =
          _solarNoonHours(jdBase, sunriseH, lng, utcOffsetHours) - sunriseHa;

      final sunsetHa =
          _hourAngleHours(jdBase, maghribH, lat, utcOffsetHours, -0.8333) ??
              6.0;
      maghribH =
          _solarNoonHours(jdBase, maghribH, lng, utcOffsetHours) + sunsetHa;

      asrH = _asrTimeHours(
        jdBase,
        asrH,
        lat,
        lng,
        utcOffsetHours,
        madhab.shadowFactor,
      );

      final nightDuration = _fixHour(sunriseH - maghribH);

      final fajrHa = _hourAngleHours(
        jdBase,
        fajrH,
        lat,
        utcOffsetHours,
        -method.fajrAngle,
      );
      if (fajrHa != null) {
        fajrH = _solarNoonHours(jdBase, fajrH, lng, utcOffsetHours) - fajrHa;
      } else {
        // High-latitude angle-based rule fallback (prevents NaN in northern summer)
        fajrH = sunriseH - (nightDuration * method.fajrAngle / 60.0);
      }

      if (method == PrayerMethod.ummAlQura) {
        final offsetMinutes = hijri.month == 9 ? 120.0 : 90.0;
        ishaH = maghribH + offsetMinutes / 60.0;
      } else {
        final ishaAngle = method.ishaAngle ?? 17.0;
        final ishaHa = _hourAngleHours(
          jdBase,
          ishaH,
          lat,
          utcOffsetHours,
          -ishaAngle,
        );
        if (ishaHa != null) {
          ishaH = _solarNoonHours(jdBase, ishaH, lng, utcOffsetHours) + ishaHa;
        } else {
          ishaH = maghribH + (nightDuration * ishaAngle / 60.0);
        }
      }
    }

    // Standard 1-minute precaution past meridian zenith & sunset
    final fajrDt = _hoursToDateTime(date, fajrH);
    final sunriseDt = _hoursToDateTime(date, sunriseH);
    final dhuhrDt = _hoursToDateTime(date, dhuhrH + 1.0 / 60.0);
    final asrDt = _hoursToDateTime(date, asrH);
    final maghribDt = _hoursToDateTime(date, maghribH + 1.0 / 60.0);
    final ishaDt = _hoursToDateTime(date, ishaH);

    // Night duration from Maghrib to next day's Fajr
    final nextFajrDt = fajrDt.add(const Duration(days: 1));
    final nightSecs = nextFajrDt.difference(maghribDt).inSeconds;
    final middleOfNight = maghribDt.add(Duration(seconds: nightSecs ~/ 2));
    final lastThirdOfNight =
        nextFajrDt.subtract(Duration(seconds: nightSecs ~/ 3));

    DateTime moved(DateTime time, int prayer) =>
        time.add(Duration(minutes: adjustments[prayer]));

    return PrayerSchedule(
      fajr: moved(fajrDt, 0),
      sunrise: sunriseDt,
      dhuhr: moved(dhuhrDt, 1),
      asr: moved(asrDt, 2),
      maghrib: moved(maghribDt, 3),
      isha: moved(ishaDt, 4),
      middleOfNight: middleOfNight,
      lastThirdOfNight: lastThirdOfNight,
      qiblaBearing: calculateQiblaBearing(lat, lng),
      distanceToKaabaKm: distanceToKaabaKm(lat, lng),
      hijriDate: hijri,
    );
  }

  /// Compass bearing in degrees [0, 360) from the first point to the second.
  static double bearingBetween(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    final phi1 = _degToRad(lat1);
    final phi2 = _degToRad(lat2);
    final dLng = _degToRad(lng2 - lng1);
    final y = math.sin(dLng) * math.cos(phi2);
    final x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLng);
    return _fixAngle(_radToDeg(math.atan2(y, x)));
  }

  static double distanceBetweenKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) =>
      _haversineKm(lat1, lng1, lat2, lng2);

  /// Find nearest preset city within [maxKm], or null if none close by.
  static CityPreset? findNearestPreset(
    double lat,
    double lng, {
    double maxKm = 90.0,
  }) {
    CityPreset? best;
    double bestDist = double.infinity;
    for (final c in kCityPresets) {
      final d = _haversineKm(lat, lng, c.lat, c.lng);
      if (d < bestDist && d <= maxKm) {
        bestDist = d;
        best = c;
      }
    }
    return best;
  }

  static double _haversineKm(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const r = 6371.0088;
    final dLat = _degToRad(lat2 - lat1);
    final dLng = _degToRad(lng2 - lng1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.pow(math.sin(dLng / 2), 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static String formatTime12h(DateTime dt, AppLang lang) {
    final hour24 = dt.hour;
    final isPm = hour24 >= 12;
    var hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final suffix =
        lang == AppLang.ar ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
    return '$hour12:$min $suffix';
  }

  static String formatCountdown(Duration d) {
    final secs = d.inSeconds.clamp(0, 86400);
    final h = (secs ~/ 3600).toString().padLeft(2, '0');
    final m = ((secs % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
