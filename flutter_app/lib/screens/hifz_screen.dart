import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/hifz.dart';
import '../models/quran.dart';
import '../state/app_controller.dart';
import '../state/hifz_plan.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/hifz_card.dart';
import '../widgets/hifz_sheets.dart';
import '../widgets/live_clock.dart';
import '../widgets/ornament.dart';
import '../widgets/pilgrim_sheet.dart';
import 'hifz_practice_screen.dart';

/// Today's new portion and review, and what is known by heart so far.
class HifzScreen extends StatelessWidget {
  final AppController controller;
  final Quran quran;

  const HifzScreen({super.key, required this.controller, required this.quran});

  HifzPlan get _plan => controller.hifz;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(
          context.l10n.hifzTitle,
          style: AppThemes.heading(tokens.onHeader, 20),
        ),
      ),
      body: LiveClock(
        builder: (context) => ListenableBuilder(
          listenable: _plan,
          builder: (context, _) {
            final today = controller.worshipDay;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                _JuzMap(plan: _plan, quran: quran),
                const GoldBand(),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _page(context, tokens, today),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _page(
    BuildContext context,
    AppThemeTokens tokens,
    DateTime today,
  ) {
    final l10n = context.l10n;
    final planned = _plan.goal != null;
    return [
      if (planned) ...[
        _newCard(context, today),
        const SizedBox(height: 18),
      ],
      if (_plan.pieces.isNotEmpty) ...[
        ..._review(context, tokens, today),
        const SizedBox(height: 12),
      ],
      if (!planned) ...[
        HifzSetup(plan: _plan, quran: quran, today: today),
        const SizedBox(height: 18),
      ],
      PilgrimCard(
        child: Column(
          children: [
            _action(
              tokens,
              RafikIcons.checklist,
              l10n.hifzKnown,
              () => showPilgrimSheet(
                context,
                HifzKnownSheet(plan: _plan, quran: quran, today: today),
              ),
            ),
            if (planned) ...[
              Divider(height: 1, color: tokens.border),
              _action(
                tokens,
                RafikIcons.tune,
                l10n.hifzChange,
                () => showPilgrimSheet(
                  context,
                  HifzPlanSheet(plan: _plan, quran: quran, today: today),
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 4),
      Text(
        l10n.hifzTeacher,
        style: TextStyle(
          fontSize: 13,
          height: 1.55,
          color: tokens.textSecondary,
        ),
      ),
    ];
  }

  Widget _action(
    AppThemeTokens tokens,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) =>
      ListTile(
        minTileHeight: 54,
        leading: Icon(icon, color: tokens.goldStrong),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
          ),
        ),
        trailing: Icon(RafikIcons.chevronRight, color: tokens.textSecondary),
        onTap: onTap,
      );

  void _practise(BuildContext context, int from, int to, [HifzPiece? piece]) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => HifzPracticeScreen(
            controller: controller,
            quran: quran,
            from: from,
            to: to,
            piece: piece,
          ),
        ),
      );

  Widget _newCard(BuildContext context, DateTime today) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final next = _plan.next(quran);
    final done = _plan.newDone(today);
    final writing = controller.quranLibrary.writing(quran);
    const heading = TextStyle(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w700,
      color: Gilt.onClothGold,
    );
    final ref = next == null ? null : quran.ref(next.from);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: Gilt.cloth,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x4DCFA45A)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (next == null || ref == null)
              Text(
                l10n.hifzGoalDone,
                style: AppThemes.heading(Gilt.onCloth, 19, height: 1.45),
              )
            else ...[
              Text(done ? l10n.hifzNewDone : l10n.hifzNew, style: heading),
              Text(
                portionLabel(quran, next.from, next.to, context.appLang),
                style: AppThemes.heading(Gilt.onCloth, 22, height: 1.45),
              ),
              if (!done)
                Text(
                  writing.text(ref.sura, ref.aya),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                  style: writing.style(tokens, 23).copyWith(color: Gilt.onCloth),
                ),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: done
                    ? OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: Gilt.onClothGold,
                          side: const BorderSide(color: Color(0x80CFA45A)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(RafikIcons.add, size: 18),
                        label: Text(l10n.hifzOneMore),
                        onPressed: () => _practise(context, next.from, next.to),
                      )
                    : GiltButton(
                        icon: RafikIcons.autoStories,
                        label: l10n.hifzMemorize,
                        onPressed: () => _practise(context, next.from, next.to),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _review(
    BuildContext context,
    AppThemeTokens tokens,
    DateTime today,
  ) {
    final l10n = context.l10n;
    final list = _plan.review(quran, today);
    final waiting = _plan.waiting(quran, today).length;
    final caption = TextStyle(
      fontSize: 13.5,
      height: 1.5,
      color: tokens.textSecondary,
    );
    return [
      Text(
        l10n.hifzReview,
        style: AppThemes.heading(tokens.textPrimary, 18.5),
      ),
      const SizedBox(height: 8),
      if (list.isEmpty)
        Text(l10n.hifzNoReview, style: caption)
      else
        PilgrimCard(
          child: Column(
            children: [
              for (final (i, piece) in list.indexed) ...[
                if (i > 0) Divider(height: 1, color: tokens.border),
                ListTile(
                  key: ValueKey('review-${piece.from}'),
                  minTileHeight: 58,
                  leading: _Firmness(step: piece.step),
                  title: Text(
                    portionLabel(
                        quran, piece.from, piece.to, context.appLang),
                    style: AppThemes.heading(tokens.textPrimary, 16.5),
                  ),
                  trailing: Icon(
                    RafikIcons.chevronRight,
                    color: tokens.textSecondary,
                  ),
                  onTap: () =>
                      _practise(context, piece.from, piece.to, piece),
                ),
              ],
            ],
          ),
        ),
      if (waiting > 0) Text(l10n.hifzWaiting(waiting), style: caption),
    ];
  }
}

/// How often a portion was known well: a ring that closes.
class _Firmness extends StatelessWidget {
  final int step;

  const _Firmness({required this.step});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 26,
        child: CircularProgressIndicator(
          value: (step + 1) / HifzPiece.intervals.length,
          strokeWidth: 3.5,
          backgroundColor: tokens.surfaceElevated,
          color: tokens.gold,
        ),
      ),
    );
  }
}

/// The Quran as thirty threads, one for each juz, gilded as far as it is known.
class _JuzMap extends StatelessWidget {
  final HifzPlan plan;
  final Quran quran;

  const _JuzMap({required this.plan, required this.quran});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final pages = plan.knownPages(quran);
    final label = TextStyle(fontSize: 12, color: tokens.onHeaderMuted);
    return Container(
      color: tokens.headerBg,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pages > 0 && pages < 1
                ? l10n.hifzLessThanPage
                // Rounded down: it says 604 only when it is all of them.
                : l10n.hifzPages((pages + 0.001).floor(), Quran.pageTotal),
            style: AppThemes.heading(tokens.onHeader, 18, height: 1.5),
          ),
          Text(l10n.hifzJuzMap, style: label.copyWith(fontSize: 13)),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Column(
              children: [
                SizedBox(
                  height: 52,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var juz = 1; juz <= 30; juz++)
                        Expanded(child: _thread(tokens, juz)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final n in const [1, 10, 20, 30])
                      Text('$n', style: label),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _thread(AppThemeTokens tokens, int juz) {
    final range = juzRange(quran, juz);
    final known =
        plan.known(range.from, range.to) / (range.to - range.from + 1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1.8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.headerSurface,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            // A single known ayah still shows.
            heightFactor: known == 0 ? 0 : known.clamp(0.08, 1.0),
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: Gilt.gradient,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
