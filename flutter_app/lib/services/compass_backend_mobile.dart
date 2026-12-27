import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'compass_service.dart';

/// Tilt-compensated compass using accelerometer + magnetometer streams from sensors_plus.
class MobileCompassBackend implements CompassBackend {
  final StreamController<double> _controller =
      StreamController<double>.broadcast();

  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<MagnetometerEvent>? _magSub;

  double _ax = 0, _ay = 0, _az = 9.81;
  bool _hasAccel = false;
  double? _smoothedHeading;

  @override
  Stream<double> get headingStream => _controller.stream;

  @override
  Future<bool> start() async {
    stop();
    try {
      _accelSub = accelerometerEventStream(
        samplingPeriod: SensorInterval.uiInterval,
      ).listen(
        (event) {
          // Low-pass filter gravity vector
          const alpha = 0.25;
          if (!_hasAccel) {
            _ax = event.x;
            _ay = event.y;
            _az = event.z;
            _hasAccel = true;
          } else {
            _ax = _ax + alpha * (event.x - _ax);
            _ay = _ay + alpha * (event.y - _ay);
            _az = _az + alpha * (event.z - _az);
          }
        },
        onError: (_) {},
      );

      _magSub = magnetometerEventStream(
        samplingPeriod: SensorInterval.uiInterval,
      ).listen(
        (event) {
          final heading = _computeTiltCompensatedHeading(
            _ax,
            _ay,
            _az,
            event.x,
            event.y,
            event.z,
          );
          if (heading == null || heading.isNaN || heading.isInfinite) return;

          if (_smoothedHeading == null) {
            _smoothedHeading = heading;
          } else {
            // Circular exponential smoothing prevents 359° -> 0° wraparound jumps
            var diff = heading - _smoothedHeading!;
            if (diff > 180.0) diff -= 360.0;
            if (diff < -180.0) diff += 360.0;
            _smoothedHeading = (_smoothedHeading! + 0.18 * diff + 360.0) % 360.0;
          }

          if (!_controller.isClosed) {
            _controller.add(_smoothedHeading!);
          }
        },
        onError: (_) {},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Standard rotation-matrix tilt-compensated heading in degrees [0, 360).
  static double? _computeTiltCompensatedHeading(
    double ax,
    double ay,
    double az,
    double mx,
    double my,
    double mz,
  ) {
    final aNorm = math.sqrt(ax * ax + ay * ay + az * az);
    if (aNorm < 0.1) return null;
    final gx = ax / aNorm;
    final gy = ay / aNorm;
    final gz = az / aNorm;

    // E = M x G (East vector in device coordinates)
    final ex = my * gz - mz * gy;
    final ey = mz * gx - mx * gz;
    final ez = mx * gy - my * gx;
    final eNorm = math.sqrt(ex * ex + ey * ey + ez * ez);
    if (eNorm < 0.1) return null;
    final exN = ex / eNorm;
    final eyN = ey / eNorm;
    final ezN = ez / eNorm;

    // N = G x E (North vector in device coordinates)
    final ny = gz * exN - gx * ezN;

    // Top of phone (+Y) azimuth clockwise from magnetic North
    final azimuthRad = math.atan2(eyN, ny);
    return (azimuthRad * 180.0 / math.pi + 360.0) % 360.0;
  }

  @override
  void stop() {
    _accelSub?.cancel();
    _accelSub = null;
    _magSub?.cancel();
    _magSub = null;
    _smoothedHeading = null;
  }
}

/// The iPhone's own compass. The raw magnetometer that [MobileCompassBackend]
/// reads is not corrected on iOS for the magnetism of the phone itself.
class IPhoneCompassBackend implements CompassBackend {
  static const _channel = EventChannel('com.umrahduas/heading');

  final StreamController<double> _controller =
      StreamController<double>.broadcast();
  StreamSubscription<dynamic>? _sub;

  @override
  Stream<double> get headingStream => _controller.stream;

  @override
  Future<bool> start() async {
    stop();
    _sub = _channel.receiveBroadcastStream().listen(
      (heading) => _controller.add((heading as num).toDouble()),
      // No compass in this device: the screen shows the bearing instead.
      onError: (_) {},
    );
    return true;
  }

  @override
  void stop() {
    _sub?.cancel();
    _sub = null;
  }
}

CompassBackend createPlatformCompassBackend() =>
    defaultTargetPlatform == TargetPlatform.iOS
        ? IPhoneCompassBackend()
        : MobileCompassBackend();
