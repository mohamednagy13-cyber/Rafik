import 'package:geolocator/geolocator.dart';

/// One reading of where the phone is, with how far off it may be.
class LocationFix {
  final double lat;
  final double lng;
  final double accuracyMeters;

  const LocationFix(this.lat, this.lng, this.accuracyMeters);
}

enum LocationProblem { off, denied, unavailable }

class LocationException implements Exception {
  final LocationProblem problem;

  const LocationException(this.problem);
}

/// Live readings only. Unlike the prayer-time lookup this never falls back to
/// the last known position, which could save a hotel in the wrong place.
Stream<LocationFix> liveLocation() async* {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationException(LocationProblem.off);
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw const LocationException(LocationProblem.denied);
  }
  yield* Geolocator.getPositionStream(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  ).map((p) => LocationFix(p.latitude, p.longitude, p.accuracy));
}
