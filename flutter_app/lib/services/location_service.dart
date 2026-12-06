import 'location_backend_mobile.dart'
    if (dart.library.js_interop) 'location_backend_web.dart';
import 'prayer_calculator.dart';

enum LocationResultStatus {
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  timeout,
  failed,
}

class OfflineLocationResult {
  final LocationResultStatus status;
  final double? lat;
  final double? lng;
  final String? labelAr;
  final String? labelEn;
  final PrayerMethod? recommendedMethod;
  final String? errorDetail;

  const OfflineLocationResult({
    required this.status,
    this.lat,
    this.lng,
    this.labelAr,
    this.labelEn,
    this.recommendedMethod,
    this.errorDetail,
  });
}

/// Requests device GPS on-demand. Coordinates & timezone are processed 100%
/// locally on-device for offline prayer times and Qibla — never sent to any server.
class OfflineLocationService {
  static Future<OfflineLocationResult> fetchCurrentLocation() async {
    final raw = await fetchPlatformCoordinates();
    if (raw.status != LocationResultStatus.success ||
        raw.lat == null ||
        raw.lng == null) {
      return raw;
    }

    final lat = raw.lat!;
    final lng = raw.lng!;
    final nearest = PrayerCalculator.findNearestPreset(lat, lng, maxKm: 90.0);

    final latDir = lat >= 0 ? 'N' : 'S';
    final lngDir = lng >= 0 ? 'E' : 'W';
    final coordsStr =
        '${lat.abs().toStringAsFixed(2)}° $latDir, ${lng.abs().toStringAsFixed(2)}° $lngDir';

    return OfflineLocationResult(
      status: LocationResultStatus.success,
      lat: lat,
      lng: lng,
      labelAr: nearest != null
          ? '${nearest.nameAr} (موقعك الحالي)'
          : 'موقعك الحالي ($coordsStr)',
      labelEn: nearest != null
          ? '${nearest.nameEn} (GPS)'
          : 'Current Location ($coordsStr)',
      recommendedMethod:
          nearest?.defaultMethod ?? _recommendMethodByRegion(lat, lng),
    );
  }

  /// Offline regional calculation method heuristic when outside preset cities.
  static PrayerMethod _recommendMethodByRegion(double lat, double lng) {
    // Arabian Peninsula (Saudi Arabia, UAE, Qatar, Kuwait, Oman, Bahrain, Yemen)
    if (lat >= 12 && lat <= 32 && lng >= 34 && lng <= 60) {
      return PrayerMethod.ummAlQura;
    }
    // Egypt, Sudan, Libya, Levant/North Africa
    if (lat >= 15 && lat <= 34 && lng >= 10 && lng < 36) {
      return PrayerMethod.egypt;
    }
    // Turkey
    if (lat >= 36 && lat <= 42.5 && lng >= 26 && lng <= 45) {
      return PrayerMethod.diyanet;
    }
    // Pakistan, India, Bangladesh, Afghanistan
    if (lat >= 6 && lat <= 37 && lng >= 60 && lng <= 97) {
      return PrayerMethod.karachi;
    }
    // Indonesia, Malaysia, Brunei, Singapore
    if (lat >= -11 && lat <= 8 && lng >= 95 && lng <= 141) {
      return PrayerMethod.kemenag;
    }
    // North America (USA, Canada)
    if (lat >= 18 && lat <= 72 && lng >= -168 && lng <= -52) {
      return PrayerMethod.isna;
    }
    return PrayerMethod.mwl;
  }

  static String formatUtcOffset(double hours) {
    final totalMins = (hours * 60.0).round();
    final sign = totalMins >= 0 ? '+' : '-';
    final absMins = totalMins.abs();
    final h = absMins ~/ 60;
    final m = absMins % 60;
    return m == 0 ? 'UTC$sign$h' : 'UTC$sign$h:${m.toString().padLeft(2, '0')}';
  }
}
