import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../models/quran_edition.dart';
import '../screens/ayah_card_screen.dart';
import '../models/quran_writing.dart';
import '../screens/tafsir_screen.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'edition_builder.dart';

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
                            icon: RafikIcons.image,
                            label: l10n.ayahImageAction,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AyahCardScreen(
                                  quran: quran,
                                  writing: writing,
                                  ayah: ayah,
                                  meaning: meaning,
                                ),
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
