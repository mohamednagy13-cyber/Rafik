import 'dart:convert';

import '../l10n/app_lang.dart';
import 'guidance.dart' show kShowUnderReview;
import 'quran.dart';

/// How the text beside a name carries it.
enum NameFound {
  /// The name itself is in the text.
  name,

  /// Only its meaning is, for example as a verb.
  sense,
}

/// One of the names in the list of Jami at-Tirmidhi.
class DivineName {
  final int number;
  final String arabic;
  final String latin;

  /// `quran:2:255`, `bukhari:1120`, or null where no text was found.
  final String? ref;
  final NameFound? found;

  /// The spelling in the ayah where it is not the usual one.
  final String? written;
  final Map<String, String> _meaning;

  /// The wording each language's reviewer approved, by language code.
  final Map<String, String> _approved;

  DivineName.fromJson(this.number, Map<String, dynamic> json)
    : arabic = json['arabic'] as String,
      latin = json['latin'] as String,
      ref = json['ref'] as String?,
      found = NameFound.values.asNameMap()[json['found']],
      written = json['written'] as String?,
      _meaning = (json['meaning'] as Map<String, dynamic>).cast(),
      _approved = {
        for (final MapEntry(:key, :value)
            in (json['review'] as Map<String, dynamic>).entries)
          key: (value as Map<String, dynamic>)['text'] as String,
      };

  String meaning(AppLang lang) => _meaning[lang.code]!;

  AyahRef? get ayah => switch (ref?.split(':')) {
    ['quran', final sura, final aya] => AyahRef(
      int.parse(sura),
      int.parse(aya),
    ),
    _ => null,
  };

  /// What a reviewer approves: in Arabic the name and its text too.
  /// content_review/names_review.py writes the same.
  String wording(AppLang lang) => lang == AppLang.ar
      ? '$arabic\n${meaning(lang)}\n${ref ?? '-'} ${found?.name ?? '-'}'
      : meaning(lang);

  /// By a scholar in Arabic and, for another language, a reader of it.
  /// Changing the text afterwards cancels the approval.
  bool approvedIn(AppLang lang) =>
      _approved['ar'] == wording(AppLang.ar) &&
      _approved[lang.code] == wording(lang);
}

/// The 99 Names from assets/data/names.json.
class DivineNames {
  final List<DivineName> _all;

  /// Whether names still waiting for review are shown.
  final bool drafts;

  const DivineNames.empty() : _all = const [], drafts = false;

  DivineNames.parse(String raw, {this.drafts = kShowUnderReview})
    : _all = [
        for (final (i, name)
            in ((jsonDecode(raw) as Map<String, dynamic>)['names'] as List)
                .indexed)
          DivineName.fromJson(i + 1, name as Map<String, dynamic>),
      ];

  bool reviewedIn(AppLang lang) => _all.every((n) => n.approvedIn(lang));

  /// All of them, or none: a list with gaps would not be the 99 Names.
  List<DivineName> visible(AppLang lang) =>
      drafts || reviewedIn(lang) ? _all : const [];
}
