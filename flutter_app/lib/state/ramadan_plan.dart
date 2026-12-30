import 'dart:convert';

import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A line the user wrote.
typedef OwnTask = ({String id, String text});

/// What the user has ticked in the Ramadan plan, and the lines they added.
/// Kept on this phone only.
///
/// Nothing is scored, and a line left blank is not called missed.
class RamadanPlan extends ChangeNotifier {
  static const _planKey = 'rafik_ramadan_plan_v1';
  static const maxOwnLength = 80;

  /// Ticks by date, and those made once a year by Hijri year.
  Map<String, Set<String>> _days = {};
  Map<String, Set<String>> _once = {};
  List<OwnTask> _own = [];

  /// The number of the last line added, so that a new line never takes over
  /// the ticks of one that was removed.
  int _lastOwn = 0;

  List<OwnTask> get own => List.unmodifiable(_own);

  static String _date(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  bool isDone(String id, DateTime day) =>
      _days[_date(day)]?.contains(id) ?? false;

  bool isDoneOnce(String id, int hijriYear) =>
      _once['$hijriYear']?.contains(id) ?? false;

  Future<void> toggle(String id, DateTime day) => _flip(_days, _date(day), id);

  Future<void> toggleOnce(String id, int hijriYear) =>
      _flip(_once, '$hijriYear', id);

  Future<void> _flip(Map<String, Set<String>> ticks, String when, String id) {
    final set = ticks[when] ??= {};
    if (!set.remove(id)) set.add(id);
    if (set.isEmpty) ticks.remove(when);
    return _changed();
  }

  Future<void> addOwn(String text) async {
    final line = text.trim();
    if (line.isEmpty) return;
    _own.add((
      id: 'own${++_lastOwn}',
      text: line.length > maxOwnLength
          ? line.characters.take(maxOwnLength).toString()
          : line,
    ));
    await _changed();
  }

  Future<void> removeOwn(String id) {
    _own.removeWhere((o) => o.id == id);
    for (final set in _days.values) {
      set.remove(id);
    }
    _days.removeWhere((_, set) => set.isEmpty);
    return _changed();
  }

  Future<void> load() async {
    _days = {};
    _once = {};
    _own = [];
    _lastOwn = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonDecode(prefs.getString(_planKey) ?? '{}');
      if (json is Map) {
        _days = _ticks(json['days']);
        _once = _ticks(json['once']);
        if (json['own'] case final List<dynamic> own) {
          _own = [
            for (final o in own)
              if (o case {'id': final String id, 'text': final String text})
                (id: id, text: text),
          ];
        }
        if (json['lastOwn'] case final int last) _lastOwn = last;
      }
    } catch (_) {}
    notifyListeners();
  }

  static Map<String, Set<String>> _ticks(Object? json) => {
    if (json is Map)
      for (final MapEntry(:key, :value) in json.entries)
        if (key is String && value is List)
          if (value.whereType<String>().toSet() case final set
              when set.isNotEmpty)
            key: set,
  };

  Future<void> _changed() async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> list(Set<String> set) => set.toList();
      await prefs.setString(
        _planKey,
        jsonEncode({
          'days': _days.map((k, v) => MapEntry(k, list(v))),
          'once': _once.map((k, v) => MapEntry(k, list(v))),
          'own': [
            for (final o in _own) {'id': o.id, 'text': o.text},
          ],
          'lastOwn': _lastOwn,
        }),
      );
    } catch (_) {}
  }
}
