import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../screens/prayer_tracker_screen.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../state/prayer_log.dart';
import '../theme/app_themes.dart';

String prayerMarkLabel(AppLocalizations l10n, PrayerMark mark) =>
    switch (mark) {
      PrayerMark.none => l10n.trackerNotMarked,
      PrayerMark.prayed => l10n.trackerPrayed,
      PrayerMark.missed => l10n.trackerMissed,
      PrayerMark.notRequired => l10n.trackerNotRequired,
    };

/// One prayer's mark: filled when prayed, a sandstone ring when missed, a quiet
/// dash when not required. Never red.
class PrayerMarkSign extends StatelessWidget {
  final PrayerMark mark;
  final double size;

  /// A prayer whose time has not come is drawn fainter.
  final bool open;

  const PrayerMarkSign({
    super.key,
    required this.mark,
    this.size = 34,
    this.open = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<AppThemeTokens>()!;
    final (fill, ring, icon, ink) = switch (mark) {
      PrayerMark.prayed => (
          tokens.emerald,
          tokens.emerald,
          Icons.check_rounded,
          theme.colorScheme.onPrimary,
        ),
      PrayerMark.missed => (
          null,
          tokens.goldStrong,
          Icons.replay_rounded,
          tokens.goldStrong,
        ),
      PrayerMark.notRequired => (
          tokens.surfaceElevated,
          tokens.surfaceElevated,
          Icons.remove_rounded,
          tokens.textSecondary,
        ),
      PrayerMark.none => (
          null,
          open ? tokens.textSecondary : tokens.border,
          null,
          tokens.textSecondary,
        ),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(color: ring, width: size < 20 ? 1.2 : 1.8),
      ),
      // Too small for a sign in the week; the colours carry it there.
      child: icon == null || size < 20
          ? null
          : Icon(icon, size: size * 0.6, color: ink),
    );
  }
}

/// The day's five prayers on Today, each marked with one touch.
class TodayPrayersCard extends StatelessWidget {
  final AppController controller;

  const TodayPrayersCard({super.key, required this.controller});

  void _open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PrayerTrackerScreen(controller: controller),
      ));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller.prayerLog,
        builder: (context, _) => _card(context),
      );

  Widget _card(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final log = controller.prayerLog;
    final day = controller.prayerDay;
    final now = controller.selectedCityNow;
    final prayers = controller.prayerScheduleFor(day).fivePrayers;
    final caption = TextStyle(
      fontSize: 13,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: tokens.textSecondary,
    );
    // After midnight the day shown is still yesterday's, so name it.
    final String? note = day.day != now.day
        ? DateFormat.MMMMEEEEd(context.appLang.code).format(day)
        : log.marks(day).every((m) => m == PrayerMark.none)
            ? l10n.trackerHint
            : null;

    return Material(
      color: tokens.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => _open(context),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.trackerTitle,
                          style: TextStyle(
                            fontSize: 17,
                            height: 1.35,
                            fontWeight: FontWeight.w800,
                            color: tokens.textPrimary,
                          ),
                        ),
                        if (note != null) Text(note, style: caption),
                      ],
                    ),
                  ),
                  Icon(
                    context.appLang.isRtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    color: tokens.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, (name, _)) in prayers.indexed)
                  Expanded(child: _prayer(context, day, i, name, caption)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _prayer(
    BuildContext context,
    DateTime day,
    int i,
    PrayerName name,
    TextStyle caption,
  ) {
    final l10n = context.l10n;
    final log = controller.prayerLog;
    final mark = log.mark(day, i);
    final open = controller.canMarkPrayer(day, i);
    final label = name.label(l10n);
    final VoidCallback? onTap = switch (mark) {
      PrayerMark.none => open
          ? () => log.setMark(day, i, PrayerMark.prayed)
          : null,
      PrayerMark.prayed => () => log.setMark(day, i, PrayerMark.none),
      // These change the count to make up; the full screen shows both.
      _ => () => _open(context),
    };
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '$label, '
          '${open || mark != PrayerMark.none ? prayerMarkLabel(l10n, mark) : l10n.trackerNotYet}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        key: ValueKey('today-prayer-$i'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              PrayerMarkSign(mark: mark, open: open),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, maxLines: 1, style: caption),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
