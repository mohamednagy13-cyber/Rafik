import 'package:flutter/material.dart';
import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import '../models/dua_about.dart';
import '../models/dua_card.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'dua_about_sheet.dart';
import 'dua_index_sheet.dart';
import 'pilgrim_sheet.dart';
import 'share_card_sheet.dart';

/// Sakina Minimal — Calm, generous-whitespace single-viewport Dua sanctuary card.
class DuaReadingCard extends StatelessWidget {
  final AppController controller;
  final DuaCard card;
  final int index;
  final int total;

  const DuaReadingCard({
    super.key,
    required this.controller,
    required this.card,
    required this.index,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final t = controller.strings;
    final isFav = controller.isFavorite(card);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final progress = total > 0 ? (index + 1) / total : 1.0;
    final (note, noteLang) = card.noteIn(
      guideLang(context.appLang, controller.translationLang),
    );
    // New texts only: the older ones have been in the app since before.
    final draft =
        card.section.isDaily &&
        !card.isEmptyPlaceholder &&
        !card.approvedIn(context.appLang);

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v.abs() < 240) return;
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        final goNext = isRtl ? (v > 0) : (v < 0);
        if (goNext) {
          controller.nextCard(autoPlay: true);
        } else {
          controller.prevCard(autoPlay: false);
        }
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: tokens.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: tokens.border, width: 1.0),
                  boxShadow: tokens.brightness == Brightness.dark
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(
                              0xFF0F191C,
                            ).withValues(alpha: 0.045),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                ),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Quiet Top Meta Row: Warm Sandstone Badge + Save & Share
                    Row(
                      children: [
                        // Takes the free width, so a long badge such as
                        // "After-Prayer Adhkar" shortens instead of pushing
                        // Save and Share off the card.
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: tokens.gold.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (card.hasQuranAudio) ...[
                                    Icon(
                                      RafikIcons.graphicEq,
                                      size: 13,
                                      color: tokens.goldStrong,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Flexible(
                                    child: Text(
                                      CardLabels.badge(
                                        card.badge,
                                        context.appLang,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.goldStrong,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (!card.isEmptyPlaceholder) ...[
                          _QuietPill(
                            label: isFav
                                ? (context.l10n.saved2)
                                : (context.l10n.save2),
                            active: isFav,
                            tokens: tokens,
                            onTap: controller.toggleCurrentFavorite,
                          ),
                          const SizedBox(width: 6),
                          _QuietIconBtn(
                            icon: RafikIcons.iosShare,
                            tooltip: context.l10n.share,
                            tokens: tokens,
                            onTap: () {
                              showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => ShareCardSheet(
                                  card: card,
                                  translationLang: controller.translationLang,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),

                    // Center Breathing Dua Sanctuary
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        child: LayoutBuilder(
                          key: ValueKey('${card.keyId}_${card.title}'),
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              physics: const ClampingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: (constraints.maxHeight - 20).clamp(
                                    0.0,
                                    double.infinity,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      CardLabels.title(
                                        card.title,
                                        context.appLang,
                                      ),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Directionality(
                                      textDirection: TextDirection.rtl,
                                      child: SelectableText(
                                        card.dua,
                                        textAlign: TextAlign.center,
                                        style:
                                            AppThemes.duaTextStyle(
                                              tokens,
                                              controller.duaFontSize,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                              height: 2.0,
                                            ),
                                      ),
                                    ),

                                    if (controller.showTransliteration &&
                                        (card.tr?.isNotEmpty ?? false)) ...[
                                      const SizedBox(height: 12),
                                      Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          card.tr!,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13,
                                            height: 1.55,
                                            fontStyle: FontStyle.italic,
                                            color: tokens.goldStrong,
                                          ),
                                        ),
                                      ),
                                    ],

                                    if (controller.translationLang !=
                                            TranslationLang.off &&
                                        (card
                                                .translationFor(
                                                  controller.translationLang,
                                                )
                                                ?.isNotEmpty ??
                                            false)) ...[
                                      const SizedBox(height: 14),
                                      Directionality(
                                        textDirection: controller
                                            .translationLang
                                            .direction,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 11,
                                          ),
                                          decoration: BoxDecoration(
                                            color: tokens.surfaceElevated,
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: SelectableText(
                                            card.translationFor(
                                              controller.translationLang,
                                            )!,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize:
                                                  controller.translationLang ==
                                                      TranslationLang.ur
                                                  ? 16.0
                                                  : 14.0,
                                              height:
                                                  controller.translationLang ==
                                                      TranslationLang.ur
                                                  ? 1.85
                                                  : 1.6,
                                              color: tokens.textSecondary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],

                                    if (card.sourceLine(context.l10n) !=
                                        null) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                        card.sourceLine(context.l10n)!,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: tokens.textSecondary,
                                        ),
                                      ),
                                    ],

                                    if (card.repeat > 1) ...[
                                      const SizedBox(height: 14),
                                      Center(
                                        child: _TasbihPill(
                                          current: controller.tasbihCount,
                                          target: card.repeat,
                                          label: t.repeatLabel(
                                            controller.tasbihCount,
                                            card.repeat,
                                          ),
                                          tokens: tokens,
                                          onTap: controller.incrementTasbih,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    // The note in two lines; a touch opens it in full, with
                    // the source.
                    Divider(height: 1, color: tokens.border),
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: card.isEmptyPlaceholder
                          ? null
                          : () => showPilgrimSheet(
                              context,
                              DuaAboutSheet(controller: controller, card: card),
                            ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 2),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  if (draft && DuaAbout.showDrafts)
                                    Text(
                                      context.l10n.guidanceDraft,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.danger,
                                      ),
                                    ),
                                  Text(
                                    note,
                                    textAlign: TextAlign.center,
                                    textDirection: noteLang.direction,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.5,
                                      color: tokens.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!card.isEmptyPlaceholder) ...[
                              const SizedBox(width: 8),
                              Icon(
                                RafikIcons.infoOutline,
                                semanticLabel: context.l10n.duaAbout,
                                size: 19,
                                color: tokens.goldStrong,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Quiet Progress Indicator & 1-Tap Index Trigger
            InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => DuaIndexSheet(controller: controller),
                );
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Text(
                        context.l10n.positionOfTotal(index + 1, total),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: tokens.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 4,
                            backgroundColor: tokens.surfaceElevated,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              tokens.goldStrong,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        RafikIcons.formatListBulleted,
                        size: 18,
                        color: tokens.goldStrong,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        context.l10n.duaList,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: tokens.goldStrong,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuietPill extends StatelessWidget {
  final String label;
  final bool active;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _QuietPill({
    required this.label,
    required this.active,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? tokens.primarySurface : Colors.transparent,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: active ? Colors.transparent : tokens.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? tokens.goldStrong : tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuietIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _QuietIconBtn({
    required this.icon,
    required this.tooltip,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(99),
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: onTap,
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: tokens.border),
            ),
            child: Icon(icon, size: 15, color: tokens.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _TasbihPill extends StatelessWidget {
  final int current;
  final int target;
  final String label;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _TasbihPill({
    required this.current,
    required this.target,
    required this.label,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final completed = current >= target;
    return Material(
      color: completed ? tokens.primary : tokens.primarySurface,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                completed
                    ? RafikIcons.checkCircle
                    : RafikIcons.touchApp,
                size: 16,
                color: completed ? tokens.onPrimary : tokens.onPrimarySurface,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: completed ? tokens.onPrimary : tokens.onPrimarySurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
