import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quran.dart';

/// A plan to read the whole Quran in [days] days, starting on [start].
class Khatma {
  static const int minDays = 3;
  static const int maxDays = 240;

  final DateTime start;
  final int days;

  const Khatma({required this.start, required this.days});

  /// Day of the plan, 1 on the start date.
  int dayNumber(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final first = DateTime(start.year, start.month, start.day);
    // Rounded, so a daylight-saving hour cannot shift the day.
    return (today.difference(first).inHours / 24).round() + 1;
  }

  /// How many ayat should be read by the end of [day], counted in juz so a
  /// 30-day plan is exactly one juz a day.
  int targetCount(Quran quran, int day) {
    final juzDone = (30 * day / days).clamp(0, 30).toDouble();
    final whole = juzDone.floor();
    if (whole >= 30) return Quran.ayahTotal;
    final from = quran.juzStart(whole + 1);
    final to = whole + 1 < 30 ? quran.juzStart(whole + 2) : Quran.ayahTotal;
    return from + ((to - from) * (juzDone - whole)).round();
  }

  Map<String, dynamic> toJson() => {
        'start': start.toIso8601String(),
        'days': days,
      };

  static Khatma? fromJson(Object? json) {
    if (json is! Map) return null;
    final start = DateTime.tryParse('${json['start']}');
    final days = json['days'];
    if (start == null || days is! int || days < 1) return null;
    return Khatma(start: start, days: days);
  }
}

/// Where the reader stopped and the khatma plan, kept on this phone only.
class QuranProgress extends ChangeNotifier {
  static const _bookmarkKey = 'quran_bookmark_v1';
  static const _khatmaKey = 'quran_khatma_v1';
  static const _completedKey = 'quran_khatmas_done_v1';

  /// Position of the last ayah read, or null before any reading.
  int? _bookmark;
  Khatma? _khatma;
  int _completed = 0;

  /// Called when the reader marks a place as read.
  void Function()? onRead;

  int? get bookmark => _bookmark;
  Khatma? get khatma => _khatma;
  int get completedKhatmas => _completed;

  /// Ayat read so far, from the start of the Quran to the bookmark.
  int get readCount => (_bookmark ?? -1) + 1;

  /// The ayah after the bookmark, or Al-Fatiha when nothing is read yet.
  AyahRef nextToRead(Quran quran) {
    final mark = _bookmark;
    if (mark == null) return const AyahRef(1, 1);
    return quran.ref(math.min(mark + 1, Quran.ayahTotal - 1));
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final mark = prefs.getInt(_bookmarkKey);
      _bookmark =
          mark != null && mark >= 0 && mark < Quran.ayahTotal ? mark : null;
      _khatma = null;
      final raw = prefs.getString(_khatmaKey);
      if (raw != null) {
        try {
          _khatma = Khatma.fromJson(jsonDecode(raw));
        } on FormatException {
          // Damaged: no plan.
        }
      }
      _completed = prefs.getInt(_completedKey) ?? 0;
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final mark = _bookmark;
      mark == null
          ? await prefs.remove(_bookmarkKey)
          : await prefs.setInt(_bookmarkKey, mark);
      final khatma = _khatma;
      khatma == null
          ? await prefs.remove(_khatmaKey)
          : await prefs.setString(_khatmaKey, jsonEncode(khatma.toJson()));
      await prefs.setInt(_completedKey, _completed);
    } catch (_) {}
  }

  /// Marks [index] as the last ayah read. Returns true when this finishes a
  /// khatma (the last ayah of the Quran, with a plan running).
  Future<bool> setBookmark(int index) async {
    _bookmark = index.clamp(0, Quran.ayahTotal - 1);
    final finished = _khatma != null && index >= Quran.ayahTotal - 1;
    if (finished) {
      _completed++;
      _khatma = null;
    }
    notifyListeners();
    onRead?.call();
    await _save();
    return finished;
  }

  /// Starts a plan today; reading starts again from Al-Fatiha.
  Future<void> startKhatma(int days, {DateTime? today}) async {
    final now = today ?? DateTime.now();
    _khatma = Khatma(start: DateTime(now.year, now.month, now.day), days: days);
    _bookmark = null;
    notifyListeners();
    await _save();
  }

  /// Ends the plan; the bookmark stays.
  Future<void> stopKhatma() async {
    _khatma = null;
    notifyListeners();
    await _save();
  }
}
