import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PrayerMark {
  none('.'),
  prayed('p'),
  missed('m'),
  notRequired('x');

  const PrayerMark(this.code);

  final String code;

  static PrayerMark fromCode(String code) =>
      values.firstWhere((m) => m.code == code, orElse: () => none);
}

/// What the user has marked for each day's five prayers, and how many of each
/// are left to make up. Kept on this phone only.
///
/// A prayer nobody marked is not called missed, here or on any screen, and
/// nothing is scored.
class PrayerLog extends ChangeNotifier {
  static const _logKey = 'rafik_prayer_log_v1';

  static const prayers = 5;
  static const maxToMakeUp = 99999;

  /// The day's five marks by date, one letter each: "pp.mx".
  Map<String, String> _days = {};
  List<int> _toMakeUp = List.filled(prayers, 0);

  static final _dayPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final _marksPattern = RegExp(r'^[.pmx]{5}$');
  static final _empty = PrayerMark.none.code * prayers;

  static String _id(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  PrayerMark mark(DateTime day, int prayer) =>
      PrayerMark.fromCode((_days[_id(day)] ?? _empty)[prayer]);

  List<PrayerMark> marks(DateTime day) =>
      [for (var i = 0; i < prayers; i++) mark(day, i)];

  /// Days with at least one mark.
  Iterable<DateTime> get markedDays => _days.keys.map(DateTime.parse);

  int toMakeUp(int prayer) => _toMakeUp[prayer];

  int get totalToMakeUp => _toMakeUp.fold(0, (a, b) => a + b);

  Future<void> load() async {
    _days = {};
    _toMakeUp = List.filled(prayers, 0);
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonDecode(prefs.getString(_logKey) ?? '{}');
      if (json case {'days': final Map<String, dynamic> days}) {
        _days = {
          for (final MapEntry(:key, :value) in days.entries)
            if (_dayPattern.hasMatch(key) &&
                value is String &&
                _marksPattern.hasMatch(value))
              key: value,
        };
      }
      if (json case {'toMakeUp': final List<dynamic> counts}
          when counts.length == prayers && counts.every((c) => c is int)) {
        _toMakeUp = [for (final c in counts) _limited(c as int)];
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _changed() async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _logKey,
        jsonEncode({'days': _days, 'toMakeUp': _toMakeUp}),
      );
    } catch (_) {}
  }

  static int _limited(int count) => count.clamp(0, maxToMakeUp);

  void _put(DateTime day, int prayer, PrayerMark mark) {
    final id = _id(day);
    final old = this.mark(day, prayer);
    if (old == mark) return;
    // Only a prayer the user calls missed is one to make up.
    if (old == PrayerMark.missed) {
      _toMakeUp[prayer] = _limited(_toMakeUp[prayer] - 1);
    }
    if (mark == PrayerMark.missed) {
      _toMakeUp[prayer] = _limited(_toMakeUp[prayer] + 1);
    }
    final marks =
        (_days[id] ?? _empty).replaceRange(prayer, prayer + 1, mark.code);
    marks == _empty ? _days.remove(id) : _days[id] = marks;
  }

  Future<void> setMark(DateTime day, int prayer, PrayerMark mark) {
    _put(day, prayer, mark);
    return _changed();
  }

  bool isDayOff(DateTime day) =>
      marks(day).contains(PrayerMark.notRequired);

  /// Marks the day's remaining prayers as not required, or takes that back.
  /// Prayers already marked stay as they are.
  Future<void> setDayOff(DateTime day, bool off) {
    final from = off ? PrayerMark.none : PrayerMark.notRequired;
    final to = off ? PrayerMark.notRequired : PrayerMark.none;
    for (var i = 0; i < prayers; i++) {
      if (mark(day, i) == from) _put(day, i, to);
    }
    return _changed();
  }

  Future<void> madeUpOne(int prayer) =>
      setToMakeUp(prayer, _toMakeUp[prayer] - 1);

  Future<void> setToMakeUp(int prayer, int count) {
    _toMakeUp[prayer] = _limited(count);
    return _changed();
  }

  /// One of each prayer for every day.
  Future<void> addDaysToMakeUp(int days) {
    _toMakeUp = [for (final c in _toMakeUp) _limited(c + days)];
    return _changed();
  }
}
