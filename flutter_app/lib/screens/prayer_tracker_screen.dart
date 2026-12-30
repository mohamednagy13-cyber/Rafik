import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../models/islamic_days.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../state/prayer_log.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/live_clock.dart';
import '../widgets/pilgrim_sheet.dart';

/// The five prayers of any day, and the prayers left to make up. A private
/// record: no streaks, scores or reproach (PRODUCT.md, Voice).
class PrayerTrackerScreen extends StatefulWidget {
  final AppController controller;

  /// The day to open at; null is the current one.
  final DateTime? day;

  const PrayerTrackerScreen({super.key, required this.controller, this.day});

  @override
  State<PrayerTrackerScreen> createState() => _PrayerTrackerScreenState();
}

class _PrayerTrackerScreenState extends State<PrayerTrackerScreen> {
  AppController get _c => widget.controller;
  PrayerLog get _log => _c.prayerLog;

  /// The chosen day; null follows the current one.
  late DateTime? _chosen = widget.day;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Scaffold(
      backgroundColor: tokens.headerBg,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(
          context.l10n.trackerTitle,
          style: AppThemes.heading(tokens.onHeader, 20),
        ),
      ),
      body: LiveClock(
        builder: (context) => ListenableBuilder(
          listenable: Listenable.merge([_c, _log]),
          builder: (context, _) {
            final today = _c.prayerDay;
            final day = _chosen ?? today;
            return Column(
              children: [
                _week(tokens, day, today),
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
                        16, 18, 16, 24 + MediaQuery.paddingOf(context).bottom),
                      children: [
                        ..._day(tokens, day),
                        const SizedBox(height: 22),
                        ..._makeUp(tokens),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  TextStyle _heading(AppThemeTokens tokens) => TextStyle(
        fontSize: 17,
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

  // The week

  Widget _week(AppThemeTokens tokens, DateTime day, DateTime today) {
    final l10n = context.l10n;
    // 0 is Sunday here and 7 in DateTime.
    final start = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final back = (day.weekday - start) % 7;
    DateTime at(int offset) =>
        DateTime(day.year, day.month, day.day - back + offset);
    final following = at(7);
    void choose(DateTime d) => setState(
          () => _chosen = d.isBefore(today) ? d : null,
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 0, 2, 14),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.trackerPreviousWeek,
            color: tokens.onHeader,
            icon: const Icon(RafikIcons.chevronLeft),
            onPressed: () =>
                choose(DateTime(day.year, day.month, day.day - 7)),
          ),
          for (var i = 0; i < 7; i++)
            Expanded(child: _weekDay(tokens, at(i), day, today, choose)),
          IconButton(
            tooltip: l10n.trackerNextWeek,
            color: tokens.onHeader,
            disabledColor: tokens.onHeaderMuted.withValues(alpha: 0.35),
            icon: const Icon(RafikIcons.chevronRight),
            onPressed: following.isAfter(today)
                ? null
                : () => choose(DateTime(day.year, day.month, day.day + 7)),
          ),
        ],
      ),
    );
  }

  Widget _weekDay(
    AppThemeTokens tokens,
    DateTime date,
    DateTime chosen,
    DateTime today,
    ValueChanged<DateTime> choose,
  ) {
    final code = context.appLang.code;
    final future = date.isAfter(today);
    final selected = date == chosen;
    final ink = future
        ? tokens.onHeaderMuted.withValues(alpha: 0.5)
        : tokens.onHeader;
    Color dot(PrayerMark mark) => switch (mark) {
          PrayerMark.prayed => tokens.onHeader,
          PrayerMark.missed => tokens.gold,
          _ => tokens.onHeader.withValues(alpha: 0.2),
        };
    return Semantics(
      button: !future,
      selected: selected,
      label: DateFormat.yMMMMEEEEd(code).format(date),
      excludeSemantics: true,
      onTap: future ? null : () => choose(date),
      child: InkWell(
        key: ValueKey('week-${date.month}-${date.day}'),
        borderRadius: BorderRadius.circular(14),
        onTap: future ? null : () => choose(date),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? tokens.headerSurface : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  weekdayInitial(date, context.appLang),
                  style: TextStyle(fontSize: 12, color: tokens.onHeaderMuted),
                ),
              ),
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 15.5,
                  height: 1.5,
                  fontWeight:
                      date == today ? FontWeight.w900 : FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(height: 2),
              for (final mark in _log.marks(date))
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: future ? Colors.transparent : dot(mark),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // One day

  List<Widget> _day(AppThemeTokens tokens, DateTime day) {
    final l10n = context.l10n;
    final code = context.appLang.code;
    final prayers = _c.prayerScheduleFor(day).fivePrayers;
    return [
      Text(
        DateFormat.yMMMMEEEEd(code).format(day),
        style: _heading(tokens),
      ),
      Text(
        PrayerCalculator.gregorianToHijri(day, adjustment: _c.hijriAdjustment)
            .format(context.appLang),
        style: _caption(tokens),
      ),
      const SizedBox(height: 10),
      PilgrimCard(
        child: Column(
          children: [
            for (final (i, (name, time)) in prayers.indexed) ...[
              if (i > 0) Divider(height: 1, color: tokens.border),
              _prayer(tokens, day, i, name, time),
            ],
          ],
        ),
      ),
      PilgrimCard(
        child: SwitchListTile.adaptive(
          value: _log.isDayOff(day),
          activeThumbColor: tokens.goldStrong,
          onChanged: (v) => _log.setDayOff(day, v),
          title: Text(
            l10n.trackerDayOff,
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
          ),
          subtitle: Text(l10n.trackerDayOffHint, style: _caption(tokens)),
        ),
      ),
      Text(l10n.trackerPrivate, style: _caption(tokens)),
    ];
  }

  Widget _prayer(
    AppThemeTokens tokens,
    DateTime day,
    int i,
    PrayerName name,
    DateTime time,
  ) {
    final l10n = context.l10n;
    final mark = _log.mark(day, i);
    final open = _c.canMarkPrayer(day, i);

    Widget choice(PrayerMark to, String label, Color color) {
      final chosen = mark == to;
      return Semantics(
        selected: chosen,
        child: OutlinedButton(
          key: ValueKey('${to.name}-$i'),
          onPressed: () {
            HapticFeedback.selectionClick();
            _log.setMark(day, i, chosen ? PrayerMark.none : to);
          },
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            foregroundColor: chosen ? color : tokens.textSecondary,
            backgroundColor: chosen ? color.withValues(alpha: 0.12) : null,
            side: BorderSide(color: chosen ? color : tokens.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontFamily: 'NotoSansArabic',
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(label),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 10, 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.label(l10n),
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.35,
                      fontWeight: FontWeight.w800,
                      color: tokens.textPrimary,
                    ),
                  ),
                  Text(
                    PrayerCalculator.formatTime12h(time, context.appLang),
                    style: _caption(tokens).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            if (mark == PrayerMark.none && !open)
              Text(l10n.trackerNotYet, style: _caption(tokens))
            else if (mark == PrayerMark.notRequired)
              Text(l10n.trackerNotRequired, style: _caption(tokens))
            else ...[
              choice(PrayerMark.missed, l10n.trackerMissed, tokens.goldStrong),
              const SizedBox(width: 8),
              choice(PrayerMark.prayed, l10n.trackerPrayed, tokens.goldStrong),
            ],
          ],
        ),
      ),
    );
  }

  // Prayers to make up

  List<Widget> _makeUp(AppThemeTokens tokens) {
    final l10n = context.l10n;
    const names = [
      PrayerName.fajr,
      PrayerName.dhuhr,
      PrayerName.asr,
      PrayerName.maghrib,
      PrayerName.isha,
    ];
    final none = _log.totalToMakeUp == 0;
    final rows = [
      for (var i = 0; i < PrayerLog.prayers; i++)
        if (_log.toMakeUp(i) > 0) _owed(tokens, i, names[i]),
    ];
    return [
      Text(l10n.qadaTitle, style: _heading(tokens)),
      const SizedBox(height: 8),
      if (none)
        Text(l10n.qadaEmpty, style: _caption(tokens))
      else
        PilgrimCard(
          child: Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) Divider(height: 1, color: tokens.border),
                row,
              ],
            ],
          ),
        ),
      const SizedBox(height: 4),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            foregroundColor: tokens.goldStrong,
          ),
          icon: const Icon(RafikIcons.add),
          label: Text(l10n.qadaAddPeriod),
          onPressed: () async {
            final days = await _askNumber(
              title: l10n.qadaAddPeriod,
              hint: l10n.qadaAddPeriodHint,
            );
            if (days != null) await _log.addDaysToMakeUp(days);
          },
        ),
      ),
      Text(l10n.qadaAdvice, style: _caption(tokens)),
    ];
  }

  Widget _owed(AppThemeTokens tokens, int i, PrayerName name) {
    final l10n = context.l10n;
    final count = _log.toMakeUp(i);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 10, 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name.label(l10n),
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: tokens.textPrimary,
              ),
            ),
          ),
          Tooltip(
            message: l10n.qadaCorrect,
            child: TextButton(
              key: ValueKey('owed-$i'),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                foregroundColor: tokens.textPrimary,
              ),
              onPressed: () async {
                final value = await _askNumber(
                  title: '${l10n.qadaCorrect}: ${name.label(l10n)}',
                  initial: count,
                );
                if (value != null) await _log.setToMakeUp(i, value);
              },
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                  decoration: TextDecoration.underline,
                  decorationStyle: TextDecorationStyle.dotted,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          FilledButton.tonal(
            key: ValueKey('made-up-$i'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              backgroundColor: tokens.primarySurface,
              foregroundColor: tokens.onPrimarySurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontFamily: 'NotoSansArabic',
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              _log.madeUpOne(i);
            },
            child: Text(l10n.qadaMadeUp),
          ),
        ],
      ),
    );
  }

  Future<int?> _askNumber({
    required String title,
    String? hint,
    int? initial,
  }) =>
      showDialog<int>(
        context: context,
        builder: (_) =>
            _NumberDialog(title: title, hint: hint, initial: initial),
      );
}

class _NumberDialog extends StatefulWidget {
  final String title;
  final String? hint;
  final int? initial;

  const _NumberDialog({required this.title, this.hint, this.initial});

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final _text = TextEditingController(text: widget.initial?.toString());

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(context, int.tryParse(_text.text));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.hint case final hint?) ...[
            Text(hint, style: const TextStyle(fontSize: 14, height: 1.5)),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _text,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [_WesternDigits(), LengthLimitingTextInputFormatter(5)],
            onSubmitted: (_) => _done(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _done, child: Text(l10n.save)),
      ],
    );
  }
}

/// Digits only. Arabic and Urdu keyboards type their own, which int.parse does
/// not read.
class _WesternDigits extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = StringBuffer();
    for (final rune in newValue.text.runes) {
      final value = switch (rune) {
        >= 0x30 && <= 0x39 => rune - 0x30,
        >= 0x660 && <= 0x669 => rune - 0x660,
        >= 0x6F0 && <= 0x6F9 => rune - 0x6F0,
        _ => null,
      };
      if (value != null) digits.write(value);
    }
    final text = digits.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
