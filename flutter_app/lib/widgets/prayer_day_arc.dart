import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../services/prayer_calculator.dart';
import '../theme/app_themes.dart';

/// The day as one arc: the five prayers in order, the part already passed in
/// sandstone, and the sun where the day is now. Runs right to left in Arabic
/// and Urdu.
class PrayerDayArc extends StatelessWidget {
  final PrayerSchedule schedule;
  final DateTime now;

  const PrayerDayArc({super.key, required this.schedule, required this.now});

  /// Where [now] falls along the arc, 0 to 1. The prayers sit evenly spaced at
  /// 0.1, 0.3, 0.5, 0.7 and 0.9, so close ones such as Maghrib and Isha stay
  /// readable; between two prayers the position follows the clock.
  static double positionOf(PrayerSchedule schedule, DateTime now) {
    final next = schedule.nextPrayerStatus(now);
    if (now.isBefore(schedule.fajr)) return 0.1 * next.progress;
    if (!now.isBefore(schedule.isha)) return 0.9 + 0.1 * next.progress;
    final i = schedule.fivePrayers.indexWhere((p) => p.$1 == next.nextPrayer);
    return 0.1 + 0.2 * (i - 1 + next.progress);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final lang = context.appLang;
    final next = schedule.nextPrayerStatus(now).nextPrayer;

    return Column(
      children: [
        SizedBox(
          height: 58,
          width: double.infinity,
          child: CustomPaint(
            painter: _ArcPainter(
              position: positionOf(schedule, now),
              nextIndex: schedule.fivePrayers.indexWhere((p) => p.$1 == next),
              night:
                  now.isBefore(schedule.sunrise) ||
                  now.isAfter(schedule.maghrib),
              rtl: Directionality.of(context) == TextDirection.rtl,
              tokens: tokens,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final (prayer, time) in schedule.fivePrayers)
              Expanded(
                child: Semantics(
                  label:
                      '${prayer.label(context.l10n)}, '
                      '${PrayerCalculator.formatTime12h(time, lang)}',
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          Text(
                            prayer.label(context.l10n),
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.35,
                              fontWeight: prayer == next
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: prayer == next
                                  ? tokens.onHeader
                                  : tokens.onHeaderMuted,
                            ),
                          ),
                          Text(
                            // The hero above says morning or evening.
                            PrayerCalculator.formatTime12h(
                              time,
                              lang,
                            ).split(' ').first,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              fontWeight: prayer == next
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: prayer == next
                                  ? tokens.onHeader
                                  : tokens.onHeaderMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double position;
  final int nextIndex;
  final bool rtl;
  final bool night;
  final AppThemeTokens tokens;

  /// Pale sandstone, light enough for the honey and coral skies.
  static const _passed = Color(0xFFFFE2AE);

  const _ArcPainter({
    required this.position,
    required this.nextIndex,
    required this.rtl,
    required this.night,
    required this.tokens,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    // Highest at Dhuhr, in the middle.
    Offset at(double t) {
      final fromNoon = 2 * t - 1;
      return Offset(
        t * size.width,
        10 + (size.height - 16) * fromNoon * fromNoon,
      );
    }

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i <= 60; i++) {
      final p = at(i / 60);
      path.lineTo(p.dx, p.dy);
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2
      ..color = tokens.onHeader.withValues(alpha: 0.45);
    canvas.drawPath(path, stroke);

    final passed = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i <= 60; i++) {
      final p = at(position * i / 60);
      passed.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      passed,
      stroke
        ..strokeWidth = 2.5
        ..color = _passed,
    );

    for (var i = 0; i < 5; i++) {
      final t = 0.1 + 0.2 * i;
      final center = at(t);
      // The sun covers a prayer it is about to reach.
      if ((t - position).abs() < 0.045) continue;
      final isNext = i == nextIndex;
      canvas.drawCircle(
        center,
        isNext ? 6 : 4,
        Paint()..color = tokens.headerBg,
      );
      if (isNext) {
        canvas.drawCircle(
          center,
          5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = tokens.onHeader,
        );
      } else {
        canvas.drawCircle(
          center,
          3,
          Paint()..color = t <= position ? _passed : tokens.onHeader,
        );
      }
    }

    // The sun by day and the moon by night, each with its glow.
    final here = at(position);
    final light = night ? const Color(0xFFF4EFE0) : const Color(0xFFFFD583);
    canvas.drawCircle(
      here,
      14,
      Paint()
        ..shader = RadialGradient(
          colors: [light.withValues(alpha: 0.6), light.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: here, radius: 14)),
    );
    final disc = Path()..addOval(Rect.fromCircle(center: here, radius: 7));
    canvas.drawPath(
      night
          ? Path.combine(
              PathOperation.difference,
              disc,
              Path()..addOval(
                Rect.fromCircle(
                  center: here + const Offset(3.4, -2),
                  radius: 6,
                ),
              ),
            )
          : disc,
      Paint()..color = light,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcPainter old) =>
      old.position != position ||
      old.nextIndex != nextIndex ||
      old.rtl != rtl ||
      old.night != night ||
      old.tokens != tokens;
}
