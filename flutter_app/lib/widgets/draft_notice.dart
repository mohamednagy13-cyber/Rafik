import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../theme/app_themes.dart';

/// Says that no qualified reviewer has approved this text yet.
class DraftNotice extends StatelessWidget {
  const DraftNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(top: 14, bottom: 6),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: tokens.dangerSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.guidanceDraft,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: tokens.danger,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.guidanceDraftBody,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: tokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
