import '../l10n/app_lang.dart';
import '../services/prayer_calculator.dart';

export 'mosque_doors.dart';
export 'visit_places.dart';

enum HolyCity { makkah, madinah }

/// A name or a short note in the four interface languages.
class LocalText {
  final String ar, en, ur, id;

  const LocalText({
    required this.ar,
    required this.en,
    required this.ur,
    required this.id,
  });

  String of(AppLang lang) => lang.pick(ar: ar, en: en, ur: ur, id: id);
}

/// One door as a pilgrim names it, however many openings it has.
class Door {
  /// The number written on the door; some women's entrances have none here.
  final String? number;

  /// The name, for the doors known by one.
  final LocalText? name;
  final bool women;
  final List<(double, double)> openings;

  const Door({
    this.number,
    this.name,
    this.women = false,
    required this.openings,
  });
}

/// A door and the opening of it nearest to the pilgrim.
class DoorDistance {
  final Door door;
  final double lat, lng, meters;

  const DoorDistance(this.door, this.lat, this.lng, this.meters);
}

double metersBetween(double lat1, double lng1, double lat2, double lng2) =>
    1000 * PrayerCalculator.distanceBetweenKm(lat1, lng1, lat2, lng2);

/// Every door once, nearest first.
List<DoorDistance> rankDoors(List<Door> doors, double lat, double lng) {
  DoorDistance nearestOpening(Door door) => [
        for (final (a, b) in door.openings)
          DoorDistance(door, a, b, metersBetween(lat, lng, a, b)),
      ].reduce((x, y) => x.meters <= y.meters ? x : y);

  return [for (final door in doors) nearestOpening(door)]
    ..sort((x, y) => x.meters.compareTo(y.meters));
}

/// The Kaaba and the Prophet's Mosque.
const (double, double) kMataf = (21.42252, 39.82618);
const (double, double) kNabawi = (24.46861, 39.61117);

/// Between the Prophet's chamber and the minbar, just west of the Green Dome.
const (double, double) kRawdah = (24.4675, 39.6112);

HolyCity nearestCity(double lat, double lng) =>
    metersBetween(lat, lng, kMataf.$1, kMataf.$2) <=
            metersBetween(lat, lng, kNabawi.$1, kNabawi.$2)
        ? HolyCity.makkah
        : HolyCity.madinah;
