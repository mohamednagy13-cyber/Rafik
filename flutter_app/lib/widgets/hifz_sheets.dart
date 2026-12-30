import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../models/hifz.dart';
import '../models/quran.dart';
import '../state/hifz_plan.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'pilgrim_sheet.dart';
import 'reader_options_sheet.dart';

enum _GoalKind { whole, juz, sura }

({int from, int to}) juzRange(Quran quran, int juz) => (
      from: quran.juzStart(juz),
      to: juz < 30 ? quran.juzStart(juz + 1) - 1 : Quran.ayahTotal - 1,
    );

({int from, int to}) suraRange(QuranSura sura) =>
    (from: sura.start, to: sura.start + sura.ayahCount - 1);

/// What to memorize and how much a day. [onDone] is called after saving.
class HifzSetup extends StatefulWidget {
  final HifzPlan plan;
  final Quran quran;
  final DateTime today;
  final VoidCallback? onDone;

  const HifzSetup({
    super.key,
    required this.plan,
    required this.quran,
    required this.today,
    this.onDone,
  });

  @override
  State<HifzSetup> createState() => _HifzSetupState();
}

class _HifzSetupState extends State<HifzSetup> {
  var _kind = _GoalKind.juz;
  int _juz = 30;
  int _sura = 67;
  var _order = HifzOrder.backward;
  late int _size = widget.plan.size;

  @override
  void initState() {
    super.initState();
    final goal = widget.plan.goal;
    if (goal == null) return;
    final range = (from: goal.from, to: goal.to);
    _order = goal.order;
    final at = widget.quran.ref(goal.from).sura;
    if (range == suraRange(widget.quran.sura(at))) {
      _kind = _GoalKind.sura;
      _sura = at;
    } else if (range == (from: 0, to: Quran.ayahTotal - 1)) {
      _kind = _GoalKind.whole;
    } else {
      _juz = widget.quran.juzOf(goal.from);
    }
  }

  HifzGoal get _goal {
    final range = switch (_kind) {
      _GoalKind.whole => (from: 0, to: Quran.ayahTotal - 1),
      _GoalKind.juz => juzRange(widget.quran, _juz),
      _GoalKind.sura => suraRange(widget.quran.sura(_sura)),
    };
    return HifzGoal(from: range.from, to: range.to, order: _order);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final days = widget.plan.daysFor(widget.quran, _goal, _size);
    final last = DateTime(
      widget.today.year,
      widget.today.month,
      widget.today.day + days - 1,
    );

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(text, style: AppThemes.heading(tokens.textPrimary, 17)),
        );
    Widget chips<T>(List<(T, String)> all, T chosen, ValueChanged<T> choose) =>
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (value, label) in all)
              ChoiceChip(
                label: Text(label),
                selected: value == chosen,
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                selectedColor: tokens.primary,
                backgroundColor: tokens.surface,
                side: BorderSide(
                  color: value == chosen ? tokens.primary : tokens.borderStrong,
                ),
                labelStyle: TextStyle(
                  fontFamily: 'NotoSansArabic',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: value == chosen ? tokens.onPrimary : tokens.textPrimary,
                ),
                onSelected: (_) => setState(() => choose(value)),
              ),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(l10n.hifzGoal),
        chips(
          [
            (_GoalKind.juz, l10n.hifzOneJuz),
            (_GoalKind.sura, l10n.hifzOneSura),
            (_GoalKind.whole, l10n.hifzWhole),
          ],
          _kind,
          (v) => _kind = v,
        ),
        if (_kind != _GoalKind.whole)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: tokens.surface,
                foregroundColor: tokens.textPrimary,
                side: BorderSide(color: tokens.borderStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _pick,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _kind == _GoalKind.juz
                          ? l10n.juzN(_juz)
                          : widget.quran.sura(_sura).name(lang),
                      style: AppThemes.heading(tokens.textPrimary, 17),
                    ),
                  ),
                  Icon(RafikIcons.expandMore, color: tokens.goldStrong),
                ],
              ),
            ),
          ),
        if (_kind != _GoalKind.sura) ...[
          heading(l10n.hifzOrder),
          chips(
            [
              (HifzOrder.backward, l10n.hifzFromEnd),
              (HifzOrder.forward, l10n.hifzFromStart),
            ],
            _order,
            (v) => _order = v,
          ),
        ],
        heading(l10n.hifzEachDay),
        chips(
          [
            (1, l10n.hifzQuarterPage),
            (2, l10n.hifzHalfPage),
            (4, l10n.hifzOnePage),
            (8, l10n.hifzTwoPages),
          ],
          _size,
          (v) => _size = v,
        ),
        const SizedBox(height: 14),
        Text(
          days == 0
              ? l10n.hifzGoalDone
              : l10n.hifzEstimate(days, DateFormat.yMMMMd(lang.code).format(last)),
          style: TextStyle(
            fontSize: 14,
            height: 1.55,
            color: tokens.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () {
            widget.plan.start(_goal, _size);
            widget.onDone?.call();
          },
          child: Text(
            widget.plan.goal == null ? l10n.hifzStart : l10n.hifzSave,
          ),
        ),
      ],
    );
  }

  Future<void> _pick() async {
    final l10n = context.l10n;
    final lang = context.appLang;
    final juz = _kind == _GoalKind.juz;
    final chosen = juz ? _juz : _sura;
    const rowHeight = 52.0;
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).extension<AppThemeTokens>()!.canvas,
      builder: (sheet) {
        final tokens = Theme.of(sheet).extension<AppThemeTokens>()!;
        return ListView.builder(
          controller: ScrollController(
            initialScrollOffset: ((chosen - 3) * rowHeight).clamp(0, 1e9),
          ),
          itemExtent: rowHeight,
          itemCount: juz ? 30 : 114,
          itemBuilder: (context, i) {
            final n = i + 1;
            return ListTile(
              selected: n == chosen,
              selectedColor: tokens.goldStrong,
              onTap: () => Navigator.pop(sheet, n),
              title: Text(
                juz ? l10n.juzN(n) : '$n. ${widget.quran.sura(n).name(lang)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: n == chosen
                  ? Icon(RafikIcons.check, color: tokens.goldStrong)
                  : null,
            );
          },
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => juz ? _juz = picked : _sura = picked);
    }
  }
}

/// Changes a plan under way, or ends it.
class HifzPlanSheet extends StatelessWidget {
  final HifzPlan plan;
  final Quran quran;
  final DateTime today;

  const HifzPlanSheet({
    super.key,
    required this.plan,
    required this.quran,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return PilgrimSheet(
      title: l10n.hifzChange,
      icon: RafikIcons.tune,
      children: [
        HifzSetup(
          plan: plan,
          quran: quran,
          today: today,
          onDone: () => Navigator.of(context).pop(),
        ),
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: tokens.danger,
          ),
          onPressed: () async {
            final navigator = Navigator.of(context);
            final stop = await confirmAction(
              context,
              message: l10n.hifzStopQuestion,
              action: l10n.hifzStop,
            );
            if (!stop) return;
            await plan.stop();
            navigator.pop();
          },
          child: Text(l10n.hifzStop),
        ),
      ],
    );
  }
}

/// Ticks what was memorized before the plan, by sura or by juz.
class HifzKnownSheet extends StatefulWidget {
  final HifzPlan plan;
  final Quran quran;
  final DateTime today;

  const HifzKnownSheet({
    super.key,
    required this.plan,
    required this.quran,
    required this.today,
  });

  @override
  State<HifzKnownSheet> createState() => _HifzKnownSheetState();
}

class _HifzKnownSheetState extends State<HifzKnownSheet> {
  bool _byJuz = false;

  HifzPlan get _plan => widget.plan;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final quran = widget.quran;
    return ListenableBuilder(
      listenable: _plan,
      builder: (context, _) => PilgrimSheet(
        title: l10n.hifzKnown,
        icon: RafikIcons.checklist,
        children: [
          Text(
            l10n.hifzKnownHint,
            style: TextStyle(
              fontSize: 14,
              height: 1.55,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.suraList)),
              ButtonSegment(value: true, label: Text(l10n.juzList)),
            ],
            selected: {_byJuz},
            showSelectedIcon: false,
            style: segmentStyle(tokens),
            onSelectionChanged: (s) => setState(() => _byJuz = s.first),
          ),
          const SizedBox(height: 10),
          PilgrimCard(
            child: Column(
              children: _byJuz
                  ? [
                      for (var juz = 1; juz <= 30; juz++)
                        _row(tokens, l10n.juzN(juz), juzRange(quran, juz)),
                    ]
                  : [
                      for (final sura in quran.suras)
                        _row(
                          tokens,
                          '${sura.number}. ${sura.name(lang)}',
                          suraRange(sura),
                        ),
                    ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(AppThemeTokens tokens, String name, ({int from, int to}) range) {
    final known = _plan.known(range.from, range.to);
    final all = range.to - range.from + 1;
    return CheckboxListTile(
      key: ValueKey('known-${range.from}-${range.to}'),
      tristate: true,
      value: known == 0
          ? false
          : known == all
              ? true
              : null,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: tokens.primary,
      checkColor: tokens.onPrimary,
      title: Text(
        name,
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: tokens.textPrimary,
        ),
      ),
      onChanged: (_) async {
        final l10n = context.l10n;
        if (known < all) {
          // Unticking takes out the whole row, also what was learned here.
          if (known > 0 &&
              !await confirmAction(
                context,
                message: l10n.hifzAllQuestion(name),
                action: l10n.hifzLearned,
              )) {
            return;
          }
          await _plan.addKnown(
              widget.quran, range.from, range.to, widget.today);
          return;
        }
        if (!mounted) return;
        final remove = await confirmAction(
          context,
          message: l10n.hifzForgetQuestion(name),
          action: l10n.hifzRemove,
        );
        if (remove) await _plan.forget(range.from, range.to);
      },
    );
  }
}
