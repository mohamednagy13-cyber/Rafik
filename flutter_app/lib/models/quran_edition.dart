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
  kemenag('indonesian_affairs', AppLang.id, 'Kementerian Agama RI', ''),
  // Known in Turkey as the Diyanet Vakfı translation.
  ozek('turkish_shahin', AppLang.tr, 'Dr. Ali Özek ve Diğer İlim İnsanları', ''),
  maach('french_rashid', AppLang.fr, 'Rachid Maach', ''),
  rowwad('bengali_rwwad', AppLang.bn, 'রুওয়াদ অনুবাদ সেন্টার', ''),
  omari('hindi_omari', AppLang.hi, 'अज़ीज़ुल हक़ उमरी', ''),
  basmeih(
    'malay_basmeih',
    AppLang.ms,
    'Abdullah Muhammad Basmeih',
    '',
    site: 'tanzil.net',
    url: 'https://tanzil.net/trans/',
  ),
  muyassar(
    'arabic_moyassar',
    AppLang.ar,
    'التفسير الميسر',
    'مجمع الملك فهد لطباعة المصحف الشريف',
  );

  const QuranEdition(
    this.key,
    this.lang,
    this.title,
    this.publisher, {
    this.site = 'QuranEnc.com',
    this.url = 'https://quranenc.com',
  });

  /// Its file name here and, for most, its name on QuranEnc.com.
  final String key;
  final AppLang lang;
  final String title;

  /// Named beside the title where the two differ.
  final String publisher;

  /// Where the text was published, to be named wherever it is shown.
  final String site;
  final String url;

  bool get isTafsir => this == muyassar;

  String get credit => publisher.isEmpty
      ? title
      : '$title${lang == AppLang.ar ? '،' : ','} $publisher';

  static QuranEdition forLang(AppLang lang) =>
      values.firstWhere((e) => e.lang == lang);

  static QuranEdition? fromKey(String? key) {
    for (final e in values) {
      if (e.key == key) return e;
    }
    return null;
  }
}

/// An edition's text, shipped unchanged in assets/data/quran/editions by
/// tool/import_quranenc.py or tool/import_tanzil_translation.py.
class QuranEditionText {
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

  /// Letters that not everybody types: Latin ones with the signs of names such
  /// as "Allāh", accents, the dots below Hindi and Bengali letters, and the
  /// joined Arabic shapes left in the Urdu text.
  static const Map<String, String> _plain = {
    'ā': 'a', 'ī': 'i', 'ū': 'u', 'ḥ': 'h', 'ṣ': 's', 'ṡ': 's', //
    'ḍ': 'd', 'ṭ': 't', 'ẓ': 'z', 'ż': 'z', '’': "'", '‘': "'", //
    'ʿ': '', '\u00AD': '', //
    'à': 'a', 'â': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
    'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'û': 'u', 'ù': 'u', 'ü': 'u', //
    // "İ" in lower case is an i and a dot of its own.
    'ş': 's', 'ğ': 'g', 'ı': 'i', '\u0307': '', //
    '\u093C': '', '\u0958': 'क', '\u0959': 'ख', '\u095A': 'ग', //
    '\u095B': 'ज', '\u095C': 'ड', '\u095D': 'ढ', '\u095E': 'फ', //
    '\u09BC': '', '\u09DC': 'ড', '\u09DD': 'ঢ', '\u09DF': 'য', //
    '\uFEFB': 'لا', '\uFEC7': 'ظ', '\uFEC6': 'ظ', '\uFE9B': 'ث', //
    '\uFE9A': 'ث', '\uFECE': 'غ', '\uFB57': 'پ', '\uFB8A': 'ژ', //
    '\uFE82': 'آ', '\uFEA6': 'خ', //
  };
  static final RegExp _signed = RegExp('[${_plain.keys.join()}]');

  /// Lower case, in plain letters, without footnote numbers.
  static String fold(String text) {
    final out = text
        .toLowerCase()
        .replaceAll(RegExp(r'\[[\d০-৯]+\]'), '')
        .replaceAllMapped(_signed, (m) => _plain[m[0]]!);
    return Quran.normalize(out);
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
