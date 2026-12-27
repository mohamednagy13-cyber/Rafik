import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import 'dua_about.dart';
import '../l10n/translations.dart';
import 'quran_edition.dart';

enum DuaSection {
  umrah,
  adhkar,
  quran,
  sunnah,
  family,
  kinship,
  friends,
  ummahDeceased,
  sleep,
  travel,
  food,
  fasting,
}

enum AdhkarTimeMode { morning, afterPrayer, evening }

/// The language of the meaning under a dua, or [off].
enum TranslationLang {
  off(null),
  en(AppLang.en),
  ur(AppLang.ur),
  id(AppLang.id),
  tr(AppLang.tr),
  fr(AppLang.fr),
  bn(AppLang.bn),
  hi(AppLang.hi),
  ms(AppLang.ms);

  const TranslationLang(this.appLang);

  final AppLang? appLang;

  /// The translation that goes with an interface language. Arabic needs none.
  static TranslationLang matching(AppLang lang) =>
      values.firstWhere((t) => t.appLang == lang, orElse: () => off);
}

/// Guide content follows the chosen translation, else the interface language.
AppLang guideLang(AppLang ui, TranslationLang translation) =>
    translation.appLang ?? ui;

extension TranslationLangMeta on TranslationLang {
  String get code => name;

  String label(AppLocalizations l10n) =>
      appLang?.nativeName ?? l10n.translationOff;

  /// Whose translation the Quran cards quote.
  String? get quranSource => switch (this) {
        TranslationLang.off => null,
        TranslationLang.en => 'Saheeh International',
        TranslationLang.ur => 'مولانا فتح محمد جالندھری',
        TranslationLang.id => 'Kementerian Agama RI',
        _ => switch (QuranEdition.forLang(appLang!)) {
            final edition => '${edition.credit} (${edition.site})',
          },
      };

  String get shortCode =>
      this == TranslationLang.ur ? 'اردو' : name.toUpperCase();

  TextDirection get direction => appLang?.direction ?? TextDirection.ltr;

  static TranslationLang fromCode(String? code) =>
      TranslationLang.values.firstWhere(
        (v) => v.code == code,
        orElse: () => TranslationLang.off,
      );
}

extension DuaSectionMeta on DuaSection {
  String get jsonKey {
    switch (this) {
      case DuaSection.umrah:
        return 'umrah';
      case DuaSection.adhkar:
        return 'adhkar';
      case DuaSection.quran:
        return 'quran';
      case DuaSection.sunnah:
        return 'sunnah';
      case DuaSection.family:
        return 'family';
      case DuaSection.kinship:
        return 'kinship';
      case DuaSection.friends:
        return 'friends';
      case DuaSection.ummahDeceased:
        return 'ummahDeceased';
      case DuaSection.sleep:
        return 'sleep';
      case DuaSection.travel:
        return 'travel';
      case DuaSection.food:
        return 'food';
      case DuaSection.fasting:
        return 'fasting';
    }
  }

  IconData get icon {
    switch (this) {
      case DuaSection.umrah:
        return Icons.mosque_outlined;
      case DuaSection.adhkar:
        return Icons.wb_twilight_rounded;
      case DuaSection.quran:
        return Icons.menu_book_rounded;
      case DuaSection.sunnah:
        return Icons.auto_awesome_outlined;
      case DuaSection.family:
        return Icons.family_restroom_rounded;
      case DuaSection.kinship:
        return Icons.diversity_3_rounded;
      case DuaSection.friends:
        return Icons.handshake_outlined;
      case DuaSection.ummahDeceased:
        return Icons.public_rounded;
      case DuaSection.sleep:
        return Icons.bedtime_outlined;
      case DuaSection.travel:
        return Icons.luggage_outlined;
      case DuaSection.food:
        return Icons.restaurant_rounded;
      case DuaSection.fasting:
        return Icons.nights_stay_outlined;
    }
  }

  IconData get activeIcon {
    switch (this) {
      case DuaSection.umrah:
        return Icons.mosque_rounded;
      case DuaSection.adhkar:
        return Icons.wb_sunny_rounded;
      case DuaSection.quran:
        return Icons.menu_book_rounded;
      case DuaSection.sunnah:
        return Icons.auto_awesome_rounded;
      case DuaSection.family:
        return Icons.family_restroom_rounded;
      case DuaSection.kinship:
        return Icons.diversity_3_rounded;
      case DuaSection.friends:
        return Icons.handshake_rounded;
      case DuaSection.ummahDeceased:
        return Icons.public_rounded;
      case DuaSection.sleep:
        return Icons.bedtime_rounded;
      case DuaSection.travel:
        return Icons.luggage_rounded;
      case DuaSection.food:
        return Icons.restaurant_rounded;
      case DuaSection.fasting:
        return Icons.nights_stay_rounded;
    }
  }

  /// Added in December 2026 from daily_duas.json. Its cards stay out of
  /// release builds until they are reviewed.
  bool get isDaily => switch (this) {
    DuaSection.sleep ||
    DuaSection.travel ||
    DuaSection.food ||
    DuaSection.fasting => true,
    _ => false,
  };

  static DuaSection? fromKey(String? key) {
    for (final s in DuaSection.values) {
      if (s.jsonKey == key) return s;
    }
    return null;
  }
}

class SubFilterOption {
  final String id;
  final String labelAr;
  final String labelEn;
  final String labelUr;
  final String labelId;

  const SubFilterOption({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.labelUr,
    required this.labelId,
  });

  String label(AppLang lang) =>
      lang.pick(ar: labelAr, en: labelEn, ur: labelUr, id: labelId);
}

class DuaCard {
  final String keyId;
  final DuaSection section;
  final String title;
  final String badge;
  final String dua;
  final String speech;
  final String hint;
  final int? surahNum;
  final int? startAyah;
  final int? endAyah;
  final int repeat;
  final String? subCat;
  final String? timeOfDay;
  final String? titleMorning;
  final String? titleEvening;
  final String? duaMorning;
  final String? duaEvening;
  final String? speechMorning;
  final String? speechEvening;
  final String? audioId;
  final String? audioIdMorning;
  final String? audioIdEvening;
  final String? tr;
  final String? en;
  final String? ur;
  final String? idTrans;
  final String? trMorning;
  final String? trEvening;
  final String? enMorning;
  final String? enEvening;
  final String? urMorning;
  final String? urEvening;
  final String? idMorning;
  final String? idEvening;
  final String? transSource;

  /// Set only after a qualified reviewer has approved it (see content_review/).
  /// One of `quran`, `hadith`, `athar`, `general`.
  final String? sourceType;
  final String? reference;

  /// Source and translated notes; null only for a placeholder.
  final DuaAbout? about;
  final bool isEmptyPlaceholder;

  const DuaCard({
    required this.keyId,
    required this.section,
    required this.title,
    required this.badge,
    required this.dua,
    required this.speech,
    required this.hint,
    this.surahNum,
    this.startAyah,
    this.endAyah,
    this.repeat = 1,
    this.subCat,
    this.timeOfDay,
    this.titleMorning,
    this.titleEvening,
    this.duaMorning,
    this.duaEvening,
    this.speechMorning,
    this.speechEvening,
    this.audioId,
    this.audioIdMorning,
    this.audioIdEvening,
    this.tr,
    this.en,
    this.ur,
    this.idTrans,
    this.trMorning,
    this.trEvening,
    this.enMorning,
    this.enEvening,
    this.urMorning,
    this.urEvening,
    this.idMorning,
    this.idEvening,
    this.transSource,
    this.sourceType,
    this.reference,
    this.about,
    this.isEmptyPlaceholder = false,
  });

  static const List<String> sourceTypes = [
    'quran',
    'hadith',
    'athar',
    'adapted',
    'general',
  ];

  /// Whether a reviewer has approved what is shown in [lang].
  bool approvedIn(AppLang lang) => about?.approvedIn(lang) ?? true;

  /// New cards wait for their reviewer; the older ones have always been shown.
  bool visibleIn(AppLang lang) =>
      !section.isDaily || DuaAbout.showDrafts || approvedIn(lang);

  /// The note under the dua, and the language it is in: Arabic when the
  /// translation has not been approved yet.
  (String, AppLang) noteIn(AppLang lang) {
    final note = about?.notes[lang.code];
    return note != null && (DuaAbout.showDrafts || approvedIn(lang))
        ? (note, lang)
        : (hint, AppLang.ar);
  }

  /// Where the dua comes from. A Quran card names its verses even before the
  /// review, since they come from the sura and ayah it recites.
  List<DuaReference> get shownReferences {
    final about = this.about;
    if (about == null) return const [];
    if (DuaAbout.showDrafts || approvedIn(AppLang.ar)) return about.references;
    return hasQuranAudio
        ? about.references.where((r) => r.isQuran).toList()
        : const [];
  }

  /// "Type · reference" line, or null while the dua has not been reviewed.
  String? sourceLine(AppLocalizations l10n) {
    final about = this.about;
    if (about != null && (DuaAbout.showDrafts || approvedIn(AppLang.ar))) {
      return _line(
        l10n,
        about.type,
        _refs(l10n, about.references),
        about.weak,
      );
    }
    if (sourceType != null) {
      return _line(l10n, sourceType!, reference?.trim() ?? '', false);
    }
    final verses = shownReferences;
    return verses.isEmpty ? null : _refs(l10n, verses);
  }

  static String _refs(AppLocalizations l10n, List<DuaReference> refs) {
    final lang = AppLang.fromCode(l10n.localeName);
    return refs.map((r) => r.label(lang)).join(lang.isRtl ? '، ' : ', ');
  }

  static String? _line(
    AppLocalizations l10n,
    String type,
    String refs,
    bool weak,
  ) {
    final label = switch (type) {
      'quran' => l10n.sourceQuran,
      'hadith' => l10n.sourceHadith,
      'athar' => l10n.sourceAthar,
      'adapted' => l10n.sourceAdapted,
      'general' => l10n.sourceGeneral,
      _ => null,
    };
    if (label == null) return null;
    return [
      // "Quran 2:201" already says what it is.
      if (type != 'quran' || !refs.startsWith(label)) label,
      if (refs.isNotEmpty) refs,
      if (weak) l10n.sourceWeak,
    ].join(' · ');
  }

  /// The id used by versions up to 3.6.2, needed to migrate saved favorites.
  String get legacyKeyId => '${section.jsonKey}::$title';

  bool get hasQuranAudio => surahNum != null && startAyah != null;
  bool get hasDuaAudio => audioId != null && audioId!.isNotEmpty;

  String? translationIn(AppLang lang) {
    // A Quran card quotes a published translation, never one of our own.
    if (!lang.isBuiltIn && hasQuranAudio) {
      final ayat = Translations.ayat(
          lang, surahNum!, startAyah!, endAyah ?? startAyah!);
      if (ayat != null) return ayat;
    }
    return lang.pick(ar: null, en: en, ur: ur, id: idTrans);
  }

  String? translationFor(TranslationLang lang) {
    final into = lang.appLang;
    return into != null && visibleIn(into) ? translationIn(into) : null;
  }

  factory DuaCard.fromJson(
    Map<String, dynamic> json,
    DuaSection section, {
    DuaAbout? about,
  }) {
    final title = (json['title'] ?? '').toString();
    final card = DuaCard(
      // Quran cards repeat a surah name as title, so the ayah is part of the id.
      keyId: section == DuaSection.quran && json['startAyah'] != null
          ? '${section.jsonKey}::$title::${json['startAyah']}'
          : '${section.jsonKey}::$title',
      section: section,
      title: title,
      badge: (json['badge'] ?? '').toString(),
      dua: (json['dua'] ?? '').toString(),
      speech: (json['speech'] ?? json['dua'] ?? '').toString(),
      hint: (json['hint'] ?? '').toString(),
      surahNum: json['surahNum'] as int?,
      startAyah: json['startAyah'] as int?,
      endAyah: json['endAyah'] as int?,
      repeat: (json['repeat'] as int?) ?? 1,
      subCat: json['subCat']?.toString(),
      timeOfDay: json['timeOfDay']?.toString(),
      titleMorning: json['titleMorning']?.toString(),
      titleEvening: json['titleEvening']?.toString(),
      duaMorning: json['duaMorning']?.toString(),
      duaEvening: json['duaEvening']?.toString(),
      speechMorning: json['speechMorning']?.toString(),
      speechEvening: json['speechEvening']?.toString(),
      audioId: json['audioId']?.toString(),
      audioIdMorning: json['audioIdMorning']?.toString(),
      audioIdEvening: json['audioIdEvening']?.toString(),
      tr: json['tr']?.toString(),
      en: json['en']?.toString(),
      ur: json['ur']?.toString(),
      idTrans: json['id']?.toString(),
      trMorning: json['trMorning']?.toString(),
      trEvening: json['trEvening']?.toString(),
      enMorning: json['enMorning']?.toString(),
      enEvening: json['enEvening']?.toString(),
      urMorning: json['urMorning']?.toString(),
      urEvening: json['urEvening']?.toString(),
      idMorning: json['idMorning']?.toString(),
      idEvening: json['idEvening']?.toString(),
      transSource: json['transSource']?.toString(),
      sourceType: json['sourceType']?.toString(),
      reference: json['reference']?.toString(),
      about: about,
    );
    about?.check(card);
    return card;
  }

  DuaCard resolveForTime(AdhkarTimeMode mode) {
    if (section != DuaSection.adhkar || mode == AdhkarTimeMode.afterPrayer) {
      return this;
    }
    final isEvening = mode == AdhkarTimeMode.evening;
    return DuaCard(
      keyId: keyId,
      section: section,
      title: (isEvening ? titleEvening : titleMorning) ?? title,
      badge: badge,
      dua: (isEvening ? duaEvening : duaMorning) ?? dua,
      speech: (isEvening ? speechEvening : speechMorning) ?? speech,
      hint: hint,
      surahNum: surahNum,
      startAyah: startAyah,
      endAyah: endAyah,
      repeat: repeat,
      subCat: subCat,
      timeOfDay: timeOfDay,
      titleMorning: titleMorning,
      titleEvening: titleEvening,
      duaMorning: duaMorning,
      duaEvening: duaEvening,
      speechMorning: speechMorning,
      speechEvening: speechEvening,
      audioId: (isEvening ? audioIdEvening : audioIdMorning) ?? audioId,
      audioIdMorning: audioIdMorning,
      audioIdEvening: audioIdEvening,
      tr: (isEvening ? trEvening : trMorning) ?? tr,
      en: (isEvening ? enEvening : enMorning) ?? en,
      ur: (isEvening ? urEvening : urMorning) ?? ur,
      idTrans: (isEvening ? idEvening : idMorning) ?? idTrans,
      trMorning: trMorning,
      trEvening: trEvening,
      enMorning: enMorning,
      enEvening: enEvening,
      urMorning: urMorning,
      urEvening: urEvening,
      idMorning: idMorning,
      idEvening: idEvening,
      transSource: transSource,
      sourceType: sourceType,
      reference: reference,
      about: about,
      isEmptyPlaceholder: isEmptyPlaceholder,
    );
  }
}

const Map<DuaSection, List<SubFilterOption>> kSectionSubFilters = {
  DuaSection.family: [
    SubFilterOption(id: 'all', labelAr: 'الكل (16)', labelEn: 'All (16)', labelUr: 'سب (16)', labelId: 'Semua (16)'),
    SubFilterOption(id: 'quran', labelAr: 'قرآنية (5)', labelEn: 'Quranic (5)', labelUr: 'قرآنی (5)', labelId: 'Qurani (5)'),
    SubFilterOption(id: 'spouse', labelAr: 'الزوجة والألفة (5)', labelEn: 'Spouse (5)', labelUr: 'شریک حیات (5)', labelId: 'Pasangan (5)'),
    SubFilterOption(id: 'children', labelAr: 'تحصين الأولاد (6)', labelEn: 'Children (6)', labelUr: 'اولاد (6)', labelId: 'Anak (6)'),
  ],
  DuaSection.kinship: [
    SubFilterOption(id: 'all', labelAr: 'الكل (11)', labelEn: 'All (11)', labelUr: 'سب (11)', labelId: 'Semua (11)'),
    SubFilterOption(id: 'general', labelAr: 'صلة الأرحام (3)', labelEn: 'General (3)', labelUr: 'عمومی (3)', labelId: 'Umum (3)'),
    SubFilterOption(id: 'paternal', labelAr: 'الأعمام والعمات (4)', labelEn: 'Paternal (4)', labelUr: 'ددھیال (4)', labelId: 'Pihak ayah (4)'),
    SubFilterOption(id: 'maternal', labelAr: 'الأخوال والخالات (4)', labelEn: 'Maternal (4)', labelUr: 'ننھیال (4)', labelId: 'Pihak ibu (4)'),
  ],
  DuaSection.friends: [
    SubFilterOption(id: 'all', labelAr: 'الكل (12)', labelEn: 'All (12)', labelUr: 'سب (12)', labelId: 'Semua (12)'),
    SubFilterOption(id: 'success', labelAr: 'التوفيق والرزق (4)', labelEn: 'Success (4)', labelUr: 'کامیابی (4)', labelId: 'Kesuksesan (4)'),
    SubFilterOption(id: 'relief', labelAr: 'تفريج الكروب (4)', labelEn: 'Relief (4)', labelUr: 'پریشانی سے نجات (4)', labelId: 'Kelapangan (4)'),
    SubFilterOption(id: 'healing', labelAr: 'الشفاء والعافية (4)', labelEn: 'Healing (4)', labelUr: 'شفا (4)', labelId: 'Kesembuhan (4)'),
  ],
  DuaSection.ummahDeceased: [
    SubFilterOption(id: 'all', labelAr: 'الكل (27)', labelEn: 'All (27)', labelUr: 'سب (27)', labelId: 'Semua (27)'),
    SubFilterOption(id: 'ummah', labelAr: 'عموم الأمة (11)', labelEn: 'Ummah (11)', labelUr: 'امت (11)', labelId: 'Umat (11)'),
    SubFilterOption(id: 'janazah', labelAr: 'صلاة الجنازة (5)', labelEn: 'Funeral (5)', labelUr: 'نمازِ جنازہ (5)', labelId: 'Salat jenazah (5)'),
    SubFilterOption(id: 'childDeceased', labelAr: 'الصغير والسقط (2)', labelEn: 'Child (2)', labelUr: 'بچہ (2)', labelId: 'Anak wafat (2)'),
    SubFilterOption(id: 'grave', labelAr: 'القبر والآخرة (9)', labelEn: 'Grave & Hereafter (9)', labelUr: 'قبر و آخرت (9)', labelId: 'Kubur & Akhirat (9)'),
  ],
};
