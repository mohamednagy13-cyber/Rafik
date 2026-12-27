import 'dart:math' as math;

/// The line where each round of Tawaf begins is the ray from the middle of the
/// Kaaba through the Black Stone. Positions: OpenStreetMap, way 103914569.
const (double, double) _kaaba = (21.4225171, 39.8261825);
const (double, double) _blackStone = (21.4224985, 39.8262546);

/// The two turning points of the Sa'i walkway: OpenStreetMap, way 584203412.
const (double, double) _safa = (21.4217456, 39.8274484);
const (double, double) _marwah = (21.4252985, 39.8271724);

enum LapState {
  /// Too few good readings to follow the walk.
  noSignal,

  /// Too far from the place of this rite.
  away,

  /// Good readings, but not yet at the place where the next round begins.
  waiting,

  /// Following the current round.
  counting,

  /// Readings were lost or contradictory in this round, so it is left to the
  /// pilgrim. A tap at its end starts the following again.
  unsure,

  /// The seventh round looks finished; only the pilgrim may close the rite.
  confirmLast,
}

/// Follows one rite from position readings and says when a round is complete.
///
/// It is built to miss a round rather than invent one: a missed round is
/// noticed and tapped, while an invented one would cut the rite short.
abstract class LapDetector {
  LapDetector(this._count);

  factory LapDetector.forRite(String lapMode, int count) =>
      lapMode == 'sai' ? SaiDetector(count) : TawafDetector(count);

  int _count;
  LapState _state = LapState.noSignal;
  DateTime? _lastGood;
  DateTime? _lastAway;
  DateTime? _lastRound;
  (double, double)? _smooth;
  bool _unsure = false;
  bool _confirm = false;

  int get count => _count;

  LapState get state => _confirm
      ? LapState.confirmLast
      : _unsure
      ? LapState.unsure
      : _state;

  /// How much of the current round is behind the pilgrim, 0 to 1.
  double get progress => _confirm ? 1 : (_unsure ? 0 : _walkedPart);

  double get _walkedPart;

  /// Without a good reading for this long, the screen says so.
  static const _quiet = Duration(seconds: 20);

  /// Averages the jitter out over about this many seconds.
  static const _smoothing = 8.0;

  /// Longest silence after which the current round can still be trusted.
  Duration get _maxGap;

  /// No one finishes a round faster than this.
  Duration get _minRound;

  double get _maxAccuracy;

  /// Metres east and north of this rite's origin.
  (double, double) _toMeters(double lat, double lng);

  bool _isAway((double, double) p);

  /// Whether a reading here can say anything about the walk.
  bool _isUsable((double, double) p, double accuracy) => true;

  /// Follows the walk; true when the current round is complete.
  bool _advance((double, double) p, double seconds);

  /// Forgets the walk so far, but not the count.
  void _restart();

  /// The pilgrim says a round ended here, or just before.
  void _anchor();

  /// Feeds one reading. True when it completes a round, which is then counted;
  /// the seventh is never counted here.
  bool addFix(double lat, double lng, double accuracy, DateTime at) {
    if (_count >= 7) return false;
    final raw = _toMeters(lat, lng);
    if (accuracy.isNaN || accuracy > _maxAccuracy) {
      tick(at);
      return false;
    }
    if (_isAway(raw)) {
      _lastAway = at;
      tick(at);
      return false;
    }
    if (!_isUsable(raw, accuracy)) {
      tick(at);
      return false;
    }

    final last = _lastGood;
    if (last != null && at.difference(last) > _maxGap) _loseTrack();
    final seconds = last == null ? 0 : at.difference(last).inMilliseconds / 1000;
    final previous = _smooth;
    // After a long silence the old average says nothing about now.
    final weight = previous == null || seconds > _quiet.inSeconds
        ? 1.0
        : 1 - math.exp(-seconds / _smoothing);
    final p = previous == null
        ? raw
        : (
            previous.$1 + (raw.$1 - previous.$1) * weight,
            previous.$2 + (raw.$2 - previous.$2) * weight,
          );
    _smooth = p;
    _lastGood = at;

    if (!_advance(p, seconds.toDouble()) || _unsure || _confirm) return false;
    final since = _lastRound;
    if (since != null && at.difference(since) < _minRound) {
      _unsure = true;
      return false;
    }
    if (_count == 6) {
      _confirm = true;
      return true;
    }
    _count++;
    _lastRound = at;
    return true;
  }

  static bool _isRecent(DateTime? then, DateTime at) =>
      then != null && at.difference(then) <= _quiet;

  /// Lets silence be noticed when no reading arrives.
  void tick(DateTime at) {
    if (_isRecent(_lastGood, at)) return;
    _state = _isRecent(_lastAway, at) ? LapState.away : LapState.noSignal;
  }

  void _loseTrack() {
    // Before the first round has begun there is nothing to lose.
    if (_following) _unsure = true;
    _restart();
  }

  bool get _following;

  /// The pilgrim counted a round by hand.
  void onTap(DateTime at) {
    _count++;
    _anchor();
    _lastRound = at;
    _unsure = false;
    _confirm = false;
  }

  /// The pilgrim took back a round. Which one is being walked is now unclear,
  /// so the next tap decides.
  void onUndo() {
    _count--;
    _restart();
    _unsure = true;
    _confirm = false;
  }
}

/// Adds up the turn around the Kaaba, anticlockwise, from the Black Stone line.
class TawafDetector extends LapDetector {
  TawafDetector(super.count);

  /// A little past the line, so that a round is never called early.
  static const _margin = 15.0;

  /// Metres a second, slowed by the crowd.
  static const _pace = 0.8;

  /// Degrees walked since the line where the followed rounds began.
  double? _turned;

  /// The multiple of 360 at which the current round began.
  double _base = 0;

  double? _bearing;
  bool _anywhere = false;

  static final double _line = _angleOf(_metersFromKaaba(
    _blackStone.$1,
    _blackStone.$2,
  ));

  static (double, double) _metersFromKaaba(double lat, double lng) =>
      _metersFrom(_kaaba, lat, lng);

  /// Anticlockwise degrees from east.
  static double _angleOf((double, double) p) =>
      math.atan2(p.$2, p.$1) * 180 / math.pi;

  static double _wrap(double degrees) =>
      degrees - 360 * ((degrees + 180) / 360).floorToDouble();

  static double _distance((double, double) p) =>
      math.sqrt(p.$1 * p.$1 + p.$2 * p.$2);

  @override
  Duration get _maxGap => const Duration(seconds: 40);

  @override
  Duration get _minRound => const Duration(seconds: 75);

  @override
  double get _maxAccuracy => 30;

  @override
  (double, double) _toMeters(double lat, double lng) =>
      _metersFromKaaba(lat, lng);

  @override
  bool _isAway((double, double) p) => _distance(p) > 250;

  @override
  bool _isUsable((double, double) p, double accuracy) =>
      _distance(p) > math.max(8, accuracy * 0.7);

  @override
  bool get _following => _turned != null;

  @override
  double get _walkedPart {
    final turned = _turned;
    if (turned == null) return 0;
    return ((turned - _base) / 360).clamp(0.0, 1.0);
  }

  @override
  bool _advance((double, double) p, double seconds) {
    final bearing = _wrap(_angleOf(p) - _line);
    final before = _bearing;
    _bearing = bearing;
    if (_turned == null) {
      if (!_anywhere && bearing.abs() > 45) {
        _state = LapState.waiting;
        return false;
      }
      _turned = bearing;
      _base = 0;
      _anywhere = false;
    } else {
      // Read the turn as the one nearest to an ordinary walk. Two readings on
      // opposite sides of the Kaaba do not say which way the pilgrim went.
      final expected = math.min(
        90.0,
        _pace * seconds / _distance(p) * 180 / math.pi,
      );
      final surprise = _wrap(bearing - before! - expected);
      final step = expected + surprise;
      if (surprise.abs() > 120) {
        _loseTrack();
        return false;
      }
      _turned = _turned! + step;
    }
    _state = LapState.counting;
    if (_turned! < _base + 360 + _margin) return false;
    _base += 360;
    return true;
  }

  @override
  void _restart() {
    _turned = null;
    _bearing = null;
    _base = 0;
    _anywhere = false;
  }

  @override
  void _anchor() {
    final turned = _turned;
    if (turned == null || _unsure) {
      _restart();
      _anywhere = true;
      return;
    }
    // Close to the end of a round, the tap is that end. Far from it, the tap
    // makes up for a round missed earlier and this one goes on.
    _base = math.max(_base, 360 * (turned / 360).roundToDouble());
  }
}

/// Watches for the two ends of the Sa'i walkway in turn. Odd rounds end at
/// Marwah and even rounds at Safa, so the count itself says which is next.
class SaiDetector extends LapDetector {
  SaiDetector(super.count);

  /// This close to an end, along the walkway, is at that end.
  static const _endZone = 35.0;

  static final (double, double) _axis = _metersFrom(
    _safa,
    _marwah.$1,
    _marwah.$2,
  );
  static final double _length = math.sqrt(
    _axis.$1 * _axis.$1 + _axis.$2 * _axis.$2,
  );

  /// The end where the current round began was reached.
  bool _begun = false;
  double _walked = 0;
  double _furthest = 0;

  @override
  Duration get _maxGap => const Duration(minutes: 3);

  @override
  Duration get _minRound => const Duration(seconds: 90);

  @override
  double get _maxAccuracy => 40;

  @override
  (double, double) _toMeters(double lat, double lng) =>
      _metersFrom(_safa, lat, lng);

  @override
  bool _isAway((double, double) p) {
    final along = _along(p);
    final across = (p.$1 * _axis.$2 - p.$2 * _axis.$1) / _length;
    return across.abs() > 80 || along < -80 || along > _length + 80;
  }

  static double _along((double, double) p) =>
      (p.$1 * _axis.$1 + p.$2 * _axis.$2) / _length;

  @override
  bool get _following => _begun;

  @override
  double get _walkedPart =>
      _begun ? (_walked / _length).clamp(0.0, 1.0) : 0;

  /// Metres from the end where the current round began.
  double _fromStart((double, double) p) =>
      _count.isEven ? _along(p) : _length - _along(p);

  @override
  bool _advance((double, double) p, double seconds) {
    _walked = _fromStart(p);
    if (_walked <= _endZone) {
      if (_begun && _furthest > _length / 2) {
        // Most of the way across and back: the far end was missed.
        _loseTrack();
        return false;
      }
      _begun = true;
      _furthest = 0;
    }
    if (!_begun) {
      _state = LapState.waiting;
      return false;
    }
    _state = LapState.counting;
    _furthest = math.max(_furthest, _walked);
    if (_walked < _length - _endZone) return false;
    // This end is where the next round begins.
    _walked = 0;
    _furthest = 0;
    return true;
  }

  @override
  void _restart() {
    _begun = false;
    _walked = 0;
    _furthest = 0;
  }

  @override
  void _anchor() {
    _restart();
    // Already at what is now the far end: this round has not been walked yet.
    final p = _smooth;
    _begun = p == null || _fromStart(p) < _length - _endZone;
  }
}

(double, double) _metersFrom((double, double) origin, double lat, double lng) =>
    (
      (lng - origin.$2) * 111320 * math.cos(origin.$1 * math.pi / 180),
      (lat - origin.$1) * 110740,
    );
