import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/dua_card.dart';
import 'mosque_scene.dart';

/// A small drawn scene for sleep, travel, food or fasting. It moves once when
/// it appears, then stands still: the town's lamps go out, a coach drives in,
/// steam rises from the tea, the lantern swings to rest.
class DuaMomentArt extends StatefulWidget {
  final DuaSection section;

  const DuaMomentArt({super.key, required this.section});

  @override
  State<DuaMomentArt> createState() => _DuaMomentArtState();
}

class _DuaMomentArtState extends State<DuaMomentArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _arrival = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _arrival.value = 1;
    } else if (!_arrival.isAnimating && _arrival.value == 0) {
      _arrival.forward();
    }
  }

  @override
  void dispose() {
    _arrival.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _ArtPainter(
        section: widget.section,
        arrival: _arrival,
        // The coach drives the way the reader reads.
        mirrored: Directionality.of(context) == TextDirection.rtl,
        dim: Theme.of(context).brightness == Brightness.dark ? 0.22 : 0,
      ),
    ),
  );
}

class _ArtPainter extends CustomPainter {
  final DuaSection section;
  final Animation<double> arrival;
  final bool mirrored;
  final double dim;

  _ArtPainter({
    required this.section,
    required this.arrival,
    required this.mirrored,
    required this.dim,
  }) : super(repaint: arrival);

  static const _teal = Color(0xFF165E52);
  static const _deepTeal = Color(0xFF0E3F37);
  static const _sand = Color(0xFFC3965B);
  static const _lamp = Color(0xFFF7D08E);

  Color _dim(Color c) => Color.lerp(c, Colors.black, dim)!;
  Paint _fill(Color c) => Paint()..color = _dim(c);
  Paint _stroke(Color c, double width) => Paint()
    ..color = _dim(c)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    if (mirrored) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    switch (section) {
      case DuaSection.sleep:
        _sleep(canvas, size);
      case DuaSection.travel:
        _travel(canvas, size);
      case DuaSection.food:
        _food(canvas, size);
      default:
        _fasting(canvas, size);
    }
  }

  void _sky(Canvas canvas, Size size, List<Color> colors) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [for (final c in colors) _dim(c)],
      ).createShader(Offset.zero & size),
  );

  void _crescent(Canvas canvas, Offset centre, double r, Color color) =>
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: centre, radius: r)),
          Path()..addOval(
            Rect.fromCircle(
              center: centre + Offset(r * 0.48, -r * 0.24),
              radius: r * 0.86,
            ),
          ),
        ),
        _fill(color),
      );

  void _sleep(Canvas canvas, Size size) {
    final (w, h, t) = (size.width, size.height, arrival.value);
    final sky = PrayerSky.isha;
    _sky(canvas, size, [sky.top, sky.middle, sky.low]);
    final random = math.Random(11);
    for (var i = 0; i < 34; i++) {
      final at = Offset(random.nextDouble() * w, random.nextDouble() * h * 0.6);
      final born = random.nextDouble() * 0.6;
      canvas.drawCircle(
        at,
        0.6 + random.nextDouble() * 0.8,
        Paint()
          ..color = Colors.white.withValues(
            alpha: ((t - born) / 0.4).clamp(0.0, 1.0) * 0.8,
          ),
      );
    }
    final rise = Curves.easeOutCubic.transform(t);
    _crescent(
      canvas,
      Offset(w * 0.74, h * (0.5 - 0.2 * rise)),
      h * 0.13,
      const Color(0xFFF3E7C8),
    );
    // Flat roofs; one window after another goes dark, and one lamp stays on.
    final wall = _fill(const Color(0xFF0A1A30));
    var window = 0;
    for (final (x, width, height) in [
      (0.0, 0.2, 0.3),
      (0.2, 0.15, 0.42),
      (0.35, 0.2, 0.26),
      (0.55, 0.14, 0.36),
      (0.69, 0.19, 0.24),
      (0.88, 0.14, 0.34),
    ]) {
      final house = Rect.fromLTRB(w * x, h * (1 - height), w * (x + width), h);
      canvas.drawRect(house, wall);
      for (final dx in [0.3, 0.7]) {
        final out = ((t - 0.25 - window * 0.055) / 0.1).clamp(0.0, 1.0);
        final lit = window == 3 ? 1.0 : 1 - out * 0.88;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: house.topLeft + Offset(house.width * dx, h * 0.11),
              width: 5,
              height: 7,
            ),
            const Radius.circular(1.5),
          ),
          Paint()..color = _dim(_lamp).withValues(alpha: lit),
        );
        window++;
      }
    }
  }

  void _travel(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    final drive = Curves.easeOutCubic.transform(arrival.value);
    final sky = PrayerSky.asr;
    _sky(canvas, size, [sky.top, sky.low, sky.horizon]);
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.36),
      h * 0.1,
      _fill(const Color(0xFFFFF1C9)),
    );
    void hill(double from, double peak, double to, double top, Color color) =>
        canvas.drawPath(
          Path()
            ..moveTo(w * from, h * 0.8)
            ..quadraticBezierTo(w * peak, h * top, w * to, h * 0.8)
            ..close(),
          _fill(color),
        );
    hill(-0.2, 0.2, 0.62, 0.28, const Color(0xFFB98350));
    hill(0.4, 0.8, 1.25, 0.36, const Color(0xFFA06D42));
    canvas.drawRect(
      Rect.fromLTRB(0, h * 0.78, w, h),
      _fill(const Color(0xFF47403C)),
    );
    // The dashes pass under the coach while it drives in.
    for (var i = -1; i < 7; i++) {
      canvas.drawRect(
        Rect.fromLTWH(w * (i / 5) - drive * w * 0.5 % (w / 5), h * 0.9, w * 0.1,
            1.8),
        _fill(const Color(0xFFE9D9B8)),
      );
    }
    final x = w * (-0.55 + 0.79 * drive);
    final body = Rect.fromLTWH(x, h * 0.5, w * 0.5, h * 0.31);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        body,
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(11),
        bottomLeft: const Radius.circular(3),
        bottomRight: const Radius.circular(4),
      ),
      _fill(_teal),
    );
    canvas.drawRect(
      Rect.fromLTWH(x, body.top + body.height * 0.62, body.width, 2.6),
      _fill(_sand),
    );
    for (var i = 0; i < 5; i++) {
      final gap = body.width / 5.3;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x + gap * (i + 0.18),
            body.top + body.height * 0.18,
            gap * 0.8,
            body.height * 0.34,
          ),
          const Radius.circular(2),
        ),
        _fill(const Color(0xFFD8ECEA)),
      );
    }
    for (final dx in [0.22, 0.78]) {
      final wheel = Offset(x + body.width * dx, body.bottom);
      canvas.drawCircle(wheel, h * 0.075, _fill(const Color(0xFF1D1A19)));
      canvas.drawCircle(wheel, h * 0.03, _fill(const Color(0xFFBDB4A8)));
    }
  }

  void _food(Canvas canvas, Size size) {
    final (w, h, t) = (size.width, size.height, arrival.value);
    _sky(canvas, size, const [Color(0xFFF2E2C6), Color(0xFFE2BF8C)]);
    // A window arch behind the cloth.
    final arch = Path()
      ..moveTo(w * 0.36, h * 0.72)
      ..lineTo(w * 0.36, h * 0.38)
      ..quadraticBezierTo(w * 0.37, h * 0.16, w * 0.5, h * 0.06)
      ..quadraticBezierTo(w * 0.63, h * 0.16, w * 0.64, h * 0.38)
      ..lineTo(w * 0.64, h * 0.72)
      ..close();
    canvas.drawPath(arch, _fill(const Color(0xFFF9F0DE)));
    canvas.drawPath(arch, _stroke(_sand, 1.5));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 1.02),
        width: w * 1.25,
        height: h * 0.72,
      ),
      _fill(_teal),
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 1.02),
        width: w * 1.14,
        height: h * 0.61,
      ),
      math.pi,
      math.pi,
      false,
      _stroke(_sand, 1.4),
    );
    // A dish of dates.
    final dish = Offset(w * 0.34, h * 0.8);
    for (final (dx, dy) in [
      (-0.085, -0.05),
      (0.0, -0.06),
      (0.085, -0.05),
      (-0.045, -0.13),
      (0.045, -0.13),
      (0.0, -0.2),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: dish + Offset(w * dx, h * dy),
          width: w * 0.1,
          height: h * 0.1,
        ),
        _fill(dy < -0.1 ? const Color(0xFF7A4322) : const Color(0xFF5E3018)),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(dish.dx - w * 0.17, dish.dy - h * 0.03)
        ..quadraticBezierTo(
            dish.dx, dish.dy + h * 0.22, dish.dx + w * 0.17, dish.dy - h * 0.03)
        ..close(),
      _fill(const Color(0xFFFDFBF6)),
    );
    // Tea, with the steam climbing out of it.
    final glass = Rect.fromCenter(
      center: Offset(w * 0.69, h * 0.74),
      width: w * 0.12,
      height: h * 0.24,
    );
    canvas.drawPath(
      Path()
        ..moveTo(glass.left, glass.top)
        ..quadraticBezierTo(
          glass.left + glass.width * 0.28,
          glass.center.dy,
          glass.left + glass.width * 0.08,
          glass.bottom,
        )
        ..lineTo(glass.right - glass.width * 0.08, glass.bottom)
        ..quadraticBezierTo(
          glass.right - glass.width * 0.28,
          glass.center.dy,
          glass.right,
          glass.top,
        )
        ..close(),
      _fill(const Color(0xFFA9471E)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(glass.center.dx, glass.bottom),
        width: glass.width * 1.7,
        height: h * 0.05,
      ),
      _fill(const Color(0xFFFDFBF6)),
    );
    final risen = Curves.easeOut.transform(t);
    for (final (dx, delay) in [(-0.025, 0.0), (0.025, 0.12)]) {
      final reach = (risen - delay).clamp(0.0, 1.0) * h * 0.36;
      final path = Path()..moveTo(glass.center.dx + w * dx, glass.top - 3);
      for (var y = 0.0; y < reach; y += 2) {
        path.lineTo(
          glass.center.dx + w * dx + math.sin(y / 5 + t * 4) * 2.6,
          glass.top - 3 - y,
        );
      }
      canvas.drawPath(
        path,
        _stroke(Colors.white, 2.2)
          ..color = Colors.white.withValues(alpha: 0.75),
      );
    }
  }

  void _fasting(Canvas canvas, Size size) {
    final (w, h, t) = (size.width, size.height, arrival.value);
    final sky = PrayerSky.maghrib;
    _sky(canvas, size, [sky.top, sky.middle, sky.low, sky.horizon]);
    _crescent(canvas, Offset(w * 0.2, h * 0.24), h * 0.1,
        const Color(0xFFFFEBC2));
    // Domes and a minaret against the sunset.
    final town = _fill(_deepTeal);
    void dome(double x, double r) => canvas.drawPath(
      Path()
        ..moveTo(w * x - r, h * 0.86)
        ..cubicTo(w * x - r * 1.1, h * 0.86 - r * 0.7, w * x - r * 0.4,
            h * 0.86 - r, w * x, h * 0.86 - r * 1.3)
        ..cubicTo(w * x + r * 0.4, h * 0.86 - r, w * x + r * 1.1,
            h * 0.86 - r * 0.7, w * x + r, h * 0.86)
        ..close(),
      town,
    );
    dome(0.3, h * 0.2);
    dome(0.12, h * 0.12);
    dome(0.9, h * 0.15);
    canvas.drawRect(Rect.fromLTRB(0, h * 0.85, w, h), town);
    canvas.drawRect(
      Rect.fromLTRB(w * 0.45, h * 0.44, w * 0.45 + 5, h),
      town,
    );
    canvas.drawRect(
      Rect.fromLTRB(w * 0.45 - 2, h * 0.56, w * 0.45 + 7, h * 0.59),
      town,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.45 - 1, h * 0.44)
        ..lineTo(w * 0.45 + 2.5, h * 0.34)
        ..lineTo(w * 0.45 + 6, h * 0.44)
        ..close(),
      town,
    );
    // The lantern swings from above and comes to rest upright.
    canvas.save();
    canvas.translate(w * 0.7, -4);
    canvas.rotate(math.sin(t * math.pi * 5) * 0.2 * (1 - t));
    final u = h / 100;
    canvas.drawLine(Offset.zero, Offset(0, 26 * u), _stroke(_lamp, 1.3));
    canvas.drawCircle(
      Offset(0, 50 * u),
      34 * u,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _lamp.withValues(alpha: 0.2 + 0.4 * t),
            _lamp.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(0, 50 * u), radius: 34 * u),
        ),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-9 * u, 36 * u)
        ..quadraticBezierTo(-7 * u, 27 * u, 0, 24 * u)
        ..quadraticBezierTo(7 * u, 27 * u, 9 * u, 36 * u)
        ..close(),
      _fill(_sand),
    );
    final glass = Path()
      ..moveTo(-9 * u, 36 * u)
      ..lineTo(-13 * u, 50 * u)
      ..lineTo(-8 * u, 66 * u)
      ..lineTo(8 * u, 66 * u)
      ..lineTo(13 * u, 50 * u)
      ..lineTo(9 * u, 36 * u)
      ..close();
    canvas.drawPath(glass, _fill(const Color(0xFFFFE1A3)));
    final frame = _stroke(_sand, 1.6);
    canvas.drawPath(glass, frame);
    canvas.drawLine(Offset(-3 * u, 36 * u), Offset(-3 * u, 66 * u), frame);
    canvas.drawLine(Offset(3 * u, 36 * u), Offset(3 * u, 66 * u), frame);
    canvas.drawLine(Offset(-13 * u, 50 * u), Offset(13 * u, 50 * u), frame);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-10 * u, 66 * u, 10 * u, 71 * u),
        Radius.circular(2 * u),
      ),
      _fill(_sand),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArtPainter old) =>
      old.section != section || old.mirrored != mirrored || old.dim != dim;
}
