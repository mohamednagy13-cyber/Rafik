import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import '../models/dua_card.dart';
import '../models/hajj_step.dart';
import '../models/umrah_step.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../widgets/completion_sheet.dart';
import '../widgets/pilgrim_tools_bar.dart';
import '../widgets/umrah_step_illustration.dart';

/// Sakina Minimal — Illustrated, user-friendly Umrah & Hajj step guide with
/// full EN/UR/ID translations for both step instructions AND integrated inline Duas.
class UmrahGuideTab extends StatefulWidget {
  final AppController controller;
  final void Function(String lapMode, {String? jamaratPillar})
      onOpenHaramCounter;
  final VoidCallback onOpenWasiyya;

  /// Open at this Umrah or Hajj step instead of the first one.
  final String? initialStepId;

  const UmrahGuideTab({
    super.key,
    required this.controller,
    required this.onOpenHaramCounter,
    required this.onOpenWasiyya,
    this.initialStepId,
  });

  @override
  State<UmrahGuideTab> createState() => _UmrahGuideTabState();
}

class _UmrahGuideTabState extends State<UmrahGuideTab> {
  int _umrahStepIndex = 0;
  int _hajjStepIndex = 0;
  int _subDuaIndex = 0;

  @override
  void initState() {
    super.initState();
    final id = widget.initialStepId;
    if (id == null) return;
    final umrah = kUmrahGuideSteps.indexWhere((s) => s.id == id);
    if (umrah >= 0) _umrahStepIndex = umrah;
    final hajj = kHajjGuideSteps.indexWhere((s) => s.id == id);
    if (hajj >= 0) _hajjStepIndex = hajj;
  }

  /// Marks a step; when it was the last one, ends with a calm completion sheet.
  Future<void> _toggleStep(String id, {required bool isHajj}) async {
    final c = widget.controller;
    final done = isHajj ? c.completedHajjSteps : c.completedUmrahSteps;
    final wasDone = done.contains(id);
    await (isHajj ? c.toggleHajjStep(id) : c.toggleUmrahStep(id));
    if (!mounted || wasDone) return;
    final ids = isHajj
        ? kHajjGuideSteps.map((s) => s.id)
        : kUmrahGuideSteps.map((s) => s.id);
    final nowDone = isHajj ? c.completedHajjSteps : c.completedUmrahSteps;
    if (!ids.every(nowDone.contains)) return;
    final l10n = context.l10n;
    await showCompletionSheet(
      context,
      title: isHajj ? l10n.hajjCompleteTitle : l10n.umrahCompleteTitle,
      message: isHajj ? l10n.hajjAcceptMessage : l10n.umrahAcceptMessage,
      actions: [
        CompletionAction(
          l10n.guideClearTicks,
          Icons.restart_alt_rounded,
          isHajj ? c.resetHajjSteps : c.resetUmrahSteps,
        ),
      ],
      closeLabel: l10n.close,
    );
  }

  void _selectStep(int idx, bool isHajj) {
    HapticFeedback.selectionClick();
    setState(() {
      if (isHajj) {
        _hajjStepIndex = idx.clamp(0, kHajjGuideSteps.length - 1);
      } else {
        _umrahStepIndex = idx.clamp(0, kUmrahGuideSteps.length - 1);
      }
      _subDuaIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final isAr = c.isArabic;
    final isHajj = c.guideMode == 'hajj';

    final umrahDone = c.completedUmrahSteps.length;
    final hajjDone = c.completedHajjSteps.length;
    final totalSteps =
        isHajj ? kHajjGuideSteps.length : kUmrahGuideSteps.length;
    final activeIdx = isHajj
        ? _hajjStepIndex.clamp(0, kHajjGuideSteps.length - 1)
        : _umrahStepIndex.clamp(0, kUmrahGuideSteps.length - 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Clean Umrah | Hajj Pill Switcher
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: tokens.surfaceElevated,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _GuideSegmentBtn(
                    icon: Icons.mosque_rounded,
                    label: context.l10n.umrah2(umrahDone, kUmrahGuideSteps.length),
                    selected: !isHajj,
                    tokens: tokens,
                    onTap: () {
                      c.setGuideMode('umrah');
                      setState(() => _subDuaIndex = 0);
                    },
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _GuideSegmentBtn(
                    icon: Icons.landscape_rounded,
                    label: context.l10n.hajj(hajjDone, kHajjGuideSteps.length),
                    selected: isHajj,
                    tokens: tokens,
                    onTap: () {
                      c.setGuideMode('hajj');
                      setState(() => _subDuaIndex = 0);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          const PilgrimToolsBar(),

          const SizedBox(height: 8),

          // 2. Clean Visual Numbered Stepper (1..9 or 1..10)
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: totalSteps,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, idx) {
                final selected = idx == activeIdx;
                final stepId = isHajj
                    ? kHajjGuideSteps[idx].id
                    : kUmrahGuideSteps[idx].id;
                final isDone = isHajj
                    ? c.completedHajjSteps.contains(stepId)
                    : c.completedUmrahSteps.contains(stepId);
                final shortTitle = isHajj
                    ? kHajjGuideSteps[idx]
                        .title(guideLang(context.appLang, c.translationLang))
                    : kUmrahGuideSteps[idx]
                        .title(guideLang(context.appLang, c.translationLang));

                return Material(
                  color: selected
                      ? tokens.emerald
                      : (isDone ? tokens.emeraldSurface : tokens.surface),
                  borderRadius: BorderRadius.circular(99),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () => _selectStep(idx, isHajj),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: selected
                              ? tokens.emerald
                              : (isDone ? tokens.emerald : tokens.border),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isDone) ...[
                            Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: selected ? Colors.white : tokens.emerald,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            '${idx + 1}. $shortTitle',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : (isDone
                                      ? tokens.emerald
                                      : tokens.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // 3. Expanded Illustrated Step Card (Swipe Left/Right)
          Expanded(
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                final v = details.primaryVelocity ?? 0;
                if (v.abs() < 240) return;
                final isRtl = Directionality.of(context) == TextDirection.rtl;
                final goNext = isRtl ? (v > 0) : (v < 0);
                if (goNext && activeIdx < totalSteps - 1) {
                  _selectStep(activeIdx + 1, isHajj);
                } else if (!goNext && activeIdx > 0) {
                  _selectStep(activeIdx - 1, isHajj);
                }
              },
              child: isHajj
                  ? _buildHajjStepViewport(
                      context,
                      kHajjGuideSteps[activeIdx],
                      activeIdx,
                      totalSteps,
                      tokens,
                      isAr,
                    )
                  : _buildUmrahStepViewport(
                      context,
                      kUmrahGuideSteps[activeIdx],
                      activeIdx,
                      totalSteps,
                      tokens,
                      isAr,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUmrahStepViewport(
    BuildContext context,
    UmrahGuideStep step,
    int stepIdx,
    int totalSteps,
    AppThemeTokens tokens,
    bool isAr,
  ) {
    final c = widget.controller;
    final isDone = c.completedUmrahSteps.contains(step.id);
    final transLang = c.translationLang;
    final hasActiveTrans = transLang != TranslationLang.off;
    final stepLang = guideLang(context.appLang, transLang);
    final stepDir = stepLang.direction;

    final umrahCards = c.sectionCards(DuaSection.umrah);
    final stepCards = step.linkedUmrahCardIndices
        .where((i) => i >= 0 && i < umrahCards.length)
        .map((i) => umrahCards[i])
        .toList();
    final activeDuaIdx =
        stepCards.isEmpty ? 0 : _subDuaIndex.clamp(0, stepCards.length - 1);
    final activeDua = stepCards.isNotEmpty ? stepCards[activeDuaIdx] : null;
    final activeDuaTrans = activeDua?.translationFor(transLang);

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isDone ? tokens.emerald : tokens.border,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: tokens.brightness == Brightness.dark ? 0.42 : 0.06,
            ),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Real Holy-Site Photo Banner Header with Overlay Step Badge, Title & Done Pill
          Stack(
            children: [
              UmrahStepIllustration(stepId: step.id, height: 136),
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x44000000),
                        Color(0x22000000),
                        Color(0xD6051611),
                      ],
                      stops: [0.0, 0.42, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 12,
                right: 12,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4C067),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        context.l10n.stepOf(step.stepNumber, totalSteps),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0A1C16),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (step.lapModeLink != null) ...[
                      _BannerPillBtn(
                        icon: Icons.add_circle_outline_rounded,
                        label: context.l10n.counter7,
                        filled: false,
                        onTap: () =>
                            widget.onOpenHaramCounter(step.lapModeLink!),
                      ),
                      const SizedBox(width: 6),
                    ],
                    _BannerPillBtn(
                      icon: isDone
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      label: isDone
                          ? (context.l10n.done)
                          : (context.l10n.mark),
                      filled: isDone,
                      onTap: () => _toggleStep(step.id, isHajj: false),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 10,
                child: Directionality(
                  textDirection: stepDir,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title(stepLang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        step.location(stepLang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFDDEEE7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Scrollable Inner Body: Translated Rulings + Integrated Inline Dua
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Step Instructions (automatically follows top-bar AR / EN / UR / ID!)
                  Directionality(
                    textDirection: stepDir,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: step
                            .rulings(stepLang)
                            .map(
                              (r) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Icon(
                                        Icons.circle,
                                        size: 5,
                                        color: tokens.emerald,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        r,
                                        style: TextStyle(
                                          fontSize:
                                              transLang == TranslationLang.ur
                                                  ? 14.0
                                                  : 12.5,
                                          height: 1.5,
                                          color: tokens.textPrimary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),

                  // Integrated Inline Umrah Dua (All 12 Umrah Duas live right here!)
                  if (activeDua != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            CardLabels.title(activeDua.title, context.appLang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: tokens.goldStrong,
                            ),
                          ),
                        ),
                        if (stepCards.length > 1)
                          ...List.generate(stepCards.length, (i) {
                            final sel = i == activeDuaIdx;
                            return Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 5,
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(99),
                                onTap: () => setState(() => _subDuaIndex = i),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? tokens.emerald
                                        : tokens.surfaceElevated,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    context.l10n.dua(i + 1),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: sel
                                          ? Colors.white
                                          : tokens.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: SelectableText(
                        activeDua.dua,
                        textAlign: TextAlign.center,
                        style: AppThemes.duaTextStyle(
                          tokens,
                          (c.duaFontSize - 2).clamp(20.0, 28.0),
                        ).copyWith(fontWeight: FontWeight.w700, height: 1.9),
                      ),
                    ),
                    if (c.showTransliteration &&
                        (activeDua.tr?.isNotEmpty ?? false)) ...[
                      const SizedBox(height: 6),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          activeDua.tr!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontStyle: FontStyle.italic,
                            color: tokens.goldStrong,
                          ),
                        ),
                      ),
                    ],
                    if (hasActiveTrans &&
                        (activeDuaTrans?.isNotEmpty ?? false)) ...[
                      const SizedBox(height: 8),
                      Directionality(
                        textDirection: transLang.direction,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.emeraldSurface.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            activeDuaTrans!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize:
                                  transLang == TranslationLang.ur ? 15.0 : 13.0,
                              height: 1.55,
                              color: tokens.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),

          // Clean 3-Button Sakina Footer (LTR physical arrows): [ ‹ Back ]  [ ▶ Listen to Dua ]  [ Next › ]
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: tokens.surface,
              border: Border(top: BorderSide(color: tokens.border)),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  _CircleStepBtn(
                    icon: Icons.chevron_left_rounded,
                    enabled: stepIdx > 0,
                    tokens: tokens,
                    onTap: () => _selectStep(stepIdx - 1, false),
                  ),
                  const SizedBox(width: 10),
                  if (activeDua != null)
                    Expanded(
                      child: Directionality(
                        textDirection:
                            context.appLang.direction,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                c.isPlaying ? tokens.danger : tokens.emerald,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          onPressed: () {
                            if (c.isPlaying) {
                              c.stopAllPlayback();
                            } else {
                              c.playSpecificCard(activeDua);
                            }
                          },
                          icon: Icon(
                            c.isPlaying
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded,
                            size: 20,
                          ),
                          label: Text(
                            c.isPlaying
                                ? (context.l10n.stopAudio)
                                : (context.l10n.listenToDua),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 10),
                  _CircleStepBtn(
                    icon: Icons.chevron_right_rounded,
                    enabled: stepIdx < totalSteps - 1,
                    tokens: tokens,
                    onTap: () => _selectStep(stepIdx + 1, false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHajjStepViewport(
    BuildContext context,
    HajjGuideStep step,
    int stepIdx,
    int totalSteps,
    AppThemeTokens tokens,
    bool isAr,
  ) {
    final c = widget.controller;
    final isDone = c.completedHajjSteps.contains(step.id);
    final stepLang = guideLang(context.appLang, c.translationLang);
    final inlineDua = step.inlineDua;
    final activeTrans = inlineDua?.translationFor(c.translationLang) ?? '';

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isDone ? tokens.emerald : tokens.border,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: tokens.brightness == Brightness.dark ? 0.42 : 0.06,
            ),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: tokens.emeraldSurface.withValues(alpha: 0.65),
              border: Border(bottom: BorderSide(color: tokens.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.emerald,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        step.dayBadge(stepLang),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (step.counterModeLink != null) ...[
                      TextButton(
                        onPressed: () => widget.onOpenHaramCounter(
                          step.counterModeLink!,
                          jamaratPillar: step.jamaratPillarLink,
                        ),
                        child: Text(
                          step.counterModeLink == 'jamarat'
                              ? (context.l10n.jamarat2)
                              : (context.l10n.counter2),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: tokens.emerald,
                          ),
                        ),
                      ),
                    ],
                    if (step.linkToWasiyya)
                      TextButton(
                        onPressed: widget.onOpenWasiyya,
                        child: Text(
                          context.l10n.wasiyya,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: tokens.goldStrong,
                          ),
                        ),
                      ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _toggleStep(step.id, isHajj: true),
                      icon: Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : Icons.check_circle_outline_rounded,
                        color: isDone ? tokens.emerald : tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  step.title(stepLang),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: tokens.textPrimary,
                  ),
                ),
                Text(
                  step.location(stepLang),
                  style: TextStyle(fontSize: 11.5, color: tokens.textSecondary),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...step.rulings(stepLang).map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Icon(
                                  Icons.circle,
                                  size: 5,
                                  color: tokens.emerald,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  r,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.5,
                                    color: tokens.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  if (inlineDua != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: tokens.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${inlineDua.title(stepLang)} (${inlineDua.reference})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: tokens.goldStrong,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: SelectableText(
                              inlineDua.arabic,
                              textAlign: TextAlign.center,
                              style: AppThemes.duaTextStyle(tokens, 21)
                                  .copyWith(height: 1.85),
                            ),
                          ),
                          if (activeTrans.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Directionality(
                              textDirection: c.translationLang.direction,
                              child: Text(
                                activeTrans,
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
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: tokens.border)),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleStepBtn(
                    icon: Icons.chevron_left_rounded,
                    enabled: stepIdx > 0,
                    tokens: tokens,
                    onTap: () => _selectStep(stepIdx - 1, true),
                  ),
                  Text(
                    '${stepIdx + 1} / $totalSteps',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: tokens.textSecondary,
                    ),
                  ),
                  _CircleStepBtn(
                    icon: Icons.chevron_right_rounded,
                    enabled: stepIdx < totalSteps - 1,
                    tokens: tokens,
                    onTap: () => _selectStep(stepIdx + 1, true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideSegmentBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _GuideSegmentBtn({
    required this.icon,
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
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? tokens.emerald : tokens.textSecondary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: selected ? tokens.emerald : tokens.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerPillBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  const _BannerPillBtn({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? const Color(0xFF2EB886) : const Color(0x55000000),
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: filled
                  ? const Color(0xFF2EB886)
                  : const Color(0x66FFFFFF),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleStepBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _CircleStepBtn({
    required this.icon,
    required this.enabled,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.surfaceElevated,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            size: 24,
            color: enabled
                ? tokens.textPrimary
                : tokens.textSecondary.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
