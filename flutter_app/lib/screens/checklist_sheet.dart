import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/pilgrim_tools_data.dart';
import '../services/pilgrim_store.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/pilgrim_sheet.dart';

class ChecklistSheet extends StatefulWidget {
  const ChecklistSheet({super.key});

  @override
  State<ChecklistSheet> createState() => _ChecklistSheetState();
}

class _ChecklistSheetState extends State<ChecklistSheet> {
  Set<String> _done = {};

  @override
  void initState() {
    super.initState();
    PilgrimStore.loadChecklist().then((done) {
      if (mounted) setState(() => _done = done);
    });
  }

  void _toggle(String id, bool value) {
    HapticFeedback.selectionClick();
    setState(() => value ? _done.add(id) : _done.remove(id));
    PilgrimStore.saveChecklist(_done);
  }

  Future<void> _reset() async {
    final sure = await confirmAction(
      context,
      message: context.l10n.checklistResetQuestion,
      action: context.l10n.reset,
    );
    if (!sure || !mounted) return;
    setState(() => _done = {});
    await PilgrimStore.saveChecklist(_done);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final items = [for (final g in kChecklist) ...g.items];
    final ticked = items.where((i) => _done.contains(i.id)).length;

    return PilgrimSheet(
      title: l10n.checklistTitle,
      icon: RafikIcons.checklist,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: ticked / items.length,
                  minHeight: 8,
                  backgroundColor: tokens.surfaceElevated,
                  color: tokens.goldStrong,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              l10n.positionOfTotal(ticked, items.length),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: tokens.textPrimary,
              ),
            ),
          ],
        ),
        for (final group in kChecklist) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
            child: Text(
              group.title(l10n),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: tokens.goldStrong,
              ),
            ),
          ),
          PilgrimCard(
            child: Column(
              children: [
                for (final item in group.items) ...[
                  CheckboxListTile(
                    value: _done.contains(item.id),
                    onChanged: (v) => _toggle(item.id, v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: tokens.primary,
                    dense: true,
                    title: Text(
                      item.label(l10n),
                      style: TextStyle(
                        fontSize: 13.5,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ),
                  if (item.opensNusuk)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => openOrCopy(
                          context,
                          nusukUri(),
                          copy: nusukUri().toString(),
                          copiedMessage: l10n.linkCopied,
                        ),
                        icon: const Icon(RafikIcons.openInNew, size: 16),
                        label: Text(l10n.openNusuk),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
        TextButton.icon(
          onPressed: ticked == 0 ? null : _reset,
          icon: const Icon(RafikIcons.restartAlt),
          label: Text(l10n.reset),
        ),
      ],
    );
  }
}
