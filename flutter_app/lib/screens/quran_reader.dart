import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/mushaf.dart';
import '../models/quran.dart';
import '../models/quran_edition.dart';
import '../models/quran_writing.dart';
import '../state/app_controller.dart';
import '../state/quran_library.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/ayah_sheet.dart';
import '../widgets/completion_sheet.dart';
import '../widgets/edition_builder.dart';
import '../widgets/mushaf_page.dart';
import '../widgets/pilgrim_sheet.dart';
import '../widgets/reader_options_sheet.dart';
import 'reciters_screen.dart';

/// The Quran, opened at [sura] and [startAya], with recitation and the reading
/// bookmark: one sura at a time, or the pages of the mushaf.
class QuranReader extends StatefulWidget {
  final AppController controller;
  final Quran quran;
  final int sura;
  final int startAya;

  /// Starts the recitation as soon as it is open.
  final bool play;

  const QuranReader({
    super.key,
    required this.controller,
    required this.quran,
    required this.sura,
    required this.startAya,
    this.play = false,
  });

  @override
  State<QuranReader> createState() => _QuranReaderState();
}

class _QuranReaderState extends State<QuranReader> {
  late int _sura = widget.sura;
  late int _startAya = widget.startAya;
  Mushaf? _mushaf = Mushaf.ready;
  late int _page = _quran.pageOf(_quran.index(_sura, _startAya));
  PageController? _pager;
  AyahRef? _heard;

  AppController get _c => widget.controller;
  Quran get _quran => widget.quran;
  QuranWriting get _writing => _c.quranLibrary.writing(_quran);
  QuranSura get _info => _quran.sura(_sura);

  @override
  void initState() {
    super.initState();
    _c.addListener(_follow);
    if (widget.play) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_play(_sura, _startAya));
      });
    }
    if (_mushaf == null) {
      Mushaf.load(_quran).then((mushaf) {
        if (mounted) setState(() => _mushaf = mushaf);
      });
    }
  }

  @override
  void dispose() {
    _c.removeListener(_follow);
    _pager?.dispose();
    // Recitation belongs to this screen; stop it after the frame, not while
    // the tree is being taken down.
    if (_c.quranPlayingAyah != null) {
      scheduleMicrotask(() => _c.stopAllPlayback(silentStatus: true));
    }
    super.dispose();
  }

  /// Turns the page with the recitation, unless the reader has left the page
  /// being recited.
  void _follow() {
    final before = _heard;
    final now = _heard = _c.quranPlayingAyah;
    final pager = _pager;
    if (before == null || now == null || now == before) return;
    if (pager == null || !pager.hasClients) return;
    final from = _quran.pageOf(_quran.index(before.sura, before.aya));
    final to = _quran.pageOf(_quran.index(now.sura, now.aya));
    if (from == to || from != _page) return;
    // Behind another page, such as the reciters, animations stand still.
    final covered = !(ModalRoute.of(context)?.isCurrent ?? true);
    if (covered || MediaQuery.disableAnimationsOf(context)) {
      pager.jumpToPage(to - 1);
    } else {
      pager.animateToPage(
        to - 1,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _play(int sura, int aya) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.recitationNeedsInternet;
    final ok = await _c.playQuranFrom(sura, aya, _quran.sura(sura).ayahCount);
    if (!ok && mounted) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  void _goTo(int sura) {
    _c.stopAllPlayback(silentStatus: true);
    setState(() {
      _sura = sura;
      _startAya = 1;
    });
  }

  /// A new page is in view: what the title names and Play starts from.
  void _turned(int page) {
    final first = _quran.ref(_quran.pageStart(page));
    setState(() {
      _page = page;
      _sura = first.sura;
      _startAya = first.aya;
    });
  }

  Future<void> _askPage() async {
    final page = await showDialog<int>(
      context: context,
      builder: (_) => _PageDialog(page: _page),
    );
    if (page != null) _pager?.jumpToPage(page - 1);
  }

  Future<void> _markRead(AyahRef ayah) async {
    final progress = _c.quranProgress;
    final days = progress.khatma?.days;
    final finished = await progress.setBookmark(_quran.index(ayah.sura, ayah.aya));
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    if (!finished) return;
    final l10n = context.l10n;
    await showCompletionSheet(
      context,
      title: l10n.khatmaDone,
      message: l10n.counterDoneMessage,
      detail: l10n.khatmaCompleted(progress.completedKhatmas),
      actions: [
        CompletionAction(
          l10n.khatmaNew,
          RafikIcons.restartAlt,
          () => progress.startKhatma(days ?? 30),
          primary: true,
        ),
      ],
      closeLabel: l10n.close,
    );
  }

  void _openAyah(int aya) => _open(AyahRef(_sura, aya));

  void _open(AyahRef ayah) => showAyahSheet(
        context,
        controller: _c,
        quran: _quran,
        ref: ayah,
        onPlay: () => _play(ayah.sura, ayah.aya),
        onMarkRead: () => _markRead(ayah),
      );

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final info = _info;

    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(
          info.name(lang),
          style: AppThemes.heading(tokens.onHeader, 20),
        ),
        actions: [
          ListenableBuilder(
            listenable: _c,
            builder: (context, _) {
              final playing = _c.quranPlayingAyah != null;
              return IconButton(
                tooltip: playing ? l10n.stopAudio : l10n.playFromHere,
                icon: Icon(
                  playing ? RafikIcons.stopCircle : RafikIcons.playCircle,
                  color: tokens.onHeader,
                ),
                onPressed: () => playing
                    ? _c.stopAllPlayback()
                    : _play(_sura, _startAya),
              );
            },
          ),
          _ReciterButton(
            controller: _c,
            quran: _quran,
            sura: () => _sura,
            onPlay: () => _play(_sura, _startAya),
          ),
          IconButton(
            tooltip: l10n.readerOptions,
            icon: const Icon(RafikIcons.textFields),
            onPressed: () => showPilgrimSheet(
              context,
              ReaderOptionsSheet(controller: _c),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([_c, _c.quranProgress, _c.quranLibrary]),
        builder: (context, _) {
          final view = _c.quranLibrary.viewFor(lang);
          if (view == QuranView.pages) return _mushafPages();
          return EditionBuilder(
            edition: _c.quranLibrary.editionFor(lang),
            builder: (context, meaning, failed) => view == QuranView.continuous
                ? _pages(meaning)
                : _ayat(meaning, failed),
          );
        },
      ),
    );
  }

  Widget _mushafPages() {
    final mushaf = _mushaf;
    if (mushaf == null) return const SizedBox.expand();
    var pager = _pager;
    // Not attached: coming back from another view, which may be elsewhere now.
    if (pager == null || !pager.hasClients) {
      pager?.dispose();
      _page = _quran.pageOf(_quran.index(_sura, _startAya));
      pager = _pager = PageController(initialPage: _page - 1);
    }
    final marks = MushafMarks(
      playing: _c.quranPlayingAyah,
      bookmark: _c.quranProgress.bookmark,
      saved: _c.quranLibrary.saved,
    );
    // A mushaf opens from the right in every language.
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PageView.builder(
        controller: pager,
        itemCount: Quran.pageTotal,
        onPageChanged: (i) => _turned(i + 1),
        itemBuilder: (_, i) => MushafPage(
          key: ValueKey('page-${i + 1}'),
          mushaf: mushaf,
          number: i + 1,
          marks: marks,
          onTapAyah: _open,
          onTapNumber: _askPage,
        ),
      ),
    );
  }

  /// The sura in runs of continuous text, one per page of the mushaf.
  Widget _pages(QuranEditionText? meaning) {
    Widget run(({int from, int to, int page}) r) => _PageRun(
          key: ValueKey('run-$_sura-${r.from}'),
          quran: _quran,
          writing: _writing,
          sura: _sura,
          from: r.from,
          to: r.to,
          page: r.page,
          fontSize: _c.duaFontSize,
          playing: _c.quranPlayingAyah,
          bookmark: _c.quranProgress.bookmark,
          saved: _c.quranLibrary.saved,
          onTap: _openAyah,
        );
    final before = _quran.pageRuns(_sura, 1, _startAya - 1);
    final after = _quran.pageRuns(_sura, _startAya, _info.ayahCount);
    return _scroll(
      view: 'pages',
      meaning: meaning,
      before: before.length,
      itemBefore: (i) => run(before[before.length - 1 - i]),
      after: after.length,
      itemAfter: (i) => run(after[i]),
    );
  }

  /// Each ayah on its own with its meaning.
  Widget _ayat(QuranEditionText? meaning, bool failed) {
    Widget item(int aya) => _AyahTile(
          key: ValueKey('ayah-$_sura-$aya'),
          quran: _quran,
          writing: _writing,
          sura: _sura,
          aya: aya,
          meaning: meaning,
          fontSize: _c.duaFontSize,
          playing: _c.quranPlayingAyah == AyahRef(_sura, aya),
          bookmarked: _c.quranProgress.bookmark == _quran.index(_sura, aya),
          saved: _c.quranLibrary.isSaved(_quran.index(_sura, aya)),
          onTap: () => _openAyah(aya),
        );
    return _scroll(
      view: 'ayat',
      meaning: meaning,
      failed: failed,
      before: _startAya - 1,
      itemBefore: (i) => item(_startAya - 1 - i),
      after: _info.ayahCount - _startAya + 1,
      itemAfter: (i) => item(_startAya + i),
    );
  }

  /// Opens at [_startAya] without measuring what is above it: the list grows
  /// upwards from there ([itemBefore], nearest first) and downwards.
  Widget _scroll({
    required String view,
    required QuranEditionText? meaning,
    bool failed = false,
    required int before,
    required Widget Function(int i) itemBefore,
    required int after,
    required Widget Function(int i) itemAfter,
  }) {
    final header =
        _SuraHeader(writing: _writing, sura: _sura, failed: failed);
    final footer = _ReaderFooter(
      writing: _writing,
      sura: _sura,
      meaning: meaning,
      onOpen: _goTo,
    );
    if (before == 0) {
      return ListView.builder(
        key: ValueKey('$view-$_sura'),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: after + 2,
        itemBuilder: (_, i) =>
            i == 0 ? header : (i <= after ? itemAfter(i - 1) : footer),
      );
    }
    final center = ValueKey('from-$view-$_sura-$_startAya');
    return CustomScrollView(
      key: ValueKey('$view-$_sura-$_startAya'),
      center: center,
      slivers: [
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => i == before ? header : itemBefore(i),
            childCount: before + 1,
          ),
        ),
        SliverList(
          key: center,
          delegate: SliverChildBuilderDelegate(
            (_, i) => i < after ? itemAfter(i) : footer,
            childCount: after + 1,
          ),
        ),
      ],
    );
  }
}

/// Opens the reciters, and shows the progress of a save.
class _ReciterButton extends StatelessWidget {
  final AppController controller;
  final Quran quran;
  final int Function() sura;
  final VoidCallback onPlay;

  const _ReciterButton({
    required this.controller,
    required this.quran,
    required this.sura,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final recitations = controller.recitations;
    return ListenableBuilder(
      listenable: recitations,
      builder: (context, _) => IconButton(
        tooltip: context.l10n.reciters,
        icon: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(RafikIcons.headphones),
            if (recitations.saving != null)
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  value: recitations.total == 0
                      ? 0
                      : recitations.done / recitations.total,
                  strokeWidth: 2.5,
                  color: tokens.onHeader,
                ),
              ),
          ],
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RecitersScreen(
              controller: controller,
              quran: quran,
              sura: sura(),
              onPlay: onPlay,
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for a page of the mushaf, 1 to 604.
class _PageDialog extends StatefulWidget {
  final int page;

  const _PageDialog({required this.page});

  @override
  State<_PageDialog> createState() => _PageDialogState();
}

class _PageDialogState extends State<_PageDialog> {
  late final _text = TextEditingController(text: '${widget.page}')
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: '${widget.page}'.length,
    );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  int? get _page {
    final n = int.tryParse(Quran.westernDigits(_text.text.trim()));
    return n != null && n >= 1 && n <= Quran.pageTotal ? n : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.goToPage),
      content: TextField(
        controller: _text,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          helperText: '1 – ${Quran.pageTotal}',
        ),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) {
          if (_page case final page?) Navigator.pop(context, page);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed:
              _page == null ? null : () => Navigator.pop(context, _page),
          child: Text(l10n.openPage),
        ),
      ],
    );
  }
}

class _SuraHeader extends StatelessWidget {
  final QuranWriting writing;
  final int sura;

  /// The chosen translation could not be opened.
  final bool failed;

  const _SuraHeader({
    required this.writing,
    required this.sura,
    required this.failed,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final info = writing.quran.sura(sura);
    final basmala = writing.basmala(sura);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
      child: Column(
        children: [
          Text(
            'سُورَةُ ${info.nameArabic}',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppThemes.duaTextStyle(tokens, 30)
                .copyWith(fontWeight: FontWeight.w700, height: 1.6),
          ),
          Text(
            [
              if (!context.appLang.isRtl) info.nameLatin,
              l10n.ayatCount(info.ayahCount),
              info.meccan ? l10n.meccan : l10n.medinan,
            ].join(' · '),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: tokens.textSecondary),
          ),
          if (failed) ...[
            const SizedBox(height: 10),
            Text(
              l10n.meaningMissing,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: tokens.danger),
            ),
          ],
          if (basmala != null) ...[
            const SizedBox(height: 10),
            Text(
              basmala,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: writing
                  .style(tokens, 24)
                  .copyWith(color: tokens.goldStrong),
            ),
          ],
        ],
      ),
    );
  }
}

/// A run of ayat as continuous text, up to where the mushaf turns the page.
class _PageRun extends StatefulWidget {
  final Quran quran;
  final QuranWriting writing;
  final int sura;
  final int from;
  final int to;
  final int page;
  final double fontSize;
  final AyahRef? playing;
  final int? bookmark;
  final List<int> saved;
  final void Function(int aya) onTap;

  const _PageRun({
    super.key,
    required this.quran,
    required this.writing,
    required this.sura,
    required this.from,
    required this.to,
    required this.page,
    required this.fontSize,
    required this.playing,
    required this.bookmark,
    required this.saved,
    required this.onTap,
  });

  @override
  State<_PageRun> createState() => _PageRunState();
}

class _PageRunState extends State<_PageRun> {
  // The key holds the sura and first ayah, and the last follows from them, so
  // one set of recognizers serves this state for life.
  late final List<TapGestureRecognizer> _taps = [
    for (var aya = widget.from; aya <= widget.to; aya++)
      TapGestureRecognizer()..onTap = () => widget.onTap(aya),
  ];

  final _text = GlobalKey();

  /// Where each ayah ends in the text, in order.
  List<int> _ends = const [];

  /// A touch between the lines or words, which no span catches, still opens
  /// the nearest ayah.
  void _tapNear(TapUpDetails details) {
    final box = _text.currentContext?.findRenderObject();
    if (box is! RenderParagraph) return;
    final at = box
        .getPositionForOffset(box.globalToLocal(details.globalPosition))
        .offset;
    final i = _ends.indexWhere((end) => at < end);
    widget.onTap(i < 0 ? widget.to : widget.from + i);
  }

  @override
  void dispose() {
    for (final tap in _taps) {
      tap.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final quran = widget.quran;
    final spans = <InlineSpan>[];
    for (var aya = widget.from; aya <= widget.to; aya++) {
      final index = quran.index(widget.sura, aya);
      final tap = _taps[aya - widget.from];
      final here = widget.bookmark == index;
      final saved = widget.saved.contains(index);
      final playing = widget.playing == AyahRef(widget.sura, aya);
      TextSpan mark(IconData icon, Color color) => TextSpan(
            text: '\u00A0${String.fromCharCode(icon.codePoint)}',
            recognizer: tap,
            style: TextStyle(
              fontFamily: icon.fontFamily,
              fontSize: widget.fontSize * 0.7,
              color: color,
            ),
          );
      spans.add(TextSpan(
        style: TextStyle(
          backgroundColor: playing ? tokens.primarySurface : null,
        ),
        children: [
          TextSpan(
            text: widget.writing.text(widget.sura, aya),
            recognizer: tap,
          ),
          TextSpan(
            text: widget.writing.sign(widget.sura, aya),
            recognizer: tap,
            style: TextStyle(color: tokens.goldStrong),
          ),
          if (here) mark(RafikIcons.flag, tokens.goldStrong),
          if (saved) mark(RafikIcons.bookmark, tokens.goldStrong),
          const TextSpan(text: ' '),
        ],
      ));
    }
    var end = 0;
    _ends = [for (final s in spans) end += s.toPlainText().length];
    final last = quran.index(widget.sura, widget.to);
    final turns =
        last == Quran.ayahTotal - 1 || quran.pageOf(last + 1) != widget.page;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            excludeFromSemantics: true,
            onTapUp: _tapNear,
            child: Text.rich(
              TextSpan(children: spans),
              key: _text,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.justify,
              style: widget.writing.style(tokens, widget.fontSize),
            ),
          ),
          if (turns) _PageTurn(page: widget.page),
        ],
      ),
    );
  }
}

/// Where the Madinah mushaf turns a page.
class _PageTurn extends StatelessWidget {
  final int page;

  const _PageTurn({required this.page});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final line = Expanded(
      child: Divider(height: 1, color: tokens.gold.withValues(alpha: 0.45)),
    );
    return Semantics(
      label: context.l10n.pageN(page),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            line,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                context.appLang.isRtl ? arabicNumber(page) : '$page',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: tokens.goldStrong,
                ),
              ),
            ),
            line,
          ],
        ),
      ),
    );
  }
}

class _AyahTile extends StatelessWidget {
  final Quran quran;
  final QuranWriting writing;
  final int sura;
  final int aya;
  final QuranEditionText? meaning;
  final double fontSize;
  final bool playing;
  final bool bookmarked;
  final bool saved;
  final VoidCallback onTap;

  const _AyahTile({
    super.key,
    required this.quran,
    required this.writing,
    required this.sura,
    required this.aya,
    required this.meaning,
    required this.fontSize,
    required this.playing,
    required this.bookmarked,
    required this.saved,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final style = writing.style(tokens, fontSize);
    return Material(
      color: playing ? tokens.primarySurface : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: tokens.border),
              right: bookmarked
                  ? BorderSide(color: tokens.gold, width: 4)
                  : BorderSide.none,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: writing.text(sura, aya)),
                  TextSpan(
                    text: writing.sign(sura, aya),
                    style: TextStyle(color: tokens.goldStrong),
                  ),
                ]),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.start,
                style: style,
              ),
              if (meaning case final meaning?) ...[
                const SizedBox(height: 4),
                MeaningText(text: meaning, index: quran.index(sura, aya)),
              ],
              if (bookmarked || saved || quran.isSajda(sura, aya))
                Wrap(
                  spacing: 12,
                  children: [
                    if (bookmarked)
                      _Tag(RafikIcons.flag, l10n.bookmarkHere,
                          tokens.goldStrong),
                    if (saved)
                      _Tag(RafikIcons.bookmark, l10n.savedAyat, tokens.goldStrong),
                    if (quran.isSajda(sura, aya))
                      _Tag(RafikIcons.south, l10n.sajda, tokens.goldStrong),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Tag(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReaderFooter extends StatelessWidget {
  final QuranWriting writing;
  final int sura;
  final QuranEditionText? meaning;
  final void Function(int sura) onOpen;

  const _ReaderFooter({
    required this.writing,
    required this.sura,
    required this.meaning,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final quran = writing.quran;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (sura > 1)
                OutlinedButton(
                  onPressed: () => onOpen(sura - 1),
                  child: Text(l10n.previousSura(quran.sura(sura - 1).name(lang))),
                ),
              if (sura < 114)
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: tokens.primary,
                    foregroundColor: tokens.onPrimary,
                  ),
                  onPressed: () => onOpen(sura + 1),
                  child: Text(l10n.nextSura(quran.sura(sura + 1).name(lang))),
                ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => openOrCopy(
              context,
              Uri.parse(writing.sourceUrl),
              copy: writing.sourceUrl,
              copiedMessage: l10n.linkCopied,
            ),
            child: Text(
              writing is IndoPakWriting ? l10n.indopakSource : l10n.quranSource,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: tokens.textSecondary),
            ),
          ),
          if (meaning case final meaning?) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: () => openOrCopy(
                context,
                Uri.parse(meaning.edition.url),
                copy: meaning.edition.url,
                copiedMessage: l10n.linkCopied,
              ),
              child: Text(
                l10n.editionSource(
                  meaning.edition.credit,
                  meaning.edition.site,
                  meaning.version,
                ),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: tokens.textSecondary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
