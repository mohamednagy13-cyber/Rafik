import 'package:flutter/material.dart';
import '../l10n/app_lang.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

/// Sakina Minimal — Simple, calm 3-button thumb control bar: [ Prev ]  [ Play / Stop ]  [ Next ]
class PlaybackDock extends StatelessWidget {
  final AppController controller;

  const PlaybackDock({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final isPlaying = controller.isPlaying || controller.isAutoAdvance;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Physical LEFT: Back / Previous Dua
            _CircleNavBtn(
              icon: RafikIcons.chevronLeft,
              tooltip: controller.strings.prevBtn,
              tokens: tokens,
              onTap: () => controller.prevCard(autoPlay: false),
            ),
            const SizedBox(width: 18),

            // Primary Play / Stop Emerald Pill FAB. It gives way on a narrow
            // phone so the row never runs off the screen.
            Flexible(
              child: Semantics(
                button: true,
                label: isPlaying
                    ? (context.l10n.stopAudio)
                    : (context.l10n.listen),
                child: Material(
                  color: isPlaying ? tokens.danger : tokens.primary,
                  borderRadius: BorderRadius.circular(99),
                  elevation: 4,
                  shadowColor: (isPlaying ? tokens.danger : tokens.primary)
                      .withValues(alpha: 0.35),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () {
                      if (isPlaying) {
                        controller.stopAllPlayback();
                      } else {
                        controller.playCurrent(forceAudio: true);
                      }
                    },
                    child: Container(
                      height: 54,
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      alignment: Alignment.center,
                      child: Directionality(
                        textDirection: context.appLang.direction,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isPlaying
                                  ? RafikIcons.stop
                                  : RafikIcons.playArrow,
                              size: 24,
                              color: isPlaying
                                ? Theme.of(context).colorScheme.onError
                                : tokens.onPrimary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  isPlaying
                                      ? (controller.totalReps > 1 &&
                                                controller.currentRep > 0
                                            ? (context.l10n.stop(
                                                controller.currentRep,
                                                controller.totalReps,
                                              ))
                                            : (context.l10n.stop2))
                                      : (context.l10n.listen),
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: isPlaying
                                ? Theme.of(context).colorScheme.onError
                                : isPlaying
                                    ? Theme.of(context).colorScheme.onError
                                    : tokens.onPrimary,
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
              ),
            ),
            const SizedBox(width: 18),

            // Physical RIGHT: Next Dua
            _CircleNavBtn(
              icon: RafikIcons.chevronRight,
              tooltip: context.l10n.nextDua,
              tokens: tokens,
              onTap: () => controller.nextCard(autoPlay: true),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleNavBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _CircleNavBtn({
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
        color: tokens.surface,
        shape: CircleBorder(side: BorderSide(color: tokens.border)),
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 50,
            height: 50,
            child: Icon(icon, size: 26, color: tokens.textPrimary),
          ),
        ),
      ),
    );
  }
}
