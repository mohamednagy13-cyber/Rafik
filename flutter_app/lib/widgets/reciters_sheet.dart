import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../models/reciter.dart';
import '../state/app_controller.dart';
import '../state/recitations.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'pilgrim_sheet.dart';

/// Whose voice recites, and what is kept on the phone.
class RecitersSheet extends StatefulWidget {
  final AppController controller;
  final Quran quran;

  /// The sura open in the reader, offered for saving.
  final int sura;

  const RecitersSheet({
    super.key,
    required this.controller,
    required this.quran,
    required this.sura,
  });

  @override
  State<RecitersSheet> createState() => _RecitersSheetState();
}

class _RecitersSheetState extends State<RecitersSheet> {
  Recitations get _r => widget.controller.recitations;
  String? _problem;
  final _cards = {for (final r in Reciter.values) r: GlobalKey()};

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) _r.refresh(widget.quran);
  }

  /// The save buttons of the last reciter close above the new one, which can
  /// push it out of view. This brings it back.
  void _choose(Reciter reciter) {
    widget.controller.stopAllPlayback(silentStatus: true);
    setState(() => _problem = null);
    _r.choose(reciter);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final card = _cards[reciter]!.currentContext;
      if (card == null || !card.mounted) return;
      Scrollable.ensureVisible(
        card,
        duration: const Duration(milliseconds: 200),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  Future<void> _save(Iterable<int> suras) async {
    final failed = context.l10n.saveAudioFailed;
    setState(() => _problem = null);
    final result = await _r.save(widget.quran, _r.reciter, suras);
    if (mounted && result == SaveResult.failed) {
      setState(() => _problem = failed);
    }
  }

  Future<void> _saveAll() async {
    final l10n = context.l10n;
    final reciter = _r.reciter;
    final yes = await confirmAction(
      context,
      message: l10n.saveWholeQuranConfirm(
        reciter.label(context.appLang),
        '${reciter.gigabytes} GB',
      ),
      action: l10n.startSaving,
    );
    if (yes) await _save([for (var s = 1; s <= 114; s++) s]);
  }

  Future<void> _delete(Reciter reciter) async {
    final l10n = context.l10n;
    final yes = await confirmAction(
      context,
      message: l10n.deleteAudioConfirm(reciter.label(context.appLang)),
      action: l10n.deleteAudio,
    );
    if (yes) await _r.delete(widget.quran, reciter);
  }

  static String _size(int bytes) => bytes >= 1e9
      ? '${(bytes / 1e9).toStringAsFixed(1)} GB'
      : '${(bytes / 1e6).ceil()} MB';

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final note = TextStyle(fontSize: 13, color: tokens.textSecondary);

    return ListenableBuilder(
      listenable: _r,
      builder: (context, _) {
        final reciter = _r.reciter;
        final name = widget.quran.sura(widget.sura).name(lang);

        Widget choice(Reciter r) {
          final selected = r == reciter;
          final saved = _r.saved(r);
          final count = saved.suras.length;
          return PilgrimCard(
            key: _cards[r],
            child: ListTile(
              selected: selected,
              selectedColor: tokens.goldStrong,
              leading: Icon(
                selected
                    ? RafikIcons.radioButtonChecked
                    : RafikIcons.radioButtonOff,
                color: selected ? tokens.goldStrong : tokens.textSecondary,
              ),
              title: Text(
                r.label(lang),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: kIsWeb
                  ? null
                  : Text(
                      [
                        count == 114
                            ? l10n.wholeQuranSaved
                            : l10n.surasSaved(count),
                        if (saved.bytes > 0) _size(saved.bytes),
                      ].join(lang.isRtl ? '، ' : ', '),
                      style: note,
                    ),
              trailing: saved.bytes > 0 && _r.saving != r
                  ? IconButton(
                      tooltip: l10n.deleteAudio,
                      icon: Icon(
                        RafikIcons.deleteOutline,
                        color: tokens.textSecondary,
                      ),
                      onPressed: () => _delete(r),
                    )
                  : null,
              onTap: () => _choose(r),
            ),
          );
        }

        return PilgrimSheet(
          title: l10n.reciters,
          icon: RafikIcons.headphones,
          children: [
            for (final r in Reciter.values) ...[
              choice(r),
              // Saving belongs to the chosen reciter, so it stays beside them.
              if (!kIsWeb && r == (_r.saving ?? reciter)) ...[
                if (_r.saving != null)
                  _progress(tokens, l10n)
                else ...[
                  if (_problem case final problem?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        problem,
                        style: TextStyle(color: tokens.danger),
                      ),
                    ),
                  if (_r.isSaved(reciter, widget.sura))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            RafikIcons.downloadDone,
                            size: 20,
                            color: tokens.goldStrong,
                          ),
                          const SizedBox(width: 8),
                          Flexible(child: Text(l10n.suraSaved(name))),
                        ],
                      ),
                    )
                  else
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: tokens.primary,
                        foregroundColor: tokens.onPrimary,
                        minimumSize: const Size.fromHeight(50),
                      ),
                      onPressed: () => _save([widget.sura]),
                      icon: const Icon(RafikIcons.download),
                      label: Text(l10n.saveThisSura(name)),
                    ),
                  if (_r.saved(reciter).suras.length < 114)
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: _saveAll,
                      child: Text(l10n.saveWholeQuran),
                    ),
                ],
                const SizedBox(height: 10),
              ],
            ],
            const SizedBox(height: 10),
            Text(l10n.recitersNote, textAlign: TextAlign.center, style: note),
          ],
        );
      },
    );
  }

  Widget _progress(AppThemeTokens tokens, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        '${_r.saving!.label(context.appLang)}\n'
        '${l10n.savingAyat(_r.done, _r.total)}',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 10),
      LinearProgressIndicator(
        value: _r.total == 0 ? 0 : _r.done / _r.total,
        color: tokens.goldStrong,
        backgroundColor: tokens.surfaceSubtle,
      ),
      const SizedBox(height: 6),
      TextButton(
        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: _r.stopSaving,
        child: Text(l10n.stopSaving),
      ),
    ],
  );
}
