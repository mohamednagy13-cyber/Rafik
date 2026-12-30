import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../models/dua_card.dart';
import '../models/islamic_days.dart';
import '../models/quran.dart';
import '../models/ramadan_task.dart';
import '../services/ramadan.dart';
import '../state/app_controller.dart';
import '../state/prayer_log.dart';
import '../state/ramadan_plan.dart';
import '../state/worship_log.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/khatma_sheet.dart';
import '../widgets/moon_phase.dart';
import '../widgets/ornament.dart';
import '../widgets/pilgrim_sheet.dart';
import 'greeting_card_screen.dart';
import 'prayer_tracker_screen.dart';
import 'quran_reader.dart';

/// What to do today: before the month to prepare for it, and in the month
/// day by day. A blank is never called missed.
class RamadanPlanView extends StatefulWidget {
  final AppController controller;
  final RamadanMonth month;
  final DateTime now;
  final Future<void> Function(int juz) onOpenJuz;
  final VoidCallback onOpenTimes;

  const RamadanPlanView({
    super.key,
    required this.controller,
    required this.month,
    required this.now,
    required this.onOpenJuz,
    required this.onOpenTimes,
  });

  @override
  State<RamadanPlanView> createState() => _RamadanPlanViewState();
}

class _RamadanPlanViewState extends State<RamadanPlanView> {
  static const _moonWidth = 52.0;

  /// The day of the month that was opened; null follows today.
  int? _opened;
  late final ScrollController _moons;

  AppController get _c => widget.controller;
  RamadanPlan get _plan => _c.ramadanPlan;
  int get _today => widget.month.dayNumber(widget.now);
  int get _day => _opened ?? _today;
  DateTime get _date => widget.month.date(_day);

  @override
  void initState() {
    super.initState();
    // Today with two days before it in view.
    _moons = ScrollController(
      initialScrollOffset: ((_today - 3) * _moonWidth).clamp(
        0,
        (RamadanMonth.days - 6) * _moonWidth,
      ),
    );
  }

  @override
  void dispose() {
    _moons.dispose();
    super.dispose();
  }

  List<RamadanTask> _daily(int day) {
    final date = widget.month.date(day);
    return [
      for (final task in RamadanTask.daily(
        day,
        voluntaryFast:
            FastKind.on(date, adjustment: _c.hijriAdjustment) != null,
      ))
        // The duas for iftar wait for the reviewer in release builds.
        if (task != RamadanTask.iftarDua ||
            _c.sectionCount(DuaSection.fasting) > 0)
          task,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: Listenable.merge([_plan, _c.prayerLog, _c.quranProgress]),
      builder: (context, _) {
        final inMonth = _day >= 1;
        final daily = _daily(_day);
        final done =
            daily.where((t) => _isDone(t, _date)).length +
            _plan.own.where((o) => _plan.isDone(o.id, _date)).length;
        return ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            if (inMonth) ...[_month(tokens), const SizedBox(height: 14)],
            _progress(
              tokens,
              title: inMonth ? l10n.ramadanDay(_day) : l10n.ramadanEachDay,
              detail: inMonth
                  ? DateFormat.yMMMMEEEEd(context.appLang.code).format(_date)
                  : null,
              done: done,
              total: daily.length + _plan.own.length,
            ),
            if (!inMonth)
              _statement(tokens, l10n.ramadanEachDayNote, [
                l10n.sourceBukhari(6464),
              ]),
            const SizedBox(height: 10),
            PilgrimCard(
              child: _rows(tokens, [
                for (final task in daily) _task(tokens, task),
                for (final own in _plan.own) _own(tokens, own),
                _add(tokens),
              ]),
            ),
            for (final (title, tasks) in [
              if (!inMonth) (l10n.ramadanBefore, RamadanTask.before),
              if (inMonth) (null, RamadanTask.closing(_day)),
            ])
              if (tasks.isNotEmpty) ...[
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 10, 4, 10),
                    child: Text(
                      title,
                      style: AppThemes.heading(tokens.textPrimary, 19),
                    ),
                  ),
                PilgrimCard(
                  child: _rows(tokens, [
                    for (final task in tasks) _task(tokens, task, once: true),
                  ]),
                ),
              ],
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Text(l10n.ramadanPlanPrivate, style: _caption(tokens)),
            ),
            const SizedBox(height: 14),
            GreetingCardsRow(controller: _c),
          ],
        );
      },
    );
  }

  /// All five marked in the prayer tracker: nobody ticks them here again.
  bool _allPrayed(DateTime date) =>
      _c.prayerLog.marks(date).every((m) => m == PrayerMark.prayed);

  bool _isDone(RamadanTask task, DateTime date) =>
      _plan.isDone(task.name, date) ||
      (task == RamadanTask.prayers && _allPrayed(date));

  /// A line ticked here is also a deed of that day on the worship page. The
  /// other way round it is not: one ayah read is not the juz of the day.
  void _toggle(RamadanTask task) {
    if (task == RamadanTask.prayers && _allPrayed(_date)) {
      return _push(PrayerTrackerScreen(controller: _c));
    }
    final deed = switch (task) {
      RamadanTask.quran => Deed.quran,
      RamadanTask.adhkar => Deed.adhkar,
      RamadanTask.charity => Deed.kindness,
      _ => null,
    };
    if (deed != null && !_plan.isDone(task.name, _date)) {
      unawaited(_c.worship.record(_date, deed));
    }
    unawaited(_plan.toggle(task.name, _date));
  }

  TextStyle _caption(AppThemeTokens tokens) =>
      TextStyle(fontSize: 13, height: 1.5, color: tokens.textSecondary);

  Widget _rows(AppThemeTokens tokens, List<Widget> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed) ...[
        if (i > 0) Divider(height: 1, color: tokens.border),
        row,
      ],
    ],
  );

  /// The thirty days, each with its own moon.
  Widget _month(AppThemeTokens tokens) => Container(
    decoration: BoxDecoration(
      gradient: Gilt.cloth,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0x4DCFA45A)),
    ),
    clipBehavior: Clip.antiAlias,
    child: SingleChildScrollView(
      controller: _moons,
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [for (var d = 1; d <= RamadanMonth.days; d++) _moon(d)],
      ),
    ),
  );

  Widget _moon(int day) {
    final open = day <= _today;
    final chosen = day == _day;
    final date = widget.month.date(day);
    final daily = _daily(day);
    final all =
        open &&
        daily.every((t) => _isDone(t, date)) &&
        _plan.own.every((o) => _plan.isDone(o.id, date));
    return Semantics(
      button: true,
      enabled: open,
      selected: chosen,
      label: [
        context.l10n.ramadanDay(day),
        if (day == _today) context.l10n.calendarToday,
      ].join(', '),
      excludeSemantics: true,
      onTap: open ? () => _open(day) : null,
      child: InkWell(
        key: ValueKey('moon-$day'),
        onTap: open ? () => _open(day) : null,
        child: Opacity(
          opacity: open ? 1 : 0.45,
          child: SizedBox(
            width: _moonWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 1.6,
                        color: chosen ? Gilt.onClothGold : Colors.transparent,
                      ),
                    ),
                    child: MoonPhase(day: day, size: 28),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: day == _today
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: chosen || day == _today
                            ? Gilt.onClothGold
                            : Gilt.onCloth,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  // Everything ticked that day.
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: all ? Gilt.onClothGold : Colors.transparent,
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

  void _open(int day) => setState(() => _opened = day == _today ? null : day);

  Widget _progress(
    AppThemeTokens tokens, {
    required String title,
    required String? detail,
    required int done,
    required int total,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: AppThemes.heading(tokens.textPrimary, 21)),
        if (detail != null) Text(detail, style: _caption(tokens)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: done / total,
            minHeight: 5,
            backgroundColor: tokens.surfaceElevated,
            color: tokens.gold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          context.l10n.ramadanPlanDone(done, total),
          style: _caption(
            tokens,
          ).copyWith(fontWeight: FontWeight.w700, color: tokens.goldStrong),
        ),
      ],
    ),
  );

  Widget _statement(AppThemeTokens tokens, String text, List<String> sources) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
        child: _sourced(tokens, text, sources),
      );

  /// A statement about the religion, with where it comes from.
  Widget _sourced(AppThemeTokens tokens, String text, List<String> sources) =>
      Text.rich(
        TextSpan(
          text: '$text ',
          children: [
            TextSpan(
              text: sources.join(' · '),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: tokens.goldStrong,
              ),
            ),
          ],
        ),
        style: _caption(tokens),
      );

  /// What the app already knows about this line today.
  String? _detail(RamadanTask task) {
    final l10n = context.l10n;
    switch (task) {
      case RamadanTask.prayers:
        final prayed = _c.prayerLog
            .marks(_date)
            .where((m) => m == PrayerMark.prayed)
            .length;
        return prayed == 0 ? null : l10n.taskPrayersMarked(prayed);
      case RamadanTask.quran when _day >= 1 && _c.quranProgress.khatma == null:
        return l10n.juzN(_day);
      case RamadanTask.night || RamadanTask.qadr:
        return l10n.nightBegins(_day + 1);
      default:
        return null;
    }
  }

  /// Opens what the line is about, or null when there is nothing to open.
  VoidCallback? _link(RamadanTask task) => switch (task) {
    RamadanTask.prayers => () => _push(PrayerTrackerScreen(controller: _c)),
    RamadanTask.quran => _openQuran,
    RamadanTask.adhkar => () => _c.onNavigateToTab?.call(
      _c.autoAdhkarMode == AdhkarTimeMode.evening
          ? 'adhkar_evening'
          : 'adhkar_morning',
    ),
    RamadanTask.iftarDua => () => _c.onNavigateToTab?.call('fasting'),
    RamadanTask.khatma => _openKhatma,
    RamadanTask.times => widget.onOpenTimes,
    _ => null,
  };

  void _push(Widget screen) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _openQuran() async {
    if (_day >= 1 && _c.quranProgress.khatma == null) {
      return widget.onOpenJuz(_day);
    }
    final quran = await Quran.load();
    if (!mounted) return;
    final next = _c.quranProgress.nextToRead(quran);
    _push(
      QuranReader(
        controller: _c,
        quran: quran,
        sura: next.sura,
        startAya: next.aya,
      ),
    );
  }

  Future<void> _openKhatma() async {
    final quran = await Quran.load();
    if (!mounted) return;
    await showPilgrimSheet(context, KhatmaSheet(controller: _c, quran: quran));
  }

  Widget _task(AppThemeTokens tokens, RamadanTask task, {bool once = false}) {
    final l10n = context.l10n;
    final year = widget.month.hijriYear;
    final note = task.note(l10n);
    final detail = _detail(task);
    final link = _link(task);
    return _line(
      tokens,
      title: task.title(l10n),
      done: once
          ? _plan.isDoneOnce(task.name, year)
          : _isDone(task, _date),
      onTap: () => once ? _plan.toggleOnce(task.name, year) : _toggle(task),
      below: [
        if (detail != null)
          Text(
            detail,
            style: _caption(tokens).copyWith(fontWeight: FontWeight.w700),
          ),
        if (note != null) _sourced(tokens, note, task.sources(l10n)),
        if (task == RamadanTask.qadr) ...[
          const SizedBox(height: 4),
          Text(
            RamadanTask.qadrDua,
            textDirection: TextDirection.rtl,
            style: AppThemes.duaTextStyle(tokens, 20),
          ),
          if (context.appLang != AppLang.ar)
            Text(l10n.taskQadrDua, style: _caption(tokens)),
        ],
      ],
      trailing: link == null
          ? null
          : IconButton(
              key: ValueKey('open-${task.name}'),
              tooltip: task.title(l10n),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              icon: StarPlate(
                size: 42,
                child: Icon(task.icon, size: 21, color: tokens.goldStrong),
              ),
              onPressed: link,
            ),
    );
  }

  Widget _own(AppThemeTokens tokens, OwnTask own) => _line(
    tokens,
    title: own.text,
    done: _plan.isDone(own.id, _date),
    onTap: () => _plan.toggle(own.id, _date),
    trailing: IconButton(
      key: ValueKey('remove-${own.id}'),
      tooltip: context.l10n.delete,
      icon: Icon(
        RafikIcons.deleteOutline,
        size: 20,
        color: tokens.textSecondary,
      ),
      onPressed: () async {
        final l10n = context.l10n;
        final yes = await confirmAction(
          context,
          message: l10n.ramadanPlanRemove,
          action: l10n.delete,
        );
        if (yes) await _plan.removeOwn(own.id);
      },
    ),
  );

  Widget _add(AppThemeTokens tokens) => InkWell(
    onTap: _writeOwn,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Icon(RafikIcons.add, size: 24, color: tokens.goldStrong),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.ramadanPlanAdd,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: tokens.goldStrong,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _writeOwn() async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _OwnTaskDialog(),
    );
    if (text != null) await _plan.addOwn(text);
  }

  Widget _line(
    AppThemeTokens tokens, {
    required String title,
    required bool done,
    required VoidCallback onTap,
    List<Widget> below = const [],
    Widget? trailing,
  }) => Row(
    children: [
      Expanded(
        child: Semantics(
          checked: done,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 13, 8, 13),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    done ? RafikIcons.checkCircle : RafikIcons.radioButtonOff,
                    size: 24,
                    color: done ? tokens.goldStrong : tokens.borderStrong,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15.5,
                            height: 1.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.textPrimary,
                          ),
                        ),
                        ...below,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      if (trailing != null) ...[trailing, const SizedBox(width: 6)],
    ],
  );
}

class _OwnTaskDialog extends StatefulWidget {
  const _OwnTaskDialog();

  @override
  State<_OwnTaskDialog> createState() => _OwnTaskDialogState();
}

class _OwnTaskDialogState extends State<_OwnTaskDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_text.text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.ramadanPlanAdd),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: RamadanPlan.maxOwnLength,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _done(),
        decoration: InputDecoration(hintText: l10n.ramadanPlanAddHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _done, child: Text(l10n.save)),
      ],
    );
  }
}
