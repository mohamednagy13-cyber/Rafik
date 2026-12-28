import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/dhikr_phrase.dart';
import '../models/sebha_style.dart';
import '../state/tasbih_counter.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/pilgrim_sheet.dart';
import '../widgets/sebha.dart';

/// Free tasbih: choose a phrase and touch anywhere around the sebha to count.
class TasbihScreen extends StatelessWidget {
  final TasbihCounter counter;

  const TasbihScreen({super.key, required this.counter});

  void _count() {
    if (counter.increment()) {
      // A round is felt, so the eyes can stay off the screen.
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _reset(BuildContext context) async {
    final yes = await confirmAction(
      context,
      message: context.l10n.tasbihResetQuestion,
      action: context.l10n.reset,
    );
    if (yes) await counter.resetPhrase();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: counter,
      builder: (context, _) => Scaffold(
        backgroundColor: tokens.headerBg,
        appBar: AppBar(
          backgroundColor: tokens.headerBg,
          foregroundColor: tokens.onHeader,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          title: Text(
            l10n.tasbihTitle,
            style: const TextStyle(fontSize: 18.5, fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Center(
                child: Text(
                  l10n.tasbihToday(counter.todayTotal),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: tokens.onHeaderMuted,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.sebhaCustomize,
              icon: const Icon(RafikIcons.palette),
              onPressed: () =>
                  showPilgrimSheet(context, _SebhaSheet(counter: counter)),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: tokens.canvas,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    _phrases(tokens),
                    Expanded(child: _sebha(context, tokens)),
                    _controls(context, tokens),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _phrases(AppThemeTokens tokens) {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: kDhikrPhrases.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final phrase = kDhikrPhrases[i];
          final selected = phrase.id == counter.phrase.id;
          final count = counter.countOf(phrase);
          return Semantics(
            selected: selected,
            button: true,
            child: Material(
              color: selected ? tokens.primarySurface : tokens.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: selected ? tokens.goldStrong : tokens.border,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  counter.selectPhrase(phrase);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Text(
                        phrase.arabic,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 18,
                          height: 1.6,
                          color: tokens.textDua,
                        ),
                      ),
                      if (count > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: tokens.goldStrong,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sebha(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final phrase = counter.phrase;
    return Semantics(
      button: true,
      liveRegion: true,
      label: context.appLang.isRtl ? phrase.arabic : phrase.transliteration,
      value: '${counter.count}',
      hint: l10n.tasbihTap,
      excludeSemantics: true,
      onTap: _count,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // On touch-down, so quick counting never drops a tap.
        onTapDown: (_) => _count(),
        child: Container(
          constraints: const BoxConstraints.expand(),
          // The strands fade out under the phrases above.
          foregroundDecoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: const Alignment(0, -0.88),
              colors: [tokens.canvas, tokens.canvas.withValues(alpha: 0)],
            ),
          ),
          child: Sebha(
            // Another phrase has its own count: no winding between the two.
            key: ValueKey(phrase.id),
            count: counter.count,
            round: counter.beads,
            shape: counter.shape,
            color: counter.color,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 250,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        phrase.arabic,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 32,
                          height: 1.6,
                          color: tokens.textDua,
                        ),
                      ),
                      if (lang != AppLang.ar) ...[
                        if (!lang.isRtl)
                          Text(
                            phrase.transliteration,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: tokens.textPrimary,
                            ),
                          ),
                        Text(
                          phrase.meaning(lang),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Text(
                        '${counter.inRound}',
                        style: TextStyle(
                          fontSize: 84,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: tokens.goldStrong,
                        ),
                      ),
                      if (counter.target != 0)
                        Text(
                          l10n.tasbihRounds(counter.rounds),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: tokens.textSecondary,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.tasbihTap,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _controls(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final hasCount = counter.count > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: l10n.tasbihTarget,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (final t in TasbihCounter.targets)
                    ButtonSegment(
                      value: t,
                      tooltip: t == 0 ? l10n.tasbihNoTarget : null,
                      label: Text(t == 0 ? '∞' : '$t'),
                    ),
                ],
                selected: {counter.target},
                onSelectionChanged: (s) => counter.setTarget(s.first),
                style: SegmentedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: tokens.surface,
                  foregroundColor: tokens.textPrimary,
                  selectedBackgroundColor: tokens.primarySurface,
                  selectedForegroundColor: tokens.onPrimarySurface,
                  side: BorderSide(color: tokens.border),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            tooltip: l10n.undo,
            onPressed: hasCount ? counter.undo : null,
            icon: const Icon(RafikIcons.undo),
          ),
          const SizedBox(width: 4),
          IconButton.outlined(
            tooltip: l10n.reset,
            onPressed: hasCount ? () => _reset(context) : null,
            icon: const Icon(RafikIcons.restartAlt),
          ),
        ],
      ),
    );
  }
}

/// Bead shape and colour, with the sebha itself as the preview.
class _SebhaSheet extends StatelessWidget {
  final TasbihCounter counter;

  const _SebhaSheet({required this.counter});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: tokens.textPrimary,
        ),
      ),
    );
    return ListenableBuilder(
      listenable: counter,
      builder: (context, _) => PilgrimSheet(
        title: l10n.sebhaCustomize,
        icon: RafikIcons.palette,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: 230,
              child: Sebha(
                count: 0,
                round: counter.beads,
                shape: counter.shape,
                color: counter.color,
              ),
            ),
          ),
          heading(l10n.sebhaShape),
          Row(
            children: [
              for (final shape in SebhaShape.values)
                Expanded(
                  child: _SebhaOption(
                    label: shape.label(l10n),
                    selected: shape == counter.shape,
                    shape: shape,
                    color: counter.color,
                    onTap: () => counter.setSebha(shape: shape),
                  ),
                ),
            ],
          ),
          heading(l10n.sebhaColor),
          for (final row in [
            SebhaColor.values.sublist(0, 3),
            SebhaColor.values.sublist(3),
          ])
            Row(
              children: [
                for (final color in row)
                  Expanded(
                    child: _SebhaOption(
                      label: color.label(l10n),
                      selected: color == counter.color,
                      shape: counter.shape,
                      color: color,
                      onTap: () => counter.setSebha(color: color),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SebhaOption extends StatelessWidget {
  final String label;
  final bool selected;
  final SebhaShape shape;
  final SebhaColor color;
  final VoidCallback onTap;

  const _SebhaOption({
    required this.label,
    required this.selected,
    required this.shape,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? tokens.primarySurface : tokens.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected ? tokens.goldStrong : tokens.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
              child: Column(
                children: [
                  SebhaBead(shape: shape, color: color),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
