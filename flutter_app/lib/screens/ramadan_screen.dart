import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../models/dua_card.dart';
import '../models/quran.dart';
import '../services/prayer_calculator.dart';
import '../services/ramadan.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/live_clock.dart';
import '../widgets/pilgrim_sheet.dart';
import 'quran_reader.dart';
import 'ramadan_plan_view.dart';
import 'today_tab.dart' show remainingLabel;

String fastEventLabel(AppLocalizations l10n, FastEvent event) =>
    switch (event) {
      FastEvent.suhoorEnds => l10n.suhoorEnds,
      FastEvent.iftar => l10n.iftar,
    };

/// "5:31": the columns already say morning or evening.
String _clock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  return '$hour:${time.minute.toString().padLeft(2, '0')}';
}

/// Ramadan in two views: the plan for the day, or for preparing, and the
/// month's fasting times for the chosen city with a juz for each day.
class RamadanScreen extends StatefulWidget {
  final AppController controller;

  /// Opens on the plan rather than the timetable.
  final bool plan;

  /// The time in the chosen city, for tests.
  final DateTime Function()? clock;

  const RamadanScreen({
    super.key,
    required this.controller,
    this.plan = false,
    this.clock,
  });

  @override
  State<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends State<RamadanScreen> {
  final _todayRow = GlobalKey();
  late bool _plan = widget.plan;

  AppController get _c => widget.controller;
  DateTime get _now => widget.clock?.call() ?? _c.selectedCityNow;

  @override
  void initState() {
    super.initState();
    _showToday();
  }

  void _show({required bool plan}) {
    if (plan == _plan) return;
    setState(() => _plan = plan);
    _showToday();
  }

  void _showToday() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _todayRow.currentContext;
      if (row != null) Scrollable.ensureVisible(row, alignment: 0.3);
    });
  }

  Future<void> _openJuz(int juz) async {
    final navigator = Navigator.of(context);
    final quran = await Quran.load();
    if (!mounted) return;
    final start = quran.ref(quran.juzStart(juz));
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => QuranReader(
          controller: _c,
          quran: quran,
          sura: start.sura,
          startAya: start.aya,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) {
        final month = RamadanMonth.around(
          _now,
          hijriAdjustment: _c.hijriAdjustment,
        );
        return Scaffold(
          backgroundColor: tokens.headerBg,
          appBar: AppBar(
            backgroundColor: tokens.headerBg,
            foregroundColor: tokens.onHeader,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            title: Text(
              '${context.l10n.ramadan} ${month.hijriYear}',
              style: AppThemes.heading(tokens.onHeader, 20),
            ),
          ),
          body: Column(
            children: [
              LiveClock(builder: (context) => _header(month, tokens)),
              _viewSwitch(tokens),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: tokens.canvas,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _plan
                      ? RamadanPlanView(
                          key: const ValueKey('ramadan-plan'),
                          controller: _c,
                          month: month,
                          now: _now,
                          onOpenJuz: _openJuz,
                          onOpenTimes: () => _show(plan: false),
                        )
                      : CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                              sliver: SliverToBoxAdapter(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (_c.sectionCount(DuaSection.fasting) >
                                        0) ...[
                                      _duasLink(tokens),
                                      const SizedBox(height: 10),
                                    ],
                                    _firstDay(month, tokens),
                                  ],
                                ),
                              ),
                            ),
                            // The columns are only times, so their names stay.
                            PinnedHeaderSliver(child: _columnNames(tokens)),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              sliver: SliverToBoxAdapter(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _timetable(month, tokens),
                                    ..._notes(tokens),
                                  ],
                                ),
                              ),
                            ),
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

  Widget _viewSwitch(AppThemeTokens tokens) {
    Widget choice(String label, IconData icon, {required bool plan}) {
      final chosen = plan == _plan;
      final color = chosen ? Gilt.ink : tokens.onHeader;
      return Expanded(
        child: Semantics(
          button: true,
          selected: chosen,
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                gradient: chosen ? Gilt.gradient : null,
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _show(plan: plan),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 18, color: color),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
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

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.headerSurface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          choice(context.l10n.ramadanPlanTab, RafikIcons.checklist, plan: true),
          choice(context.l10n.ramadanTimesTab, RafikIcons.dates, plan: false),
        ],
      ),
    );
  }

  List<Widget> _notes(AppThemeTokens tokens) {
    final l10n = context.l10n;
    return [
      const SizedBox(height: 4),
      Text(
        '${l10n.ramadanLastDay}\n${l10n.ramadanKhatmaHint}',
        style: TextStyle(
          fontSize: 13,
          height: 1.6,
          color: tokens.textSecondary,
        ),
      ),
      const SizedBox(height: 12),
      PilgrimCard(
        child: SwitchListTile.adaptive(
          value: _c.showImsak,
          activeThumbColor: tokens.goldStrong,
          onChanged: _c.setShowImsak,
          title: Text(
            l10n.showImsakTitle,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            l10n.showImsakHint,
            style: TextStyle(color: tokens.textSecondary),
          ),
        ),
      ),
    ];
  }

  Widget _columnNames(AppThemeTokens tokens) {
    final l10n = context.l10n;
    Widget name(String text, {int flex = 4}) => Expanded(
      flex: flex,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: tokens.textSecondary,
        ),
      ),
    );
    return Container(
      color: tokens.canvas,
      padding: const EdgeInsets.fromLTRB(17, 10, 17, 8),
      child: Row(
        children: [
          name(l10n.dayColumn, flex: 6),
          if (_c.showImsak) name(l10n.imsak),
          name(l10n.fajr),
          name(l10n.iftar),
          name(l10n.juzList, flex: 3),
        ],
      ),
    );
  }

  Widget _duasLink(AppThemeTokens tokens) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      foregroundColor: tokens.goldStrong,
      side: BorderSide(color: tokens.borderStrong),
      minimumSize: const Size(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    onPressed: () => _c.onNavigateToTab?.call('fasting'),
    icon: const Icon(RafikIcons.nightsStay, size: 19),
    label: Text(context.l10n.duaRamadanLink),
  );

  Widget _header(RamadanMonth month, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final now = _now;
    final next = FastingMoment.next(month, now, _c.prayerScheduleFor);
    final today = month.dayNumber(now);
    final muted = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: tokens.onHeaderMuted,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (next == null)
            Text(
              today < 1
                  ? l10n.ramadanInDays(1 - today)
                  : l10n.ramadanDay(today),
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: tokens.onHeader,
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.ramadanDay(next.day), style: muted),
                      Text(
                        fastEventLabel(l10n, next.event),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: tokens.onHeader,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      PrayerCalculator.formatTime12h(
                        next.time,
                        context.appLang,
                      ),
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: tokens.onHeader,
                      ),
                    ),
                    Text(remainingLabel(l10n, next.remaining), style: muted),
                  ],
                ),
              ],
            ),
          const SizedBox(height: 4),
          Text(_c.prayerWidgetCity, style: muted),
        ],
      ),
    );
  }

  /// The first day, with a step either way for the announced date.
  Widget _firstDay(RamadanMonth month, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final date = DateFormat.yMMMMEEEEd(
      context.appLang.code,
    ).format(month.firstDay);
    final adjust = _c.hijriAdjustment;
    const limit = PrayerCalculator.maxHijriAdjustment;
    return PilgrimCard(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.ramadanBegins(date),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: tokens.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.ramadanMoonHint,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // A Hijri date one day ahead means the month began a day earlier.
            Column(
              children: [
                IconButton(
                  tooltip: l10n.oneDayLater,
                  icon: const Icon(RafikIcons.add),
                  onPressed: adjust <= -limit
                      ? null
                      : () => _c.setHijriAdjustment(adjust - 1),
                ),
                IconButton(
                  tooltip: l10n.oneDayEarlier,
                  icon: const Icon(RafikIcons.remove),
                  onPressed: adjust >= limit
                      ? null
                      : () => _c.setHijriAdjustment(adjust + 1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _timetable(RamadanMonth month, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final today = month.dayNumber(_now);
    final weekday = DateFormat.E(context.appLang.code);
    final monthDay = DateFormat.MMMd(context.appLang.code);
    final imsak = _c.showImsak;

    Widget cell(Widget child) => Expanded(flex: 4, child: Center(child: child));
    final rows = <Widget>[];
    for (var day = 1; day <= RamadanMonth.days; day++) {
      final date = month.date(day);
      final times = _c.prayerScheduleFor(date);
      final isToday = day == today;
      final time = TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: tokens.textPrimary,
      );
      rows.add(
        Container(
          key: isToday ? _todayRow : ValueKey('ramadan-$day'),
          decoration: BoxDecoration(
            color: isToday ? tokens.primarySurface : null,
            border: day == 1
                ? null
                : Border(top: BorderSide(color: tokens.border)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 26,
                        child: Text(
                          '$day',
                          style: time.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isToday
                                ? tokens.goldStrong
                                : tokens.goldStrong,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${weekday.format(date)}\n${monthDay.format(date)}',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (imsak)
                cell(
                  Text(
                    _clock(
                      times.fajr.subtract(
                        const Duration(minutes: RamadanMonth.imsakMinutes),
                      ),
                    ),
                    style: time.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
              cell(Text(_clock(times.fajr), style: time)),
              cell(Text(_clock(times.maghrib), style: time)),
              Expanded(
                flex: 3,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    padding: EdgeInsets.zero,
                    foregroundColor: tokens.goldStrong,
                  ),
                  onPressed: () => _openJuz(day),
                  child: Text(
                    '$day',
                    semanticsLabel: l10n.juzN(day),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return PilgrimCard(child: Column(children: rows));
  }
}

/// Ramadan on Today: the days left, then the two times that matter that day.
/// Empty outside the month and the 30 days before it.
class RamadanTodayCard extends StatelessWidget {
  final AppController controller;

  const RamadanTodayCard({super.key, required this.controller});

  static bool isDue(AppController c) {
    final now = c.selectedCityNow;
    final day = c.ramadan.dayNumber(now);
    if (day < 1) return 1 - day <= RamadanMonth.noticeDays;
    // After the 30th iftar the month is over.
    return FastingMoment.next(c.ramadan, now, c.prayerScheduleFor) != null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final month = controller.ramadan;
    final now = controller.selectedCityNow;
    final next = FastingMoment.next(month, now, controller.prayerScheduleFor);
    final caption = TextStyle(
      fontSize: 13,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: tokens.textSecondary,
    );

    Widget body;
    if (next == null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.ramadanInDays(1 - month.dayNumber(now)),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: tokens.textPrimary,
            ),
          ),
          Text(
            l10n.ramadanPrepare,
            style: caption.copyWith(color: tokens.goldStrong),
          ),
        ],
      );
    } else {
      final times = controller.prayerScheduleFor(month.date(next.day));
      Widget side(FastEvent event, DateTime time) {
        final leads = event == next.event;
        return Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fastEventLabel(l10n, event), style: caption),
              Text(
                PrayerCalculator.formatTime12h(time, context.appLang),
                style: TextStyle(
                  fontSize: leads ? 22 : 17,
                  height: 1.4,
                  fontWeight: leads ? FontWeight.w800 : FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: leads ? tokens.textPrimary : tokens.textSecondary,
                ),
              ),
              if (leads)
                Text(
                  remainingLabel(l10n, next.remaining),
                  style: caption.copyWith(color: tokens.goldStrong),
                ),
            ],
          ),
        );
      }

      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.ramadanDay(next.day),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: tokens.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              side(FastEvent.suhoorEnds, times.fajr),
              const SizedBox(width: 12),
              side(FastEvent.iftar, times.maghrib),
            ],
          ),
        ],
      );
    }

    return Material(
      color: tokens.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tokens.gold.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RamadanScreen(controller: controller, plan: true),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
          child: Row(
            children: [
              Expanded(child: body),
              Icon(RafikIcons.chevronRight, color: tokens.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
