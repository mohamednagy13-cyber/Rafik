import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../widgets/completion_sheet.dart';
import '../widgets/pilgrim_sheet.dart';

const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

String _arabicNumber(int n) =>
    '$n'.split('').map((d) => _arabicDigits[int.parse(d)]).join();

/// One sura, opened at [startAya], with recitation and the reading bookmark.
class QuranReader extends StatefulWidget {
  final AppController controller;
  final Quran quran;
  final int sura;
  final int startAya;

  const QuranReader({
    super.key,
    required this.controller,
    required this.quran,
    required this.sura,
    required this.startAya,
  });

  @override
  State<QuranReader> createState() => _QuranReaderState();
}

class _QuranReaderState extends State<QuranReader> {
  late int _sura = widget.sura;
  late int _startAya = widget.startAya;
  bool? _audioSaved;
  double? _saving;

  AppController get _c => widget.controller;
  Quran get _quran => widget.quran;
  QuranSura get _info => _quran.sura(_sura);

  @override
  void initState() {
    super.initState();
    _checkAudio();
  }

  @override
  void dispose() {
    // Recitation belongs to this screen; stop it after the frame, not while
    // the tree is being taken down.
    if (_c.quranPlayingAyah != null) {
      scheduleMicrotask(() => _c.stopAllPlayback(silentStatus: true));
    }
    super.dispose();
  }

  Future<void> _checkAudio() async {
    if (kIsWeb) return;
    final saved = await _c.isSuraAudioSaved(_sura, _info.ayahCount);
    if (mounted) setState(() => _audioSaved = saved);
  }

  Future<void> _saveAudio() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = 0);
    await _c.saveSuraAudio(_sura, _info.ayahCount, (done, total) {
      if (mounted) setState(() => _saving = done / total);
    });
    final saved = await _c.isSuraAudioSaved(_sura, _info.ayahCount);
    if (!mounted) return;
    setState(() {
      _saving = null;
      _audioSaved = saved;
    });
    messenger.showSnackBar(SnackBar(
      content: Text(saved ? l10n.suraAudioSaved : l10n.saveAudioFailed),
    ));
  }

  void _goTo(int sura) {
    _c.stopAllPlayback(silentStatus: true);
    setState(() {
      _sura = sura;
      _startAya = 1;
      _audioSaved = null;
    });
    _checkAudio();
  }

  Future<void> _markRead(int aya) async {
    final progress = _c.quranProgress;
    final days = progress.khatma?.days;
    final finished = await progress.setBookmark(_quran.index(_sura, aya));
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
          Icons.restart_alt_rounded,
          () => progress.startKhatma(days ?? 30),
          primary: true,
        ),
      ],
      closeLabel: l10n.close,
    );
  }

  void _ayahActions(int aya) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final messenger = ScaffoldMessenger.of(context);
    final place = '${_info.name(context.appLang)} $_sura:$aya';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tokens.surface,
      builder: (sheet) {
        void run(VoidCallback action) {
          Navigator.of(sheet).pop();
          action();
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  place,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: tokens.goldStrong,
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.play_arrow_rounded, color: tokens.emerald),
                title: Text(l10n.playFromHere),
                onTap: () => run(
                  () => _c.playQuranFrom(_sura, aya, _info.ayahCount),
                ),
              ),
              ListTile(
                leading: Icon(Icons.bookmark_rounded, color: tokens.goldStrong),
                title: Text(l10n.markStoppedHere),
                onTap: () => run(() => _markRead(aya)),
              ),
              ListTile(
                leading: Icon(Icons.copy_rounded, color: tokens.textSecondary),
                title: Text(l10n.copyText),
                onTap: () => run(() {
                  Clipboard.setData(ClipboardData(
                    text: '${_quran.text(_sura, aya)}\n($place)',
                  ));
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.ayahCopied)),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final info = _info;

    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: tokens.surface,
        foregroundColor: tokens.textPrimary,
        title: Text(
          info.name(lang),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          ListenableBuilder(
            listenable: _c,
            builder: (context, _) {
              final playing = _c.quranPlayingAyah?.sura == _sura;
              return IconButton(
                tooltip: playing ? l10n.stopAudio : l10n.playFromHere,
                icon: Icon(
                  playing ? Icons.stop_circle_rounded : Icons.play_circle_rounded,
                  color: playing ? tokens.danger : tokens.emerald,
                ),
                onPressed: () => playing
                    ? _c.stopAllPlayback()
                    : _c.playQuranFrom(_sura, _startAya, info.ayahCount),
              );
            },
          ),
          if (!kIsWeb)
            _saving != null
                ? Padding(
                    padding: const EdgeInsets.all(14),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        value: _saving,
                        strokeWidth: 2.5,
                        color: tokens.emerald,
                      ),
                    ),
                  )
                : IconButton(
                    tooltip: _audioSaved == true
                        ? l10n.suraAudioSaved
                        : l10n.saveSuraAudio,
                    icon: Icon(
                      _audioSaved == true
                          ? Icons.download_done_rounded
                          : Icons.download_rounded,
                      color: _audioSaved == true
                          ? tokens.emerald
                          : tokens.textSecondary,
                    ),
                    onPressed: _audioSaved == true ? null : _saveAudio,
                  ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([_c, _c.quranProgress]),
        builder: (context, _) => _ayat(tokens),
      ),
    );
  }

  Widget _ayat(AppThemeTokens tokens) {
    final count = _info.ayahCount;
    Widget item(int aya) => _AyahTile(
          key: ValueKey('ayah-$_sura-$aya'),
          quran: _quran,
          sura: _sura,
          aya: aya,
          fontSize: _c.duaFontSize,
          playing: _c.quranPlayingAyah == AyahRef(_sura, aya),
          bookmarked: _c.quranProgress.bookmark == _quran.index(_sura, aya),
          onTap: () => _ayahActions(aya),
        );
    final header = _SuraHeader(quran: _quran, sura: _sura);
    final footer = _ReaderFooter(
      quran: _quran,
      sura: _sura,
      onOpen: _goTo,
    );

    if (_startAya <= 1) {
      return ListView.builder(
        key: ValueKey('sura-$_sura'),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: count + 2,
        itemBuilder: (_, i) => i == 0
            ? header
            : (i <= count ? item(i) : footer),
      );
    }
    // Opens at [_startAya] without measuring the ayat above it: the list
    // grows upwards from that ayah and downwards from it.
    final center = ValueKey('from-$_sura-$_startAya');
    return CustomScrollView(
      key: ValueKey('sura-$_sura-$_startAya'),
      center: center,
      slivers: [
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => i == _startAya - 1 ? header : item(_startAya - 1 - i),
            childCount: _startAya,
          ),
        ),
        SliverList(
          key: center,
          delegate: SliverChildBuilderDelegate(
            (_, i) => _startAya + i <= count ? item(_startAya + i) : footer,
            childCount: count - _startAya + 2,
          ),
        ),
      ],
    );
  }
}

class _SuraHeader extends StatelessWidget {
  final Quran quran;
  final int sura;

  const _SuraHeader({required this.quran, required this.sura});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final info = quran.sura(sura);
    final basmala = quran.forDisplay(sura, 1).basmala;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(
            'سُورَةُ ${info.nameArabic}',
            textDirection: TextDirection.rtl,
            style: AppThemes.duaTextStyle(tokens, 26)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            [
              if (!context.appLang.isRtl) info.nameLatin,
              l10n.ayatCount(info.ayahCount),
              info.meccan ? l10n.meccan : l10n.medinan,
            ].join(' · '),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
          ),
          if (basmala != null) ...[
            const SizedBox(height: 12),
            Text(
              basmala,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppThemes.duaTextStyle(tokens, 22),
            ),
          ],
        ],
      ),
    );
  }
}

class _AyahTile extends StatelessWidget {
  final Quran quran;
  final int sura;
  final int aya;
  final double fontSize;
  final bool playing;
  final bool bookmarked;
  final VoidCallback onTap;

  const _AyahTile({
    super.key,
    required this.quran,
    required this.sura,
    required this.aya,
    required this.fontSize,
    required this.playing,
    required this.bookmarked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final style = AppThemes.duaTextStyle(tokens, fontSize).copyWith(height: 2.0);
    return Material(
      color: playing ? tokens.emeraldSurface : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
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
                  TextSpan(text: quran.forDisplay(sura, aya).text),
                  TextSpan(
                    // End-of-ayah sign with the number in Arabic digits,
                    // after a no-break space so it never sits alone on a line.
                    text: ' ۝${_arabicNumber(aya)}',
                    style: TextStyle(color: tokens.goldStrong),
                  ),
                ]),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.start,
                style: style,
              ),
              if (bookmarked || quran.isSajda(sura, aya))
                Wrap(
                  spacing: 12,
                  children: [
                    if (bookmarked)
                      _Tag(Icons.bookmark_rounded, l10n.bookmarkHere,
                          tokens.goldStrong),
                    if (quran.isSajda(sura, aya))
                      _Tag(Icons.south_rounded, l10n.sajda, tokens.emerald),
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
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _ReaderFooter extends StatelessWidget {
  final Quran quran;
  final int sura;
  final void Function(int sura) onOpen;

  const _ReaderFooter({
    required this.quran,
    required this.sura,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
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
                    backgroundColor: tokens.emerald,
                    foregroundColor: Colors.white,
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
              Uri.parse(Quran.sourceUrl),
              copy: Quran.sourceUrl,
              copiedMessage: l10n.linkCopied,
            ),
            child: Text(
              l10n.quranSource,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: tokens.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
