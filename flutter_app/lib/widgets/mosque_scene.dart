import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/prayer_calculator.dart';

/// The sky's colours at one moment. All are deep enough for white text.
class SkyColors {
  final Color top;
  final Color bottom;

  /// 0 in daylight, 1 when the stars are out.
  final double stars;

  const SkyColors(this.top, this.bottom, this.stars);

  static const night = SkyColors(Color(0xFF081522), Color(0xFF1B4152), 1);
  static const dawn = SkyColors(Color(0xFF1B2C52), Color(0xFF96606A), 0.35);
  static const day = SkyColors(Color(0xFF0D5270), Color(0xFF2C7F8E), 0);
  static const afternoon = SkyColors(Color(0xFF1D5568), Color(0xFF93683A), 0);
  static const sunset = SkyColors(Color(0xFF35204F), Color(0xFFAD5433), 0.15);

  static SkyColors lerp(SkyColors a, SkyColors b, double t) => SkyColors(
    Color.lerp(a.top, b.top, t)!,
    Color.lerp(a.bottom, b.bottom, t)!,
    a.stars + (b.stars - a.stars) * t,
  );

  /// The sky at [now], moving from one prayer's light into the next.
  static SkyColors at(PrayerSchedule s, DateTime now) {
    Duration m({required int minutes}) => Duration(minutes: minutes);
    final frames = [
      (s.fajr.subtract(m(minutes: 30)), night),
      (s.fajr.add(m(minutes: 20)), dawn),
      (s.sunrise.add(m(minutes: 10)), dawn),
      (s.sunrise.add(m(minutes: 75)), day),
      (s.asr.subtract(m(minutes: 30)), day),
      (s.asr.add(m(minutes: 45)), afternoon),
      (s.maghrib.subtract(m(minutes: 35)), afternoon),
      (s.maghrib, sunset),
      (s.maghrib.add(m(minutes: 25)), sunset),
      (s.isha, night),
    ];
    if (now.isBefore(frames.first.$1)) return night;
    for (var i = 1; i < frames.length; i++) {
      final (end, to) = frames[i];
      if (!now.isBefore(end)) continue;
      final (start, from) = frames[i - 1];
      final span = end.difference(start).inSeconds;
      return span <= 0
          ? to
          : lerp(from, to, now.difference(start).inSeconds / span);
    }
    return night;
  }
}

/// A mosque on the horizon under the sky of this time of day. [ground] fills
/// the bottom [groundHeight], so text there keeps a plain backdrop.
class MosqueScene extends StatelessWidget {
  final PrayerSchedule schedule;
  final DateTime now;
  final Color ground;
  final double groundHeight;
  final Widget child;

  const MosqueScene({
    super.key,
    required this.schedule,
    required this.now,
    required this.ground,
    required this.groundHeight,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ScenePainter(
      sky: SkyColors.at(schedule, now),
      ground: ground,
      groundHeight: groundHeight,
      dim: Theme.of(context).brightness == Brightness.dark ? 0.28 : 0,
    ),
    child: child,
  );
}

class _ScenePainter extends CustomPainter {
  final SkyColors sky;
  final Color ground;
  final double groundHeight;

  /// How much the night theme darkens the sky.
  final double dim;

  const _ScenePainter({
    required this.sky,
    required this.ground,
    required this.groundHeight,
    required this.dim,
  });

  Color _dimmed(Color c) => Color.lerp(c, Colors.black, dim)!;

  @override
  void paint(Canvas canvas, Size size) {
    final horizon = size.height - groundHeight;
    final top = _dimmed(sky.top);
    final bottom = _dimmed(sky.bottom);
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(Rect.fromLTWH(0, 0, size.width, horizon)),
    );

    if (sky.stars > 0) {
      final random = math.Random(7);
      for (var i = 0; i < 46; i++) {
        canvas.drawCircle(
          Offset(
            random.nextDouble() * size.width,
            random.nextDouble() * horizon * 0.8,
          ),
          0.5 + random.nextDouble() * 0.8,
          Paint()
            ..color = Colors.white.withValues(
              alpha: sky.stars * (0.25 + random.nextDouble() * 0.5),
            ),
        );
      }
    }

    // A far row of domes in the haze, then the mosque itself.
    final w = size.width;
    final far = Paint()..color = Color.lerp(bottom, ground, 0.4)!;
    for (final (x, r) in [
      (0.06, 15.0),
      (0.36, 13.0),
      (0.64, 13.0),
      (0.94, 15.0),
    ]) {
      _dome(canvas, Offset(w * x, horizon - 12), r, far);
    }
    canvas.drawRect(Rect.fromLTRB(0, horizon - 12, w, size.height), far);
    _minaret(canvas, Offset(w * 0.27, horizon), 46, 4.5, far);
    _minaret(canvas, Offset(w * 0.73, horizon), 46, 4.5, far);

    final near = Paint()..color = Color.lerp(bottom, ground, 0.86)!;
    _minaret(canvas, Offset(w * 0.14, horizon + 2), 62, 6.5, near);
    _minaret(canvas, Offset(w * 0.86, horizon + 2), 62, 6.5, near);
    _dome(canvas, Offset(w * 0.5, horizon - 14), 25, near);
    for (final side in [-1, 1]) {
      _dome(canvas, Offset(w * 0.5 + side * 46, horizon - 8), 13, near);
    }
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w * 0.5, horizon), width: 134, height: 28),
      near,
    );

    canvas.drawRect(
      Rect.fromLTRB(0, horizon, w, size.height),
      Paint()..color = ground,
    );
    // The arcade: windows warm at night, only shade by day.
    final arch = Paint()
      ..color = Color.lerp(
        Color.lerp(bottom, ground, 0.95),
        const Color(0xFFF0C98A),
        sky.stars * 0.75,
      )!;
    for (var k = -4; k <= 4; k++) {
      final x = w * 0.5 + k * 13.5;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(x - 2.6, horizon - 10, x + 2.6, horizon - 1),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        arch,
      );
    }
  }

  void _dome(Canvas canvas, Offset base, double r, Paint paint) {
    final top = base.dy - r * 1.18;
    canvas.drawPath(
      Path()
        ..moveTo(base.dx - r, base.dy)
        ..cubicTo(
          base.dx - r * 1.12,
          base.dy - r * 0.62,
          base.dx - r * 0.42,
          base.dy - r * 0.95,
          base.dx,
          top,
        )
        ..cubicTo(
          base.dx + r * 0.42,
          base.dy - r * 0.95,
          base.dx + r * 1.12,
          base.dy - r * 0.62,
          base.dx + r,
          base.dy,
        )
        ..close(),
      paint,
    );
    _finial(canvas, Offset(base.dx, top), r * 0.3, paint);
  }

  void _minaret(Canvas canvas, Offset base, double h, double w, Paint paint) {
    final x = base.dx;
    final y = base.dy;
    void block(double from, double to, double width) => canvas.drawRect(
      Rect.fromLTRB(x - width / 2, y - h * to, x + width / 2, y - h * from),
      paint,
    );
    block(0, 0.5, w);
    block(0.5, 0.54, w * 1.7);
    block(0.54, 0.76, w * 0.8);
    block(0.76, 0.8, w * 1.4);
    block(0.8, 0.88, w * 0.6);
    canvas.drawPath(
      Path()
        ..moveTo(x - w * 0.45, y - h * 0.88)
        ..lineTo(x, y - h)
        ..lineTo(x + w * 0.45, y - h * 0.88)
        ..close(),
      paint,
    );
    _finial(canvas, Offset(x, y - h), w * 0.7, paint);
  }

  /// A short rod with a crescent.
  void _finial(Canvas canvas, Offset tip, double size, Paint paint) {
    canvas.drawRect(
      Rect.fromLTRB(tip.dx - 0.6, tip.dy - size, tip.dx + 0.6, tip.dy + 1),
      paint,
    );
    final c = Offset(tip.dx, tip.dy - size - 2.2);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: c, radius: 2.6)),
        Path()..addOval(
          Rect.fromCircle(center: c + const Offset(0, -1.4), radius: 2.1),
        ),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) =>
      old.sky.top != sky.top ||
      old.sky.bottom != sky.bottom ||
      old.sky.stars != sky.stars ||
      old.ground != ground ||
      old.groundHeight != groundHeight ||
      old.dim != dim;
}
