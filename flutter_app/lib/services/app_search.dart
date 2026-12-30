import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import '../models/hadith.dart';
import '../models/quran.dart';
import '../models/quran_edition.dart';
import '../models/umrah_step.dart';
import '../screens/guidance_screen.dart';
import '../screens/hadith_screens.dart';
import '../screens/names_screen.dart';
import '../screens/quran_reader.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'app_places.dart';

/// The groups of results, in the order they are shown.
enum SearchKind { place, sura, name, dua, guide, ayah, meaning, hadith }

class SearchHit {
  final SearchKind kind;
  final IconData icon;
  final String title;

  /// Shown under the title, from where the words were found.
  final String detail;

  /// The language of [detail]; null for an ayah.
  final AppLang? detailLang;
  final void Function(BuildContext context) open;

  const SearchHit({
    required this.kind,
    required this.icon,
    required this.title,
    required this.open,
    this.detail = '',
    this.detailLang = AppLang.ar,
  });
}

/// Finds words in everything the app shows in one language. What is hidden
/// until it is reviewed is not found either.
class AppSearch {
  final AppController controller;
  final AppLang lang;

  Quran? _quran;
  QuranEditionText? _meaning;
  HadithBook? _hadiths;

  AppSearch(this.controller, this.lang);

  /// Loads the texts. Until then [run] finds only what needs none of them;
  /// [onReady] is called each time there is more to find.
  Future<void> prepare([VoidCallback? onReady]) async {
    _quran = await Quran.load();
    final edition = controller.quranLibrary.editionFor(lang);
    if (edition != null) _meaning = await QuranEditionText.load(edition);
    onReady?.call();
    final hadiths = await HadithBook.load(lang);
    await hadiths.prepareSearch();
    _hadiths = hadiths;
    onReady?.call();
  }

  static String fold(String text) => QuranEditionText.fold(text);

  Map<SearchKind, List<SearchHit>> run(String query) {
    final q = fold(query);
    final number = Quran.westernDigits(q);
    final isNumber = RegExp(r'^\d+(:\d+)?$').hasMatch(number);
    // One letter is in nearly everything.
    if (q.length < 2 && !isNumber) return const {};
    final found = {
      if (!isNumber) ...{
        SearchKind.place: _places(q),
        SearchKind.name: _names(q),
        SearchKind.dua: _duas(query),
        SearchKind.guide: _guide(q),
        SearchKind.meaning: _meanings(query),
        SearchKind.hadith: _hadith(query),
      },
      SearchKind.sura: _suras(query),
      SearchKind.ayah: isNumber ? _reference(number) : _ayat(query),
    };
    return {
      for (final kind in SearchKind.values)
        if (found[kind]?.isNotEmpty ?? false) kind: found[kind]!,
    };
  }

  /// The Quran writing the reader chose, for an ayah among the results.
  TextStyle ayahStyle(AppThemeTokens tokens, double size) =>
      controller.quranLibrary.writing(_quran!).style(tokens, size);

  List<SearchHit> places() => [
    for (final place in appPlaces(controller, lang)) _place(place),
  ];

  SearchHit _place(AppPlace place) => SearchHit(
    kind: SearchKind.place,
    icon: place.icon,
    title: place.title(lang.l10n),
    open: (context) => place.open(context, controller),
  );

  List<SearchHit> _places(String q) => [
    for (final place in appPlaces(controller, lang))
      if (fold(
        [
          for (final l in {lang, AppLang.en, AppLang.ar}) place.title(l.l10n),
          place.words,
        ].join(' '),
      ).contains(q))
        _place(place),
  ];

  List<SearchHit> _suras(String query) {
    final quran = _quran;
    if (quran == null) return const [];
    return [
      for (final sura in quran.suras)
        if (sura.matches(query))
          SearchHit(
            kind: SearchKind.sura,
            icon: RafikIcons.menuBook,
            title: '${sura.number}. ${sura.name(lang)}',
            detail: lang == AppLang.en
                ? sura.nameEnglish
                : lang.l10n.ayatCount(sura.ayahCount),
            detailLang: lang,
            open: (context) => _read(context, quran, AyahRef(sura.number, 1)),
          ),
    ];
  }

  void _read(BuildContext context, Quran quran, AyahRef ref) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => QuranReader(
            controller: controller,
            quran: quran,
            sura: ref.sura,
            startAya: ref.aya,
          ),
        ),
      );

  SearchHit _ayah(Quran quran, AyahRef ref) => SearchHit(
    kind: SearchKind.ayah,
    icon: RafikIcons.autoStories,
    title: quran.place(ref, lang),
    detail: controller.quranLibrary.writing(quran).text(ref.sura, ref.aya),
    detailLang: null,
    open: (context) => _read(context, quran, ref),
  );

  /// "2:255" is an ayah.
  List<SearchHit> _reference(String number) {
    final quran = _quran;
    final parts = [for (final p in number.split(':')) int.tryParse(p) ?? 0];
    if (quran == null || parts.length < 2) return const [];
    final [sura, aya] = parts;
    if (sura < 1 || sura > quran.suras.length) return const [];
    if (aya < 1 || aya > quran.sura(sura).ayahCount) return const [];
    return [_ayah(quran, AyahRef(sura, aya))];
  }

  List<SearchHit> _ayat(String query) {
    final quran = _quran;
    if (quran == null) return const [];
    return [
      for (final i in quran.search(query, limit: Quran.ayahTotal))
        _ayah(quran, quran.ref(i)),
    ];
  }

  List<SearchHit> _meanings(String query) {
    final (quran, meaning) = (_quran, _meaning);
    if (quran == null || meaning == null) return const [];
    return [
      for (final i in meaning.search(query, limit: Quran.ayahTotal))
        SearchHit(
          kind: SearchKind.meaning,
          icon: RafikIcons.translate,
          title: quran.place(quran.ref(i), lang),
          detail: meaning.text(i),
          detailLang: meaning.edition.lang,
          open: (context) => _read(context, quran, quran.ref(i)),
        ),
    ];
  }

  List<SearchHit> _hadith(String query) {
    final book = _hadiths;
    if (book == null) return const [];
    final ids = book.search(query);
    return [
      for (final (i, id) in ids.indexed)
        if (book.byId(id) case final hadith?)
          SearchHit(
            kind: SearchKind.hadith,
            icon: RafikIcons.menuBook,
            title: hadith.attribution,
            detail: hadith.text,
            detailLang: lang,
            open: (context) => openHadith(context, controller, ids, i),
          ),
    ];
  }

  List<SearchHit> _duas(String query) => [
    for (final card in controller.findDuas(query))
      SearchHit(
        kind: SearchKind.dua,
        icon: RafikIcons.dua,
        title: CardLabels.title(card.title, lang),
        detail: controller.strings.sectionLabel(card.section),
        detailLang: lang,
        open: (_) => controller.openDua(card),
      ),
  ];

  List<SearchHit> _names(String q) {
    final latin = Quran.latinKey(q);
    return [
      for (final (i, name) in controller.divineNames.visible(lang).indexed)
        if (fold('${name.arabic} ${name.meaning(lang)}').contains(q) ||
            (latin.length > 1 && Quran.latinKey(name.latin).contains(latin)))
          SearchHit(
            kind: SearchKind.name,
            icon: RafikIcons.autoAwesome,
            title: lang.isRtl ? name.arabic : '${name.latin} · ${name.arabic}',
            detail: name.meaning(lang),
            detailLang: lang,
            open: (context) => openDivineName(context, controller, i),
          ),
    ];
  }

  List<SearchHit> _guide(String q) {
    bool has(String text) => fold(text).contains(q);
    final l10n = lang.l10n;

    /// A step by its title, place or one of its lines.
    SearchHit? step(
      String rite,
      String id,
      String title,
      String location,
      List<String> lines,
    ) {
      final line = lines.where(has).firstOrNull;
      if (line == null && !has(title) && !has(location)) return null;
      return SearchHit(
        kind: SearchKind.guide,
        icon: RafikIcons.kaaba,
        title: '${rite == 'hajj' ? l10n.hajjLabel : l10n.umrah}: $title',
        detail: line ?? location,
        detailLang: lang,
        open: (_) => controller.onNavigateToTab?.call('guide:$rite:$id'),
      );
    }

    return [
      for (final s in kUmrahGuideSteps)
        ?step('umrah', s.id, s.title(lang), s.location(lang), s.rulings(lang)),
      for (final s in controller.hajjSteps)
        ?step('hajj', s.id, s.title(lang), s.location(lang), s.rulings(lang)),
      for (final topic in controller.guidance.visible(lang))
        if ([
                  topic.intro.of(lang),
                  for (final item in topic.items) item.wording(lang),
                ]
                .where((text) => has(text) || has(topic.title.of(lang)))
                .firstOrNull
            case final text?)
          SearchHit(
            kind: SearchKind.guide,
            icon: RafikIcons.rule,
            title: topic.title.of(lang),
            detail: text,
            detailLang: lang,
            open: (context) => openGuidanceTopic(context, controller, topic.id),
          ),
    ];
  }
}

/// The part of [text] around the first word that has one of the words of
/// [query], each word with whether it does. The words are never changed; a cut
/// at the start is shown as "…".
List<(String, bool)> searchExcerpt(
  String text,
  String query, {
  bool cut = true,
}) {
  final wanted = AppSearch.fold(
    query,
  ).split(' ').where((w) => w.length > 1).toList();
  final words = [
    for (final word in text.split(RegExp(r'\s+')))
      if (word.isNotEmpty) (word, wanted.any(AppSearch.fold(word).contains)),
  ];
  final first = words.indexWhere((w) => w.$2);
  if (!cut || first < 9) return words;
  return [('…', false), ...words.skip(first - 5)];
}
