import 'package:flutter/foundation.dart' show kReleaseMode;

import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import 'dua_card.dart';
import 'holy_places.dart' show LocalText;

/// One place a dua comes from: `muslim:2720`, `quran:2:201` or, where the
/// number is not known, only `hakim`.
class DuaReference {
  final String collection;
  final String number;

  DuaReference(String key)
      : collection = key.split(':').first,
        number = key.contains(':') ? key.substring(key.indexOf(':') + 1) : '';

  bool get isQuran => collection == 'quran';

  /// The books sunnah.com has under the same numbers.
  static const _onSunnahCom = {
    'bukhari',
    'muslim',
    'abudawud',
    'tirmidhi',
    'nasai',
    'ibnmajah',
  };

  Uri? get url {
    if (isQuran) {
      return Uri.parse('https://quran.com/${number.replaceFirst(':', '/')}');
    }
    if (number.isEmpty || !_onSunnahCom.contains(collection)) return null;
    return Uri.parse('https://sunnah.com/$collection:$number');
  }

  String label(AppLang lang) {
    final name = isQuran
        ? lang.l10n.sourceQuran
        : DuaAbout.collections[collection]?.of(lang) ?? collection;
    return number.isEmpty ? name : '$name $number';
  }
}

/// Where a dua comes from and what its note says in each language, with the
/// reviewers' approvals. Read from dua_notes.json.
class DuaAbout {
  final String type;
  final List<String> refs;

  /// The chain of narration is weak.
  final bool weak;

  /// The note in every language but Arabic, which is the card's own hint.
  final Map<String, String> notes;

  /// The wording each language's reviewer approved, by language code.
  final Map<String, String> approved;

  DuaAbout({
    required this.type,
    this.refs = const [],
    this.weak = false,
    this.notes = const {},
    this.approved = const {},
  });

  factory DuaAbout.fromJson(Map<String, dynamic> json) => DuaAbout(
        type: json['type'] as String,
        refs: (json['refs'] as List).cast<String>(),
        weak: json['weak'] as bool? ?? false,
        notes: (json['note'] as Map<String, dynamic>).cast<String, String>(),
        approved: {
          for (final MapEntry(:key, :value)
              in (json['review'] as Map<String, dynamic>).entries)
            key: (value as Map<String, dynamic>)['text'] as String,
        },
      );

  /// Names of the hadith books, by the key used in [refs].
  static Map<String, LocalText> collections = const {};

  static void loadCollections(Map<String, dynamic> json) => collections = {
        for (final MapEntry(:key, :value) in json.entries)
          key: LocalText(
            ar: value['ar'] as String,
            en: value['en'] as String,
            ur: value['ur'] as String,
            id: value['id'] as String,
          ),
      };

  /// True shows what no reviewer has approved yet, marked as a draft. Off in
  /// release builds unless made with DUA_DRAFTS=true. Only tests set it.
  static bool showDrafts =
      const bool.fromEnvironment('DUA_DRAFTS', defaultValue: !kReleaseMode);

  List<DuaReference> get references => [for (final r in refs) DuaReference(r)];

  /// What a reviewer reads and approves in one language. The review scripts
  /// build the same text (content_review/dua_review.py).
  String wording(DuaCard card, AppLang lang) {
    if (lang == AppLang.ar) {
      return [
        card.title,
        if (card.duaMorning != null) card.duaMorning!,
        if (card.duaEvening != null) card.duaEvening!,
        if (card.duaMorning == null) card.dua,
        card.hint,
        [type, ...refs, if (weak) 'weak'].join(' '),
      ].join('\n');
    }
    return [
      if (card.section.isDaily) ...[
        CardLabels.title(card.title, lang),
        card.translationIn(lang) ?? '',
      ],
      notes[lang.code] ?? '',
    ].join('\n');
  }

  final Set<AppLang> _approvedLanguages = {};

  /// Compares the approvals with [card] once, when it is read. Approval takes a
  /// scholar in Arabic and, for another language, a reader of that language
  /// too. Changing the text afterwards cancels it.
  void check(DuaCard card) {
    bool same(AppLang lang) => approved[lang.code] == wording(card, lang);
    _approvedLanguages.clear();
    if (!same(AppLang.ar)) return;
    _approvedLanguages.addAll(AppLang.values.where(same));
  }

  bool approvedIn(AppLang lang) => _approvedLanguages.contains(lang);
}
