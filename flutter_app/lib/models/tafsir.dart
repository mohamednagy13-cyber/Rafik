import 'dart:convert';

import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import 'quran.dart';

/// One tafsir for each language: Al-Mukhtasar, or as-Sa'di's in Urdu, which
/// Al-Mukhtasar is not in.
enum TafsirBook {
  ar(
    'arabic_mokhtasar',
    AppLang.ar,
    'المختصر في تفسير القرآن الكريم',
    'مركز تفسير للدراسات القرآنية',
  ),
  en('english_mokhtasar', AppLang.en, 'Al-Mukhtasar'),
  ur(
    'urdu_saadi',
    AppLang.ur,
    'تفسیر السعدی',
    'Abdur-Rahman ibn Nasir As-Sa‘di',
  ),
  id('indonesian_mokhtasar', AppLang.id, 'Al-Mukhtasar'),
  tr('turkish_mokhtasar', AppLang.tr, 'el-Muhtasar'),
  fr('french_mokhtasar', AppLang.fr, 'Al-Mukhtasar'),
  bn('bengali_mokhtasar', AppLang.bn, 'আল-মুখতাসার'),
  hi('hindi_mokhtasar', AppLang.hi, 'अल-मुख़्तसर');

  const TafsirBook(
    this.key,
    this.lang,
    this.title, [
    this.publisher = 'Tafsir Center for Quranic Studies',
  ]);

  /// Its name on QuranEnc.com, and its file name here.
  final String key;
  final AppLang lang;
  final String title;
  final String publisher;

  /// "As-Siraj fi Bayan Gharib al-Quran": difficult words, in Arabic only.
  static const words = 'arabic_seraj';
  static const wordsTitle = 'السراج في بيان غريب القرآن';

  /// The tafsir in [lang]. There is none in Malay that an app may publish, so
  /// its readers get the one in the closest language, Indonesian.
  static TafsirBook forLang(AppLang lang) =>
      values.firstWhere((b) => b.lang == lang, orElse: () => id);

  static TafsirBook? fromKey(String? key) =>
      values.where((b) => b.key == key).firstOrNull;
}

/// A book with one text for each ayah, written by tool/import_tafsir.py: a line
/// about the book, then a line for each ayah, decoded only when it is read.
class LineBook {
  final String version;

  /// The site it is from, as readers know it.
  final String site;
  final List<String> _lines;

  LineBook._(this.version, this.site, this._lines);

  /// The two last opened: a tafsir and the word meanings.
  static final Map<String, LineBook> _open = {};

  static LineBook? ready(String key) => _open[key];

  static void forget() => _open.clear();

  static Future<LineBook> load(String key) async {
    final open = _open[key];
    if (open != null) return open;
    final book = parse(
      key,
      await rootBundle.loadString(
        'assets/data/quran/tafsir/$key.txt',
        cache: false,
      ),
    );
    if (_open.length > 1) _open.remove(_open.keys.first);
    return _open[key] = book;
  }

  static LineBook parse(String key, String raw) {
    final lines = raw.trimRight().split('\n');
    if (lines.length != Quran.ayahTotal + 1) {
      throw FormatException('$key: ${lines.length - 1} ayat');
    }
    final head = jsonDecode(lines.first) as Map<String, dynamic>;
    final host = Uri.parse(head['source'] as String).host;
    return LineBook._(
      head['version'] as String,
      host == 'quranenc.com' ? 'QuranEnc.com' : host,
      lines,
    );
  }

  /// The ayah whose text is shown for this one: itself, or another in its
  /// passage where the book has no separate text for it.
  int source(int index) => switch (jsonDecode(_lines[index + 1])) {
    final int other => other,
    _ => index,
  };

  /// Exactly as published; empty where the book has nothing on the ayah.
  String text(int index) => jsonDecode(_lines[source(index) + 1]) as String;
}
