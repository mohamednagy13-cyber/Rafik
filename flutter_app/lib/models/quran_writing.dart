import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/app_themes.dart';
import 'quran.dart';

/// The two ways the app can write the Quran. The words are the same; the
/// letter shapes, vowel signs and pause signs differ.
enum QuranScript {
  /// As in the Madinah mushaf.
  uthmani,

  /// As in the mushafs printed in India, Pakistan and Bangladesh.
  indopak,
}

/// The text of the ayat in one script, with the font and end signs that go
/// with it.
abstract class QuranWriting {
  final Quran quran;

  const QuranWriting(this.quran);

  /// The basmala above [sura], or null where there is none or it is an ayah.
  String? basmala(int sura);

  /// The ayah without the sura's basmala.
  String text(int sura, int aya);

  /// The end-of-ayah sign with the number in Arabic digits, after a no-break
  /// space so it never sits alone on a line.
  String sign(int sura, int aya);

  TextStyle style(AppThemeTokens tokens, double fontSize);

  /// Where the text was published.
  String get sourceUrl;

  static const _digits = '٠١٢٣٤٥٦٧٨٩';

  static String _number(int n) =>
      '$n'.split('').map((d) => _digits[int.parse(d)]).join();
}

class UthmaniWriting extends QuranWriting {
  const UthmaniWriting(super.quran);

  @override
  String get sourceUrl => Quran.sourceUrl;

  @override
  String? basmala(int sura) => quran.forDisplay(sura, 1).basmala;

  @override
  String text(int sura, int aya) => quran.forDisplay(sura, aya).text;

  @override
  String sign(int sura, int aya) => '\u00A0۝${QuranWriting._number(aya)}';

  @override
  TextStyle style(AppThemeTokens tokens, double fontSize) =>
      AppThemes.duaTextStyle(tokens, fontSize);
}

class IndoPakWriting extends QuranWriting {
  final IndoPakText _text;

  const IndoPakWriting(super.quran, this._text);

  @override
  String get sourceUrl => 'https://github.com/DigitalKhatt';

  @override
  String? basmala(int sura) =>
      sura == 1 || sura == 9 ? null : _text._ayat.first;

  @override
  String text(int sura, int aya) => _text._ayat[quran.index(sura, aya)];

  @override
  String sign(int sura, int aya) => '\u00A0۝${QuranWriting._number(aya)}'
      '${_text._pauses[quran.index(sura, aya)]}';

  @override
  TextStyle style(AppThemeTokens tokens, double fontSize) =>
      // The font's own spaces are made for printed lines and look closed here.
      AppThemes.duaTextStyle(tokens, fontSize).copyWith(
        fontFamily: 'DigitalKhattIndoPak',
        wordSpacing: fontSize * 0.12,
      );
}

/// The Quran in the IndoPak script, by DigitalKhatt, from
/// assets/data/quran/quran-indopak.txt. See tool/import_indopak.py.
class IndoPakText {
  final List<String> _ayat;

  /// Pause signs that stand on the end sign of each ayah.
  final List<String> _pauses;

  IndoPakText._(this._ayat, this._pauses);

  static Future<IndoPakText> load() async => parse(
        await rootBundle.loadString(
          'assets/data/quran/quran-indopak.txt',
          cache: false,
        ),
      );

  static IndoPakText parse(String file) {
    final ayat = <String>[], pauses = <String>[];
    for (final line in const LineSplitter().convert(file)) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final parts = line.split('|');
      ayat.add(parts[2]);
      pauses.add(parts[3]);
    }
    if (ayat.length != Quran.ayahTotal) {
      throw FormatException(
        'IndoPak: expected ${Quran.ayahTotal} ayat, found ${ayat.length}',
      );
    }
    return IndoPakText._(ayat, pauses);
  }
}
