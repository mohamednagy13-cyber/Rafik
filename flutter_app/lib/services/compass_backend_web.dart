import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;

import 'compass_service.dart';

/// Web DeviceOrientation compass (works on mobile browsers with magnetometer;
/// silently stays idle on desktop browsers without compass sensors).
class WebCompassBackend implements CompassBackend {
  final StreamController<double> _controller =
      StreamController<double>.broadcast();

  JSFunction? _listener;
  double? _smoothedHeading;

  @override
  Stream<double> get headingStream => _controller.stream;

  @override
  Future<bool> start() async {
    stop();
    try {
      // iOS 13+ Safari requires requesting orientation permission on user gesture
      final doe = web.window.getProperty('DeviceOrientationEvent'.toJS);
      if (doe != null && doe.isA<JSObject>()) {
        final reqProp = (doe as JSObject).getProperty('requestPermission'.toJS);
        if (reqProp != null && reqProp.isA<JSFunction>()) {
          try {
            final res = await ((reqProp as JSFunction).callAsFunction(doe)
                    as JSPromise)
                .toDart;
            if (res.dartify()?.toString() != 'granted') {
              return false;
            }
          } catch (_) {
            // Permission may require direct user gesture; continue gracefully
          }
        }
      }

      _listener = ((web.Event event) {
        final obj = event as JSObject;
        double? rawHeading;

        // iOS Safari provides direct magnetic heading
        final webkit = obj.getProperty('webkitCompassHeading'.toJS);
        if (webkit != null && webkit.isA<JSNumber>()) {
          rawHeading = (webkit as JSNumber).toDartDouble;
        } else {
          // Android Chrome / standard W3C alpha (counter-clockwise from North)
          final alpha = obj.getProperty('alpha'.toJS);
          final absProp = obj.getProperty('absolute'.toJS);
          final isAbs =
              absProp != null && absProp.isA<JSBoolean>() && (absProp as JSBoolean).toDart;
          if (alpha != null && alpha.isA<JSNumber>() && isAbs) {
            rawHeading = (360.0 - (alpha as JSNumber).toDartDouble) % 360.0;
          }
        }

        if (rawHeading == null || rawHeading.isNaN || rawHeading.isInfinite) {
          return;
        }
        rawHeading = (rawHeading + 360.0) % 360.0;

        if (_smoothedHeading == null) {
          _smoothedHeading = rawHeading;
        } else {
          var diff = rawHeading - _smoothedHeading!;
          if (diff > 180.0) diff -= 360.0;
          if (diff < -180.0) diff += 360.0;
          _smoothedHeading = (_smoothedHeading! + 0.22 * diff + 360.0) % 360.0;
        }

        if (!_controller.isClosed) {
          _controller.add(_smoothedHeading!);
        }
      }).toJS;

      web.window.addEventListener('deviceorientationabsolute', _listener!);
      web.window.addEventListener('deviceorientation', _listener!);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void stop() {
    if (_listener != null) {
      try {
        web.window.removeEventListener('deviceorientationabsolute', _listener!);
        web.window.removeEventListener('deviceorientation', _listener!);
      } catch (_) {}
      _listener = null;
    }
    _smoothedHeading = null;
  }
}

CompassBackend createPlatformCompassBackend() => WebCompassBackend();
