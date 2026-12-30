import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/card_backdrop.dart';
import '../models/quran.dart';
import '../models/quran_edition.dart';
import '../models/quran_writing.dart';
import '../theme/app_themes.dart';
import '../widgets/card_canvas.dart';
import 'card_studio.dart';

/// An ayah as it is written in the reader, its place, and its [meaning] with
/// who published it.
CardContent ayahContent({
  required Quran quran,
  required QuranWriting writing,
  required AyahRef ayah,
  required QuranEditionText? meaning,
  required AppLang lang,
}) => CardContent(
  main: writing.text(ayah.sura, ayah.aya),
  mainStyle: (size) => writing.style(AppThemeTokens.darkGold, size),
  body: meaning?.text(quran.index(ayah.sura, ayah.aya)),
  bodyLang: meaning?.edition.lang ?? lang,
  title: quran.place(ayah, lang),
  credit: meaning?.edition.title,
);

/// A picture of an ayah to share or to keep on the lock screen.
class AyahCardScreen extends StatefulWidget {
  final Quran quran;
  final QuranWriting writing;
  final AyahRef ayah;

  /// Null when no meaning is chosen or it could not be read.
  final QuranEditionText? meaning;

  const AyahCardScreen({
    super.key,
    required this.quran,
    required this.writing,
    required this.ayah,
    required this.meaning,
  });

  @override
  State<AyahCardScreen> createState() => _AyahCardScreenState();
}

class _AyahCardScreenState extends State<AyahCardScreen> {
  bool _withMeaning = true;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final ayah = widget.ayah;
    return CardStudio(
      title: context.l10n.ayahImageAction,
      filename: 'rafiqy_${ayah.sura}_${ayah.aya}',
      backdrop: CardBackdrop.cloth,
      content: ayahContent(
        quran: widget.quran,
        writing: widget.writing,
        ayah: ayah,
        meaning: _withMeaning ? widget.meaning : null,
        lang: context.appLang,
      ),
      controls: [
        if (widget.meaning != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _withMeaning,
            activeTrackColor: tokens.goldStrong,
            onChanged: (on) => setState(() => _withMeaning = on),
            title: Text(
              context.l10n.cardMeaning,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: tokens.textPrimary,
              ),
            ),
          ),
      ],
    );
  }
}
