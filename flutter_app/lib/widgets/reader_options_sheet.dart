import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/quran_edition.dart';
import '../models/quran_writing.dart';
import '../state/app_controller.dart';
import '../state/quran_library.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'pilgrim_sheet.dart';

/// View, translation and text size of the Quran reader.
class ReaderOptionsSheet extends StatelessWidget {
  final AppController controller;

  const ReaderOptionsSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final library = controller.quranLibrary;
    return ListenableBuilder(
      listenable: Listenable.merge([controller, library]),
      builder: (context, _) {
        final tokens = Theme.of(context).extension<AppThemeTokens>()!;
        final l10n = context.l10n;
        final lang = context.appLang;
        final edition = library.editionFor(lang);

        Widget heading(String text) => Padding(
              padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: tokens.textSecondary,
                ),
              ),
            );

        Widget choice(String title, String? detail, QuranEdition? value) {
          final selected = edition == value;
          return PilgrimCard(
            child: ListTile(
              selected: selected,
              selectedColor: tokens.goldStrong,
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: detail == null
                  ? null
                  : Text(detail, style: TextStyle(color: tokens.textSecondary)),
              trailing:
                  selected ? Icon(RafikIcons.check, color: tokens.goldStrong) : null,
              onTap: () => library.setEdition(value),
            ),
          );
        }

        return PilgrimSheet(
          title: l10n.readerOptions,
          icon: RafikIcons.menuBook,
          children: [
            SegmentedButton<QuranView>(
              segments: [
                for (final (view, name) in [
                  (QuranView.pages, l10n.viewPages),
                  (QuranView.continuous, l10n.viewContinuous),
                  (QuranView.ayat, l10n.viewByAyah),
                ])
                  ButtonSegment(
                    value: view,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(name, maxLines: 1),
                    ),
                  ),
              ],
              selected: {library.viewFor(lang)},
              showSelectedIcon: false,
              style: segmentStyle(tokens),
              onSelectionChanged: (s) => library.setView(s.first),
            ),
            if (library.viewFor(lang) == QuranView.pages)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.viewPagesHint,
                      style:
                          TextStyle(fontSize: 13, color: tokens.textSecondary),
                    ),
                    InkWell(
                      onTap: () => showLicensePage(context: context),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l10n.mushafSource,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: tokens.goldStrong,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              heading(l10n.quranScript),
              SegmentedButton<QuranScript>(
                segments: [
                  ButtonSegment(
                    value: QuranScript.uthmani,
                    label: Text(l10n.scriptUthmani),
                  ),
                  ButtonSegment(
                    value: QuranScript.indopak,
                    label: Text(l10n.scriptIndopak),
                  ),
                ],
                selected: {library.script},
                showSelectedIcon: false,
                style: segmentStyle(tokens),
                onSelectionChanged: (s) => library.setScript(s.first),
              ),
              if (library.script == QuranScript.indopak)
                InkWell(
                  onTap: () => showLicensePage(context: context),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        l10n.indopakSource,
                        style: TextStyle(fontSize: 12.5, color: tokens.goldStrong),
                      ),
                    ),
                  ),
                ),
            ],
            heading(l10n.textSize),
            Row(
              children: [
                Text('ا', style: AppThemes.duaTextStyle(tokens, 18)),
                Expanded(
                  child: Slider(
                    min: 18,
                    max: 34,
                    divisions: 16,
                    label: '${controller.duaFontSize.round()}',
                    semanticFormatterCallback: (v) =>
                        '${l10n.textSize} ${v.round()}',
                    value: controller.duaFontSize,
                    activeColor: tokens.goldStrong,
                    onChanged: controller.setFontSize,
                  ),
                ),
                Text('ا', style: AppThemes.duaTextStyle(tokens, 32)),
              ],
            ),
            heading(l10n.meaning),
            // The reader's own language first.
            for (final e in [
              QuranEdition.forLang(lang),
              ...QuranEdition.values
                  .where((e) => e != QuranEdition.forLang(lang)),
            ])
              choice(e.lang.nativeName, e.credit, e),
            choice(l10n.meaningOff, null, null),
          ],
        );
      },
    );
  }
}

/// The app's two- and three-way switches: the chosen part filled.
ButtonStyle segmentStyle(AppThemeTokens tokens) => SegmentedButton.styleFrom(
      backgroundColor: tokens.surface,
      foregroundColor: tokens.textPrimary,
      selectedBackgroundColor: tokens.primary,
      selectedForegroundColor: tokens.brightness == Brightness.dark
          ? tokens.canvas
          : tokens.onPrimary,
      side: BorderSide(color: tokens.border),
    );
