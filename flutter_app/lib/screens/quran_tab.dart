import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../models/quran_edition.dart';
import '../models/quran_writing.dart';
import '../state/app_controller.dart';
import '../state/quran_progress.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/edition_builder.dart';
import '../widgets/hifz_card.dart';
import '../widgets/khatma_sheet.dart';
import '../widgets/ornament.dart';
import '../widgets/pilgrim_sheet.dart';
import '../widgets/reader_options_sheet.dart';
import 'quran_reader.dart';
import 'reciters_screen.dart';
import 'search_screen.dart';

enum _QuranList { suras, juz, saved }

/// Where to continue, the khatma, search, and the surah, juz and saved lists.
class QuranTab extends StatefulWidget {
  final AppController controller;

  const QuranTab({super.key, required this.controller});

  @override
  State<QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<QuranTab> {
  late final Future<Quran> _quran = Quran.load();
  _QuranList _list = _QuranList.suras;
  String _query = '';

  QuranProgress get _progress => widget.controller.quranProgress;

  void _open(Quran quran, int sura, int aya) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => QuranReader(
        controller: widget.controller,
        quran: quran,
        sura: sura,
        startAya: aya,
      ),
    ));
  }

  String _place(Quran quran, AyahRef ref) =>
      quran.place(ref, context.appLang);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Quran>(
      future: _quran,
      builder: (context, snapshot) {
        final quran = snapshot.data;
        if (quran == null) {
          return Center(
            child: snapshot.hasError
                ? Text('${snapshot.error}')
                : const CircularProgressIndicator(),
          );
        }
        return ListenableBuilder(
          listenable: Listenable.merge([_progress, widget.controller.quranLibrary]),
          builder: (context, _) => _content(quran),
        );
      },
    );
  }

  Widget _content(Quran quran) {
    // Loaded only once there is something to search for.
    return EditionBuilder(
      edition: _query.trim().isEmpty
          ? null
          : widget.controller.quranLibrary.editionFor(context.appLang),
      builder: (context, meaning, _) => _lists(quran, meaning),
    );
  }

  Widget _lists(Quran quran, QuranEditionText? meaning) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final query = _query.trim();
    final rows = <Widget>[
      _ContinueCard(
        quran: quran,
        writing: widget.controller.quranLibrary.writing(quran),
        progress: _progress,
        onOpen: (ref) => _open(quran, ref.sura, ref.aya),
      ),
      const SizedBox(height: 10),
      Material(
        color: tokens.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tokens.border),
        ),
        child: Column(
          children: [
            _KhatmaRow(controller: widget.controller, quran: quran),
            Divider(height: 1, indent: 54, color: tokens.border),
            HifzCard(controller: widget.controller, quran: quran),
            Divider(height: 1, indent: 54, color: tokens.border),
            _RecitersRow(controller: widget.controller, quran: quran),
          ],
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: l10n.searchQuran,
          prefixIcon: Icon(RafikIcons.search, color: tokens.goldStrong),
          filled: true,
          fillColor: tokens.surface,
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: tokens.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: tokens.border),
          ),
        ),
      ),
      const SizedBox(height: 10),
    ];

    if (query.isEmpty) {
      rows.add(SegmentedButton<_QuranList>(
        segments: [
          ButtonSegment(value: _QuranList.suras, label: Text(l10n.suraList)),
          ButtonSegment(value: _QuranList.juz, label: Text(l10n.juzList)),
          ButtonSegment(value: _QuranList.saved, label: Text(l10n.savedAyat)),
        ],
        selected: {_list},
        showSelectedIcon: false,
        style: segmentStyle(tokens),
        onSelectionChanged: (s) => setState(() => _list = s.first),
      ));
      rows.add(const SizedBox(height: 8));
      switch (_list) {
        case _QuranList.suras:
          for (final sura in quran.suras) {
            rows.add(_suraTile(quran, sura, tokens));
          }
        case _QuranList.juz:
          for (var juz = 1; juz <= 30; juz++) {
            final start = quran.ref(quran.juzStart(juz));
            rows.add(_tile(
              tokens,
              number: juz,
              title: l10n.juzN(juz),
              subtitle: _place(quran, start),
              onTap: () => _open(quran, start.sura, start.aya),
            ));
          }
        case _QuranList.saved:
          final saved = widget.controller.quranLibrary.saved;
          if (saved.isEmpty) {
            rows.add(Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Text(
                l10n.savedEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.6,
                  color: tokens.textSecondary,
                ),
              ),
            ));
          }
          for (final i in saved) {
            rows.add(_ayahTile(quran, i, tokens));
          }
      }
    } else {
      for (final sura in quran.suras) {
        if (sura.matches(query)) rows.add(_suraTile(quran, sura, tokens));
      }
      final ayat = quran.search(query);
      if (ayat.isNotEmpty) {
        // The search stops at 50.
        rows.add(_found(
          tokens,
          l10n.ayahMatches(ayat.length >= 50 ? '50+' : ayat.length),
        ));
        for (final i in ayat) {
          rows.add(_ayahTile(quran, i, tokens));
        }
      }
      final hits = meaning?.search(query) ?? const <int>[];
      if (meaning != null && hits.isNotEmpty) {
        rows.add(_found(
          tokens,
          l10n.meaningMatches(hits.length >= 50 ? '50+' : '${hits.length}'),
        ));
        for (final i in hits) {
          rows.add(_ayahTile(quran, i, tokens, meaning: meaning));
        }
      }
      rows.add(
        SearchEverywhereRow(controller: widget.controller, query: query),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: rows,
    );
  }

  Widget _found(AppThemeTokens tokens, String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: tokens.goldStrong,
          ),
        ),
      );

  /// An ayah in the saved list or among the search results, with its Arabic
  /// text or, when that is where the words were found, its [meaning].
  Widget _ayahTile(
    Quran quran,
    int index,
    AppThemeTokens tokens, {
    QuranEditionText? meaning,
  }) {
    final ref = quran.ref(index);
    final writing = widget.controller.quranLibrary.writing(quran);
    return PilgrimCard(
      child: ListTile(
        onTap: () => _open(quran, ref.sura, ref.aya),
        title: Text(
          _place(quran, ref),
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: tokens.textSecondary,
          ),
        ),
        subtitle: meaning == null
            ? Text(
                writing.text(ref.sura, ref.aya),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.rtl,
                style: writing.style(tokens, 19),
              )
            : Text(
                meaning.text(index),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                textDirection: meaning.edition.lang.direction,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.6,
                  color: tokens.textPrimary,
                ),
              ),
      ),
    );
  }

  Widget _suraTile(Quran quran, QuranSura sura, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final details = [
      if (lang == AppLang.en) sura.nameEnglish,
      l10n.ayatCount(sura.ayahCount),
      sura.meccan ? l10n.meccan : l10n.medinan,
    ].join(' · ');
    return _tile(
      tokens,
      number: sura.number,
      title: sura.name(lang),
      subtitle: details,
      trailing: lang.isRtl
          ? null
          : Text(
              sura.nameArabic,
              textDirection: TextDirection.rtl,
              style: AppThemes.duaTextStyle(tokens, 18),
            ),
      onTap: () => _open(quran, sura.number, 1),
    );
  }

  Widget _tile(
    AppThemeTokens tokens, {
    required int number,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return PilgrimCard(
      child: ListTile(
        onTap: onTap,
        leading: StarPlate(
          size: 42,
          outlined: true,
          child: FittedBox(
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: tokens.goldStrong,
              ),
            ),
          ),
        ),
        title: Text(
          title,
          style: AppThemes.heading(tokens.textPrimary, 17.5),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: tokens.textSecondary),
        ),
        trailing: trailing,
      ),
    );
  }
}

/// The way back into the Quran. It shows the opening words of the next ayah,
/// so the reader recognises the place by its text.
class _ContinueCard extends StatelessWidget {
  final Quran quran;
  final QuranWriting writing;
  final QuranProgress progress;
  final void Function(AyahRef ref) onOpen;

  const _ContinueCard({
    required this.quran,
    required this.writing,
    required this.progress,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final next = progress.nextToRead(quran);
    return Material(
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        decoration: BoxDecoration(
          gradient: Gilt.cloth,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x4DCFA45A)),
        ),
        child: InkWell(
        onTap: () => onOpen(next),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                progress.bookmark == null
                    ? l10n.startReading
                    : l10n.continueReading,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Gilt.onClothGold,
                ),
              ),
              Text(
                writing.text(next.sura, next.aya),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.rtl,
                style: writing
                    .style(tokens, 25)
                    .copyWith(color: Gilt.onCloth),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      quran.place(next, context.appLang),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Gilt.onCloth,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.pageN(quran.pageOf(quran.index(next.sura, next.aya))),
                    style: TextStyle(fontSize: 13.5, color: Gilt.onClothGold),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

/// One line until a khatma is started, then today's portion.
class _KhatmaRow extends StatelessWidget {
  final AppController controller;
  final Quran quran;

  const _KhatmaRow({required this.controller, required this.quran});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final progress = controller.quranProgress;
    final khatma = progress.khatma;
    final secondary = TextStyle(
      fontSize: 13,
      height: 1.45,
      color: tokens.textSecondary,
    );

    var title = l10n.khatmaPlan;
    Widget detail = Text(
      progress.completedKhatmas > 0
          ? l10n.khatmaCompleted(progress.completedKhatmas)
          : l10n.khatmaPlanHint,
      style: secondary,
    );
    if (khatma != null) {
      final read = progress.readCount;
      final day = khatma.dayNumber(DateTime.now()).clamp(1, khatma.days);
      final target = khatma.targetCount(quran, day);
      // Only past days count as behind: today's portion is still open.
      final behind = 30 * (day - 1) / khatma.days - quran.juzProgress(read);
      title = '${l10n.khatmaTitle}: ${l10n.khatmaDayOf(day, khatma.days)}';
      detail = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: quran.juzProgress(read) / 30,
              minHeight: 6,
              backgroundColor: tokens.surfaceElevated,
              color: tokens.gold,
              semanticsLabel: l10n.khatmaTitle,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            [
              read >= target
                  ? l10n.khatmaTodayDone
                  : l10n.khatmaToday(quran.place(
                      quran.ref(math.max(0, target - 1)),
                      context.appLang,
                    )),
              if (behind >= 0.05) l10n.khatmaBehind(behind.toStringAsFixed(1)),
            ].join('\n'),
            style: secondary,
          ),
        ],
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => showPilgrimSheet(
          context,
          KhatmaSheet(controller: controller, quran: quran),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
          child: Row(
            children: [
              Icon(RafikIcons.menuBook, size: 24, color: tokens.goldStrong),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    detail,
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                RafikIcons.chevronRight,
                color: tokens.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Whose voice recites, and the way to the others.
class _RecitersRow extends StatelessWidget {
  final AppController controller;
  final Quran quran;

  const _RecitersRow({required this.controller, required this.quran});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RecitersScreen.standalone(
              controller: controller,
              quran: quran,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
          child: Row(
            children: [
              Icon(RafikIcons.headphones, size: 24, color: tokens.goldStrong),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.reciters,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    ListenableBuilder(
                      listenable: controller.recitations,
                      builder: (context, _) => Text(
                        controller.recitations.reciter.label(context.appLang),
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(RafikIcons.chevronRight, color: tokens.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
