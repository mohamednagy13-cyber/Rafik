import 'package:flutter/services.dart';

import 'quran.dart';

/// Part of a line that belongs to one ayah: [start] to [end] in the line's
/// text, the ayah's number sign included.
typedef AyahPart = ({int index, int start, int end});

sealed class MushafLine {
  const MushafLine();
}

/// The heading that opens a sura.
class SuraLine extends MushafLine {
  final int sura;

  const SuraLine(this.sura);
}

class BasmalaLine extends MushafLine {
  final String text;

  const BasmalaLine(this.text);
}

class TextLine extends MushafLine {
  final String text;

  /// In reading order; they cover the whole text.
  final List<AyahPart> parts;

  /// Share of the full width when the line is centred, or null when it runs
  /// from edge to edge.
  final double? width;

  const TextLine(this.text, this.parts, this.width);
}

/// The Madinah mushaf page by page and line by line, as printed since 1441 AH.
/// Written by tool/import_mushaf.py, which checks it against the Tanzil text.
class Mushaf {
  /// Drawn with this family only: the text uses its spelling of some letters.
  static const String fontFamily = 'NewMadina';

  final Quran quran;
  final List<String> _raw;
  final List<List<MushafLine>?> _pages;

  Mushaf._(this.quran, this._raw)
      : _pages = List.filled(_raw.length, null);

  static Mushaf? _loaded;

  /// The mushaf, if it has been opened before: lets a screen draw it at once.
  static Mushaf? get ready => _loaded;

  static Future<Mushaf> load(Quran quran) async => _loaded ??= parse(
        quran,
        await rootBundle.loadString(
          'assets/data/quran/mushaf-1441.txt',
          cache: false,
        ),
      );

  static Mushaf parse(Quran quran, String file) {
    final raw = [
      for (final line in file.split('\n'))
        if (line.isNotEmpty && !line.startsWith('#')) line,
    ];
    if (raw.length != Quran.pageTotal) {
      throw FormatException(
        'Expected ${Quran.pageTotal} pages, found ${raw.length}',
      );
    }
    return Mushaf._(quran, raw);
  }

  static const String _ayahSign = '۝';

  late final String _basmala = () {
    final first = _parse(1)[1] as TextLine;
    return first.text.substring(0, first.text.indexOf(' $_ayahSign'));
  }();

  /// The lines of [number] (1 to 604).
  List<MushafLine> page(int number) =>
      _pages[number - 1] ??= _parse(number);

  List<MushafLine> _parse(int number) {
    // Every page of this print starts with a new ayah.
    var ayah = quran.pageStart(number);
    final lines = <MushafLine>[];
    for (var text in _raw[number - 1].split('|')) {
      if (text == 'b') {
        lines.add(BasmalaLine(_basmala));
        continue;
      }
      if (text.startsWith('s')) {
        lines.add(SuraLine(int.parse(text.substring(1))));
        continue;
      }
      double? width;
      if (text.startsWith('~')) {
        final close = text.indexOf('~', 1);
        width = double.parse(text.substring(1, close));
        text = text.substring(close + 1);
      }
      final parts = <AyahPart>[];
      var from = 0;
      while (from < text.length) {
        final sign = text.indexOf(_ayahSign, from);
        final space = sign < 0 ? -1 : text.indexOf(' ', sign);
        final to = space < 0 ? text.length : space + 1;
        parts.add((index: ayah, start: from, end: to));
        if (sign >= 0) ayah++;
        from = to;
      }
      lines.add(TextLine(text, parts, width));
    }
    return lines;
  }
}
