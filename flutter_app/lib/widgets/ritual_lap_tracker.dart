import 'package:flutter/material.dart';
import '../l10n/app_lang.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

/// Compact single-line 7-lap tracker bar (~38px height) for the Duas tab.
class RitualLapTracker extends StatelessWidget {
  final AppController controller;

  const RitualLapTracker({super.key, required this.controller});

  Future<void> _confirmReset(BuildContext context) async {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final isTawaf = controller.lapMode != 'sai';
    final modeName =
        isTawaf ? controller.strings.tawafLabel : controller.strings.saiLabel;
    final count = isTawaf ? controller.tawafLaps : controller.saiLaps;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tokens.borderStrong),
        ),
        title: Text(
          context.l10n.confirmLapReset,
          style: TextStyle(color: tokens.goldStrong),
        ),
        content: Text(
          context.l10n.resetCounterCurrentlyOf7(modeName, count),
          style: TextStyle(color: tokens.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: tokens.danger,
              foregroundColor: tokens.onPrimary,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.reset),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resetLap();
    }
  }

  void _onLapTap(BuildContext context) {
    if (controller.lapMode == 'jamarat') {
      controller.setLapMode('tawaf');
    }
    final before = controller.lapMode == 'sai'
        ? controller.saiLaps
        : controller.tawafLaps;
    if (before >= 7) return;
    controller.incrementLap();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Text(
            context.l10n.countedLapOf7(before + 1),
          ),
          action: SnackBarAction(
            label: context.l10n.undo,
            onPressed: controller.decrementLap,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final t = controller.strings;
    final isTawaf = controller.lapMode != 'sai';
    final count = isTawaf ? controller.tawafLaps : controller.saiLaps;
    final isComplete = count >= 7;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 2, 12, 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isComplete ? tokens.goldStrong : tokens.border,
        ),
      ),
      child: Row(
        children: [
          _ModeChip(
            label: '${t.tawafLabel} ${controller.tawafLaps}/7',
            selected: isTawaf,
            tokens: tokens,
            onTap: () => controller.setLapMode('tawaf'),
          ),
          const SizedBox(width: 4),
          _ModeChip(
            label: '${t.saiLabel} ${controller.saiLaps}/7',
            selected: !isTawaf,
            tokens: tokens,
            onTap: () => controller.setLapMode('sai'),
          ),
          const SizedBox(width: 6),
          // 7 compact progress dots
          Expanded(
            child: Row(
              children: List.generate(7, (idx) {
                final done = idx < count;
                return Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: done ? tokens.primary : tokens.surfaceElevated,
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 6),
          // +1 Lap Button
          Material(
            color: isComplete ? tokens.primary : tokens.primarySurface,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _onLapTap(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: tokens.goldStrong),
                ),
                child: Text(
                  isComplete
                      ? '✓ 7/7'
                      : (context.l10n.lap),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color:
                        isComplete ? tokens.onPrimary : tokens.onPrimarySurface,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          // Safe Reset Icon
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: count > 0 ? () => _confirmReset(context) : null,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                RafikIcons.lockReset,
                size: 17,
                color: count > 0
                    ? tokens.textSecondary
                    : tokens.textSecondary.withValues(alpha: 0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? tokens.primary : tokens.surfaceElevated,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: selected ? tokens.onPrimary : tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
