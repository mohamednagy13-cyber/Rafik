import 'package:flutter/material.dart';
import '../l10n/app_lang.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

class WasiyyaTab extends StatefulWidget {
  final AppController controller;

  const WasiyyaTab({super.key, required this.controller});

  @override
  State<WasiyyaTab> createState() => _WasiyyaTabState();
}

class _WasiyyaTabState extends State<WasiyyaTab> {
  String _filter = 'all'; // 'all', 'pending', 'done'

  Future<void> _showAddDialog() async {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final nameCtrl = TextEditingController();
    final reqCtrl = TextEditingController();

    final quickTags = [
      context.l10n.tagHealing,
      context.l10n.tagProvision,
      context.l10n.tagChildren,
      context.l10n.tagRelief,
      context.l10n.tagMercy,
      context.l10n.tagSuccess,
    ];

    final defaultRequest = context.l10n.goodnessInThisWorldHereafter;

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: tokens.borderStrong),
        ),
        title: Row(
          children: [
            Icon(RafikIcons.volunteerActivism, color: tokens.goldStrong),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.l10n.addPrayerRequest,
                style: TextStyle(
                  color: tokens.goldStrong,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: context.l10n.personName,
                  filled: true,
                  fillColor: tokens.surfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reqCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: context.l10n.prayerRequest,
                  filled: true,
                  fillColor: tokens.surfaceElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: quickTags.map((tag) {
                  return ActionChip(
                    label: Text(tag, style: const TextStyle(fontSize: 11.5)),
                    backgroundColor: tokens.surfaceElevated,
                    side: BorderSide(color: tokens.border),
                    onPressed: () {
                      final cur = reqCtrl.text.trim();
                      reqCtrl.text = cur.isEmpty ? tag : '$cur، $tag';
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: tokens.primary,
              foregroundColor: tokens.onPrimary,
            ),
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );

    if (added == true && nameCtrl.text.trim().isNotEmpty) {
      await widget.controller.addWasiyya(
        personName: nameCtrl.text.trim(),
        requestText: reqCtrl.text.trim().isEmpty
            ? defaultRequest
            : reqCtrl.text.trim(),
      );
    }
    nameCtrl.dispose();
    reqCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final all = c.wasiyyaItems;
    final doneCount = all.where((i) => i.isPrayed).length;
    final pendingCount = all.length - doneCount;

    final filtered = all.where((item) {
      if (_filter == 'pending') return !item.isPrayed;
      if (_filter == 'done') return item.isPrayed;
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: tokens.borderStrong, width: 1.3),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: tokens.primarySurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        RafikIcons.volunteerActivism,
                        color: tokens.goldStrong,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.personalDuaListWasiyya,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: tokens.goldStrong,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.l10n.saveNamesRequestsToPray,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: tokens.primary,
                          foregroundColor: tokens.onPrimary,
                          minimumSize: const Size.fromHeight(44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        onPressed: _showAddDialog,
                        icon: const Icon(RafikIcons.add, size: 20),
                        label: Text(
                          context.l10n.addPrayerRequest2,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    if (doneCount > 0) ...[
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: context.l10n.uncheckAll,
                        style: IconButton.styleFrom(
                          side: BorderSide(color: tokens.borderStrong),
                          minimumSize: const Size(44, 44),
                        ),
                        icon: Icon(RafikIcons.refresh, color: tokens.textSecondary),
                        onPressed: c.resetAllWasiyyaStatus,
                      ),
                    ],
                  ],
                ),
                if (all.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _FilterChipBtn(
                        label: context.l10n.all(all.length),
                        selected: _filter == 'all',
                        tokens: tokens,
                        onTap: () => setState(() => _filter = 'all'),
                      ),
                      const SizedBox(width: 6),
                      _FilterChipBtn(
                        label: context.l10n.pending(pendingCount),
                        selected: _filter == 'pending',
                        tokens: tokens,
                        onTap: () => setState(() => _filter = 'pending'),
                      ),
                      const SizedBox(width: 6),
                      _FilterChipBtn(
                        label: context.l10n.prayed(doneCount),
                        selected: _filter == 'done',
                        tokens: tokens,
                        onTap: () => setState(() => _filter = 'done'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          RafikIcons.favoriteBorder,
                          size: 48,
                          color: tokens.gold.withValues(alpha: 0.45),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          all.isEmpty
                              ? (context.l10n.addYourParentsFamilyAnd)
                              : (context.l10n.noItemsInThisFilter),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: tokens.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final item = filtered[idx];
                    return Material(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => c.toggleWasiyya(item.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: item.isPrayed
                                  ? tokens.goldStrong
                                  : tokens.border,
                              width: item.isPrayed ? 1.4 : 1.1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                item.isPrayed
                                    ? RafikIcons.checkCircle
                                    : RafikIcons.radioButtonOff,
                                color: item.isPrayed
                                    ? tokens.goldStrong
                                    : tokens.goldStrong,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.personName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.5,
                                        color: item.isPrayed
                                            ? tokens.goldStrong
                                            : tokens.textPrimary,
                                        decoration: item.isPrayed
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item.requestText,
                                      style: TextStyle(
                                        fontSize: 13,
                                        height: 1.45,
                                        color: tokens.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: context.l10n.delete,
                                icon: Icon(
                                  RafikIcons.deleteOutline,
                                  size: 20,
                                  color: tokens.textSecondary,
                                ),
                                onPressed: () => c.deleteWasiyya(item.id),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChipBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _FilterChipBtn({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? tokens.primary : tokens.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: selected ? tokens.onPrimary : tokens.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
