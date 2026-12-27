import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/lap_detector.dart';
import '../services/lap_tracker.dart';
import '../services/live_location.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import 'pilgrim_sheet.dart';

/// The switch for GPS lap counting, and one line on what GPS is doing.
class GpsLapBar extends StatelessWidget {
  final AppController controller;

  const GpsLapBar({super.key, required this.controller});

  void _turnOn(BuildContext context) => showPilgrimSheet(
    context,
    _GpsLapIntro(
      isSai: controller.lapMode == 'sai',
      onTurnOn: controller.lapTracker.start,
    ),
  );

  String _status(AppLocalizations l10n, LapTracker tracker) {
    final count = controller.activeLapCount;
    final isSai = controller.lapMode == 'sai';
    final problem = tracker.problem;
    if (problem != null) {
      return switch (problem) {
        LocationProblem.off => l10n.gpsLapLocationOff,
        LocationProblem.denied => l10n.gpsLapDenied,
        LocationProblem.unavailable => l10n.gpsLapUnavailable,
      };
    }
    if (tracker.justCounted) return l10n.gpsLapCounted(count);
    return switch (tracker.state) {
      LapState.noSignal => l10n.gpsLapNoSignal,
      LapState.away => isSai ? l10n.gpsLapAwaySai : l10n.gpsLapAwayTawaf,
      LapState.waiting when !isSai => l10n.gpsLapWaitTawaf,
      LapState.waiting =>
        count.isEven ? l10n.gpsLapWaitSafa : l10n.gpsLapWaitMarwah,
      LapState.counting => l10n.gpsLapFollowing(count + 1),
      LapState.unsure => l10n.gpsLapUnsure,
      LapState.confirmLast => l10n.gpsLapConfirmLast,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final tracker = controller.lapTracker;
    final on = tracker.isOn;
    // The pilgrim is needed: GPS cannot carry on by itself.
    final needsTap =
        on &&
        (tracker.problem != null ||
            tracker.state == LapState.unsure ||
            tracker.state == LapState.confirmLast);

    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 2, 4, 2),
      decoration: BoxDecoration(
        color: on ? tokens.emeraldSurface : tokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: needsTap ? tokens.gold : tokens.border),
      ),
      child: Row(
        children: [
          Icon(
            needsTap ? Icons.touch_app_rounded : Icons.my_location_rounded,
            size: 20,
            color: on ? tokens.onEmeraldSurface : tokens.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              liveRegion: on,
              child: Text(
                on ? _status(l10n, tracker) : l10n.gpsLapTitle,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: on ? tokens.onEmeraldSurface : tokens.textPrimary,
                ),
              ),
            ),
          ),
          if (tracker.problem != null)
            IconButton(
              tooltip: l10n.tryAgain,
              onPressed: tracker.listen,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              color: tokens.onEmeraldSurface,
            ),
          Semantics(
            label: l10n.gpsLapTitle,
            child: Switch(
              value: on,
              activeTrackColor: tokens.emerald,
              onChanged: (value) =>
                  value ? _turnOn(context) : tracker.stop(),
            ),
          ),
        ],
      ),
    );
  }
}

/// What GPS counting does and where it fails, before it is turned on.
class _GpsLapIntro extends StatelessWidget {
  final bool isSai;
  final VoidCallback onTurnOn;

  const _GpsLapIntro({required this.isSai, required this.onTurnOn});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: tokens.emerald),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.5,
                color: tokens.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );

    return PilgrimSheet(
      title: l10n.gpsLapTitle,
      icon: Icons.my_location_rounded,
      children: [
        line(Icons.touch_app_rounded, l10n.gpsLapOptional),
        line(
          Icons.flag_rounded,
          isSai ? l10n.gpsLapHowSai : l10n.gpsLapHowTawaf,
        ),
        line(Icons.gps_not_fixed_rounded, l10n.gpsLapLimit),
        line(Icons.done_all_rounded, l10n.gpsLapSeventh),
        line(Icons.lock_outline_rounded, l10n.gpsLapScreenOn),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: tokens.emerald,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: () {
            Navigator.pop(context);
            onTurnOn();
          },
          child: Text(l10n.gpsLapTurnOn),
        ),
      ],
    );
  }
}
