import 'package:flutter/material.dart';
import '../models/dua_card.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';

/// Compact 4x2 grid of all 8 categories (~66px total height) so all categories
/// and the reading card fit on a single mobile viewport with no scrolling.
class CategoryStrip extends StatelessWidget {
  final AppController controller;

  const CategoryStrip({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final t = c.strings;
    final adhkarMode = c.effectiveAdhkarMode;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: DuaSection.values.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          mainAxisExtent: 30,
        ),
        itemBuilder: (context, idx) {
          final sec = DuaSection.values[idx];
          final selected = !c.isFavoritesMode &&
              c.searchQuery.trim().isEmpty &&
              c.currentSection == sec;
          final count = c.sectionCount(sec);
          final label = t.sectionLabel(sec, adhkarMode: adhkarMode);

          return Semantics(
            button: true,
            selected: selected,
            label: '$label ($count)',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: () => c.switchSection(sec),
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: selected ? tokens.primary : tokens.surface,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: selected ? tokens.primary : tokens.border,
                      width: selected ? 1.2 : 0.9,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected ? sec.activeIcon : sec.icon,
                        size: 13,
                        color: selected ? tokens.onPrimary : tokens.goldStrong,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.2,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                            color:
                                selected ? tokens.onPrimary : tokens.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
