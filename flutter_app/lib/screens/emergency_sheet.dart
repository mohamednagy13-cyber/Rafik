import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/pilgrim_tools_data.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/lost_card_button.dart';
import '../widgets/my_contacts.dart';
import '../widgets/pilgrim_sheet.dart';

/// Official numbers (built in, so they work offline) and the pilgrim's own.
class EmergencySheet extends StatelessWidget {
  const EmergencySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return PilgrimSheet(
      title: l10n.emergencyTitle,
      icon: RafikIcons.emergency,
      children: [
        // Closes the sheet, so contacts edited on the card are not shown stale.
        LostCardButton(onOpen: () => Navigator.of(context).pop()),
        const SizedBox(height: 12),
        Text(
          l10n.emergencyInsideSaudi,
          style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
        ),
        const SizedBox(height: 10),
        for (final entry in kEmergencyNumbers)
          NumberTile(title: entry.label(l10n), number: entry.number),
        const SizedBox(height: 8),
        const MyContacts(),
      ],
    );
  }
}
