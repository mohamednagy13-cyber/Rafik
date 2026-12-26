import 'dart:convert';

import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import 'quran.dart';

/// A translation of the meaning, or the short Arabic tafsir.
enum QuranEdition {
  saheeh(
    'english_saheeh',
    AppLang.en,
    'Saheeh International',
    'Noor International Center',
  ),
  junagarhi('urdu_junagarhi', AppLang.ur, 'مولانا محمد جوناگڑھی', ''),
  kemenag(
    'indonesian_affairs',
    AppLang.id,
    'Kementerian Agama RI',
    '',
  ),
  muyassar('arabic_moyassar', AppLang.ar, 'التفسير الميسر', '');

  const QuranEdition(this.key, this.lang, this.title, this.publisher);

  /// The edition's name on QuranEnc.com, and its file name here.
  final String key;
  final AppLang lang;
  final String title;

  /// Named beside the title where the two differ.
  final String publisher;

  bool get isTafsir => this == muyassar;

  String get credit => publisher.isEmpty ? title : '$title, $publisher';

  static QuranEdition forLang(AppLang lang) =>
      values.firstWhere((e) => e.lang == lang);

  static QuranEdition? fromKey(String? key) {
    for (final e in values) {
      if (e.key == key) return e;
    }
    return null;
  }
}

/// An edition's text from QuranEnc.com, shipped unchanged in
/// assets/data/quran/editions by tool/import_quranenc.py.
class QuranEditionText {
  static const String sourceUrl = 'https://quranenc.com';

  final QuranEdition edition;
  final String version;
  final List<String> _texts;
  final List<String> _notes;

  QuranEditionText._(this.edition, this.version, this._texts, this._notes);

  // One at a time: a reader uses one edition, and each is a megabyte or more.
  static QuranEditionText? _loaded;

  /// The edition last loaded, if it is this one: lets a screen draw it at once.
  static QuranEditionText? ready(QuranEdition edition) =>
      _loaded?.edition == edition ? _loaded : null;

  static Future<QuranEditionText> load(QuranEdition edition) async {
    final cached = ready(edition);
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(
      'assets/data/quran/editions/${edition.key}.json',
      cache: false,
    );
    return _loaded = parse(edition, raw);
  }

  static QuranEditionText parse(QuranEdition edition, String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final ayat = json['ayat'] as List<dynamic>;
    if (ayat.length != Quran.ayahTotal) {
      throw FormatException(
        '${edition.key}: expected ${Quran.ayahTotal} ayat, '
        'found ${ayat.length}',
      );
    }
    return QuranEditionText._(
      edition,
      json['version'] as String,
      [for (final a in ayat) (a as List<dynamic>)[0] as String],
      [for (final a in ayat) (a as List<dynamic>)[1] as String],
    );
  }

  /// The meaning of the ayah at [index] among all ayat, exactly as published.
  String text(int index) => _texts[index];

  /// Its footnotes, or an empty text.
  String notes(int index) => _notes[index];

  List<String>? _folded;

  /// Lower case, without the long-vowel signs of names such as "Allāh", and
  /// without footnote numbers.
  static String fold(String text) {
    final out = text.toLowerCase().replaceAll(RegExp(r'\[\d+\]'), '');
    return Quran.normalize(out)
        .replaceAll('ā', 'a')
        .replaceAll('ī', 'i')
        .replaceAll('ū', 'u')
        .replaceAll('ḥ', 'h')
        .replaceAll('ṣ', 's')
        .replaceAll('ḍ', 'd')
        .replaceAll('ṭ', 't')
        .replaceAll('’', "'");
  }

  /// Positions of ayat whose meaning contains [query].
  List<int> search(String query, {int limit = 50}) {
    final q = fold(query);
    // Two letters match almost every ayah.
    if (q.length < 3) return const [];
    final folded = _folded ??= _texts.map(fold).toList();
    final hits = <int>[];
    for (var i = 0; i < folded.length && hits.length < limit; i++) {
      if (folded[i].contains(q)) hits.add(i);
    }
    return hits;
  }
}
