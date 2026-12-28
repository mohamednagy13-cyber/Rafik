import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

class CompletionAction {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  const CompletionAction(
    this.label,
    this.icon,
    this.onTap, {
    this.primary = false,
  });
}

/// A calm end point after 7 rounds or a finished Umrah or Hajj: a check mark,
/// a short dua of acceptance and what to do next. Each action closes the sheet.
Future<void> showCompletionSheet(
  BuildContext context, {
  required String title,
  required String message,
  String? detail,
  List<CompletionAction> actions = const [],
  required String closeLabel,
}) {
  HapticFeedback.heavyImpact();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheet) {
      final tokens = Theme.of(sheet).extension<AppThemeTokens>()!;
      final still = MediaQuery.disableAnimationsOf(sheet);
      void run(VoidCallback action) {
        Navigator.of(sheet).pop();
        action();
      }

      return Container(
        decoration: BoxDecoration(
          color: tokens.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: still ? 1 : 0.6, end: 1),
                    duration: Duration(milliseconds: still ? 0 : 450),
                    curve: Curves.easeOutBack,
                    builder: (_, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tokens.primarySurface,
                      ),
                      child: Icon(
                        RafikIcons.check,
                        size: 44,
                        color: tokens.goldStrong,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: tokens.goldStrong),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                for (final action in actions) ...[
                  action.primary
                      ? FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: tokens.primary,
                            foregroundColor: tokens.onPrimary,
                            minimumSize: const Size(0, 46),
                          ),
                          onPressed: () => run(action.onTap),
                          icon: Icon(action.icon),
                          label: Text(action.label),
                        )
                      : OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: tokens.textPrimary,
                            side: BorderSide(color: tokens.border),
                            minimumSize: const Size(0, 46),
                          ),
                          onPressed: () => run(action.onTap),
                          icon: Icon(action.icon),
                          label: Text(action.label),
                        ),
                  const SizedBox(height: 8),
                ],
                TextButton(
                  onPressed: () => Navigator.of(sheet).pop(),
                  child: Text(closeLabel),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
