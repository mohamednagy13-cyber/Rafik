import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../screens/checklist_sheet.dart';
import '../screens/emergency_sheet.dart';
import '../screens/lost_card_screen.dart';
import '../screens/way_back_sheet.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'ornament.dart';
import 'pilgrim_sheet.dart';

/// Checklist, way back and emergency numbers, one tap from the guide.
class PilgrimToolsBar extends StatelessWidget {
  const PilgrimToolsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;

    Widget button(
      IconData icon,
      String label,
      Color color,
      Widget Function() sheet,
    ) {
      return Expanded(
        child: Material(
          color: tokens.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => showPilgrimSheet(context, sheet()),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tokens.border),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Icon(icon, size: 17, color: color),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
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

    return Row(
      children: [
        button(RafikIcons.checklist, l10n.toolChecklist, tokens.goldStrong,
            () => const ChecklistSheet()),
        const SizedBox(width: 6),
        button(RafikIcons.wayBack, l10n.toolWayBack, tokens.goldStrong,
            () => const WayBackSheet()),
        const SizedBox(width: 6),
        button(RafikIcons.emergency, l10n.toolEmergency, tokens.danger,
            () => const EmergencySheet()),
      ],
    );
  }
}

/// The same help on Today, on star plates, with the "I'm lost" card first.
class PilgrimPlates extends StatelessWidget {
  const PilgrimPlates({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;

    Widget plate(
      IconData icon,
      String label,
      VoidCallback onTap, {
      Color? color,
    }) => Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
          child: Column(
            children: [
              StarPlate(
                size: 58,
                child: Icon(icon, size: 27, color: color ?? tokens.goldStrong),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: tokens.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        plate(
          RafikIcons.helpCircle,
          l10n.lostCard,
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const LostCardScreen()),
          ),
        ),
        plate(
          RafikIcons.wayBack,
          l10n.toolWayBack,
          () => showPilgrimSheet(context, const WayBackSheet()),
        ),
        plate(
          RafikIcons.emergency,
          l10n.toolEmergency,
          () => showPilgrimSheet(context, const EmergencySheet()),
          color: tokens.danger,
        ),
        plate(
          RafikIcons.checklist,
          l10n.toolChecklist,
          () => showPilgrimSheet(context, const ChecklistSheet()),
        ),
      ],
    );
  }
}
