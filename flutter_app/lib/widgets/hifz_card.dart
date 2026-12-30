import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../screens/hifz_screen.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'ornament.dart';

/// "An-Naba 78:1–5", kept in one direction whatever the language.
String portionLabel(Quran quran, int from, int to, AppLang lang) {
  final a = quran.ref(from), b = quran.ref(to);
  final range = a.aya == b.aya ? '${a.aya}' : '${a.aya}–${b.aya}';
  return '${quran.sura(a.sura).name(lang)} \u2066${a.sura}:$range\u2069';
}

/// One line that opens the plan to memorize, with what today asks for. On
/// Today it is there only while there is something to memorize or review.
class HifzCard extends StatelessWidget {
  final AppController controller;
  final Quran quran;
  final bool onToday;

  const HifzCard({
    super.key,
    required this.controller,
    required this.quran,
    this.onToday = false,
  });

  static bool isDue(AppController c) =>
      c.hifz.goal != null || c.hifz.pieces.isNotEmpty;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller.hifz,
        builder: (context, _) => _card(context),
      );

  Widget _card(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final plan = controller.hifz;
    final today = controller.worshipDay;
    final next = plan.newDone(today) ? null : plan.next(quran);
    final reviews = plan.review(quran, today).length;
    final detail = !isDue(controller)
        ? l10n.hifzHint
        : [
            if (next != null)
              portionLabel(quran, next.from, next.to, context.appLang),
            if (reviews > 0) l10n.hifzToReview(reviews),
            if (next == null && reviews == 0) l10n.hifzTodayDone,
          ].join(' · ');
    return Material(
      color: tokens.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(onToday ? 20 : 18),
        side: BorderSide(color: tokens.border),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => HifzScreen(controller: controller, quran: quran),
          ),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            16, onToday ? 14 : 12, 12, onToday ? 14 : 12),
          child: Row(
            children: [
              if (onToday) ...[
                StarPlate(
                  child: Icon(
                    RafikIcons.autoStories,
                    size: 26,
                    color: tokens.goldStrong,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.hifzTitle,
                      style: onToday
                          ? AppThemes.heading(
                              tokens.textPrimary, 18.5, height: 1.35)
                          : TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: tokens.textPrimary,
                            ),
                    ),
                    Text(
                      detail,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: tokens.textSecondary,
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
