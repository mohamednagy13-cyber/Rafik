import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'prayer_log.dart';

/// What a day of worship is made of, one letter each in storage.
enum Deed {
  prayers('p'),
  quran('q'),
  adhkar('a'),
  tasbih('t'),
  kindness('k');

  const Deed(this.code);

  final String code;
}

/// The palm that all deeds so far have grown. It only ever grows.
class Palm {
  /// Deeds until a palm is full grown and the next one is planted.
  static const full = 300;

  /// Deeds at which each stage begins: seed, sprout, seedling, young palm, tall
  /// palm, and bearing dates.
  static const stages = [0, 1, 10, 45, 120, 240];

  /// Deeds that grew the palm standing now.
  final int deeds;

  /// Full-grown palms before this one.
  final int finished;

  const Palm._(this.deeds, this.finished);

  /// The deed after the last of one palm plants the next, so a full-grown palm
  /// is seen before it goes to the garden.
  factory Palm.of(int total) => total <= 0
      ? const Palm._(0, 0)
      : Palm._((total - 1) % full + 1, (total - 1) ~/ full);

  double get growth => deeds / full;

  int get stage => stages.lastIndexWhere((from) => deeds >= from);
}

/// The worship of each day. Kept on this phone only.
///
/// The five prayers are read from the prayer tracker, never stored here. A row
/// of days that ends is not announced, and nothing is taken away for it.
class WorshipLog extends ChangeNotifier {
  static const _key = 'rafik_worship_v1';
  static const _tasbihKey = 'rafik_worship_tasbih_v1';
  static const _cardKey = 'rafik_worship_card_v1';

  static const tasbihGoal = 33;

  final PrayerLog _prayers;

  WorshipLog(this._prayers) {
    _prayers.addListener(notifyListeners);
  }

  /// Deeds by day, without the prayers.
  Map<DateTime, Set<Deed>> _days = {};
  bool _showCard = true;

  // Tasbih on [_tasbihDay], counted up to [tasbihGoal].
  DateTime? _tasbihDay;
  int _tasbih = 0;

  /// Whether Today shows the palm.
  bool get showCard => _showCard;

  static DateTime _date(DateTime d, [int plus = 0]) =>
      DateTime(d.year, d.month, d.day + plus);

  Set<Deed> on(DateTime day) => {
        if (_prayers.marks(day).every((m) => m == PrayerMark.prayed))
          Deed.prayers,
        ...?_days[_date(day)],
      };

  Set<DateTime> get _activeDays => {
        ..._days.keys,
        for (final day in _prayers.markedDays)
          if (on(day).isNotEmpty) day,
      };

  int get daysInAll => _activeDays.length;

  /// All deeds so far.
  int get total =>
      _activeDays.fold(0, (sum, day) => sum + on(day).length);

  /// Days in a row up to [today]. A day still open does not break the row, and
  /// neither does one when prayer is not required.
  int streak(DateTime today) => _rows(today).last;

  int longest(DateTime today) => _rows(today).reduce(math.max);

  List<int> _rows(DateTime today) {
    final active = _activeDays;
    final end = _date(today);
    final rows = [0];
    if (active.isEmpty) return rows;
    var day = active.reduce((a, b) => a.isBefore(b) ? a : b);
    while (!day.isAfter(end)) {
      if (active.contains(day)) {
        rows.last++;
      } else if (day != end && !_prayers.isDayOff(day)) {
        if (rows.last > 0) rows.add(0);
      }
      day = _date(day, 1);
    }
    return rows;
  }

  Future<void> load() async {
    _days = {};
    _showCard = true;
    _tasbihDay = null;
    _tasbih = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      _showCard = prefs.getBool(_cardKey) ?? true;
      if (prefs.getString(_tasbihKey)?.split(' ') case [
        final day,
        final count,
      ]) {
        _tasbihDay = DateTime.tryParse(day);
        _tasbih = int.tryParse(count) ?? 0;
      }
      final json = jsonDecode(prefs.getString(_key) ?? '{}');
      if (json is Map) {
        for (final MapEntry(:key, :value) in json.entries) {
          final day = RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch('$key')
              ? DateTime.tryParse('$key')
              : null;
          // Every day since the first is walked through, so not from year 1.
          if (day == null || day.year < 2020 || value is! String) continue;
          final deeds = {
            for (final d in Deed.values)
              if (d != Deed.prayers && value.contains(d.code)) d,
          };
          if (deeds.isNotEmpty) _days[day] = deeds;
        }
      }
    } catch (_) {}
    notifyListeners();
  }

  /// Notes a deed the app has seen. A second time the same day changes nothing.
  Future<void> record(DateTime day, Deed deed) async {
    if (deed == Deed.prayers) return;
    if ((_days[_date(day)] ??= {}).add(deed)) await _changed();
  }

  /// Notes one tasbih; the last of [tasbihGoal] makes the deed. The sebha
  /// starts again at midnight, this at Fajr, so it has its own count.
  Future<void> countTasbih(DateTime day) async {
    final id = _date(day);
    if (_tasbihDay != id) {
      _tasbihDay = id;
      _tasbih = 0;
    }
    if (_tasbih >= tasbihGoal) return;
    _tasbih++;
    if (_tasbih == tasbihGoal) unawaited(record(id, Deed.tasbih));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _tasbihKey,
        '${id.toIso8601String().substring(0, 10)} $_tasbih',
      );
    } catch (_) {}
  }

  /// Ticks or unticks by hand. The prayers are marked in their own tracker.
  Future<void> toggle(DateTime day, Deed deed) async {
    if (deed == Deed.prayers) return;
    final id = _date(day);
    final deeds = _days[id] ??= {};
    if (!deeds.remove(deed)) deeds.add(deed);
    if (deeds.isEmpty) _days.remove(id);
    await _changed();
  }

  Future<void> _changed() async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          for (final MapEntry(:key, :value) in _days.entries)
            key.toIso8601String().substring(0, 10):
                value.map((d) => d.code).join(),
        }),
      );
    } catch (_) {}
  }

  Future<void> setShowCard(bool show) async {
    _showCard = show;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_cardKey, show);
    } catch (_) {}
  }

  @override
  void dispose() {
    _prayers.removeListener(notifyListeners);
    super.dispose();
  }
}
