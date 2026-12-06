import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../screens/checklist_sheet.dart';
import '../screens/emergency_sheet.dart';
import '../screens/way_back_sheet.dart';
import '../theme/app_themes.dart';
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
              height: 40,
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
        button(Icons.checklist_rounded, l10n.toolChecklist, tokens.emerald,
            () => const ChecklistSheet()),
        const SizedBox(width: 6),
        button(Icons.near_me_rounded, l10n.toolWayBack, tokens.emerald,
            () => const WayBackSheet()),
        const SizedBox(width: 6),
        button(Icons.emergency_rounded, l10n.toolEmergency, Colors.red.shade600,
            () => const EmergencySheet()),
      ],
    );
  }
}
