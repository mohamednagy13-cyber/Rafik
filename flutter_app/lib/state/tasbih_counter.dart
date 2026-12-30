import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dhikr_phrase.dart';
import '../models/sebha_style.dart';

/// The free tasbih: a count for each phrase that starts again every day.
/// Kept on this phone only.
class TasbihCounter extends ChangeNotifier {
  static const _countsKey = 'rafik_tasbih_counts_v1';
  static const _phraseKey = 'rafik_tasbih_phrase_v1';
  static const _targetKey = 'rafik_tasbih_target_v1';
  static const _shapeKey = 'rafik_sebha_shape_v1';
  static const _colorKey = 'rafik_sebha_color_v1';

  /// Round sizes on offer; 0 counts on without rounds.
  static const targets = [33, 100, 0];

  /// Replaced in tests.
  final DateTime Function() _now;

  TasbihCounter({DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// Called after each count.
  void Function()? onCount;

  String _day = '';
  Map<String, int> _counts = {};
  DhikrPhrase _phrase = kDhikrPhrases.first;
  int _target = targets.first;
  SebhaShape _shape = SebhaShape.round;
  SebhaColor _color = SebhaColor.wood;

  DhikrPhrase get phrase => _phrase;
  int get target => _target;
  SebhaShape get shape => _shape;
  SebhaColor get color => _color;

  /// Beads on the sebha: the round, or 33 when counting without one.
  int get beads => _target == 0 ? targets.first : _target;

  String get _today {
    final n = _now();
    return '${n.year}-${n.month}-${n.day}';
  }

  /// Counts from an earlier day read as zero, also when midnight passes with
  /// the app open.
  int countOf(DhikrPhrase phrase) =>
      _day == _today ? (_counts[phrase.id] ?? 0) : 0;

  int get count => countOf(_phrase);

  int get todayTotal =>
      _day == _today ? _counts.values.fold(0, (a, b) => a + b) : 0;

  /// Full rounds of the current phrase today.
  int get rounds => _target == 0 ? 0 : count ~/ _target;

  /// Position in the current round: a full round shows as full, not as zero.
  int get inRound {
    if (_target == 0 || count == 0) return count;
    final rest = count % _target;
    return rest == 0 ? _target : rest;
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _phrase = DhikrPhrase.fromId(prefs.getString(_phraseKey));
      _shape = SebhaShape.fromName(prefs.getString(_shapeKey));
      _color = SebhaColor.fromName(prefs.getString(_colorKey));
      final target = prefs.getInt(_targetKey);
      _target = targets.contains(target) ? target! : targets.first;
      _day = '';
      _counts = {};
      final raw = prefs.getString(_countsKey);
      if (raw != null) {
        final json = jsonDecode(raw);
        if (json is Map && json['day'] is String && json['counts'] is Map) {
          _day = json['day'] as String;
          _counts = {
            for (final e in (json['counts'] as Map).entries)
              if (e.value is int && (e.value as int) > 0)
                '${e.key}': e.value as int,
          };
        }
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _saveCounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _countsKey,
        jsonEncode({'day': _day, 'counts': _counts}),
      );
    } catch (_) {}
  }

  Future<void> _set(int value) async {
    if (_day != _today) {
      _day = _today;
      _counts = {};
    }
    value <= 0 ? _counts.remove(_phrase.id) : _counts[_phrase.id] = value;
    notifyListeners();
    await _saveCounts();
  }

  /// Returns true when this count completes a round.
  bool increment() {
    final next = count + 1;
    _set(next);
    onCount?.call();
    return _target != 0 && next % _target == 0;
  }

  Future<void> undo() async {
    if (count > 0) await _set(count - 1);
  }

  Future<void> resetPhrase() => _set(0);

  Future<void> selectPhrase(DhikrPhrase phrase) async {
    _phrase = phrase;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_phraseKey, phrase.id);
    } catch (_) {}
  }

  Future<void> setSebha({SebhaShape? shape, SebhaColor? color}) async {
    _shape = shape ?? _shape;
    _color = color ?? _color;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_shapeKey, _shape.name);
      await prefs.setString(_colorKey, _color.name);
    } catch (_) {}
  }

  Future<void> setTarget(int target) async {
    _target = target;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_targetKey, target);
    } catch (_) {}
  }
}
