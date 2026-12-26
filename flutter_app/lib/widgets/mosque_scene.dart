import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/prayer_calculator.dart';

/// The sky of one prayer, from the top down to the horizon. The upper part is
/// deep enough for white text; the light gathers low, behind the mosque.
class PrayerSky {
  final Color top;
  final Color middle;
  final Color low;
  final Color horizon;

  /// 0 for none, 1 for a full night of stars.
  final double stars;

  /// Clouds lit by this sky, or null for a clear one.
  final Color? clouds;

  const PrayerSky(
    this.top,
    this.middle,
    this.low,
    this.horizon, {
    this.stars = 0,
    this.clouds,
  });

  static const stops = [0.0, 0.52, 0.82, 1.0];

  List<Color> get colors => [top, middle, low, horizon];

  /// Dawn: lavender into rose and peach, the last stars still out.
  static const fajr = PrayerSky(
    Color(0xFF1F2B5E),
    Color(0xFF5D4F8C),
    Color(0xFFC9869B),
    Color(0xFFF8CBA4),
    stars: 0.45,
    clouds: Color(0xFFF3B7B0),
  );

  /// Midday: clear blue with white clouds.
  static const dhuhr = PrayerSky(
    Color(0xFF0B5585),
    Color(0xFF1C76A0),
    Color(0xFF6DB8D0),
    Color(0xFFD3EDF1),
    clouds: Color(0xFFFFFFFF),
  );

  /// Afternoon: blue turning to honey.
  static const asr = PrayerSky(
    Color(0xFF285A7A),
    Color(0xFF76695F),
    Color(0xFFD79F56),
    Color(0xFFF9DC9B),
    clouds: Color(0xFFFFE3AE),
  );

  /// Sunset: violet into rose, coral and gold.
  static const maghrib = PrayerSky(
    Color(0xFF38215E),
    Color(0xFF8D3B6E),
    Color(0xFFE0704C),
    Color(0xFFFCBD68),
    clouds: Color(0xFFF58E6C),
  );

  /// Night: deep blue, a crescent and stars.
  static const isha = PrayerSky(
    Color(0xFF070F26),
    Color(0xFF122B50),
    Color(0xFF23507B),
    Color(0xFF4481A0),
    stars: 1,
  );

  static PrayerSky of(PrayerName prayer) => switch (prayer) {
    PrayerName.fajr => fajr,
    PrayerName.sunrise || PrayerName.dhuhr => dhuhr,
    PrayerName.asr => asr,
    PrayerName.maghrib => maghrib,
    PrayerName.isha => isha,
  };
}

/// A mosque on the horizon under the sky of [prayer], the prayer named in
/// front of it. [ground] fills the bottom [groundHeight], so text there keeps
/// a plain backdrop.
class MosqueScene extends StatelessWidget {
  final PrayerName prayer;
  final Color ground;
  final double groundHeight;

  /// Draws the sun or moon. Off where the day's arc already shows them.
  final bool showSun;
  final Widget child;

  const MosqueScene({
    super.key,
    required this.prayer,
    required this.ground,
    required this.groundHeight,
    this.showSun = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ScenePainter(
      prayer: prayer,
      ground: ground,
      groundHeight: groundHeight,
      showSun: showSun,
      dim: Theme.of(context).brightness == Brightness.dark ? 0.2 : 0,
    ),
    child: child,
  );
}

class _ScenePainter extends CustomPainter {
  final PrayerName prayer;
  final Color ground;
  final double groundHeight;
  final bool showSun;

  /// How much the night theme darkens the sky.
  final double dim;

  const _ScenePainter({
    required this.prayer,
    required this.ground,
    required this.groundHeight,
    required this.showSun,
    required this.dim,
  });

  Color _dimmed(Color c) => Color.lerp(c, Colors.black, dim)!;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = PrayerSky.of(prayer);
    final w = size.width;
    final horizon = size.height - groundHeight;
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final c in sky.colors) _dimmed(c)],
          stops: PrayerSky.stops,
        ).createShader(Rect.fromLTWH(0, 0, w, horizon)),
    );
    _drawStars(canvas, size, sky, horizon);
    _drawLight(canvas, w, horizon);
    _drawClouds(canvas, w, sky, horizon);
    _drawMosque(canvas, size, sky, horizon);
  }

  void _drawStars(Canvas canvas, Size size, PrayerSky sky, double horizon) {
    if (sky.stars == 0) return;
    final random = math.Random(7);
    for (var i = 0; i < 60; i++) {
      final y = random.nextDouble() * 0.85;
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, y * horizon),
        0.5 + random.nextDouble() * 0.8,
        Paint()
          ..color = Colors.white.withValues(
            // Fewer and fainter towards the light.
            alpha: sky.stars * (1 - y) * (0.4 + random.nextDouble() * 0.6),
          ),
      );
    }
  }

  /// The glow on the horizon, and the sun or moon itself.
  void _drawLight(Canvas canvas, double w, double horizon) {
    final (centre, radius, color) = switch (prayer) {
      PrayerName.fajr => (
        Offset(w * 0.5, horizon + 6),
        w * 0.42,
        const Color(0xFFFFE2BC),
      ),
      PrayerName.sunrise || PrayerName.dhuhr => (
        Offset(w * 0.5, horizon * 0.3),
        w * 0.3,
        const Color(0xFFFFE9A6),
      ),
      PrayerName.asr => (
        Offset(w * 0.7, horizon * 0.72),
        w * 0.3,
        const Color(0xFFFFEDB8),
      ),
      PrayerName.maghrib => (
        Offset(w * 0.68, horizon - 8),
        w * 0.4,
        const Color(0xFFFFDC8A),
      ),
      PrayerName.isha => (
        Offset(w * 0.5, horizon * 0.3),
        w * 0.16,
        const Color(0xFFDCE9F5),
      ),
    };
    final area = Rect.fromCircle(center: centre, radius: radius);
    final strength = switch (prayer) {
      PrayerName.fajr || PrayerName.maghrib => 0.6,
      PrayerName.asr => 0.45,
      PrayerName.isha => 0.16,
      _ => 0.3,
    };
    canvas.drawRect(
      area,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _dimmed(color).withValues(alpha: strength),
            color.withValues(alpha: 0),
          ],
        ).createShader(area),
    );
    if (!showSun || prayer == PrayerName.fajr) return;
    final disc = Path()
      ..addOval(
        Rect.fromCircle(
          center: centre,
          radius: prayer == PrayerName.maghrib ? 17 : 11,
        ),
      );
    canvas.drawPath(
      prayer == PrayerName.isha
          ? Path.combine(
              PathOperation.difference,
              disc,
              Path()..addOval(
                Rect.fromCircle(
                  center: centre + const Offset(5, -3),
                  radius: 9.5,
                ),
              ),
            )
          : disc,
      Paint()..color = Color.lerp(color, Colors.white, 0.25)!,
    );
  }

  /// Long soft banks, low enough to stay clear of the text.
  void _drawClouds(Canvas canvas, double w, PrayerSky sky, double horizon) {
    final color = sky.clouds;
    if (color == null) return;
    final flat = prayer == PrayerName.maghrib || prayer == PrayerName.fajr;
    final paint = Paint()
      ..color = _dimmed(color).withValues(alpha: flat ? 0.42 : 0.5)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, flat ? 2.5 : 3.5);
    for (final (x, y, length) in [
      (0.1, 0.7, 84.0),
      (0.36, 0.6, 56.0),
      (0.63, 0.66, 70.0),
      (0.93, 0.74, 92.0),
    ]) {
      final c = Offset(w * x, horizon * y);
      void puff(double dx, double dy, double width, double height) =>
          canvas.drawOval(
            Rect.fromCenter(
              center: c + Offset(dx * length, dy),
              width: width * length,
              height: height,
            ),
            paint,
          );
      if (flat) {
        puff(0, 0, 1, 5);
        puff(0.25, 6, 0.7, 3.5);
      } else {
        puff(0, 0, 1, 8);
        puff(-0.14, -4, 0.42, 11);
        puff(0.16, -5, 0.34, 9);
      }
    }
  }

  void _drawMosque(Canvas canvas, Size size, PrayerSky sky, double horizon) {
    final w = size.width;
    // A far row of domes in the haze, then the mosque itself.
    final far = Paint()..color = Color.lerp(_dimmed(sky.low), ground, 0.45)!;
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

    final near = Paint()..color = Color.lerp(_dimmed(sky.middle), ground, 0.8)!;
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
    // The arcade: lamps lit at Isha, dimmer at Fajr, only shade by day.
    final arch = Paint()
      ..color = Color.lerp(
        Color.lerp(near.color, Colors.black, 0.25),
        const Color(0xFFF7D08E),
        sky.stars * 0.85,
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
      old.prayer != prayer ||
      old.showSun != showSun ||
      old.ground != ground ||
      old.groundHeight != groundHeight ||
      old.dim != dim;
}
