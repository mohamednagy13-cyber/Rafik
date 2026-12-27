import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/lap_detector.dart';
import '../state/app_controller.dart';
import 'live_location.dart';

/// Optional GPS help for the Tawaf and Sa'i counter. Off until the pilgrim
/// turns it on, and off again when the rite is complete. Tapping always works.
///
/// Readings are used as they arrive and never stored or sent.
class LapTracker extends ChangeNotifier {
  LapTracker(
    this._controller, {
    this.locationSource = liveLocation,
    this.now = DateTime.now,
  });

  final AppController _controller;

  @visibleForTesting
  Stream<LocationFix> Function() locationSource;

  @visibleForTesting
  DateTime Function() now;

  StreamSubscription<LocationFix>? _location;
  Timer? _timer;
  LapDetector? _detector;
  String _mode = '';
  int _seenCount = 0;
  LocationProblem? _problem;
  DateTime? _countedAt;

  bool get isOn => _detector != null;
  LocationProblem? get problem => _problem;
  LapState get state => _detector?.state ?? LapState.noSignal;

  /// How much of the current round is walked, 0 to 1.
  double get progress => _detector?.progress ?? 0;

  /// GPS counted a round moments ago, so a tap now is most likely the same one.
  bool get justCounted =>
      _countedAt != null &&
      now().difference(_countedAt!) < const Duration(seconds: 45);

  void start() {
    if (isOn || _controller.lapMode == 'jamarat') return;
    if (_controller.activeLapCount >= 7) return;
    _newDetector();
    _controller.addListener(_onControllerChanged);
    _controller.setHaramWakelock(true);
    listen();
  }

  void stop() {
    if (!isOn) return;
    _controller.removeListener(_onControllerChanged);
    _location?.cancel();
    _timer?.cancel();
    _detector = null;
    _problem = null;
    _countedAt = null;
    notifyListeners();
  }

  /// Starts the readings, and again after location was off or refused.
  void listen() {
    _problem = null;
    _location?.cancel();
    _location = locationSource().listen(
      _onFix,
      onError: (Object error) {
        _problem = error is LocationException
            ? error.problem
            : LocationProblem.unavailable;
        notifyListeners();
      },
    );
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      _detector?.tick(now());
      notifyListeners();
    });
    notifyListeners();
  }

  void _newDetector() {
    _mode = _controller.lapMode;
    _seenCount = _controller.activeLapCount;
    _detector = LapDetector.forRite(_mode, _seenCount);
    _countedAt = null;
  }

  void _onFix(LocationFix fix) {
    final detector = _detector;
    if (detector == null) return;
    _problem = null;
    if (detector.addFix(fix.lat, fix.lng, fix.accuracyMeters, now())) {
      // Felt through a pocket or a bag, unlike the light tick of a tap.
      unawaited(HapticFeedback.vibrate());
      if (detector.count != _seenCount) {
        _seenCount = detector.count;
        _countedAt = now();
        unawaited(_controller.incrementLap());
      }
    }
    notifyListeners();
  }

  /// Taps, undo, reset and a change of rite all reach the tracker here.
  void _onControllerChanged() {
    if (_controller.lapMode == 'jamarat') return stop();
    final count = _controller.activeLapCount;
    if (_controller.lapMode != _mode) {
      _newDetector();
    } else if (count == _seenCount) {
      return;
    } else {
      final change = count - _seenCount;
      _seenCount = count;
      _countedAt = null;
      if (change == 1) {
        _detector!.onTap(now());
      } else if (change == -1 && count > 0) {
        _detector!.onUndo();
      } else {
        _newDetector();
      }
    }
    if (count >= 7) return stop();
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
