import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/dhikr_phrase.dart';
import '../state/tasbih_counter.dart';
import '../theme/app_themes.dart';
import '../widgets/pilgrim_sheet.dart';

/// Free tasbih: choose a phrase and touch anywhere in the large ring to count.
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
              padding: const EdgeInsetsDirectional.only(end: 18),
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
                    Expanded(child: _ring(context, tokens)),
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
              color: selected ? tokens.emeraldSurface : tokens.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: selected ? tokens.emerald : tokens.border,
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

  Widget _ring(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final phrase = counter.phrase;
    final target = counter.target;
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      phrase.arabic,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 34,
                        height: 1.7,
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
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 232,
                      height: 232,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: tokens.surface,
                            ),
                          ),
                          CircularProgressIndicator(
                            value: target == 0 ? 0 : counter.inRound / target,
                            strokeWidth: 10,
                            strokeCap: StrokeCap.round,
                            backgroundColor: tokens.surfaceElevated,
                            color: tokens.gold,
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${counter.inRound}',
                                  style: TextStyle(
                                    fontSize: 68,
                                    height: 1.1,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                    color: tokens.emerald,
                                  ),
                                ),
                                if (target != 0)
                                  Text(
                                    l10n.tasbihRounds(counter.rounds),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: tokens.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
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
                  selectedBackgroundColor: tokens.emeraldSurface,
                  selectedForegroundColor: tokens.onEmeraldSurface,
                  side: BorderSide(color: tokens.border),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            tooltip: l10n.undo,
            onPressed: hasCount ? counter.undo : null,
            icon: const Icon(Icons.undo_rounded),
          ),
          const SizedBox(width: 4),
          IconButton.outlined(
            tooltip: l10n.reset,
            onPressed: hasCount ? () => _reset(context) : null,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
    );
  }
}
