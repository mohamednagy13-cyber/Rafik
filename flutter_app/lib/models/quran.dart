import 'dart:convert';

import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';

/// One sura's details from Tanzil's metadata.
class QuranSura {
  final int number;
  final int ayahCount;

  /// Position of ayah 1 among all 6,236 ayat, counting from 0.
  final int start;
  final String nameArabic;
  final String nameLatin;
  final String nameEnglish;
  final bool meccan;

  const QuranSura({
    required this.number,
    required this.ayahCount,
    required this.start,
    required this.nameArabic,
    required this.nameLatin,
    required this.nameEnglish,
    required this.meccan,
  });

  /// Arabic script for Arabic and Urdu readers, Latin letters otherwise.
  String name(AppLang lang) => lang.isRtl ? nameArabic : nameLatin;

  /// Whether [query] is its number or part of one of its names.
  bool matches(String query) {
    final latin = Quran.latinKey(query);
    final folded = Quran.normalize(query).toLowerCase();
    return '$number' == Quran.westernDigits(query.trim()) ||
        Quran.normalize(nameArabic).contains(folded) ||
        (latin.isNotEmpty && Quran.latinKey(nameLatin).contains(latin)) ||
        nameEnglish.toLowerCase().contains(folded);
  }
}

class AyahRef {
  final int sura;
  final int aya;

  const AyahRef(this.sura, this.aya);

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.sura == sura && other.aya == aya;

  @override
  int get hashCode => Object.hash(sura, aya);

  @override
  String toString() => '$sura:$aya';
}

/// The Quran text from the Tanzil Project (tanzil.net), shipped unchanged in
/// assets/data/quran with its copyright notice. Nothing here edits a letter.
class Quran {
  static const int ayahTotal = 6236;

  /// Pages of the Madinah mushaf.
  static const int pageTotal = 604;
  static const String sourceUrl = 'https://tanzil.net';

  final List<QuranSura> suras;
  final List<String> _uthmani;
  final List<String> _plain;
  final List<int> _juzStarts;
  final Set<int> _sajdas;
  final List<int> _pageStarts;

  Quran._(this.suras, this._uthmani, this._plain, this._juzStarts,
      this._sajdas, this._pageStarts);

  static Quran? _loaded;

  static Future<Quran> load() async {
    final cached = _loaded;
    if (cached != null) return cached;
    final files = await Future.wait([
      rootBundle.loadString('assets/data/quran/quran-uthmani.txt'),
      rootBundle.loadString('assets/data/quran/quran-simple-clean.txt'),
      rootBundle.loadString('assets/data/quran/quran-meta.json'),
    ]);
    return _loaded = parse(
      uthmani: files[0],
      simpleClean: files[1],
      metaJson: files[2],
    );
  }

  static List<String> _verses(String file) {
    final out = <String>[];
    for (final line in const LineSplitter().convert(file)) {
      if (line.isEmpty || line.startsWith('#')) continue;
      // sura|aya|text: the text itself never contains '|'.
      out.add(line.substring(line.indexOf('|', line.indexOf('|') + 1) + 1));
    }
    if (out.length != ayahTotal) {
      throw FormatException('Expected $ayahTotal ayat, found ${out.length}');
    }
    return out;
  }

  static Quran parse({
    required String uthmani,
    required String simpleClean,
    required String metaJson,
  }) {
    final meta = jsonDecode(metaJson) as Map<String, dynamic>;
    final rawSuras = meta['suras'] as List<dynamic>;
    final suras = [
      for (var i = 0; i < rawSuras.length; i++)
        QuranSura(
          number: i + 1,
          ayahCount: rawSuras[i]['ayas'] as int,
          start: rawSuras[i]['start'] as int,
          nameArabic: rawSuras[i]['name'] as String,
          nameLatin: rawSuras[i]['tname'] as String,
          nameEnglish: rawSuras[i]['ename'] as String,
          meccan: rawSuras[i]['type'] == 'Meccan',
        ),
    ];
    final quran = Quran._(suras, _verses(uthmani), _verses(simpleClean), [],
        <int>{}, []);
    for (final j in meta['juzs'] as List<dynamic>) {
      quran._juzStarts.add(quran.index(j[0] as int, j[1] as int));
    }
    for (final s in meta['sajdas'] as List<dynamic>) {
      quran._sajdas.add(quran.index(s[0] as int, s[1] as int));
    }
    for (final p in meta['pages'] as List<dynamic>) {
      quran._pageStarts.add(quran.index(p[0] as int, p[1] as int));
    }
    return quran;
  }

  QuranSura sura(int number) => suras[number - 1];

  /// A place to show the reader, such as "Al-Baqara 2:142".
  String place(AyahRef ref, AppLang lang) =>
      '${sura(ref.sura).name(lang)} ${ref.sura}:${ref.aya}';

  int index(int sura, int aya) => suras[sura - 1].start + aya - 1;

  AyahRef ref(int index) {
    var low = 0, high = suras.length - 1;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (suras[mid].start <= index) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return AyahRef(low + 1, index - suras[low].start + 1);
  }

  /// Exactly as published.
  String text(int sura, int aya) => _uthmani[index(sura, aya)];

  bool isSajda(int sura, int aya) => _sajdas.contains(index(sura, aya));

  /// Juz (1 to 30) that the ayah at [index] belongs to.
  int juzOf(int index) {
    var juz = 1;
    while (juz < 30 && _juzStarts[juz] <= index) {
      juz++;
    }
    return juz;
  }

  /// First ayah of [juz] (1 to 30), as a position among all ayat.
  int juzStart(int juz) => _juzStarts[juz - 1];

  /// Page of the Madinah mushaf (1 to 604) on which the ayah at [index] starts.
  int pageOf(int index) {
    var low = 0, high = _pageStarts.length - 1;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (_pageStarts[mid] <= index) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low + 1;
  }

  /// First ayah of [page] (1 to 604), as a position among all ayat.
  int pageStart(int page) => _pageStarts[page - 1];

  /// The ayat of [sura] from [from] to [to] in runs that end where the mushaf
  /// turns a page.
  List<({int from, int to, int page})> pageRuns(int sura, int from, int to) {
    final runs = <({int from, int to, int page})>[];
    var aya = from;
    while (aya <= to) {
      final page = pageOf(index(sura, aya));
      var last = to;
      if (page < pageTotal) {
        final next = ref(pageStart(page + 1));
        if (next.sura == sura && next.aya <= to) last = next.aya - 1;
      }
      runs.add((from: aya, to: last, page: page));
      aya = last + 1;
    }
    return runs;
  }

  /// How far [count] ayat from the start reach, in juz (0 to 30). Juz are
  /// close in length but not in ayat, so this is fairer than an ayah count.
  double juzProgress(int count) {
    if (count <= 0) return 0;
    if (count >= ayahTotal) return 30;
    final juz = juzOf(count);
    final from = juzStart(juz);
    final to = juz < 30 ? juzStart(juz + 1) : ayahTotal;
    return juz - 1 + (count - from) / (to - from);
  }

  /// Tanzil places the sura's basmala before ayah 1 of every sura except 1
  /// and 9. The reader shows it as a heading, so the ayah is split into the
  /// basmala (its first four words) and the rest, without changing either.
  ({String? basmala, String text}) forDisplay(int sura, int aya) {
    final full = text(sura, aya);
    if (aya != 1 || sura == 1 || sura == 9) {
      return (basmala: null, text: full);
    }
    var cut = -1;
    for (var i = 0; i < 4; i++) {
      cut = full.indexOf(' ', cut + 1);
      if (cut < 0) return (basmala: null, text: full);
    }
    return (basmala: full.substring(0, cut), text: full.substring(cut + 1));
  }

  static final _marks =
      RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]');

  /// For matching only: letters without marks and with one form of alef.
  static String normalize(String text) => text
      .replaceAll(_marks, '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp('[ؤئ]'), 'ء')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// For matching Latin sura names typed in different spellings: "Fatiha",
  /// "Fatihah" and Tanzil's "Al-Faatiha" share "fatiha"; "Yasin" matches
  /// "Yaseen".
  static String latinKey(String text) {
    var key = text
        .toLowerCase()
        .replaceAll(RegExp('[^a-z]'), '')
        .replaceAll('ee', 'i')
        .replaceAll('oo', 'u')
        .replaceAllMapped(RegExp(r'(.)\1+'), (m) => m[1]!);
    if (key.length > 3 && key.endsWith('h')) {
      key = key.substring(0, key.length - 1);
    }
    return key;
  }

  /// Arabic-Indic and Persian digits as 0 to 9, for sura numbers.
  static String westernDigits(String text) => text.replaceAllMapped(
        RegExp('[٠-٩۰-۹]'),
        (m) => '${'٠١٢٣٤٥٦٧٨٩۰۱۲۳۴۵۶۷۸۹'.indexOf(m[0]!) % 10}',
      );

  List<String>? _normalizedPlain;

  /// Positions of ayat containing [query] (Arabic letters, marks ignored).
  List<int> search(String query, {int limit = 50}) {
    final q = normalize(query);
    if (q.length < 2) return const [];
    final plain = _normalizedPlain ??= _plain.map(normalize).toList();
    final hits = <int>[];
    for (var i = 0; i < plain.length && hits.length < limit; i++) {
      if (plain[i].contains(q)) hits.add(i);
    }
    return hits;
  }

  /// The plain (simple-clean) text of a range of ayat, for checks and search.
  String plainRange(int sura, int fromAya, int toAya) => [
        for (var a = fromAya; a <= toAya; a++) _plain[index(sura, a)],
      ].join(' ');
}
