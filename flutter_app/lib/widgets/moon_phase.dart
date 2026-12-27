import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The moon on a day of the Hijri month: a thread of light on the 1st, full in
/// the white days, a thread again at the end. Drawn as seen from the northern
/// hemisphere, and never mirrored.
class MoonPhase extends StatelessWidget {
  final int day;
  final double size;

  const MoonPhase({super.key, required this.day, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: day.toDouble()),
        duration: still ? Duration.zero : const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        builder: (_, value, _) => CustomPaint(
          size: Size.square(size),
          painter: _MoonPainter(value / 29.53),
        ),
      ),
    );
  }
}

class _MoonPainter extends CustomPainter {
  /// 0 new moon, 0.5 full moon, 1 new moon again.
  final double phase;

  const _MoonPainter(this.phase);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final centre = Offset(r, r);
    final disc = Rect.fromCircle(center: centre, radius: r);
    canvas.drawCircle(centre, r, Paint()..color = const Color(0x26FFFFFF));

    // The lit half, then the edge of the shadow: half an ellipse that narrows
    // to a line at the quarters.
    final waxing = phase <= 0.5;
    final edge = r * math.cos(2 * math.pi * phase);
    final lit = Path()
      ..moveTo(r, 0)
      ..arcTo(disc, -math.pi / 2, waxing ? math.pi : -math.pi, false)
      ..arcTo(
        Rect.fromCenter(
          center: centre,
          width: 2 * edge.abs(),
          height: 2 * r,
        ),
        math.pi / 2,
        waxing == (edge > 0) ? -math.pi : math.pi,
        false,
      )
      ..close();
    canvas.save();
    canvas.clipPath(lit);
    canvas.drawCircle(centre, r, Paint()..color = const Color(0xFFF3E9D6));
    // The dark plains, faint.
    final sea = Paint()..color = const Color(0x1F8A6B3F);
    for (final (x, y, s) in [
      (0.62, 0.34, 0.17),
      (0.40, 0.30, 0.12),
      (0.34, 0.55, 0.19),
      (0.66, 0.62, 0.11),
    ]) {
      canvas.drawCircle(Offset(2 * r * x, 2 * r * y), 2 * r * s, sea);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoonPainter old) => old.phase != phase;
}
