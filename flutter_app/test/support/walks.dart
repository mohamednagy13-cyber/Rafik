import 'dart:math' as math;

import 'package:umrah_duas/models/lap_detector.dart';

/// Simulated walks, in metres from the Kaaba, with the drift a phone shows:
/// errors that wander slowly rather than jump at every reading.
class Drift {
  Drift(this.sigma, int seed) : _random = math.Random(seed) {
    x = _gauss() * sigma;
    y = _gauss() * sigma;
  }

  final double sigma;
  final math.Random _random;
  late double x, y;

  double _gauss() =>
      math.sqrt(-2 * math.log(1 - _random.nextDouble())) *
      math.cos(2 * math.pi * _random.nextDouble());

  void step(double seconds) {
    final keep = math.exp(-seconds / 30);
    final fresh = sigma * math.sqrt(1 - keep * keep);
    x = x * keep + _gauss() * fresh;
    y = y * keep + _gauss() * fresh;
  }
}

const kStep = Duration(seconds: 5);
const _metersPerSecond = 0.9;

(double, double) latLng((double, double) p) => (
      21.4225171 + p.$2 / 110740,
      39.8261825 + p.$1 / (111320 * math.cos(21.4225171 * math.pi / 180)),
    );

/// Anticlockwise from the Black Stone line, [rounds] times around.
Iterable<(double, double)> tawafPath(double radius, double rounds) sync* {
  final line = math.atan2(-2.06, 7.47);
  final step = _metersPerSecond * kStep.inSeconds / radius;
  for (var a = 0.0; a < rounds * 2 * math.pi; a += step) {
    yield (radius * math.cos(line + a), radius * math.sin(line + a));
  }
}

const _safa = (131.18, -85.44);
const _marwah = (102.58, 308.0);

/// Safa to Marwah and back, [rounds] lengths, resting briefly at each end.
Iterable<(double, double)> saiPath(double rounds) sync* {
  final dx = _marwah.$1 - _safa.$1, dy = _marwah.$2 - _safa.$2;
  final length = math.sqrt(dx * dx + dy * dy);
  final step = _metersPerSecond * kStep.inSeconds / length;
  for (var lap = 0; lap < rounds.ceil(); lap++) {
    final end = math.min(1.0, rounds - lap);
    for (var i = 0; i < 6; i++) {
      yield lap.isEven ? _safa : _marwah;
    }
    for (var f = 0.0; f <= end; f += step) {
      final along = lap.isEven ? f : 1 - f;
      yield (_safa.$1 + dx * along, _safa.$2 + dy * along);
    }
  }
}

/// Walks [path] with [drift]. [accuracy] is what the phone reports.
/// Returns the times, as positions along the path, at which a round was called.
List<int> walk(
  LapDetector detector,
  Iterable<(double, double)> path, {
  Drift? drift,
  double? accuracy,
  DateTime? from,
}) {
  var at = from ?? DateTime(2027);
  final called = <int>[];
  var i = 0;
  for (final p in path) {
    drift?.step(kStep.inSeconds.toDouble());
    final (lat, lng) = latLng((p.$1 + (drift?.x ?? 0), p.$2 + (drift?.y ?? 0)));
    final reported = accuracy ?? math.max(4.0, (drift?.sigma ?? 0) * 1.5);
    if (detector.addFix(lat, lng, reported, at)) called.add(i);
    at = at.add(kStep);
    i++;
  }
  return called;
}
