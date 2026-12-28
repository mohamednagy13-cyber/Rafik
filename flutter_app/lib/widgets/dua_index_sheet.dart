import 'package:flutter/material.dart';
import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

class DuaIndexSheet extends StatelessWidget {
  final AppController controller;

  const DuaIndexSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final list = controller.activeList;
    final currentIdx = controller.currentIndex;
    final sectionTitle = controller.isFavoritesMode
        ? controller.strings.favorites
        : controller.strings.sectionLabel(
            controller.currentSection,
            adhkarMode: controller.effectiveAdhkarMode,
          );

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(
          top: BorderSide(color: tokens.borderStrong, width: 1.4),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.borderStrong,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(
                children: [
                  Icon(RafikIcons.formatListNumbered,
                      color: tokens.goldStrong),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.index(sectionTitle, list.length),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: tokens.goldStrong,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.close,
                    icon: Icon(RafikIcons.close, color: tokens.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: tokens.border),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, idx) {
                  final card = list[idx];
                  final selected = idx == currentIdx;
                  final isFav = controller.isFavorite(card);

                  return Material(
                    color: selected
                        ? tokens.gold.withValues(alpha: 0.16)
                        : tokens.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        controller.jumpToIndex(idx);
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? tokens.gold : tokens.border,
                            width: selected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selected ? tokens.gold : tokens.surface,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                '${idx + 1}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: selected
                                      ? tokens.onGold
                                      : tokens.goldStrong,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    CardLabels.title(
                                        card.title, context.appLang),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? tokens.goldStrong
                                          : tokens.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    CardLabels.badge(
                                        card.badge, context.appLang),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: tokens.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (card.hasQuranAudio)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Icon(
                                  RafikIcons.graphicEq,
                                  size: 16,
                                  color: tokens.goldStrong,
                                ),
                              ),
                            if (isFav)
                              Icon(
                                RafikIcons.star,
                                size: 17,
                                color: tokens.gold,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
