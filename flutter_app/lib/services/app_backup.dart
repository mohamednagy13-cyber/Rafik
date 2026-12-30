import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum BackupProblem { notABackup, tooNew }

class BackupException implements Exception {
  final BackupProblem problem;

  const BackupException(this.problem);
}

enum SettingType { text, integer, number, flag, texts }

/// Everything the user has set or saved in the app, as one file.
class AppBackup {
  static const _app = 'rafik';
  static const _format = 1;

  /// Every setting worth keeping, with its type. A setting that is neither here
  /// nor in [leftOut] fails app_backup_test.
  static const keys = {
    // Pilgrim tools
    'pilgrim_checklist_v1': SettingType.texts,
    'pilgrim_contacts_v1': SettingType.text,
    'pilgrim_lost_card_v1': SettingType.text,
    'pilgrim_place_hotel_v1': SettingType.text,
    'pilgrim_place_tent_v1': SettingType.text,
    // Guide, laps and dua requests
    'umrah_guide_mode_v1': SettingType.text,
    'umrah_completed_steps_v1': SettingType.texts,
    'hajj_completed_steps_v1': SettingType.texts,
    'hajj_type_v1': SettingType.text,
    'umrah_lap_mode': SettingType.text,
    'umrah_lap_tawaf': SettingType.integer,
    'umrah_lap_sai': SettingType.integer,
    'hajj_jamarat_pillar': SettingType.text,
    'hajj_jamarat_sughra': SettingType.integer,
    'hajj_jamarat_wusta': SettingType.integer,
    'hajj_jamarat_aqabah': SettingType.integer,
    'umrah_wasiyya_v1': SettingType.text,
    // Duas and tasbih
    'umrah_favorites_v1': SettingType.texts,
    'rafik_tasbih_counts_v1': SettingType.text,
    'rafik_tasbih_phrase_v1': SettingType.text,
    'rafik_tasbih_target_v1': SettingType.integer,
    'rafik_sebha_shape_v1': SettingType.text,
    'rafik_sebha_color_v1': SettingType.text,
    // Prayers and fasting
    'rafik_prayer_log_v1': SettingType.text,
    'rafik_ramadan_plan_v1': SettingType.text,
    'rafik_fast_rem_weekly_v1': SettingType.flag,
    'rafik_fast_rem_white_v1': SettingType.flag,
    'rafik_fast_rem_special_v1': SettingType.flag,
    'rafik_fast_rem_h_v1': SettingType.integer,
    'rafik_fast_rem_m_v1': SettingType.integer,
    // Quran
    'quran_bookmark_v1': SettingType.integer,
    'quran_khatma_v1': SettingType.text,
    'quran_khatmas_done_v1': SettingType.integer,
    'quran_edition_v1': SettingType.text,
    'quran_continuous_v1': SettingType.flag,
    'quran_view_v1': SettingType.text,
    'quran_reciter_v1': SettingType.text,
    'quran_reciter_favourites_v1': SettingType.texts,
    'quran_script_v1': SettingType.text,
    'quran_tafsir_v1': SettingType.text,
    'hadith_saved_v1': SettingType.texts,
    'quran_saved_ayat_v1': SettingType.texts,
    'rafik_hifz_v1': SettingType.text,
    // Worship days
    'rafik_worship_v1': SettingType.text,
    'rafik_worship_tasbih_v1': SettingType.text,
    'rafik_worship_card_v1': SettingType.flag,
    // Language and look
    'umrah_app_lang': SettingType.text,
    'umrah_trans_lang_v1': SettingType.text,
    'umrah_show_translit_v1': SettingType.flag,
    'umrah_app_theme': SettingType.text,
    'umrah_follow_system_theme': SettingType.flag,
    'umrah_font_size': SettingType.number,
    'umrah_playback_speed': SettingType.number,
    // Prayer times
    'umrah_prayer_city_id': SettingType.text,
    'umrah_prayer_lat': SettingType.number,
    'umrah_prayer_lng': SettingType.number,
    'umrah_prayer_label_ar': SettingType.text,
    'umrah_prayer_label_en': SettingType.text,
    'umrah_prayer_utc_offset': SettingType.number,
    'umrah_prayer_method': SettingType.text,
    'umrah_asr_madhab': SettingType.text,
    'umrah_prayer_manual_city': SettingType.flag,
    'rafik_mosque_times_v1': SettingType.text,
    'rafik_hijri_adjust_v1': SettingType.integer,
    'rafik_show_imsak_v1': SettingType.flag,
    // Reminders and azan
    'umrah_rem_morning_on': SettingType.flag,
    'umrah_rem_morning_h': SettingType.integer,
    'umrah_rem_morning_m': SettingType.integer,
    'umrah_rem_evening_on': SettingType.flag,
    'umrah_rem_evening_h': SettingType.integer,
    'umrah_rem_evening_m': SettingType.integer,
    'umrah_rem_friday_on': SettingType.flag,
    'rafik_azan_enabled_v1': SettingType.flag,
    'rafik_azan_prayers_v1': SettingType.texts,
    'rafik_pre_prayer_min_v1': SettingType.integer,
    'rafik_muadhin_v1': SettingType.text,
    'rafik_khatma_rem_on_v1': SettingType.flag,
    'rafik_khatma_rem_h_v1': SettingType.integer,
    'rafik_khatma_rem_m_v1': SettingType.integer,
  };

  /// The dua last shown: of no use on another phone.
  static const leftOut = {
    'umrah_last_section',
    'umrah_last_subfilter',
    'umrah_last_index',
  };

  final DateTime createdAt;
  final Map<String, Object> values;

  const AppBackup({required this.createdAt, required this.values});

  /// What is stored on this phone now.
  static Future<AppBackup> capture({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    return AppBackup(
      createdAt: now ?? DateTime.now(),
      values: {
        for (final MapEntry(:key, value: type) in keys.entries)
          key: ?_typed(type, prefs.get(key)),
      },
    );
  }

  String get filename =>
      'rafiqy-backup-${createdAt.toIso8601String().substring(0, 10)}.json';

  String encode() => const JsonEncoder.withIndent('  ').convert({
        'app': _app,
        'format': _format,
        'createdAt': createdAt.toIso8601String(),
        'values': values,
      });

  /// Reads a file the user picked, which can be anything at all.
  static AppBackup decode(String source) {
    const invalid = BackupException(BackupProblem.notABackup);
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException {
      throw invalid;
    }
    if (json is! Map || json['app'] != _app) throw invalid;
    final format = json['format'];
    if (format is! int) throw invalid;
    if (format > _format) throw const BackupException(BackupProblem.tooNew);
    final createdAt = DateTime.tryParse('${json['createdAt']}');
    final stored = json['values'];
    if (createdAt == null || stored is! Map || stored.isEmpty) throw invalid;

    final values = <String, Object>{};
    for (final MapEntry(:key, value: type) in keys.entries) {
      if (!stored.containsKey(key)) continue;
      final value = _typed(type, stored[key]);
      if (value == null || !_makesSense(key, value)) throw invalid;
      values[key] = value;
    }
    if (values.isEmpty) throw invalid;
    return AppBackup(createdAt: createdAt, values: values);
  }

  /// Puts these values in place of the ones on the phone. If that fails half
  /// way, the phone's own values are put back and the error is passed on.
  Future<void> restore() async {
    final before = await capture();
    try {
      await _write(values);
    } catch (_) {
      await _write(before.values);
      rethrow;
    }
  }

  static Future<void> _write(Map<String, Object> values) async {
    final prefs = await SharedPreferences.getInstance();
    for (final MapEntry(:key, value: type) in keys.entries) {
      final value = values[key];
      final done = await (value == null
          ? prefs.remove(key)
          : switch (type) {
              SettingType.text => prefs.setString(key, value as String),
              SettingType.integer => prefs.setInt(key, value as int),
              SettingType.number => prefs.setDouble(key, value as double),
              SettingType.flag => prefs.setBool(key, value as bool),
              SettingType.texts =>
                prefs.setStringList(key, value as List<String>),
            });
      if (!done) throw StateError('Could not write $key');
    }
  }

  static Object? _typed(SettingType type, Object? value) => switch (type) {
        SettingType.text => value is String ? value : null,
        SettingType.integer => value is int ? value : null,
        // A whole number can come back from JSON as an int.
        SettingType.number => value is num ? value.toDouble() : null,
        SettingType.flag => value is bool ? value : null,
        SettingType.texts => value is List && value.every((v) => v is String)
            ? value.cast<String>().toList()
            : null,
      };

  /// Values that would break a screen; the rest is checked where it is read.
  static bool _makesSense(String key, Object value) {
    bool within(num low, num high) =>
        value is num && value >= low && value <= high;
    switch (key) {
      case 'umrah_prayer_lat':
        return within(-90, 90);
      case 'umrah_prayer_lng':
        return within(-180, 180);
      case 'umrah_rem_morning_h' || 'umrah_rem_evening_h':
        return within(0, 23);
      case 'umrah_rem_morning_m' || 'umrah_rem_evening_m':
        return within(0, 59);
      case 'umrah_wasiyya_v1':
        try {
          final list = jsonDecode(value as String);
          return list is List && list.every((e) => e is Map<String, dynamic>);
        } on FormatException {
          return false;
        }
      default:
        return true;
    }
  }
}
