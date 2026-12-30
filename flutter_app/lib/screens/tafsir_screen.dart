import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../models/tafsir.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/ornament.dart';
import '../widgets/pilgrim_sheet.dart';

void openTafsir(
  BuildContext context,
  AppController controller,
  Quran quran,
  AyahRef ayah,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) =>
        TafsirScreen(controller: controller, quran: quran, ayah: ayah),
  ),
);

/// An ayah and its explanation, as a page to read.
class TafsirScreen extends StatefulWidget {
  final AppController controller;
  final Quran quran;
  final AyahRef ayah;

  const TafsirScreen({
    super.key,
    required this.controller,
    required this.quran,
    required this.ayah,
  });

  @override
  State<TafsirScreen> createState() => _TafsirScreenState();
}

class _TafsirScreenState extends State<TafsirScreen> {
  late int _index = widget.quran.index(widget.ayah.sura, widget.ayah.aya);
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int index) {
    setState(() => _index = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _choose() {
    final library = widget.controller.quranLibrary;
    showPilgrimSheet(
      context,
      Builder(
        builder: (context) {
          final tokens = Theme.of(context).extension<AppThemeTokens>()!;
          final now = library.tafsirFor(context.appLang);
          return PilgrimSheet(
            title: context.l10n.tafsirChoose,
            icon: RafikIcons.translate,
            children: [
              for (final book in TafsirBook.values)
                PilgrimCard(
                  child: ListTile(
                    selected: book == now,
                    selectedColor: tokens.goldStrong,
                    title: Text(
                      book.lang.nativeName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      book.title,
                      style: TextStyle(color: tokens.textSecondary),
                    ),
                    trailing: book == now
                        ? Icon(RafikIcons.check, color: tokens.goldStrong)
                        : null,
                    onTap: () {
                      library.setTafsir(book);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(l10n.tafsir, style: AppThemes.heading(tokens.onHeader, 20)),
        actions: [
          IconButton(
            tooltip: l10n.tafsirChoose,
            icon: const Icon(RafikIcons.translate),
            onPressed: _choose,
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(GoldBand.height),
          child: GoldBand(),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListenableBuilder(
            listenable: Listenable.merge([
              widget.controller,
              widget.controller.quranLibrary,
            ]),
            builder: (context, _) => _page(context, tokens),
          ),
        ),
      ),
      bottomNavigationBar: _turner(context, tokens),
    );
  }

  Widget _page(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final quran = widget.quran;
    final library = widget.controller.quranLibrary;
    final writing = library.writing(quran);
    final ref = quran.ref(_index);
    final book = library.tafsirFor(lang);
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        Semantics(
          header: true,
          child: Text(
            quran.place(ref, lang),
            style: AppThemes.heading(tokens.goldStrong, 18),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          writing.text(ref.sura, ref.aya),
          textDirection: TextDirection.rtl,
          style: writing.style(tokens, widget.controller.duaFontSize),
        ),
        const SizedBox(height: 12),
        Divider(height: 1, color: tokens.border),
        // A reader who has chosen this book knows its language.
        if (book.lang != lang && !library.choseTafsir) ...[
          const SizedBox(height: 12),
          Text(
            l10n.tafsirOtherLanguage(book.lang.nativeName),
            style: TextStyle(
              fontSize: 13.5,
              height: 1.55,
              color: tokens.textSecondary,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: tokens.goldStrong,
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero,
              ),
              onPressed: _choose,
              child: Text(l10n.tafsirChoose),
            ),
          ),
        ],
        const SizedBox(height: 12),
        _Book(
          key: ValueKey(book),
          file: book.key,
          failed: Text(
            l10n.tafsirMissing,
            style: TextStyle(fontSize: 15, color: tokens.textSecondary),
          ),
          builder: (text) => _tafsir(context, tokens, book, text),
        ),
        if (lang == AppLang.ar)
          _Book(
            key: const ValueKey(TafsirBook.words),
            file: TafsirBook.words,
            builder: (text) => _words(context, tokens, text),
          ),
      ],
    );
  }

  Widget _credit(
    BuildContext context,
    AppThemeTokens tokens,
    TextDirection direction,
    String title,
    String publisher,
    LineBook text,
  ) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textDirection: direction,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: tokens.goldStrong,
          ),
        ),
        Text(
          [
            if (publisher.isNotEmpty) publisher,
            context.l10n.sourceVersion(text.site, text.version),
          ].join('\n'),
          style: TextStyle(
            fontSize: 12.5,
            height: 1.5,
            color: tokens.textSecondary,
          ),
        ),
      ],
    ),
  );

  Widget _tafsir(
    BuildContext context,
    AppThemeTokens tokens,
    TafsirBook book,
    LineBook text,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (text.source(_index) case final other when other != _index)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            context.l10n.tafsirSharedText(
              widget.quran.place(widget.quran.ref(other), context.appLang),
            ),
            style: TextStyle(
              fontSize: 13.5,
              height: 1.55,
              color: tokens.textSecondary,
            ),
          ),
        ),
      SelectableText(
        text.text(_index),
        textDirection: book.lang.direction,
        style: TextStyle(
          fontSize: 16.5,
          height: book.lang.isRtl ? 2 : 1.7,
          color: tokens.textPrimary,
        ),
      ),
      _credit(
        context,
        tokens,
        book.lang.direction,
        book.title,
        book.publisher,
        text,
      ),
    ],
  );

  Widget _words(BuildContext context, AppThemeTokens tokens, LineBook text) {
    final lines = [
      for (final line in text.text(_index).split('\n'))
        if (line.trim().isNotEmpty) line,
    ];
    if (lines.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text(
            context.l10n.wordMeanings,
            style: AppThemes.heading(tokens.textPrimary, 18),
          ),
        ),
        const SizedBox(height: 6),
        for (final line in lines) _word(tokens, line),
        _credit(
          context,
          tokens,
          TextDirection.rtl,
          TafsirBook.wordsTitle,
          '',
          text,
        ),
      ],
    );
  }

  /// "word: meaning", with the word in gold.
  Widget _word(AppThemeTokens tokens, String line) {
    final colon = line.indexOf(':');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: line.substring(0, colon + 1),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: tokens.goldStrong,
              ),
            ),
            TextSpan(text: line.substring(colon + 1)),
          ],
        ),
        textDirection: TextDirection.rtl,
        style: TextStyle(fontSize: 16, height: 1.9, color: tokens.textPrimary),
      ),
    );
  }

  Widget _turner(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    Widget button(String label, IconData icon, int to, {required bool back}) {
      final open = to >= 0 && to < Quran.ayahTotal;
      final parts = [
        Icon(icon, size: 20),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            textAlign: back ? TextAlign.start : TextAlign.end,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
      ];
      return Expanded(
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: tokens.goldStrong,
            minimumSize: const Size(0, 56),
          ),
          onPressed: open ? () => _go(to) : null,
          child: Row(
            mainAxisAlignment: back
                ? MainAxisAlignment.start
                : MainAxisAlignment.end,
            children: back ? parts : parts.reversed.toList(),
          ),
        ),
      );
    }

    return Material(
      color: tokens.surface,
      shape: Border(top: BorderSide(color: tokens.border)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              button(
                l10n.previousAyah,
                RafikIcons.arrowBack,
                _index - 1,
                back: true,
              ),
              button(
                l10n.nextAyah,
                RafikIcons.arrowForward,
                _index + 1,
                back: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a book and shows it, or [failed].
class _Book extends StatefulWidget {
  final String file;
  final Widget Function(LineBook text) builder;
  final Widget failed;

  const _Book({
    super.key,
    required this.file,
    required this.builder,
    this.failed = const SizedBox.shrink(),
  });

  @override
  State<_Book> createState() => _BookState();
}

class _BookState extends State<_Book> {
  late LineBook? _text = LineBook.ready(widget.file);
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (_text == null) _load();
  }

  Future<void> _load() async {
    LineBook? text;
    try {
      text = await LineBook.load(widget.file);
    } catch (e) {
      debugPrint('Tafsir ${widget.file}: $e');
    }
    if (!mounted) return;
    setState(() {
      _text = text;
      _failed = text == null;
    });
  }

  @override
  Widget build(BuildContext context) => switch (_text) {
    final text? => widget.builder(text),
    null => _failed ? widget.failed : const SizedBox(height: 80),
  };
}
