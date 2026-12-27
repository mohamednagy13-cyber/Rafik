import 'dart:convert';

import 'package:flutter/services.dart';

import 'app_lang.dart';
import 'translations.dart';

/// Translated dua titles and labels, keyed by the Arabic text in duas.json.
/// Anything without a translation is shown in Arabic.
class CardLabels {
  CardLabels._();

  static Map<String, dynamic> _titles = {};
  static Map<String, dynamic> _parts = {};

  static final _numberPrefix = RegExp(r'^([٠-٩0-9]+)\.\s*');
  static final _vowelMarks = RegExp(r'[ً-ٰٟ]');
  static final _number = RegExp(r'[0-9]+');
  static const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  static Future<void> load() async {
    final raw = await rootBundle.loadString('assets/data/card_labels.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    _titles = data['titles'] as Map<String, dynamic>;
    _parts = data['badgeParts'] as Map<String, dynamic>;
  }

  static String? _pick(dynamic row, AppLang lang) {
    if (row == null || lang == AppLang.ar) return null;
    final texts = row as List<dynamic>;
    return lang.isBuiltIn
        ? texts[lang.index - 1] as String
        : Translations.of(lang, texts.first as String);
  }

  static String title(String arabic, AppLang lang) {
    final prefix = _numberPrefix.firstMatch(arabic);
    final text = arabic.substring(prefix?.end ?? 0);
    final translated = _pick(_titles[text], lang);
    if (translated == null) return arabic;
    if (prefix == null) return translated;
    final number = prefix.group(1)!.split('').map((d) {
      final i = _arabicDigits.indexOf(d);
      return i < 0 ? d : '$i';
    }).join();
    return '$number. $translated';
  }

  static String badge(String arabic, AppLang lang) {
    if (lang == AppLang.ar) return arabic;
    return arabic.split(' • ').map((part) {
      final numbers =
          _number.allMatches(part).map((m) => m.group(0)!).toList();
      final key =
          part.replaceAll(_vowelMarks, '').replaceAll(_number, '#');
      var translated = _pick(_parts[key], lang);
      if (translated == null) return part;
      for (final n in numbers) {
        translated = translated!.replaceFirst('#', n);
      }
      return translated!;
    }).join(' • ');
  }
}
