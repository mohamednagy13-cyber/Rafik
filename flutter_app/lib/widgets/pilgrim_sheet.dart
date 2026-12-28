import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../services/android_widget_reminder_service.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

/// Opens a tall bottom sheet with the app's usual handle, title and close button.
Future<void> showPilgrimSheet(BuildContext context, Widget child) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => child,
  );
}

class PilgrimSheet extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const PilgrimSheet({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.88,
      decoration: BoxDecoration(
        color: tokens.canvas,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: tokens.borderStrong,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 4),
            child: Row(
              children: [
                Icon(icon, color: tokens.goldStrong),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.close,
                  icon: Icon(RafikIcons.close, color: tokens.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

/// A bordered card matching the rest of the app.
class PilgrimCard extends StatelessWidget {
  final Widget child;

  const PilgrimCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(color: Colors.transparent, child: child),
    );
  }
}

/// Opens a phone number or web page; where that is not possible, copies [copy]
/// and shows [copiedMessage] so the pilgrim still has it.
Future<void> openOrCopy(
  BuildContext context,
  Uri uri, {
  required String copy,
  required String copiedMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await AndroidWidgetReminderService.openLink(uri)) return;
  await Clipboard.setData(ClipboardData(text: copy));
  messenger.showSnackBar(SnackBar(content: Text(copiedMessage)));
}

Future<bool> confirmAction(
  BuildContext context, {
  required String message,
  required String action,
}) async {
  final cancel = context.l10n.cancel;
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return yes ?? false;
}
