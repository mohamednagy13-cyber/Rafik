import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import '../models/dua_card.dart';
import '../models/umrah_step.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/completion_sheet.dart';
import '../widgets/gps_lap_bar.dart';

/// Tawaf / Sa'i / Jamarat counter: a ring that fills one segment per round,
/// numbered round markers, the dua for the round, and a calm end point.
class HaramModeTab extends StatefulWidget {
  final AppController controller;

  /// Opens the guide at the step with this id.
  final void Function(String stepId)? onOpenGuideStep;

  const HaramModeTab({
    super.key,
    required this.controller,
    this.onOpenGuideStep,
  });

  @override
  State<HaramModeTab> createState() => _HaramModeTabState();
}

class _HaramModeTabState extends State<HaramModeTab> {
  @override
  void initState() {
    super.initState();
    widget.controller.setHaramWakelock(true);
  }

  @override
  void dispose() {
    // GPS counting needs the screen on, also while a dua is read elsewhere.
    widget.controller.setHaramWakelock(widget.controller.lapTracker.isOn);
    super.dispose();
  }

  String _pillarLabel(String pillar) {
    switch (pillar) {
      case 'sughra':
        return context.l10n.small;
      case 'wusta':
        return context.l10n.middle;
      default:
        return context.l10n.aqabah;
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final c = widget.controller;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tokens.surface,
        title: Text(
          context.l10n.confirmReset,
          style: TextStyle(color: tokens.textPrimary),
        ),
        content: Text(
          context.l10n.resetTheCurrentCounterOf(c.activeLapCount),
          style: TextStyle(color: tokens.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: tokens.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.reset),
          ),
        ],
      ),
    );
    if (ok == true) {
      await c.resetLap();
    }
  }

  void _handleTap(BuildContext context) {
    final c = widget.controller;
    if (c.activeLapCount >= 7) return;
    if (c.lapTracker.justCounted) {
      // The pilgrim taps at the end of the lap that GPS has just counted.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 6),
            content: Text(context.l10n.gpsLapAlready(c.activeLapCount)),
            action: SnackBarAction(
              label: context.l10n.gpsLapCountAnyway,
              onPressed: () {
                if (mounted) _countLap(this.context);
              },
            ),
          ),
        );
      return;
    }
    _countLap(context);
  }

  void _countLap(BuildContext context) {
    final c = widget.controller;
    final before = c.activeLapCount;
    if (before >= 7) return;
    c.incrementLap();
    if (before == 6) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      // Let the ring finish filling before the sheet rises.
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (mounted && c.activeLapCount == 7) _showCompletion();
      });
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Text(
            c.lapMode == 'jamarat'
                ? (context.l10n.allahuAkbarPebbleOf7(before + 1))
                : (context.l10n.countedLapOf7(before + 1)),
          ),
          action: SnackBarAction(
            label: context.l10n.undo,
            onPressed: c.decrementLap,
          ),
        ),
      );
  }

  /// The guide step after the one this counter belongs to.
  UmrahGuideStep? _nextGuideStep(String lapMode) {
    final i = kUmrahGuideSteps.indexWhere((s) => s.lapModeLink == lapMode);
    if (i < 0 || i + 1 >= kUmrahGuideSteps.length) return null;
    return kUmrahGuideSteps[i + 1];
  }

  void _showCompletion() {
    final c = widget.controller;
    final l10n = context.l10n;
    final mode = c.lapMode;
    final actions = <CompletionAction>[];
    String? detail;
    String name;

    if (mode == 'jamarat') {
      final pillar = c.jamaratPillar;
      name = '${l10n.jamarat}: ${_pillarLabel(pillar)}';
      const order = ['sughra', 'wusta', 'aqabah'];
      final next = order.indexOf(pillar) + 1;
      if (next > 0 && next < order.length) {
        actions.add(
          CompletionAction(
            l10n.nextPillar(_pillarLabel(order[next])),
            RafikIcons.arrowForward,
            () => c.setJamaratPillar(order[next]),
            primary: true,
          ),
        );
      }
    } else {
      name = mode == 'sai' ? l10n.saI : l10n.tawaf;
      final step = _nextGuideStep(mode);
      if (step != null) {
        detail = l10n.nextStepInGuide(step.title(context.appLang));
        if (widget.onOpenGuideStep != null) {
          actions.add(
            CompletionAction(
              l10n.openGuideStep,
              RafikIcons.menuBook,
              () => widget.onOpenGuideStep!(step.id),
              primary: true,
            ),
          );
        }
      }
      if (mode == 'tawaf') {
        actions.add(
          CompletionAction(
            l10n.startSaiCounter,
            RafikIcons.directionsWalk,
            () => c.setLapMode('sai'),
          ),
        );
      }
    }
    actions.add(
      CompletionAction(
        l10n.counterStartAgain,
        RafikIcons.restartAlt,
        c.resetLap,
      ),
    );

    showCompletionSheet(
      context,
      title: l10n.counterDoneTitle(name),
      message: l10n.counterDoneMessage,
      detail: detail,
      actions: actions,
      closeLabel: l10n.close,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller.lapTracker,
    builder: (context, _) => _buildCounter(context),
  );

  Widget _buildCounter(BuildContext context) {
    final c = widget.controller;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final isTawaf = c.lapMode == 'tawaf';
    final isSai = c.lapMode == 'sai';
    final isJamarat = c.lapMode == 'jamarat';
    final count = c.activeLapCount;
    final isDone = count >= 7;
    final dua = isJamarat ? null : c.activeRoundDua;
    final still = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
      child: Column(
        children: [
          // Tawaf | Sa'i | Jamarat; shrinks rather than overflow on narrow phones.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: tokens.surfaceElevated,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModePill(
                    label: context.l10n.tawaf,
                    selected: isTawaf,
                    tokens: tokens,
                    onTap: () => c.setLapMode('tawaf'),
                  ),
                  _ModePill(
                    label: context.l10n.saI,
                    selected: isSai,
                    tokens: tokens,
                    onTap: () => c.setLapMode('sai'),
                  ),
                  _ModePill(
                    label: context.l10n.jamarat,
                    selected: isJamarat,
                    tokens: tokens,
                    onTap: () => c.setLapMode('jamarat'),
                  ),
                ],
              ),
            ),
          ),

          if (isJamarat) ...[
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: ['sughra', 'wusta', 'aqabah'].map((p) {
                final sel = c.jamaratPillar == p;
                return ChoiceChip(
                  label: Text(
                    _pillarLabel(p),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: sel ? tokens.onPrimary : tokens.textSecondary,
                    ),
                  ),
                  selected: sel,
                  selectedColor: tokens.primary,
                  backgroundColor: tokens.surface,
                  side: BorderSide(color: tokens.border),
                  onSelected: (_) => c.setJamaratPillar(p),
                );
              }).toList(),
            ),
          ],

          if (!isJamarat && !isDone) ...[
            const SizedBox(height: 8),
            GpsLapBar(controller: c),
          ],

          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                // The ring takes what the markers, dua and buttons leave.
                final room = (box.maxHeight * (dua != null ? 0.44 : 0.62))
                    .clamp(112.0, 236.0);
                final ring = math.max(
                  72.0,
                  math.min(
                    math.min(box.maxWidth - 24, room),
                    box.maxHeight - 72,
                  ),
                );
                return Column(
                  children: [
                    SizedBox(height: dua != null ? 10 : 0),
                    if (dua == null) const Spacer(),
                    Semantics(
                      button: true,
                      label: '$count / 7',
                      hint: isDone ? null : context.l10n.tapAfterEachLap,
                      child: GestureDetector(
                        onTap: () => _handleTap(context),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: count.toDouble()),
                          duration: Duration(milliseconds: still ? 0 : 380),
                          curve: Curves.easeOutCubic,
                          builder: (context, filled, _) => _CounterRing(
                            size: ring,
                            filled: filled,
                            count: count,
                            walked: c.lapTracker.progress,
                            caption: isDone
                                ? context.l10n.completed
                                : (isJamarat
                                      ? context.l10n.allahuAkbarTap
                                      : context.l10n.tapAfterEachLap),
                            tokens: tokens,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _RoundMarkers(count: count, tokens: tokens),
                    const SizedBox(height: 12),
                    if (dua != null)
                      Expanded(
                        child: _RoundDuaCard(controller: c, card: dua),
                      )
                    else
                      const Spacer(),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: tokens.textPrimary,
                      side: BorderSide(color: tokens.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    onPressed: count > 0 ? c.decrementLap : null,
                    icon: const Icon(RafikIcons.undo, size: 17),
                    label: Text(context.l10n.undo2),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: tokens.danger,
                      side: BorderSide(color: tokens.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    onPressed: count > 0 ? () => _confirmReset(context) : null,
                    icon: const Icon(RafikIcons.lockReset, size: 17),
                    label: Text(context.l10n.reset),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Seven arcs around the count; each round fills one.
class _CounterRing extends StatelessWidget {
  final double size;
  final double filled;
  final int count;

  /// How much of the current round GPS has seen walked, 0 to 1.
  final double walked;
  final String caption;
  final AppThemeTokens tokens;

  const _CounterRing({
    required this.size,
    required this.filled,
    required this.count,
    required this.walked,
    required this.caption,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    final stroke = size * 0.07;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          filled: filled,
          walkedFrom: count,
          walked: walked,
          stroke: stroke,
          track: tokens.surfaceElevated,
          fill: tokens.goldStrong,
          walkedFill: tokens.gold,
        ),
        child: Padding(
          padding: EdgeInsets.all(stroke * 1.6),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tokens.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: tokens.brightness == Brightness.dark ? 0.4 : 0.07,
                  ),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(size * 0.08),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      child: Text(
                        '$count / 7',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: tokens.goldStrong,
                          height: 1.05,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size * 0.03),
                  Text(
                    caption,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: (size * 0.06).clamp(11.0, 13.5),
                      fontWeight: FontWeight.w700,
                      color: tokens.textSecondary,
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

class _RingPainter extends CustomPainter {
  final double filled;
  final int walkedFrom;
  final double walked;
  final double stroke;
  final Color track;
  final Color fill;
  final Color walkedFill;

  const _RingPainter({
    required this.filled,
    required this.walkedFrom,
    required this.walked,
    required this.stroke,
    required this.track,
    required this.fill,
    required this.walkedFill,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const segments = 7;
    const gap = 0.09; // radians between segments
    const sweep = 2 * math.pi / segments - gap;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - stroke / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    for (var i = 0; i < segments; i++) {
      final start = -math.pi / 2 + gap / 2 + i * (2 * math.pi / segments);
      canvas.drawArc(rect, start, sweep, false, paint..color = track);
      if (i == walkedFrom && walked > 0) {
        canvas.drawArc(
          rect,
          start,
          sweep * walked,
          false,
          paint..color = walkedFill,
        );
      }
      final part = (filled - i).clamp(0.0, 1.0);
      if (part > 0) {
        canvas.drawArc(rect, start, sweep * part, false, paint..color = fill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.filled != filled ||
      old.walkedFrom != walkedFrom ||
      old.walked != walked ||
      old.stroke != stroke ||
      old.track != track ||
      old.fill != fill ||
      old.walkedFill != walkedFill;
}

/// Numbered rounds: done ones filled, the next one outlined.
class _RoundMarkers extends StatelessWidget {
  final int count;
  final AppThemeTokens tokens;

  const _RoundMarkers({required this.count, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(7, (i) {
        final done = i < count;
        final next = i == count;
        return Container(
          width: 28,
          height: 28,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? tokens.primary : tokens.surface,
            border: Border.all(
              color: done || next ? tokens.goldStrong : tokens.border,
              width: next ? 2 : 1,
            ),
          ),
          child: done
              ? Icon(RafikIcons.check, size: 16, color: tokens.onPrimary)
              : Text(
                  '${i + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: next ? FontWeight.w800 : FontWeight.w600,
                    color: next ? tokens.goldStrong : tokens.textSecondary,
                  ),
                ),
        );
      }),
    );
  }
}

/// The dua for Tawaf or Sa'i, so nobody has to switch tabs mid-rite.
class _RoundDuaCard extends StatelessWidget {
  final AppController controller;
  final DuaCard card;

  const _RoundDuaCard({required this.controller, required this.card});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final lang = context.appLang;
    final translation = card.translationFor(controller.translationLang);
    final playing = controller.isPlaying;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.border),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    CardLabels.badge(card.badge, lang),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: tokens.goldStrong,
                    ),
                  ),
                  Text(
                    CardLabels.title(card.title, lang),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: tokens.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      card.dua,
                      textAlign: TextAlign.center,
                      style: AppThemes.duaTextStyle(
                        tokens,
                        19,
                      ).copyWith(fontWeight: FontWeight.w700, height: 1.8),
                    ),
                  ),
                  if (translation != null && translation.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Directionality(
                      textDirection: controller.translationLang.direction,
                      child: Text(
                        translation,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          IconButton.filled(
            tooltip: playing
                ? context.l10n.stopAudio
                : context.l10n.listenToDua,
            style: IconButton.styleFrom(
              backgroundColor: playing ? tokens.danger : tokens.primary,
              foregroundColor: playing
                  ? Theme.of(context).colorScheme.onError
                  : tokens.onPrimary,
            ),
            icon: Icon(playing ? RafikIcons.stop : RafikIcons.playArrow),
            onPressed: () => playing
                ? controller.stopAllPlayback()
                : controller.playSpecificCard(card),
          ),
        ],
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  final String label;
  final bool selected;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _ModePill({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? tokens.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(99),
      elevation: selected ? 1 : 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: selected ? tokens.goldStrong : tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
