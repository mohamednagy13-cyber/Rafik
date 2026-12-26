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
import '../widgets/rafik_nav_icons.dart';
import '../widgets/umrah_step_illustration.dart';
import 'guidance_screen.dart';
import 'haram_mode_tab.dart';

/// Interactive Vertical Travel Guide Timeline for Umrah (9 stops), Hajj (10 stops),
/// and the integrated 7-Lap Ritual Counter (Tawaf / Sa'i / Jamarat).
class UmrahGuideTab extends StatefulWidget {
  final AppController controller;
  final void Function(String lapMode, {String? jamaratPillar})?
      onOpenHaramCounter;
  final VoidCallback onOpenWasiyya;

  /// Open directly at this Umrah or Hajj step instead of the first incomplete one.
  final String? initialStepId;

  const UmrahGuideTab({
    super.key,
    required this.controller,
    this.onOpenHaramCounter,
    required this.onOpenWasiyya,
    this.initialStepId,
  });

  @override
  State<UmrahGuideTab> createState() => _UmrahGuideTabState();
}

class _UmrahGuideTabState extends State<UmrahGuideTab> {
  late int _umrahStepIndex;
  late int _hajjStepIndex;
  int _subDuaIndex = 0;

  late final List<GlobalKey> _umrahKeys =
      List.generate(kUmrahGuideSteps.length, (_) => GlobalKey());
  /// By step, as each kind of Hajj has its own list.
  final Map<String, GlobalKey> _hajjKeys = {};

  List<HajjGuideStep> get _hajjSteps => widget.controller.hajjSteps;

  GlobalKey _keyOf(int idx, bool isHajj) => isHajj
      ? _hajjKeys.putIfAbsent(_hajjSteps[idx].id, GlobalKey.new)
      : _umrahKeys[idx];

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    final id = widget.initialStepId;

    if (id != null) {
      final umrah = kUmrahGuideSteps.indexWhere((s) => s.id == id);
      final hajj = _hajjSteps.indexWhere((s) => s.id == id);
      _umrahStepIndex = umrah >= 0 ? umrah : _firstIncompleteUmrah(c);
      _hajjStepIndex = hajj >= 0 ? hajj : _firstIncompleteHajj(c);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final isHajj = c.guideMode == 'hajj';
        _scrollToStop(isHajj ? _hajjStepIndex : _umrahStepIndex, isHajj,
            animate: false);
      });
    } else {
      _umrahStepIndex = _firstIncompleteUmrah(c);
      _hajjStepIndex = _firstIncompleteHajj(c);
    }
  }

  int _firstIncompleteUmrah(AppController c) {
    final idx = kUmrahGuideSteps
        .indexWhere((s) => !c.completedUmrahSteps.contains(s.id));
    return idx >= 0 ? idx : 0;
  }

  int _firstIncompleteHajj(AppController c) {
    final idx =
        _hajjSteps.indexWhere((s) => !c.completedHajjSteps.contains(s.id));
    return idx >= 0 ? idx : 0;
  }

  void _scrollToStop(int idx, bool isHajj, {bool animate = true}) {
    final count = isHajj ? _hajjSteps.length : _umrahKeys.length;
    if (idx < 0 || idx >= count) return;
    final ctx = _keyOf(idx, isHajj).currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.06,
      duration: animate ? const Duration(milliseconds: 280) : Duration.zero,
      curve: Curves.easeOutCubic,
    );
  }

  /// Marks a step; when it was the last one, ends with a calm completion sheet.
  Future<void> _toggleStep(
    String id, {
    required bool isHajj,
    bool advanceToNext = false,
  }) async {
    final c = widget.controller;
    final done = isHajj ? c.completedHajjSteps : c.completedUmrahSteps;
    final wasDone = done.contains(id);
    if (!wasDone || !advanceToNext) {
      await (isHajj ? c.toggleHajjStep(id) : c.toggleUmrahStep(id));
    }
    if (!mounted) return;

    final ids = isHajj
        ? _hajjSteps.map((s) => s.id).toList()
        : kUmrahGuideSteps.map((s) => s.id).toList();
    final nowDone = isHajj ? c.completedHajjSteps : c.completedUmrahSteps;

    if (!wasDone && ids.every(nowDone.contains)) {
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
      return;
    }

    if (advanceToNext) {
      final curIdx = ids.indexOf(id);
      if (curIdx >= 0 && curIdx + 1 < ids.length) {
        _selectStep(curIdx + 1, isHajj);
      }
    }
  }

  void _selectStep(int idx, bool isHajj) {
    HapticFeedback.selectionClick();
    final maxIdx =
        (isHajj ? _hajjSteps.length : kUmrahGuideSteps.length) - 1;
    final next = idx.clamp(0, maxIdx);
    setState(() {
      if (isHajj) {
        _hajjStepIndex = next;
      } else {
        _umrahStepIndex = next;
      }
      _subDuaIndex = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToStop(next, isHajj);
    });
  }

  void _openIntegratedCounter(String lapMode, {String? jamaratPillar}) {
    final c = widget.controller;
    c.setLapMode(lapMode);
    if (jamaratPillar != null) {
      c.setJamaratPillar(jamaratPillar);
    }
    c.setGuideMode('counter');
    widget.onOpenHaramCounter?.call(lapMode, jamaratPillar: jamaratPillar);
  }

  void _jumpToStepFromCounter(String stepId) {
    final c = widget.controller;
    final umrahIdx = kUmrahGuideSteps.indexWhere((s) => s.id == stepId);
    final hajjIdx = _hajjSteps.indexWhere((s) => s.id == stepId);
    if (hajjIdx >= 0 && umrahIdx < 0) {
      c.setGuideMode('hajj');
      _selectStep(hajjIdx, true);
    } else {
      c.setGuideMode('umrah');
      _selectStep(umrahIdx >= 0 ? umrahIdx : _firstIncompleteUmrah(c), false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final isCounter = c.guideMode == 'counter';
    final isHajj = c.guideMode == 'hajj';

    final umrahDone = c.completedUmrahSteps.length;
    final hajjDone = c.hajjStepsDone;
    final totalSteps =
        isHajj ? _hajjSteps.length : kUmrahGuideSteps.length;
    final doneCount = isHajj ? hajjDone : umrahDone;
    final activeIdx = isHajj
        ? _hajjStepIndex.clamp(0, _hajjSteps.length - 1)
        : _umrahStepIndex.clamp(0, kUmrahGuideSteps.length - 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Clean 3-Way Switcher: Umrah | Hajj | Integrated 7-Lap Counter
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
                    label: context.l10n.umrah,
                    selected: !isHajj && !isCounter,
                    tokens: tokens,
                    onTap: () {
                      c.setGuideMode('umrah');
                      setState(() => _subDuaIndex = 0);
                    },
                  ),
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: _GuideSegmentBtn(
                    icon: Icons.landscape_rounded,
                    label: context.l10n.hajjLabel,
                    selected: isHajj,
                    tokens: tokens,
                    onTap: () {
                      c.setGuideMode('hajj');
                      setState(() => _subDuaIndex = 0);
                    },
                  ),
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: _GuideSegmentBtn(
                    iconWidget: RafikNavIcon(
                      kind: RafikNavIconKind.counter,
                      selected: isCounter,
                      color: isCounter ? tokens.emerald : tokens.textSecondary,
                      accentColor: tokens.gold,
                      size: 14,
                    ),
                    label: context.l10n.counter,
                    selected: isCounter,
                    tokens: tokens,
                    onTap: () => c.setGuideMode('counter'),
                  ),
                ),
              ],
            ),
          ),

          if (isCounter) ...[
            const SizedBox(height: 6),
            Expanded(
              child: HaramModeTab(
                controller: c,
                onOpenGuideStep: _jumpToStepFromCounter,
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),

            // 2. Offline Pilgrim Toolkit (Checklist · Way Back · Emergency)
            const PilgrimToolsBar(),

            if (c.guidance.visible(context.appLang).isNotEmpty) ...[
              const SizedBox(height: 6),
              _guidanceEntry(context, tokens),
            ],

            const SizedBox(height: 8),

            // 3. Slim Journey Progress Bar with the step count
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: totalSteps == 0 ? 0 : doneCount / totalSteps,
                      minHeight: 5,
                      backgroundColor: tokens.surfaceElevated,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(tokens.emerald),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  context.l10n.stepsDone(doneCount, totalSteps),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // 4. Vertical Connected Travel Guide Timeline
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isHajj) _hajjTypeChooser(context, tokens),
                    for (var idx = 0; idx < totalSteps; idx++)
                      _buildTimelineRow(
                        context,
                        idx: idx,
                        totalSteps: totalSteps,
                        activeIdx: activeIdx,
                        isHajj: isHajj,
                        tokens: tokens,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _guidanceEntry(BuildContext context, AppThemeTokens tokens) {
    return Material(
      color: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: tokens.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GuidanceScreen(controller: widget.controller),
          ),
        ),
        child: SizedBox(
          height: 48,
          child: Row(
            children: [
              const SizedBox(width: 13),
              Icon(Icons.menu_book_rounded, size: 19, color: tokens.emerald),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.guidanceTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: tokens.textSecondary),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }

  /// Tamattu, Qiran or Ifrad. Each has its own steps; ticks are kept.
  Widget _hajjTypeChooser(BuildContext context, AppThemeTokens tokens) {
    final c = widget.controller;
    final lang = guideLang(context.appLang, c.translationLang);
    final paths = c.guidance.hajjPaths(lang);
    if (paths.isEmpty) return const SizedBox.shrink();
    final chosen = c.hajjPath;
    final canCompare =
        c.guidance.topic('hajj_types', context.appLang) != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.hajjTypeQuestion,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              for (final (i, path) in paths.indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Semantics(
                    selected: path == chosen,
                    button: true,
                    child: Material(
                      color: path == chosen
                          ? tokens.emeraldSurface
                          : tokens.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color:
                              path == chosen ? tokens.emerald : tokens.border,
                          width: path == chosen ? 1.6 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () async {
                          await c.setHajjType(path.type);
                          if (!mounted) return;
                          setState(
                            () => _hajjStepIndex = _firstIncompleteHajj(c),
                          );
                        },
                        child: SizedBox(
                          height: 48,
                          child: Center(
                            child: Text(
                              path.name.of(lang),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: path == chosen
                                    ? tokens.onEmeraldSurface
                                    : tokens.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (chosen != null) ...[
            const SizedBox(height: 7),
            Directionality(
              textDirection: lang.direction,
              child: Text(
                chosen.summary.of(lang),
                style: TextStyle(fontSize: 13, color: tokens.textSecondary),
              ),
            ),
          ],
          if (canCompare)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: tokens.emerald,
                  minimumSize: const Size(0, 44),
                  padding: EdgeInsets.zero,
                ),
                onPressed: () => openGuidanceTopic(context, c, 'hajj_types'),
                child: Text(context.l10n.hajjTypeCompare),
              ),
            ),
          if (chosen != null && !c.guidance.topic('hajj_types', lang)!.reviewedIn(lang))
            Text(
              context.l10n.guidanceDraft,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: tokens.danger,
              ),
            ),
        ],
      ),
    );
  }

  /// Guidance that helps at this step, one touch away.
  Widget _stepTopics(BuildContext context, String stepId, AppThemeTokens tokens) {
    final c = widget.controller;
    final lang = context.appLang;
    final topics = [
      for (final id in kStepTopics[stepId] ?? const <String>[])
        ?c.guidance.topic(id, lang),
    ];
    if (topics.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 8,
        children: [
          for (final topic in topics)
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: tokens.emerald,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () => openGuidanceTopic(context, c, topic.id),
              icon: Icon(guidanceIcon(topic.id), size: 18),
              label: Text(topic.title.of(lang)),
            ),
        ],
      ),
    );
  }

  Widget _buildTimelineRow(
    BuildContext context, {
    required int idx,
    required int totalSteps,
    required int activeIdx,
    required bool isHajj,
    required AppThemeTokens tokens,
  }) {
    final c = widget.controller;
    final stepId = isHajj ? _hajjSteps[idx].id : kUmrahGuideSteps[idx].id;
    final prevId = idx > 0
        ? (isHajj ? _hajjSteps[idx - 1].id : kUmrahGuideSteps[idx - 1].id)
        : null;
    final doneSet = isHajj ? c.completedHajjSteps : c.completedUmrahSteps;
    final isDone = doneSet.contains(stepId);
    final prevDone = prevId != null && doneSet.contains(prevId);
    final isExpanded = idx == activeIdx;
    final isFirst = idx == 0;
    final isLast = idx == totalSteps - 1;
    final key = _keyOf(idx, isHajj);

    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 2),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Vertical Route Rail with Step Node & Connector Lines
            SizedBox(
              width: 30,
              child: Column(
                children: [
                  // Top connector segment
                  SizedBox(
                    height: isExpanded ? 18 : 16,
                    child: isFirst
                        ? const SizedBox.shrink()
                        : Center(
                            child: Container(
                              width: 2.5,
                              color: prevDone ? tokens.emerald : tokens.border,
                            ),
                          ),
                  ),
                  // Circular Stop Node
                  GestureDetector(
                    onTap: () => _selectStep(idx, isHajj),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: isExpanded ? 28 : 24,
                      height: isExpanded ? 28 : 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone
                            ? tokens.emerald
                            : (isExpanded
                                ? tokens.emeraldSurface
                                : tokens.surface),
                        border: Border.all(
                          color: isDone
                              ? tokens.emerald
                              : (isExpanded ? tokens.gold : tokens.border),
                          width: isExpanded ? 2.2 : 1.4,
                        ),
                      ),
                      child: isDone
                          ? const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            )
                          : Text(
                              '${idx + 1}',
                              style: TextStyle(
                                fontSize: isExpanded ? 12 : 11,
                                fontWeight: FontWeight.w800,
                                color: isExpanded
                                    ? tokens.emerald
                                    : tokens.textSecondary,
                              ),
                            ),
                    ),
                  ),
                  // Bottom connector segment
                  Expanded(
                    child: isLast
                        ? const SizedBox.shrink()
                        : Center(
                            child: Container(
                              width: 2.5,
                              color: isDone ? tokens.emerald : tokens.border,
                            ),
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Stop Card (Collapsed or Rich Expanded Inline Guide)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: isExpanded
                    ? (isHajj
                        ? _buildExpandedHajjStop(
                            context,
                            _hajjSteps[idx],
                            idx,
                            totalSteps,
                            tokens,
                          )
                        : _buildExpandedUmrahStop(
                            context,
                            kUmrahGuideSteps[idx],
                            idx,
                            totalSteps,
                            tokens,
                          ))
                    : _buildCollapsedStop(
                        context,
                        idx: idx,
                        isHajj: isHajj,
                        isDone: isDone,
                        tokens: tokens,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsedStop(
    BuildContext context, {
    required int idx,
    required bool isHajj,
    required bool isDone,
    required AppThemeTokens tokens,
  }) {
    final c = widget.controller;
    final stepLang = guideLang(context.appLang, c.translationLang);
    final stepId = isHajj ? _hajjSteps[idx].id : kUmrahGuideSteps[idx].id;
    final title = isHajj
        ? _hajjSteps[idx].title(stepLang)
        : kUmrahGuideSteps[idx].title(stepLang);
    final location = isHajj
        ? _hajjSteps[idx].location(stepLang)
        : kUmrahGuideSteps[idx].location(stepLang);
    final dayBadge = isHajj ? _hajjSteps[idx].dayBadge(stepLang) : null;

    return Material(
      color: isDone
          ? tokens.emeraldSurface.withValues(alpha: 0.45)
          : tokens.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _selectStep(idx, isHajj),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDone
                  ? tokens.emerald.withValues(alpha: 0.45)
                  : tokens.border,
            ),
          ),
          child: Row(
            children: [
              if (!isHajj) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: UmrahStepIllustration(stepId: stepId, height: 44),
                  ),
                ),
                const SizedBox(width: 10),
              ] else ...[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tokens.emeraldSurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.landscape_rounded,
                    size: 18,
                    color: tokens.emerald,
                  ),
                ),
                const SizedBox(width: 9),
              ],
              Expanded(
                child: Directionality(
                  textDirection: stepLang.direction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (dayBadge != null) ...[
                        Text(
                          dayBadge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: tokens.emerald,
                          ),
                        ),
                        const SizedBox(height: 1),
                      ],
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                tooltip: isDone ? context.l10n.done : context.l10n.mark,
                icon: Icon(
                  isDone
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: isDone ? tokens.emerald : tokens.textSecondary,
                ),
                onPressed: () => _toggleStep(stepId, isHajj: isHajj),
              ),
              Icon(
                Icons.expand_more_rounded,
                size: 18,
                color: tokens.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedUmrahStop(
    BuildContext context,
    UmrahGuideStep step,
    int stepIdx,
    int totalSteps,
    AppThemeTokens tokens,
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
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDone ? tokens.emerald : tokens.gold.withValues(alpha: 0.65),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: tokens.brightness == Brightness.dark ? 0.38 : 0.07,
            ),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Holy-site Photo Header Banner
          Stack(
            children: [
              UmrahStepIllustration(stepId: step.id, height: 126),
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x44000000),
                        Color(0x22000000),
                        Color(0xDA0E2925),
                      ],
                      stops: [0.0, 0.42, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 10,
                right: 10,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.gold,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        context.l10n.stepOf(step.stepNumber, totalSteps),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: tokens.onGold,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (step.lapModeLink != null) ...[
                          _BannerPillBtn(
                            icon: Icons.add_circle_outline_rounded,
                            label: context.l10n.counter7,
                            filled: false,
                            onTap: () =>
                                _openIntegratedCounter(step.lapModeLink!),
                          ),
                          const SizedBox(width: 5),
                        ],
                        _BannerPillBtn(
                          icon: isDone
                              ? Icons.check_circle_rounded
                              : Icons.check_circle_outline_rounded,
                          label: isDone ? context.l10n.done : context.l10n.mark,
                          filled: isDone,
                          onTap: () => _toggleStep(step.id, isHajj: false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 9,
                child: Directionality(
                  textDirection: stepDir,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title(stepLang),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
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
                          fontSize: 11,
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

          // Rulings + Inline Duas + Audio + Timeline Next Stop
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Directionality(
                  textDirection: stepDir,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surfaceElevated,
                      borderRadius: BorderRadius.circular(13),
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
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      r,
                                      style: TextStyle(
                                        fontSize:
                                            transLang == TranslationLang.ur
                                                ? 13.5
                                                : 12,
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

                _stepTopics(context, step.id, tokens),

                if (activeDua != null) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        CardLabels.title(activeDua.title, context.appLang),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: tokens.goldStrong,
                        ),
                      ),
                      if (stepCards.length > 1)
                        ...List.generate(stepCards.length, (i) {
                          final sel = i == activeDuaIdx;
                          return InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () => setState(() => _subDuaIndex = i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2.5,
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
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: sel
                                      ? Colors.white
                                      : tokens.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: SelectableText(
                      activeDua.dua,
                      textAlign: TextAlign.center,
                      style: AppThemes.duaTextStyle(
                        tokens,
                        (c.duaFontSize - 3).clamp(19.0, 26.0),
                      ).copyWith(fontWeight: FontWeight.w700, height: 1.85),
                    ),
                  ),
                  if (c.showTransliteration &&
                      (activeDua.tr?.isNotEmpty ?? false)) ...[
                    const SizedBox(height: 5),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        activeDua.tr!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: tokens.goldStrong,
                        ),
                      ),
                    ),
                  ],
                  if (hasActiveTrans &&
                      (activeDuaTrans?.isNotEmpty ?? false)) ...[
                    const SizedBox(height: 6),
                    Directionality(
                      textDirection: transLang.direction,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.emeraldSurface.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(
                          activeDuaTrans!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize:
                                transLang == TranslationLang.ur ? 14.5 : 12.5,
                            height: 1.5,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          c.isPlaying ? tokens.danger : tokens.emerald,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 42),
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
                      size: 19,
                    ),
                    label: Text(
                      c.isPlaying
                          ? context.l10n.stopAudio
                          : context.l10n.listenToDua,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 8),
                _buildStopFooterNav(
                  context,
                  stepId: step.id,
                  stepIdx: stepIdx,
                  totalSteps: totalSteps,
                  isDone: isDone,
                  isHajj: false,
                  tokens: tokens,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedHajjStop(
    BuildContext context,
    HajjGuideStep step,
    int stepIdx,
    int totalSteps,
    AppThemeTokens tokens,
  ) {
    final c = widget.controller;
    final isDone = c.completedHajjSteps.contains(step.id);
    final stepLang = guideLang(context.appLang, c.translationLang);
    final inlineDua = step.inlineDua;
    final activeTrans = inlineDua?.translationFor(c.translationLang) ?? '';

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDone ? tokens.emerald : tokens.gold.withValues(alpha: 0.65),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: tokens.brightness == Brightness.dark ? 0.38 : 0.07,
            ),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: tokens.emeraldSurface.withValues(alpha: 0.65),
              border: Border(bottom: BorderSide(color: tokens.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.emerald,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        step.dayBadge(stepLang),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (step.counterModeLink != null)
                      InkWell(
                        borderRadius: BorderRadius.circular(99),
                        onTap: () => _openIntegratedCounter(
                          step.counterModeLink!,
                          jamaratPillar: step.jamaratPillarLink,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: tokens.emerald),
                          ),
                          child: Text(
                            step.counterModeLink == 'jamarat'
                                ? context.l10n.jamarat2
                                : context.l10n.counter2,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: tokens.emerald,
                            ),
                          ),
                        ),
                      ),
                    if (step.linkToWasiyya)
                      InkWell(
                        borderRadius: BorderRadius.circular(99),
                        onTap: widget.onOpenWasiyya,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.surface,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: tokens.gold),
                          ),
                          child: Text(
                            context.l10n.wasiyya,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: tokens.goldStrong,
                            ),
                          ),
                        ),
                      ),
                    InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: () => _toggleStep(step.id, isHajj: true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isDone ? tokens.emerald : tokens.surface,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: tokens.emerald),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isDone
                                  ? Icons.check_circle_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 13,
                              color: isDone ? Colors.white : tokens.emerald,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isDone ? context.l10n.done : context.l10n.mark,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDone ? Colors.white : tokens.emerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Directionality(
                  textDirection: stepLang.direction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title(stepLang),
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: tokens.textPrimary,
                        ),
                      ),
                      Text(
                        step.location(stepLang),
                        style: TextStyle(
                          fontSize: 11,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Directionality(
                  textDirection: stepLang.direction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: step
                        .rulings(stepLang)
                        .map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 5),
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
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    r,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.5,
                                      color: tokens.textPrimary,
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
                if (step.sources.isNotEmpty)
                  Directionality(
                    textDirection: stepLang.direction,
                    child: Text(
                      step.sources
                          .map((s) => c.guidance.source(s, stepLang).title)
                          .join('\n'),
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.45,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ),
                _stepTopics(context, step.id, tokens),
                if (inlineDua != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: tokens.surfaceElevated,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${inlineDua.title(stepLang)} (${inlineDua.reference})',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: tokens.goldStrong,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: SelectableText(
                            inlineDua.arabic,
                            textAlign: TextAlign.center,
                            style: AppThemes.duaTextStyle(tokens, 20)
                                .copyWith(height: 1.85),
                          ),
                        ),
                        if (activeTrans.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Directionality(
                            textDirection: c.translationLang.direction,
                            child: Text(
                              activeTrans,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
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
                const SizedBox(height: 8),
                _buildStopFooterNav(
                  context,
                  stepId: step.id,
                  stepIdx: stepIdx,
                  totalSteps: totalSteps,
                  isDone: isDone,
                  isHajj: true,
                  tokens: tokens,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopFooterNav(
    BuildContext context, {
    required String stepId,
    required int stepIdx,
    required int totalSteps,
    required bool isDone,
    required bool isHajj,
    required AppThemeTokens tokens,
  }) {
    final l10n = context.l10n;
    final hasPrev = stepIdx > 0;
    final hasNext = stepIdx < totalSteps - 1;

    return Row(
      children: [
        if (hasPrev) ...[
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: tokens.textSecondary,
              side: BorderSide(color: tokens.border),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            onPressed: () => _selectStep(stepIdx - 1, isHajj),
            icon: const Icon(Icons.arrow_upward_rounded, size: 15),
            label: Text(
              l10n.guidePrevStop,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (hasNext)
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: tokens.emerald,
                side: BorderSide(color: tokens.emerald),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: const Size(0, 36),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              onPressed: () => _toggleStep(
                stepId,
                isHajj: isHajj,
                advanceToNext: true,
              ),
              icon: const Icon(Icons.arrow_downward_rounded, size: 15),
              label: Text(
                isDone ? l10n.guideNextStop : l10n.guideDoneNext,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GuideSegmentBtn extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final bool selected;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _GuideSegmentBtn({
    this.icon,
    this.iconWidget,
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
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (iconWidget != null)
                iconWidget!
              else if (icon != null)
                Icon(
                  icon,
                  size: 13.5,
                  color: selected ? tokens.emerald : tokens.textSecondary,
                ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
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
      color: filled ? const Color(0xFF165E52) : const Color(0x55000000),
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
                  ? const Color(0xFF38B2A0)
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
