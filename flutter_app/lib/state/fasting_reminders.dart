import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/islamic_days.dart';
import '../services/android_widget_reminder_service.dart';

/// Reminders on the evening before a recommended fast. All off at first.
class FastingReminders extends ChangeNotifier {
  static const _weeklyKey = 'rafik_fast_rem_weekly_v1';
  static const _whiteKey = 'rafik_fast_rem_white_v1';
  static const _specialKey = 'rafik_fast_rem_special_v1';
  static const _hourKey = 'rafik_fast_rem_h_v1';
  static const _minuteKey = 'rafik_fast_rem_m_v1';

  /// The phone gets the fasts this far ahead, and again whenever the app opens.
  static const daysAhead = 400;

  bool _weekly = false;
  bool _white = false;
  bool _special = false;
  int _hour = 20;
  int _minute = 0;

  bool get weekly => _weekly;
  bool get white => _white;
  bool get special => _special;
  int get hour => _hour;
  int get minute => _minute;
  bool get anyOn => _weekly || _white || _special;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _weekly = prefs.getBool(_weeklyKey) ?? false;
      _white = prefs.getBool(_whiteKey) ?? false;
      _special = prefs.getBool(_specialKey) ?? false;
      _hour = (prefs.getInt(_hourKey) ?? 20).clamp(0, 23);
      _minute = (prefs.getInt(_minuteKey) ?? 0).clamp(0, 59);
    } catch (_) {}
    notifyListeners();
  }

  /// The fasts to remind of. Today's is included; the phone skips what is past.
  List<({DateTime date, FastKind kind})> upcoming(
    DateTime today, {
    int hijriAdjustment = 0,
  }) {
    final list = <({DateTime date, FastKind kind})>[];
    if (!anyOn) return list;
    for (var i = 0; i <= daysAhead; i++) {
      final date = DateTime(today.year, today.month, today.day + i);
      final kind = FastKind.on(date, adjustment: hijriAdjustment);
      final monOrThu = date.weekday == DateTime.monday ||
          date.weekday == DateTime.thursday;
      final wanted = switch (kind) {
        null => null,
        FastKind.weekly => _weekly ? kind : null,
        // A white day that is also a Monday belongs to both switches.
        FastKind.white => _white
            ? kind
            : _weekly && monOrThu
                ? FastKind.weekly
                : null,
        _ => _special
            ? kind
            : _weekly && monOrThu
                ? FastKind.weekly
                : null,
      };
      if (wanted != null) list.add((date: date, kind: wanted));
    }
    return list;
  }

  Future<void> schedule({required int hijriAdjustment}) {
    String two(int n) => n.toString().padLeft(2, '0');
    return AndroidWidgetReminderService.scheduleFastingReminders(
      hour: _hour,
      minute: _minute,
      fasts: [
        for (final f in upcoming(
          DateTime.now(),
          hijriAdjustment: hijriAdjustment,
        ))
          '${f.date.year}-${two(f.date.month)}-${two(f.date.day)}'
              ' ${f.kind.name}',
      ],
    );
  }

  Future<void> update({
    bool? weekly,
    bool? white,
    bool? special,
    int? hour,
    int? minute,
    required int hijriAdjustment,
  }) async {
    _weekly = weekly ?? _weekly;
    _white = white ?? _white;
    _special = special ?? _special;
    _hour = hour ?? _hour;
    _minute = minute ?? _minute;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_weeklyKey, _weekly);
      await prefs.setBool(_whiteKey, _white);
      await prefs.setBool(_specialKey, _special);
      await prefs.setInt(_hourKey, _hour);
      await prefs.setInt(_minuteKey, _minute);
    } catch (_) {}
    await schedule(hijriAdjustment: hijriAdjustment);
  }
}
