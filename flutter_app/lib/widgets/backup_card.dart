import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../services/app_backup.dart';
import '../services/backup_files.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'pilgrim_sheet.dart';

/// Saves the user's data to a file and restores it, for a new phone.
class BackupCard extends StatefulWidget {
  final AppController controller;

  /// Replaced in tests.
  final Future<bool> Function(String text, String filename) save;
  final Future<String?> Function() open;

  const BackupCard({
    super.key,
    required this.controller,
    this.save = BackupFiles.save,
    this.open = BackupFiles.open,
  });

  @override
  State<BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends State<BackupCard> {
  bool _busy = false;

  /// The outcome, on the card itself: a snack bar would be under the sheet.
  String? _outcome;
  bool _failed = false;

  /// Runs [work], which returns the outcome to show and whether it is a failure.
  Future<void> _run(Future<(String?, bool)> Function() work) async {
    setState(() {
      _busy = true;
      _outcome = null;
    });
    final (outcome, failed) = await work();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _outcome = outcome;
      _failed = failed;
    });
  }

  Future<(String?, bool)> _save() async {
    final l10n = context.l10n;
    try {
      final backup = await AppBackup.capture();
      final saved = await widget.save(backup.encode(), backup.filename);
      return (saved ? l10n.backupSaved : null, false);
    } catch (_) {
      return (l10n.backupSaveFailed, true);
    }
  }

  Future<(String?, bool)> _restore() async {
    final l10n = context.l10n;
    final AppBackup backup;
    try {
      final text = await widget.open();
      if (text == null) return (null, false);
      backup = AppBackup.decode(text);
    } on BackupException catch (e) {
      return (
        e.problem == BackupProblem.tooNew
            ? l10n.backupTooNew
            : l10n.backupNotValid,
        true,
      );
    } catch (_) {
      return (l10n.backupNotValid, true);
    }
    if (!mounted) return (null, false);
    final sure = await confirmAction(
      context,
      message: l10n.backupRestoreQuestion(
        DateFormat.yMMMMd(context.appLang.code).format(backup.createdAt),
      ),
      action: l10n.backupRestore,
    );
    if (!sure) return (null, false);
    try {
      await backup.restore();
    } catch (_) {
      return (l10n.backupRestoreFailed, true);
    }
    await widget.controller.reloadFromStorage();
    // The backup may have brought its own language.
    return (widget.controller.l10n.backupRestored, false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(RafikIcons.saveAlt, color: tokens.goldStrong),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.backupTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.backupHint,
            style: TextStyle(
              fontSize: 12,
              color: tokens.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: tokens.primary,
                    foregroundColor: tokens.onPrimary,
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: shape,
                  ),
                  onPressed: _busy ? null : () => _run(_save),
                  child: Text(l10n.backupSave, textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: tokens.goldStrong,
                    side: BorderSide(color: tokens.goldStrong),
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: shape,
                  ),
                  onPressed: _busy ? null : () => _run(_restore),
                  child: Text(l10n.backupRestore, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
          if (_outcome case final outcome?) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _failed
                        ? RafikIcons.errorOutline
                        : RafikIcons.checkCircle,
                    size: 18,
                    color: _failed ? tokens.goldStrong : tokens.goldStrong,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      outcome,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
