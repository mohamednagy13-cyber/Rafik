import 'dart:async';
import 'package:geolocator/geolocator.dart';

import 'location_service.dart';

/// Native Android & iOS GPS fetcher with indoor last-known-position fallback.
Future<OfflineLocationResult> fetchPlatformCoordinates() async {
  try {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const OfflineLocationResult(
        status: LocationResultStatus.serviceDisabled,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return const OfflineLocationResult(
          status: LocationResultStatus.permissionDenied,
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return const OfflineLocationResult(
        status: LocationResultStatus.permissionDeniedForever,
      );
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return OfflineLocationResult(
        status: LocationResultStatus.success,
        lat: pos.latitude,
        lng: pos.longitude,
      );
    } on TimeoutException {
      // Fallback to cached OS location when indoors (e.g., inside hotel or Haram)
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        return OfflineLocationResult(
          status: LocationResultStatus.success,
          lat: last.latitude,
          lng: last.longitude,
        );
      }
      return const OfflineLocationResult(status: LocationResultStatus.timeout);
    }
  } catch (e) {
    // Attempt last-known position on any transient provider error
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        return OfflineLocationResult(
          status: LocationResultStatus.success,
          lat: last.latitude,
          lng: last.longitude,
        );
      }
    } catch (_) {}
    return OfflineLocationResult(
      status: LocationResultStatus.failed,
      errorDetail: e.toString(),
    );
  }
}
