import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../services/ramadan.dart';
import '../state/app_controller.dart';
import '../state/quran_progress.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'pilgrim_sheet.dart';

/// Chooses the length of a khatma, or shows the one under way.
class KhatmaSheet extends StatefulWidget {
  final AppController controller;
  final Quran quran;

  const KhatmaSheet({super.key, required this.controller, required this.quran});

  @override
  State<KhatmaSheet> createState() => _KhatmaSheetState();
}

class _KhatmaSheetState extends State<KhatmaSheet> {
  int _days = 30;

  QuranProgress get _progress => widget.controller.quranProgress;

  /// Days from today to the 29th of Ramadan, the last that is certain, or null
  /// outside the month and when too few are left.
  int? get _ramadanDays {
    final month = widget.controller.ramadan;
    final today = month.dayNumber(widget.controller.selectedCityNow);
    final left = RamadanMonth.days - today;
    return today >= 1 && left >= Khatma.minDays ? left : null;
  }

  @override
  void initState() {
    super.initState();
    _days = _ramadanDays ?? 30;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _progress,
      builder: (context, _) {
        final tokens = Theme.of(context).extension<AppThemeTokens>()!;
        final khatma = _progress.khatma;
        return PilgrimSheet(
          title: context.l10n.khatmaTitle,
          icon: RafikIcons.autoStories,
          children: khatma == null ? _plan(tokens) : _underWay(khatma, tokens),
        );
      },
    );
  }

  List<Widget> _plan(AppThemeTokens tokens) {
    final l10n = context.l10n;
    final ramadan = _ramadanDays;
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day + _days - 1);
    final date = DateFormat.MMMMd(context.appLang.code).format(end);

    Widget step(IconData icon, String label, int days) => IconButton.outlined(
          tooltip: label,
          iconSize: 26,
          style: IconButton.styleFrom(
            minimumSize: const Size.square(52),
            side: BorderSide(color: tokens.borderStrong),
          ),
          icon: Icon(icon),
          onPressed: days < Khatma.minDays || days > Khatma.maxDays
              ? null
              : () => setState(() => _days = days),
        );
    Widget chip(String label, int days) => ChoiceChip(
          label: Text(label),
          selected: _days == days,
          selectedColor: tokens.primarySurface,
          onSelected: (_) => setState(() => _days = days),
        );

    return [
      const SizedBox(height: 8),
      Row(
        children: [
          step(RafikIcons.remove, l10n.oneDayLess, _days - 1),
          Expanded(
            child: Text(
              l10n.khatmaDays(_days),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: tokens.textPrimary,
              ),
            ),
          ),
          step(RafikIcons.add, l10n.oneDayMore, _days + 1),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        l10n.khatmaPagesADay(
          date,
          math.max(1, (Quran.pageTotal / _days).round()),
        ),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 14.5, color: tokens.textSecondary),
      ),
      const SizedBox(height: 18),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          if (ramadan != null) chip(l10n.khatmaWithRamadan, ramadan),
          for (final days in const [3, 7, 10, 15, 20, 30, 60, 120, 240])
            if (days != ramadan) chip(l10n.khatmaDays(days), days),
        ],
      ),
      const SizedBox(height: 22),
      FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () {
          _progress.startKhatma(_days);
          Navigator.of(context).pop();
        },
        child: Text(l10n.khatmaStart),
      ),
      if (_progress.bookmark != null) ...[
        const SizedBox(height: 10),
        Text(
          l10n.khatmaStartsOver,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: tokens.textSecondary),
        ),
      ],
    ];
  }

  List<Widget> _underWay(Khatma khatma, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final quran = widget.quran;
    final read = _progress.readCount;
    final day = khatma.dayNumber(DateTime.now()).clamp(1, khatma.days);
    final target = khatma.targetCount(quran, day);
    return [
      const SizedBox(height: 4),
      Text(
        l10n.khatmaDayOf(day, khatma.days),
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: tokens.textPrimary,
        ),
      ),
      const SizedBox(height: 10),
      ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
          value: quran.juzProgress(read) / 30,
          minHeight: 8,
          backgroundColor: tokens.surfaceElevated,
          color: tokens.gold,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        [
          l10n.khatmaProgress((100 * quran.juzProgress(read) / 30).floor()),
          read >= target
              ? l10n.khatmaTodayDone
              : l10n.khatmaToday(quran.place(
                  quran.ref(math.max(0, target - 1)),
                  context.appLang,
                )),
        ].join('\n'),
        style: TextStyle(
          fontSize: 14.5,
          height: 1.6,
          color: tokens.textSecondary,
        ),
      ),
      const SizedBox(height: 16),
      _khatmaReminderRow(tokens),
      const SizedBox(height: 16),
      TextButton(
        style: TextButton.styleFrom(foregroundColor: tokens.danger),
        onPressed: () async {
          final stop = await confirmAction(
            context,
            message: l10n.khatmaStopQuestion,
            action: l10n.khatmaStop,
          );
          if (stop) await _progress.stopKhatma();
        },
        child: Text(l10n.khatmaStop),
      ),
    ];
  }

  Widget _khatmaReminderRow(AppThemeTokens tokens) {
    final c = widget.controller;
    final l10n = context.l10n;
    final lang = context.appLang;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final h = c.khatmaReminderHour;
        final m = c.khatmaReminderMinute;
        final isPm = h >= 12;
        var h12 = h % 12;
        if (h12 == 0) h12 = 12;
        final timeLabel =
            '$h12:${m.toString().padLeft(2, '0')} ${lang == AppLang.ar ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM')}';
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: tokens.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tokens.border),
          ),
          child: Row(
            children: [
              Icon(
                RafikIcons.notificationsActive,
                size: 16,
                color: c.khatmaReminderEnabled
                    ? tokens.goldStrong
                    : tokens.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.khatmaDailyReminder,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              if (c.khatmaReminderEnabled) ...[
                const SizedBox(width: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: c.khatmaReminderHour,
                        minute: c.khatmaReminderMinute,
                      ),
                    );
                    if (picked != null) {
                      await c.setKhatmaReminder(
                        hour: picked.hour,
                        minute: picked.minute,
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Text(
                      timeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: tokens.goldStrong,
                      ),
                    ),
                  ),
                ),
              ],
              Transform.scale(
                scale: 0.85,
                child: Switch.adaptive(
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  value: c.khatmaReminderEnabled,
                  activeThumbColor: tokens.goldStrong,
                  onChanged: (v) => c.setKhatmaReminder(enabled: v),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
