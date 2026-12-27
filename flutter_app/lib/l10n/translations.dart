import 'dart:convert';

import 'package:flutter/services.dart';

import 'app_lang.dart';

/// Content in the languages added after Arabic, English, Urdu and Indonesian:
/// duas, guide steps, places and names. Each language has one file,
/// assets/data/lang/<code>.json, that maps the English text to its translation.
///
/// A text that is not in the file, because it is new or its English wording
/// has changed, is shown in English, never in an outdated translation.
/// tool/translations.py lists what is missing.
class Translations {
  Translations._();

  static final Map<AppLang, Map<String, String>> _texts = {};
  static final Map<AppLang, Map<String, String>> _ayat = {};

  /// Whether [lang] takes its content from a file.
  static bool uses(AppLang lang) => !lang.isBuiltIn;

  static Future<void> load(AppLang lang) async {
    if (!uses(lang) || _texts.containsKey(lang)) return;
    // Not loadString: it hands a large file to another isolate.
    final bytes = await rootBundle.load('assets/data/lang/${lang.code}.json');
    final json = jsonDecode(utf8.decode(Uint8List.sublistView(bytes)))
        as Map<String, dynamic>;
    _ayat[lang] = (json['quran'] as Map<String, dynamic>).cast();
    _texts[lang] = (json['texts'] as Map<String, dynamic>).cast();
  }

  /// [english] in [lang], or null without a translation.
  static String? find(AppLang lang, String english) => _texts[lang]?[english];

  /// The published meaning of the ayat of a dua from the Quran, or null.
  static String? ayat(AppLang lang, int sura, int from, int to) =>
      _ayat[lang]?['$sura:$from-$to'];

  /// [value], a text or a list of texts, in [lang]; English where missing.
  static T of<T>(AppLang lang, T value) => switch (value) {
        final String text => (find(lang, text) ?? text) as T,
        final List<String> texts => [
            for (final text in texts) find(lang, text) ?? text,
          ] as T,
        _ => value,
      };
}
