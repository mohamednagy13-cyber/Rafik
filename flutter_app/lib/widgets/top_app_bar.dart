import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

class UmrahTopBar extends StatelessWidget {
  final AppController controller;
  final bool isSearchOpen;
  final VoidCallback onToggleSearch;
  final VoidCallback onOpenSettings;

  const UmrahTopBar({
    super.key,
    required this.controller,
    required this.isSearchOpen,
    required this.onToggleSearch,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final t = controller.strings;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: tokens.borderStrong, width: 1.2),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.cover,
                semanticLabel: t.appTitle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                t.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: tokens.goldStrong,
                    ),
              ),
            ),
            const SizedBox(width: 6),
            _HeaderIconButton(
              icon: isSearchOpen ? RafikIcons.close : RafikIcons.search,
              tooltip: t.searchHint(controller.totalDuaCount),
              isActive: isSearchOpen || controller.searchQuery.isNotEmpty,
              tokens: tokens,
              onPressed: onToggleSearch,
            ),
            const SizedBox(width: 6),
            _HeaderIconButton(
              icon: controller.isFavoritesMode
                  ? RafikIcons.star
                  : RafikIcons.starOutline,
              tooltip: '${t.favorites} (${controller.favoritesCount})',
              isActive: controller.isFavoritesMode,
              badgeCount: controller.favoritesCount,
              tokens: tokens,
              onPressed: controller.toggleFavoritesMode,
            ),
            const SizedBox(width: 6),
            _HeaderIconButton(
              icon: RafikIcons.tune,
              tooltip: t.settingsTitle,
              isActive: false,
              tokens: tokens,
              onPressed: onOpenSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isActive;
  final int? badgeCount;
  final AppThemeTokens tokens;
  final VoidCallback onPressed;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.isActive,
    this.badgeCount,
    required this.tokens,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isActive ? tokens.gold : tokens.surface;
    final fg = isActive ? tokens.onGold : tokens.goldStrong;

    return Semantics(
      button: true,
      selected: isActive,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onPressed,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isActive ? tokens.gold : tokens.border,
                  width: 1.1,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, size: 18, color: fg),
                  if (badgeCount != null && badgeCount! > 0)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3.5,
                          vertical: 0.5,
                        ),
                        decoration: BoxDecoration(
                          color: isActive ? tokens.onGold : tokens.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badgeCount! > 99 ? '99+' : '$badgeCount',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: isActive ? tokens.gold : tokens.onPrimary,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
