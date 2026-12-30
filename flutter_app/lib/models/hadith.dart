import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import 'quran_edition.dart';

/// One hadith as HadeethEnc.com publishes it.
class Hadith {
  final AppLang lang;
  final int id;

  /// Its words in short, for a list.
  final String title;
  final String text;

  /// Who recorded it, such as "Agreed upon".
  final String attribution;
  final String grade;

  /// Empty for a few.
  final String explanation;
  final List<String> lessons;

  /// Hard words with their meaning, in Arabic only.
  final List<(String, String)> words;

  Hadith._(this.lang, List<dynamic> json)
    : id = json[0] as int,
      title = json[1] as String,
      text = json[2] as String,
      attribution = json[3] as String,
      grade = json[4] as String,
      explanation = json[5] as String,
      lessons = (json[6] as List).cast(),
      words = [
        for (final word in json[7] as List)
          ((word as List)[0] as String, word[1] as String),
      ];

  Uri get page =>
      Uri.parse('https://hadeethenc.com/${lang.code}/browse/hadith/$id');
}

class HadithTopic {
  final int id;

  /// The topic it is part of; 0 for the seven main ones.
  final int parent;
  final String title;

  /// The ids of its hadiths, those of the topics below it too.
  final List<int> hadiths;

  const HadithTopic(this.id, this.parent, this.title, this.hadiths);
}

/// The hadiths in one language, from tool/import_hadeethenc.py: a line about
/// the book, then a line for each hadith, decoded only when it is read.
class HadithBook {
  final AppLang lang;

  /// The day it was copied from the site.
  final String date;
  final List<HadithTopic> topics;
  final Map<int, int> _rows;
  final List<String> _lines;

  HadithBook._(this.lang, this.date, this.topics, this._rows, this._lines);

  /// The reader's language and the Arabic original.
  static final Map<AppLang, HadithBook> _open = {};

  static HadithBook? ready(AppLang lang) => _open[lang];

  static void forget() => _open.clear();

  static Future<HadithBook> load(AppLang lang) async {
    final open = _open[lang];
    if (open != null) return open;
    final book = parse(
      lang,
      await rootBundle.loadString(
        'assets/data/hadith/${lang.code}.txt',
        cache: false,
      ),
    );
    _open.removeWhere((l, _) => l != AppLang.ar && lang != AppLang.ar);
    return _open[lang] = book;
  }

  static HadithBook parse(AppLang lang, String raw) {
    final lines = raw.trimRight().split('\n');
    final head = jsonDecode(lines.first) as Map<String, dynamic>;
    final ids = (head['ids'] as List).cast<int>();
    if (lines.length != ids.length + 1) {
      throw FormatException('${lang.code}: ${lines.length - 1} hadiths');
    }
    return HadithBook._(
      lang,
      head['date'] as String,
      [
        for (final topic in head['topics'] as List)
          HadithTopic(
            (topic as List)[0] as int,
            topic[1] as int,
            topic[2] as String,
            [for (final row in topic[3] as List) ids[row as int]],
          ),
      ],
      {for (final (row, id) in ids.indexed) id: row},
      lines,
    );
  }

  Iterable<int> get ids => _rows.keys;

  List<HadithTopic> within(int parent) => [
    for (final topic in topics)
      if (topic.parent == parent) topic,
  ];

  Hadith? byId(int id) {
    final row = _rows[id];
    return row == null
        ? null
        : Hadith._(lang, jsonDecode(_lines[row + 1]) as List<dynamic>);
  }

  List<String>? _folded;

  /// Gets the texts ready to be searched, away from the screen's own thread.
  Future<void> prepareSearch() async =>
      _folded ??= await compute(_fold, _lines);

  /// The ids of the hadiths whose words have [query]. Empty until
  /// [prepareSearch] is done.
  List<int> search(String query) {
    final q = QuranEditionText.fold(query);
    final folded = _folded;
    if (folded == null || q.length < 3) return const [];
    return [
      for (final MapEntry(key: id, value: row) in _rows.entries)
        if (folded[row].contains(q)) id,
    ];
  }
}

/// The title and text of each hadith in plain letters.
List<String> _fold(List<String> lines) => [
  for (final line in lines.skip(1))
    if (jsonDecode(line) case final List<dynamic> hadith)
      QuranEditionText.fold('${hadith[1]} ${hadith[2]}'),
];
