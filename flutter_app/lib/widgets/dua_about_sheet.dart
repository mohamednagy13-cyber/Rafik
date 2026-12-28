import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import '../models/dua_about.dart';
import '../models/dua_card.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'draft_notice.dart';
import 'pilgrim_sheet.dart';

/// The whole note of a dua, and where the dua comes from.
class DuaAboutSheet extends StatelessWidget {
  final AppController controller;
  final DuaCard card;

  const DuaAboutSheet({super.key, required this.controller, required this.card});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = guideLang(context.appLang, controller.translationLang);
    final (note, noteLang) = card.noteIn(lang);
    final source = card.sourceLine(l10n);
    return PilgrimSheet(
      title: l10n.duaAbout,
      icon: RafikIcons.infoOutline,
      children: [
        Text(
          CardLabels.title(card.title, context.appLang),
          style: TextStyle(
            fontSize: 18.5,
            height: 1.45,
            fontWeight: FontWeight.w800,
            color: tokens.textPrimary,
          ),
        ),
        if (DuaAbout.showDrafts && !card.approvedIn(lang)) const DraftNotice(),
        const SizedBox(height: 10),
        Directionality(
          textDirection: noteLang.direction,
          child: Text(
            note,
            style: TextStyle(
              fontSize: 16,
              height: noteLang.isRtl ? 1.85 : 1.6,
              color: tokens.textPrimary,
            ),
          ),
        ),
        if (source != null) ...[
          const SizedBox(height: 24),
          Text(
            l10n.duaAboutSource,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: tokens.goldStrong,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            source,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          for (final reference in card.shownReferences)
            if (reference.url case final url?)
              Semantics(
                link: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => openOrCopy(
                    context,
                    url,
                    copy: '$url',
                    copiedMessage: l10n.guidanceLinkCopied,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            reference.label(context.appLang),
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.goldStrong,
                            ),
                          ),
                        ),
                        Icon(
                          RafikIcons.openInNew,
                          size: 18,
                          color: tokens.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ],
    );
  }
}
