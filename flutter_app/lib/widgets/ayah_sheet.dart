import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../models/quran_edition.dart';
import '../models/quran_writing.dart';
import '../screens/tafsir_screen.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'edition_builder.dart';
import 'pilgrim_sheet.dart';
import 'share_image.dart';

/// The meaning of an ayah in its own language's direction and size.
class MeaningText extends StatelessWidget {
  final QuranEditionText text;
  final int index;
  final double fontSize;
  final Color? color;
  final TextAlign textAlign;

  const MeaningText({
    super.key,
    required this.text,
    required this.index,
    this.fontSize = 16,
    this.color,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final lang = text.edition.lang;
    return Text(
      text.text(index),
      textDirection: lang.direction,
      textAlign: textAlign,
      locale: lang.locale,
      style: TextStyle(
        fontSize: fontSize,
        height: lang.isRtl ? 1.9 : 1.6,
        color: color ?? tokens.textPrimary,
      ),
    );
  }
}

/// One ayah with its meaning and what can be done with it.
Future<void> showAyahSheet(
  BuildContext context, {
  required AppController controller,
  required Quran quran,
  required AyahRef ref,
  required VoidCallback onPlay,
  required VoidCallback onMarkRead,
}) {
  final tokens = Theme.of(context).extension<AppThemeTokens>()!;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: tokens.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    constraints: BoxConstraints(
      maxWidth: 520,
      maxHeight: MediaQuery.sizeOf(context).height * 0.85,
    ),
    builder: (sheet) => _AyahSheet(
      controller: controller,
      quran: quran,
      ayah: ref,
      onPlay: onPlay,
      onMarkRead: onMarkRead,
    ),
  );
}

class _AyahSheet extends StatelessWidget {
  final AppController controller;
  final Quran quran;
  final AyahRef ayah;
  final VoidCallback onPlay;
  final VoidCallback onMarkRead;

  const _AyahSheet({
    required this.controller,
    required this.quran,
    required this.ayah,
    required this.onPlay,
    required this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final index = quran.index(ayah.sura, ayah.aya);
    final library = controller.quranLibrary;
    final edition = library.editionFor(lang);
    final writing = library.writing(quran);

    return EditionBuilder(
      edition: edition,
      builder: (context, meaning, failed) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quran.place(ayah, lang),
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: tokens.textPrimary,
                          ),
                        ),
                        Text(
                          '${l10n.juzN(quran.juzOf(index))} · '
                          '${l10n.pageN(quran.pageOf(index))}',
                          style: TextStyle(
                            fontSize: 13,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    icon: Icon(RafikIcons.close, color: tokens.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      writing.text(ayah.sura, ayah.aya),
                      textDirection: TextDirection.rtl,
                      style: writing.style(tokens, controller.duaFontSize),
                    ),
                    if (failed) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.meaningMissing,
                        style: TextStyle(color: tokens.textSecondary),
                      ),
                    ],
                    if (meaning != null) ...[
                      const SizedBox(height: 10),
                      Divider(height: 1, color: tokens.border),
                      const SizedBox(height: 12),
                      MeaningText(text: meaning, index: index),
                      if (meaning.notes(index).isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          meaning.notes(index),
                          textDirection: meaning.edition.lang.direction,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.6,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        meaning.edition.title,
                        textDirection: meaning.edition.lang.direction,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.goldStrong,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    _TafsirRow(
                      onTap: () => openTafsir(context, controller, quran, ayah),
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: tokens.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListenableBuilder(
                    listenable: library,
                    builder: (context, _) {
                      final saved = library.isSaved(index);
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Action(
                            icon: RafikIcons.playArrow,
                            label: l10n.playFromHere,
                            onTap: () {
                              Navigator.of(context).pop();
                              onPlay();
                            },
                          ),
                          _Action(
                            icon: saved
                                ? RafikIcons.bookmark
                                : RafikIcons.bookmarkAdd,
                            label: saved ? l10n.unsaveAyah : l10n.saveAyah,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              library.toggleSaved(index);
                            },
                          ),
                          _Action(
                            icon: RafikIcons.iosShare,
                            label: l10n.shareAsImage,
                            onTap: () => showPilgrimSheet(
                              context,
                              AyahImageSheet(
                                quran: quran,
                                writing: writing,
                                ayah: ayah,
                                meaning: meaning,
                              ),
                            ),
                          ),
                          _Action(
                            icon: RafikIcons.copy,
                            label: l10n.copyText,
                            onTap: () => _copy(context, meaning, index),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      onMarkRead();
                    },
                    icon: const Icon(RafikIcons.flag),
                    label: Text(l10n.markStoppedHere),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copy(BuildContext context, QuranEditionText? meaning, int index) {
    final place = quran.place(ayah, context.appLang);
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.ayahCopied;
    Clipboard.setData(ClipboardData(
      text: [
        // Uthmani for both scripts: other apps have fonts that can show it.
        quran.forDisplay(ayah.sura, ayah.aya).text,
        if (meaning != null)
          '${meaning.text(index)}\n${meaning.edition.title}',
        place,
      ].join('\n\n'),
    ));
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// The way from an ayah to the page that explains it.
class _TafsirRow extends StatelessWidget {
  final VoidCallback onTap;

  const _TafsirRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Material(
      color: tokens.primarySurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Icon(RafikIcons.menuBook, size: 22, color: tokens.goldStrong),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.l10n.tafsirRead,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: tokens.onPrimarySurface,
                    ),
                  ),
                ),
                Icon(RafikIcons.chevronRight, color: tokens.goldStrong),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Action({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            children: [
              Icon(icon, color: tokens.goldStrong),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: tokens.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A picture of the ayah, with its meaning when one is chosen.
class AyahImageSheet extends StatefulWidget {
  final Quran quran;
  final QuranWriting writing;
  final AyahRef ayah;
  final QuranEditionText? meaning;

  const AyahImageSheet({
    super.key,
    required this.quran,
    required this.writing,
    required this.ayah,
    required this.meaning,
  });

  @override
  State<AyahImageSheet> createState() => _AyahImageSheetState();
}

class _AyahImageSheetState extends State<AyahImageSheet> {
  final _boundary = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final name = 'rafik_${widget.ayah.sura}_${widget.ayah.aya}.png';
    var result = ShareImageResult.failed;
    try {
      result = await shareBoundaryImage(_boundary, name);
    } catch (e) {
      debugPrint('Ayah image: $e');
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == ShareImageResult.shared) return;
    // The message shows on the page below, so close the sheets over it.
    navigator.popUntil((route) => route is PageRoute);
    messenger.showSnackBar(SnackBar(
      content: Text(
        result == ShareImageResult.saved
            ? l10n.ayahImageSaved(name)
            : l10n.couldNotSaveImage,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final meaning = widget.meaning;
    final ayah = widget.ayah;
    final arabic = widget.writing.text(ayah.sura, ayah.aya);
    const paper = AppThemeTokens.warmParchment;
    return PilgrimSheet(
      title: l10n.shareAsImage,
      icon: RafikIcons.iosShare,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: _busy ? null : _share,
          icon: const Icon(RafikIcons.image),
          label: Text(kIsWeb ? l10n.saveImagePng : l10n.shareAsImage),
        ),
        const SizedBox(height: 14),
        RepaintBoundary(
          key: _boundary,
          child: Container(
            color: paper.headerBg,
            padding: const EdgeInsets.fromLTRB(26, 34, 26, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  arabic,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: widget.writing
                      .style(paper, arabic.length > 400 ? 20 : 27)
                      .copyWith(color: paper.onHeader),
                ),
                if (meaning != null) ...[
                  const SizedBox(height: 16),
                  MeaningText(
                    text: meaning,
                    index: widget.quran.index(ayah.sura, ayah.aya),
                    fontSize: 14.5,
                    color: paper.onHeaderMuted,
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  widget.quran.place(ayah, context.appLang),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppThemeTokens.darkGold.gold,
                  ),
                ),
                if (meaning != null)
                  Text(
                    meaning.edition.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: paper.onHeaderMuted),
                  ),
                const SizedBox(height: 18),
                Text(
                  l10n.shareBrand,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: paper.onHeaderMuted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
