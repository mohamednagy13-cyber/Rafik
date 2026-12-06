import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

import 'location_service.dart';

/// Direct browser Geolocation API backend (Chrome, Safari, Edge, Firefox, iOS/Android Web).
/// Calls `navigator.geolocation.getCurrentPosition` directly so the browser
/// permission dialog triggers reliably on user gesture without plugin timeouts.
Future<OfflineLocationResult> fetchPlatformCoordinates() async {
  try {
    final geo = web.window.navigator.geolocation;
    final completer = Completer<OfflineLocationResult>();

    final onSuccess = ((web.GeolocationPosition pos) {
      if (!completer.isCompleted) {
        completer.complete(
          OfflineLocationResult(
            status: LocationResultStatus.success,
            lat: pos.coords.latitude.toDouble(),
            lng: pos.coords.longitude.toDouble(),
          ),
        );
      }
    }).toJS;

    final onError = ((web.GeolocationPositionError err) {
      if (!completer.isCompleted) {
        LocationResultStatus status;
        switch (err.code) {
          case 1: // PERMISSION_DENIED
            status = LocationResultStatus.permissionDenied;
          case 2: // POSITION_UNAVAILABLE
            status = LocationResultStatus.serviceDisabled;
          case 3: // TIMEOUT
            status = LocationResultStatus.timeout;
          default:
            status = LocationResultStatus.failed;
        }
        completer.complete(
          OfflineLocationResult(
            status: status,
            errorDetail: err.message,
          ),
        );
      }
    }).toJS;

    final options = web.PositionOptions(
      enableHighAccuracy: false,
      timeout: 15000,
      maximumAge: 300000, // accept cached browser fix up to 5 min for instant UX
    );

    geo.getCurrentPosition(onSuccess, onError, options);

    return await completer.future.timeout(
      const Duration(seconds: 17),
      onTimeout: () =>
          const OfflineLocationResult(status: LocationResultStatus.timeout),
    );
  } catch (e) {
    return OfflineLocationResult(
      status: LocationResultStatus.failed,
      errorDetail: e.toString(),
    );
  }
}
