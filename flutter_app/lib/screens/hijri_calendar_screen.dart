import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../models/hijri_month.dart';
import '../models/islamic_days.dart';
import '../services/android_widget_reminder_service.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/moon_phase.dart';
import '../widgets/pilgrim_sheet.dart';

/// The Hijri month with its occasions and recommended fasts, and the reminders
/// for them.
class HijriCalendarScreen extends StatefulWidget {
  final AppController controller;

  const HijriCalendarScreen({super.key, required this.controller});

  @override
  State<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends State<HijriCalendarScreen> {
  AppController get _c => widget.controller;

  /// Null shows today and its month, also after a correction.
  DateTime? _chosen;

  DateTime get _today {
    final now = _c.selectedCityNow;
    return DateTime(now.year, now.month, now.day);
  }

  HijriDate _hijri(DateTime date) =>
      PrayerCalculator.gregorianToHijri(date, adjustment: _c.hijriAdjustment);

  void _choose(DateTime date) =>
      setState(() => _chosen = date == _today ? null : date);

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: Listenable.merge([_c, _c.fastingReminders]),
      builder: (context, _) {
        final day = _chosen ?? _today;
        final month = HijriMonth.of(day, adjustment: _c.hijriAdjustment);
        return Scaffold(
          backgroundColor: tokens.headerBg,
          appBar: AppBar(
            backgroundColor: tokens.headerBg,
            foregroundColor: tokens.onHeader,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            title: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                l10n.hijriCalendar,
                style: const TextStyle(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            actions: [
              if (_chosen != null)
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: tokens.onHeader,
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: () => setState(() => _chosen = null),
                  child: Text(l10n.calendarToday),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: Column(
            children: [
              _header(tokens, day),
              Expanded(
                child: Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: tokens.canvas,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      _monthBar(tokens, month, day),
                      _grid(tokens, month, day),
                      _legend(tokens),
                      const SizedBox(height: 14),
                      ..._about(tokens, day),
                      ..._comingUp(tokens),
                      const SizedBox(height: 14),
                      _reminders(tokens),
                      _correction(tokens),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  TextStyle _heading(AppThemeTokens tokens) => TextStyle(
    fontSize: 17,
    height: 1.4,
    fontWeight: FontWeight.w800,
    color: tokens.textPrimary,
  );

  TextStyle _strong(AppThemeTokens tokens) => TextStyle(
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w800,
    color: tokens.textPrimary,
  );

  TextStyle _caption(AppThemeTokens tokens) => TextStyle(
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: tokens.textSecondary,
  );

  Widget _header(AppThemeTokens tokens, DateTime day) {
    final hijri = _hijri(day);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 18),
      child: Row(
        children: [
          MoonPhase(day: hijri.day),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // One line, so choosing a day never moves the calendar.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    hijri.format(context.appLang),
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 25,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: tokens.onHeader,
                    ),
                  ),
                ),
                Text(
                  DateFormat.yMMMMEEEEd(context.appLang.code).format(day),
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: tokens.onHeaderMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthBar(AppThemeTokens tokens, HijriMonth month, DateTime day) {
    final l10n = context.l10n;
    final code = context.appLang.code;
    final first = month.firstDay;
    final last = month.date(month.length);
    final start = first.year == last.year
        ? DateFormat.MMMM(code).format(first)
        : DateFormat.yMMMM(code).format(first);
    final end = DateFormat.yMMMM(code).format(last);

    /// The same day of the other month, or its last one.
    void go(HijriMonth to) {
      final h = _hijri(day).day;
      _choose(to.date(h > to.length ? to.length : h));
    }

    return Row(
      children: [
        IconButton(
          tooltip: l10n.calendarPreviousMonth,
          icon: const Icon(RafikIcons.chevronLeft),
          onPressed: () => go(month.previous),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                HijriDate(
                  year: month.year,
                  month: month.month,
                  day: 1,
                ).monthName(context.appLang),
                textAlign: TextAlign.center,
                style: _heading(tokens),
              ),
              Text(
                first.month == last.month ? end : '$start – $end',
                textAlign: TextAlign.center,
                style: _caption(tokens),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.calendarNextMonth,
          icon: const Icon(RafikIcons.chevronRight),
          onPressed: () => go(month.next),
        ),
      ],
    );
  }

  Widget _grid(AppThemeTokens tokens, HijriMonth month, DateTime chosen) {
    final code = context.appLang.code;
    final start = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final lead = (month.firstDay.weekday - start) % 7;
    final cells = lead + month.length;
    Widget weekday(int column) {
      // 4 January 2026 was a Sunday.
      final date = DateTime(2026, 1, 4 + start + column);
      return Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            weekdayInitial(date, context.appLang),
            semanticsLabel: DateFormat.EEEE(code).format(date),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: tokens.textSecondary,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        const SizedBox(height: 6),
        Row(children: [for (var i = 0; i < 7; i++) weekday(i)]),
        const SizedBox(height: 4),
        for (var row = 0; row * 7 < cells; row++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: switch (row * 7 + i - lead + 1) {
                    final d when d >= 1 && d <= month.length => _cell(
                      tokens,
                      month,
                      d,
                      chosen,
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
            ],
          ),
      ],
    );
  }

  Widget _cell(
    AppThemeTokens tokens,
    HijriMonth month,
    int d,
    DateTime chosen,
  ) {
    final l10n = context.l10n;
    final date = month.date(d);
    final hijri = HijriDate(year: month.year, month: month.month, day: d);
    final fast = FastKind.on(date, adjustment: _c.hijriAdjustment);
    final occasions = Occasion.on(hijri);
    final selected = date == chosen;
    final today = date == _today;
    Widget dot(Color color) => Container(
      width: 5,
      height: 5,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: [
        hijri.format(context.appLang),
        DateFormat.MMMMd(context.appLang.code).format(date),
        if (today) l10n.calendarToday,
        for (final o in occasions) o.title(l10n),
        if (fast != null) l10n.calendarFast,
      ].join(', '),
      excludeSemantics: true,
      onTap: () => _choose(date),
      child: InkWell(
        key: ValueKey('hijri-$d'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => _choose(date),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: selected ? tokens.primarySurface : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: today ? tokens.goldStrong : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$d',
                style: TextStyle(
                  fontSize: 16.5,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? tokens.onPrimarySurface
                      : tokens.textPrimary,
                ),
              ),
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.25,
                  color: selected
                      ? tokens.onPrimarySurface
                      : tokens.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (fast != null) dot(tokens.goldStrong),
                    if (occasions.isNotEmpty) dot(tokens.gold),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend(AppThemeTokens tokens) {
    final l10n = context.l10n;
    Widget entry(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(label, style: _caption(tokens)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 18,
        children: [
          entry(tokens.goldStrong, l10n.calendarFast),
          entry(tokens.gold, l10n.calendarOccasion),
        ],
      ),
    );
  }

  /// What the chosen day is. Nothing for an ordinary one.
  List<Widget> _about(AppThemeTokens tokens, DateTime day) {
    final l10n = context.l10n;
    final fast = FastKind.on(day, adjustment: _c.hijriAdjustment);
    final entries = [
      for (final o in Occasion.on(_hijri(day)))
        (o.title(l10n), o.note(l10n), o.sources(l10n)),
      // The others are occasions too, and are listed above.
      if (fast == FastKind.white)
        (l10n.fastWhite, l10n.fastWhiteNote, [l10n.sourceTirmidhi(761)]),
      if (fast == FastKind.weekly)
        (
          DateFormat.EEEE(context.appLang.code).format(day),
          l10n.fastWeeklyNote,
          [l10n.sourceTirmidhi(745)],
        ),
    ];
    return [
      for (final (title, note, sources) in entries)
        PilgrimCard(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: _strong(tokens)),
                const SizedBox(height: 2),
                Text(
                  note,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    color: tokens.textPrimary,
                  ),
                ),
                for (final source in sources)
                  Text(
                    source,
                    style: _caption(tokens).copyWith(color: tokens.goldStrong),
                  ),
              ],
            ),
          ),
        ),
    ];
  }

  List<Widget> _comingUp(AppThemeTokens tokens) {
    final l10n = context.l10n;
    final today = _today;
    final list = Occasion.comingUp(today, adjustment: _c.hijriAdjustment);
    return [
      const SizedBox(height: 8),
      Text(l10n.calendarComingUp, style: _heading(tokens)),
      const SizedBox(height: 8),
      PilgrimCard(
        child: Column(
          children: [
            for (final (i, item) in list.indexed) ...[
              if (i > 0) Divider(height: 1, color: tokens.border),
              InkWell(
                onTap: () => _choose(item.date),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.occasion.title(l10n),
                              style: _strong(tokens),
                            ),
                            Text(
                              DateFormat.MMMMEEEEd(
                                context.appLang.code,
                              ).format(item.date),
                              style: _caption(tokens),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        inDaysLabel(l10n, daysBetween(today, item.date)),
                        style: _caption(tokens).copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.goldStrong,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  Widget _reminders(AppThemeTokens tokens) {
    final l10n = context.l10n;
    final r = _c.fastingReminders;
    final adjust = _c.hijriAdjustment;
    Widget toggle(
      String title,
      String note,
      bool value,
      ValueChanged<bool> onChanged,
    ) => SwitchListTile.adaptive(
      value: value,
      activeThumbColor: tokens.goldStrong,
      onChanged: onChanged,
      title: Text(title, style: _strong(tokens)),
      subtitle: Text(note, style: _caption(tokens)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.fastReminders, style: _heading(tokens)),
        Text(
          AndroidWidgetReminderService.isSupported
              ? l10n.fastRemindersHint
              : '${l10n.fastRemindersHint} ${l10n.fastRemindersPhone}',
          style: _caption(tokens),
        ),
        const SizedBox(height: 8),
        PilgrimCard(
          child: Column(
            children: [
              toggle(
                l10n.fastWeekly,
                l10n.fastWeeklyNote,
                r.weekly,
                (v) => r.update(weekly: v, hijriAdjustment: adjust),
              ),
              Divider(height: 1, color: tokens.border),
              toggle(
                l10n.fastWhite,
                l10n.fastWhiteNote,
                r.white,
                (v) => r.update(white: v, hijriAdjustment: adjust),
              ),
              Divider(height: 1, color: tokens.border),
              toggle(
                l10n.fastSpecial,
                l10n.fastSpecialNote,
                r.special,
                (v) => r.update(special: v, hijriAdjustment: adjust),
              ),
              if (r.anyOn) ...[
                Divider(height: 1, color: tokens.border),
                ListTile(
                  title: Text(l10n.fastReminderTime, style: _strong(tokens)),
                  trailing: Text(
                    PrayerCalculator.formatTime12h(
                      DateTime(2026, 1, 1, r.hour, r.minute),
                      context.appLang,
                    ),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: tokens.goldStrong,
                    ),
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: r.hour, minute: r.minute),
                    );
                    if (picked == null) return;
                    await r.update(
                      hour: picked.hour,
                      minute: picked.minute,
                      hijriAdjustment: _c.hijriAdjustment,
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _correction(AppThemeTokens tokens) {
    final l10n = context.l10n;
    final adjust = _c.hijriAdjustment;
    const limit = PrayerCalculator.maxHijriAdjustment;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: PilgrimCard(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.calendarCorrection, style: _strong(tokens)),
                    Text(
                      '${l10n.calendarToday}: '
                      '${_c.hijriToday.format(context.appLang)}',
                      style: _caption(
                        tokens,
                      ).copyWith(color: tokens.goldStrong),
                    ),
                    Text(l10n.ramadanMoonHint, style: _caption(tokens)),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    tooltip: l10n.calendarDayForward,
                    icon: const Icon(RafikIcons.add),
                    onPressed: adjust >= limit
                        ? null
                        : () => _c.setHijriAdjustment(adjust + 1),
                  ),
                  IconButton(
                    tooltip: l10n.calendarDayBack,
                    icon: const Icon(RafikIcons.remove),
                    onPressed: adjust <= -limit
                        ? null
                        : () => _c.setHijriAdjustment(adjust - 1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's Hijri date and what comes next, on Today.
class HijriTodayCard extends StatelessWidget {
  final AppController controller;

  /// The Ramadan card already counts the days to it.
  final bool skipRamadan;

  const HijriTodayCard({
    super.key,
    required this.controller,
    this.skipRamadan = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final today = controller.selectedCityNow;
    final hijri = controller.hijriToday;
    final next = Occasion.comingUp(
      today,
      adjustment: controller.hijriAdjustment,
    ).firstWhere((o) => !skipRamadan || o.occasion != Occasion.ramadan);
    return Material(
      color: tokens.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tokens.border),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => HijriCalendarScreen(controller: controller),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.headerBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: MoonPhase(day: hijri.day, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.hijriCalendar,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    Text(
                      '${next.occasion.title(l10n)}: '
                      '${inDaysLabel(l10n, daysBetween(today, next.date))}',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                context.appLang.isRtl
                    ? RafikIcons.chevronLeft
                    : RafikIcons.chevronRight,
                color: tokens.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
