import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/sebha_style.dart';

/// A sebha hung in a U. Every count draws one bead across the gap at the
/// bottom, from the right strand to the left one, and the rest follow. The
/// imam bead and its tassel come to the gap when a round is complete.
class Sebha extends StatelessWidget {
  /// Beads drawn so far.
  final int count;

  /// Beads between two imam beads.
  final int round;
  final SebhaShape shape;
  final SebhaColor color;

  /// Shown inside the U.
  final Widget? child;

  const Sebha({
    super.key,
    required this.count,
    required this.round,
    required this.shape,
    required this.color,
    this.child,
  });

  /// Room the child needs to leave for the strands and the bottom beads.
  static const EdgeInsets inside = EdgeInsets.fromLTRB(52, 0, 52, 104);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: count.toDouble()),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, drawn, child) => CustomPaint(
        painter: SebhaPainter(
          drawn: drawn,
          round: round,
          shape: shape,
          color: color,
        ),
        child: child,
      ),
      child: Padding(padding: inside, child: child),
    );
  }
}

/// One bead, as a sample.
class SebhaBead extends StatelessWidget {
  final SebhaShape shape;
  final SebhaColor color;

  const SebhaBead({super.key, required this.shape, required this.color});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(40, 36),
    painter: SebhaPainter.bead(shape: shape, color: color),
  );
}

class SebhaPainter extends CustomPainter {
  final double drawn;
  final int round;
  final SebhaShape shape;
  final SebhaColor color;
  final bool single;

  const SebhaPainter({
    required this.drawn,
    required this.round,
    required this.shape,
    required this.color,
  }) : single = false;

  /// Paints only one bead, in the middle.
  const SebhaPainter.bead({required this.shape, required this.color})
    : drawn = 0,
      round = 1,
      single = true;

  static const double _radius = 16;

  /// Bare thread at the bottom, where the fingers hold it.
  static const double _gap = 52;

  /// Room the imam bead takes between two rounds.
  static const double _imamRoom = 14;

  double get _pitch => shape == SebhaShape.oval ? 37 : 33;

  /// Distance of bead [i] along the thread. Beads count from 1; those at 0 and
  /// below belong to the round before.
  double _along(int i) =>
      i * _pitch + ((i - 1) / round).floorToDouble() * _imamRoom;

  /// The middle of the gap after [n] beads.
  double _middle(int n) => (_along(n) + _along(n + 1)) / 2;

  /// Opens the gap: beads right of the middle move right, the rest left.
  double _spread(double x) =>
      x + _gap / 2 * (x / (_pitch / 2)).clamp(-1.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    if (single) {
      _drawBead(
        canvas,
        ui.Tangent(size.center(Offset.zero), const Offset(1, 0)),
      );
      return;
    }
    canvas.clipRect(Rect.fromLTWH(-20, 0, size.width + 40, size.height));
    final width = math.min(size.width, 380.0);
    final left = (size.width - width) / 2 + _radius + 6;
    final right = size.width - left;
    // Room below for the tassel.
    final bottom = size.height - 62;
    final bend = math.min((right - left) / 2, 150.0);
    final path = Path()
      ..moveTo(right, -60)
      ..lineTo(right, bottom - bend)
      ..cubicTo(
        right,
        bottom - bend * 0.35,
        right - (right - left) * 0.2,
        bottom,
        size.width / 2,
        bottom,
      )
      ..cubicTo(
        left + (right - left) * 0.2,
        bottom,
        left,
        bottom - bend * 0.35,
        left,
        bottom - bend,
      )
      ..lineTo(left, -60);
    final metric = path.computeMetrics().first;
    final centre = metric.length / 2;

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = color.thread,
    );

    final whole = drawn.floor();
    final focus = ui.lerpDouble(
      _middle(whole),
      _middle(whole + 1),
      drawn - whole,
    )!;
    // Along the path the right strand comes first, so later beads sit earlier.
    ui.Tangent? at(double along) {
      final d = centre - _spread(along - focus);
      return d < 0 || d > metric.length ? null : metric.getTangentForOffset(d);
    }

    final reach = (centre / _pitch).ceil() + 1;
    final first = whole - reach;
    final last = whole + reach + 1;

    // Tassels hang behind the beads.
    for (var j = (first / round).floor(); j <= (last / round).ceil(); j++) {
      final spot = at((_along(j * round) + _along(j * round + 1)) / 2);
      if (spot != null) _drawImam(canvas, spot);
    }
    for (var i = first; i <= last; i++) {
      final spot = at(_along(i));
      if (spot == null) continue;
      _drawBead(canvas, spot);
      // A thin metal ring marks each third of the round.
      final third = (round / 3).round();
      final inRound = (i - 1) % round + 1;
      if (inRound == third || inRound == third * 2) {
        final ring = at(_along(i) + _pitch / 2);
        // Not in the gap, where it would float alone.
        if (ring != null && (_along(i) + _pitch / 2 - focus).abs() > 4) {
          _drawRing(canvas, ring);
        }
      }
    }
  }

  void _aligned(Canvas canvas, ui.Tangent spot, VoidCallback draw) {
    canvas.save();
    canvas.translate(spot.position.dx, spot.position.dy);
    canvas.rotate(math.atan2(spot.vector.dy, spot.vector.dx));
    draw();
    canvas.restore();
  }

  void _drawBead(Canvas canvas, ui.Tangent spot) {
    final c = spot.position;
    final along = shape == SebhaShape.oval ? 18.0 : _radius;
    final across = shape == SebhaShape.oval ? 13.5 : _radius;

    canvas.drawCircle(
      c + const Offset(0, 5),
      across * 0.92,
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    _aligned(canvas, spot, () {
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: along * 2,
        height: across * 2,
      );
      // The light stays above and to the left, whichever way the bead lies.
      final turn = -math.atan2(spot.vector.dy, spot.vector.dx);
      final toLight = Offset(
        -0.38 * math.cos(turn) + 0.45 * math.sin(turn),
        -0.38 * math.sin(turn) - 0.45 * math.cos(turn),
      );
      final body = Paint()
        ..shader = RadialGradient(
          center: Alignment(toLight.dx, toLight.dy),
          radius: 0.95,
          colors: [color.light, color.base, color.dark],
          stops: const [0, 0.48, 1],
        ).createShader(rect);
      if (shape == SebhaShape.faceted) {
        _drawFacets(canvas, body);
      } else {
        canvas.drawOval(rect, body);
      }
    });

    // The shine, always from above left.
    canvas.drawOval(
      Rect.fromCenter(
        center: c + Offset(-across * 0.36, -across * 0.44),
        width: across * 0.62,
        height: across * 0.4,
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
    );
  }

  void _drawFacets(Canvas canvas, Paint body) {
    Offset corner(int k, double r) {
      final a = (k + 0.5) * math.pi / 4;
      return Offset(math.cos(a) * r, math.sin(a) * r);
    }

    Path ring(double r) =>
        Path()..addPolygon([for (var k = 0; k < 8; k++) corner(k, r)], true);

    canvas.drawPath(ring(_radius + 0.8), body);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = color.light.withValues(alpha: 0.6);
    canvas.drawPath(ring(_radius * 0.55), edge);
    for (var k = 0; k < 8; k++) {
      canvas.drawLine(corner(k, _radius * 0.55), corner(k, _radius), edge);
    }
  }

  static const _metal = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF3DDB4), Color(0xFFC3965B), Color(0xFF7E5A2B)],
  );

  void _drawRing(Canvas canvas, ui.Tangent spot) {
    _aligned(canvas, spot, () {
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: 4.5,
        height: _radius * 1.5,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        Paint()..shader = _metal.createShader(rect),
      );
    });
  }

  /// The long bead that closes a round, with its tassel hanging straight down.
  void _drawImam(Canvas canvas, ui.Tangent spot) {
    final c = spot.position;
    final thread = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5;
    for (var k = -4; k <= 4; k++) {
      final sway = k * 2.1;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + k * 0.7, c.dy + 25)
          ..quadraticBezierTo(
            c.dx + sway * 0.9,
            c.dy + 38,
            c.dx + sway,
            c.dy + 56 - k.abs() * 0.8,
          ),
        thread
          ..color = Color.lerp(
            color.thread,
            k.isEven ? color.base : color.dark,
            0.45,
          )!,
      );
    }
    final cap = Rect.fromCenter(
      center: c + const Offset(0, 23),
      width: 11,
      height: 8,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cap, const Radius.circular(3)),
      Paint()..shader = _metal.createShader(cap),
    );
    final bead = Rect.fromCenter(
      center: c + const Offset(0, 5),
      width: 17,
      height: 31,
    );
    canvas.drawOval(
      bead,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.45),
          radius: 0.95,
          colors: [color.light, color.base, color.dark],
          stops: const [0, 0.48, 1],
        ).createShader(bead),
    );
    canvas.drawOval(
      Rect.fromCenter(center: c + const Offset(-3, -3), width: 4.5, height: 9),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
    );
  }

  @override
  bool shouldRepaint(covariant SebhaPainter old) =>
      old.drawn != drawn ||
      old.round != round ||
      old.shape != shape ||
      old.color != color;
}
