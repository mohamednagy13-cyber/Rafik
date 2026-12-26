import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../screens/lost_card_screen.dart';
import '../theme/app_themes.dart';

/// Opens the "I'm lost" card in one tap.
class LostCardButton extends StatelessWidget {
  /// Runs just before the card opens.
  final VoidCallback? onOpen;

  const LostCardButton({super.key, this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Material(
      color: tokens.emeraldSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: tokens.emerald),
      ),
      child: InkWell(
        onTap: () {
          final navigator = Navigator.of(context);
          onOpen?.call();
          navigator.push(
            MaterialPageRoute<void>(builder: (_) => const LostCardScreen()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.pan_tool_rounded, size: 24, color: tokens.emerald),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.lostCard,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                        color: tokens.onEmeraldSurface,
                      ),
                    ),
                    Text(
                      l10n.lostCardHint,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: tokens.onEmeraldSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
