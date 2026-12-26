import 'dart:convert';

import '../services/prayer_calculator.dart';

/// Minutes added to the five prayers to match a mosque, kept with the place
/// they were set in: a London timetable must not move the azan in Makkah.
class MosqueTimes {
  static const prefsKey = 'rafik_mosque_times_v1';
  static const none = [0, 0, 0, 0, 0];

  /// One city; Makkah and Jeddah are about 65 km apart.
  static const _sameCityKm = 30.0;

  final double lat;
  final double lng;

  /// Fajr, Dhuhr, Asr, Maghrib, Isha.
  final List<int> minutes;

  const MosqueTimes(this.lat, this.lng, this.minutes);

  /// The nearest saved place in the same city, or null.
  static MosqueTimes? near(List<MosqueTimes> all, double lat, double lng) {
    MosqueTimes? best;
    var bestKm = _sameCityKm;
    for (final m in all) {
      final km = PrayerCalculator.distanceBetweenKm(lat, lng, m.lat, m.lng);
      if (km <= bestKm) {
        best = m;
        bestKm = km;
      }
    }
    return best;
  }

  /// [all] with this city's minutes replaced; all zeros removes the city.
  static List<MosqueTimes> put(
    List<MosqueTimes> all,
    double lat,
    double lng,
    List<int> minutes,
  ) {
    final old = near(all, lat, lng);
    return [
      for (final m in all)
        if (!identical(m, old)) m,
      if (minutes.any((m) => m != 0))
        MosqueTimes(
          old?.lat ?? lat,
          old?.lng ?? lng,
          List.unmodifiable(minutes),
        ),
    ];
  }

  static String encode(List<MosqueTimes> all) => jsonEncode([
    for (final m in all) {'lat': m.lat, 'lng': m.lng, 'min': m.minutes},
  ]);

  /// Skips anything it cannot read.
  static List<MosqueTimes> decode(String? raw) {
    if (raw == null) return const [];
    Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return const [];
    }
    return [
      if (json is List)
        for (final e in json)
          if (e case {
            'lat': final num lat,
            'lng': final num lng,
            'min': final List<dynamic> min,
          } when min.length == 5 && min.every((m) => m is int))
            MosqueTimes(lat.toDouble(), lng.toDouble(), [
              for (final m in min)
                (m as int).clamp(
                  -PrayerCalculator.maxAdjustment,
                  PrayerCalculator.maxAdjustment,
                ),
            ]),
    ];
  }
}
