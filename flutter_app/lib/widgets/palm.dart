import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../state/worship_log.dart';
import 'ornament.dart';

String palmStageLabel(AppLocalizations l10n, int stage) => switch (stage) {
      0 => l10n.palmStage0,
      1 => l10n.palmStage1,
      2 => l10n.palmStage2,
      3 => l10n.palmStage3,
      4 => l10n.palmStage4,
      _ => l10n.palmStage5,
    };

/// The palm grown by all deeds so far, sewn in gold on black cloth. The five
/// stars over it are the deeds of today. When a deed is added it grows and its
/// leaves move for a moment; with reduced motion it stands still.
class PalmScene extends StatefulWidget {
  final int total;
  final Set<Deed> today;

  /// Only the palm, for a small picture.
  final bool small;

  const PalmScene({
    super.key,
    required this.total,
    required this.today,
    this.small = false,
  });

  @override
  State<PalmScene> createState() => _PalmSceneState();
}

class _PalmSceneState extends State<PalmScene>
    with SingleTickerProviderStateMixin {
  late final _wind = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
    value: 1,
  );
  late int _from = widget.total;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void didUpdateWidget(PalmScene old) {
    super.didUpdateWidget(old);
    if (old.total == widget.total) return;
    // Only a new deed moves it, not one taken back.
    final grew = widget.total > old.total;
    _from = grew ? old.total : widget.total;
    _still || !grew ? _wind.value = 1 : _wind.forward(from: 0);
  }

  @override
  void dispose() {
    _wind.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palm = Palm.of(widget.total);
    final before = Palm.of(_from);
    final l10n = context.l10n;
    return Semantics(
      image: true,
      label: palmStageLabel(l10n, palm.stage),
      child: AnimatedBuilder(
        animation: _wind,
        builder: (context, _) {
          final t = _wind.value;
          final grown = Curves.easeOut.transform((t * 2.5).clamp(0.0, 1.0));
          return CustomPaint(
            size: Size.infinite,
            painter: PalmPainter(
              // A new palm starts from its seed.
              deeds: lerpDouble(
                before.finished == palm.finished ? before.deeds : 0,
                palm.deeds,
                grown,
              )!,
              finished: palm.finished,
              today: widget.today,
              sway: math.sin(t * math.pi * 5) * (1 - t),
              small: widget.small,
            ),
          );
        },
      ),
    );
  }
}

class PalmPainter extends CustomPainter {
  final double deeds;
  final int finished;
  final Set<Deed> today;
  final double sway;
  final bool small;

  const PalmPainter({
    required this.deeds,
    required this.finished,
    required this.today,
    this.sway = 0,
    this.small = false,
  });

  static const _gold = Color(0xFFCB9C50);
  static const _light = Color(0xFFF5E0AE);
  static const _deep = Color(0xFF8A6428);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final ground = size.height * (small ? 0.88 : 0.86);
    _ground(canvas, size, ground);
    if (!small) {
      _garden(canvas, size, ground);
      _stars(canvas, size);
    }
    _palm(
      canvas,
      Offset(size.width / 2, ground),
      // The stars keep the top of the picture.
      size.height * (small ? 0.80 : 0.70),
      deeds,
      sway,
    );
  }

  void _stars(Canvas canvas, Size size) {
    final reach = math.min(size.width * 0.38, 170.0);
    for (final (i, deed) in Deed.values.indexed) {
      final along = (i - 2) / 2;
      final at = Offset(
        size.width / 2 + reach * along,
        size.height * (0.10 + 0.10 * along * along),
      );
      final done = today.contains(deed);
      if (done) {
        canvas.drawCircle(
          at,
          20,
          Paint()
            ..shader = RadialGradient(
              colors: [_light.withValues(alpha: 0.34), Colors.transparent],
            ).createShader(Rect.fromCircle(center: at, radius: 20)),
        );
        paintStar(canvas, at, 9, Paint()..color = _light);
      } else {
        paintStar(
          canvas,
          at,
          8,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = _gold.withValues(alpha: 0.75),
        );
      }
    }
  }

  void _ground(Canvas canvas, Size size, double y) {
    Path ridge(double left, double top, double right) => Path()
      ..moveTo(0, left)
      ..quadraticBezierTo(size.width * 0.5, top, size.width, right);
    // The sand sinks into the cloth, so the picture has no lower edge.
    void dune(Path ridge, Color sand, double gold) {
      canvas.drawPath(
        Path.from(ridge)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [sand, small ? sand : sand.withValues(alpha: 0)],
          ).createShader(Rect.fromLTRB(0, y, size.width, size.height)),
      );
      canvas.drawPath(
        ridge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = small ? 0.8 : 1
          ..color = _gold.withValues(alpha: gold),
      );
    }

    final h = size.height;
    dune(
      ridge(y + h * 0.02, y - h * 0.05, y - h * 0.035),
      const Color(0xFF231B10),
      0.3,
    );
    dune(
      ridge(y + h * 0.045, y - h * 0.045, y + h * 0.045),
      const Color(0xFF2E2415),
      0.7,
    );
  }

  /// Full-grown palms stand behind, smaller the farther they are.
  void _garden(Canvas canvas, Size size, double ground) {
    const places = [0.17, 0.84, 0.30, 0.71, 0.06, 0.95];
    final n = math.min(finished, places.length);
    for (var i = n - 1; i >= 0; i--) {
      final scale = 0.34 - 0.035 * i;
      canvas.saveLayer(
        null,
        Paint()..color = Colors.white.withValues(alpha: 0.62 - 0.05 * i),
      );
      _palm(
        canvas,
        Offset(size.width * places[i], ground + size.height * 0.005),
        size.height * scale,
        Palm.full.toDouble(),
        sway * 0.5,
      );
      canvas.restore();
    }
  }

  static double _part(double x, double from, double to) =>
      ((x - from) / (to - from)).clamp(0.0, 1.0);

  /// A palm [height] tall when full grown, standing at [foot].
  void _palm(
    Canvas canvas,
    Offset foot,
    double height,
    double deeds,
    double sway,
  ) {
    if (deeds <= 0) {
      _seed(canvas, foot, height);
      return;
    }
    final young = _part(deeds, 0, 45);
    final rise = math.pow(_part(deeds, 12, Palm.full * 1.0), 0.8).toDouble();
    final trunk = height * 0.60 * rise;
    final crown = height *
        lerpDouble(small ? 0.30 : 0.17, 0.30, Curves.easeOut.transform(young))! +
        height * 0.10 * rise;
    final lean = trunk * 0.10;
    final top = foot + Offset(lean + sway * trunk * 0.012, -trunk);

    if (trunk > 1) _trunk(canvas, foot, top, height, rise);

    // One leaf at first, thirteen at the end, a pair at a time.
    final pairs = 6 * Curves.easeOut.transform(_part(deeds, 0, 130));
    final n = 1 + 2 * pairs.ceil();
    final newest = pairs == 0 ? 1.0 : pairs - pairs.ceil() + 1;
    // A sprout points up; a grown crown opens and hangs.
    final open = Curves.easeOut.transform(_part(deeds, 0, 90));
    final spread = lerpDouble(0.45, 1.80, open)!;
    // The outer leaves lie behind the middle ones.
    final order = [for (var i = 0; i < n; i++) i]
      ..sort((a, b) =>
          (b - (n - 1) / 2).abs().compareTo((a - (n - 1) / 2).abs()));
    if (deeds >= Palm.stages.last) {
      _dates(canvas, top, crown, _part(deeds, 239, Palm.full * 1.0));
    }
    for (final i in order) {
      final side = n == 1 ? 0.0 : (i / (n - 1) - 0.5) * 2;
      // The outermost pair is the newest, and still short.
      final own = i == 0 || i == n - 1 ? newest : 1.0;
      _leaf(
        canvas,
        top,
        side * spread + sway * 0.05 * (1 + side.abs()),
        crown * (1 - 0.10 * side.abs()) * (0.35 + 0.65 * own),
        open,
        i.isEven,
        height,
      );
    }
  }

  void _seed(Canvas canvas, Offset foot, double height) {
    final at = foot + Offset(0, -height * 0.035);
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(-0.5);
    final body = Rect.fromCenter(
      center: Offset.zero,
      width: height * 0.13,
      height: height * 0.055,
    );
    canvas.drawOval(body, Paint()..color = _gold);
    canvas.drawLine(
      body.centerLeft + Offset(body.width * 0.18, 0),
      body.centerRight - Offset(body.width * 0.18, 0),
      Paint()
        ..strokeWidth = math.max(1, height * 0.006)
        ..strokeCap = StrokeCap.round
        ..color = _deep,
    );
    canvas.restore();
  }

  void _trunk(
    Canvas canvas,
    Offset foot,
    Offset top,
    double height,
    double rise,
  ) {
    final wide = height * (0.020 + 0.018 * rise);
    final bend = Offset(foot.dx - (top.dx - foot.dx) * 0.3,
        lerpDouble(foot.dy, top.dy, 0.45)!);
    Offset at(double t) =>
        foot * ((1 - t) * (1 - t)) + bend * (2 * t * (1 - t)) + top * (t * t);
    double half(double t) => wide * (1 - 0.35 * t) * (t < 0.08 ? 1.25 : 1);

    // Rows of old leaf stumps, like stitches, each a little chevron.
    final rows = math.max(3, ((foot.dy - top.dy) / (height * 0.026)).round());
    for (var i = 0; i < rows; i++) {
      final t = i / rows, next = (i + 1) / rows;
      final a = at(t), b = at(next);
      final w = half(t), v = half(next);
      final rise = (a.dy - b.dy) * 0.55;
      final stitch = Path()
        ..moveTo(a.dx - w, a.dy)
        ..lineTo(b.dx - v * 1.12, b.dy)
        ..lineTo(b.dx, b.dy + rise)
        ..lineTo(b.dx + v * 1.12, b.dy)
        ..lineTo(a.dx + w, a.dy)
        ..lineTo(a.dx, a.dy + rise)
        ..close();
      canvas.drawPath(
        stitch,
        Paint()..color = Color.lerp(_deep, _gold, i.isEven ? 0.85 : 0.35)!,
      );
    }
  }

  void _dates(Canvas canvas, Offset top, double crown, double ripe) {
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, crown * 0.014)
      ..color = _gold;
    for (final side in const [-1.0, 1.0, -0.35, 0.45]) {
      final hang = top +
          Offset(side * crown * 0.24, crown * (0.30 - 0.05 * side.abs()));
      canvas.drawPath(
        Path()
          ..moveTo(top.dx, top.dy)
          ..quadraticBezierTo(
              hang.dx, top.dy + crown * 0.02, hang.dx, hang.dy),
        stem,
      );
      final r = crown * 0.026 * (0.6 + 0.4 * ripe);
      for (var row = 0; row < 5; row++) {
        final across = const [2, 3, 3, 2, 1][row];
        for (var k = 0; k < across; k++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: hang +
                  Offset((k - (across - 1) / 2) * r * 2.1, row * r * 2.1),
              width: r * 2,
              height: r * 2.5,
            ),
            Paint()
              ..color = Color.lerp(
                const Color(0xFFE0A93F),
                const Color(0xFFB5532A),
                (row + k).isEven ? 0.25 : 0.75,
              )!,
          );
        }
      }
    }
  }

  /// One leaf: a bent rib with narrow leaflets on both sides. [turn] is the
  /// angle from straight up.
  void _leaf(
    Canvas canvas,
    Offset base,
    double turn,
    double length,
    double open,
    bool light,
    double height,
  ) {
    final out = Offset(math.sin(turn), -math.cos(turn));
    final sag = length * 0.42 * open * math.sin(turn.abs().clamp(0.0, 1.57));
    final tip = base + out * length + Offset(0, sag);
    final bend = base + out * (length * 0.62) - Offset(0, sag * 0.42);
    Offset at(double t) =>
        base * ((1 - t) * (1 - t)) + bend * (2 * t * (1 - t)) + tip * (t * t);

    final rib = light ? _light : _gold;
    final thin = math.max(0.7, height * 0.0042);
    final leaflet = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = thin * 1.25;
    final count = math.max(6, (length / math.max(height * 0.016, 1.8)).round());
    for (var i = 1; i <= count; i++) {
      final t = 0.10 + 0.90 * i / count;
      final p = at(t);
      final q = at(math.min(1, t + 0.02)) - at(math.max(0, t - 0.02));
      final along = q / math.max(q.distance, 0.001);
      final across = Offset(-along.dy, along.dx);
      // Longest just before the middle, nothing at the tip.
      final reach = length * 0.25 * math.sin(math.pi * math.pow(t, 0.75));
      for (final side in const [-1.0, 1.0]) {
        final end = p +
            along * (reach * 0.75) +
            across * (side * reach * 0.62) +
            Offset(0, reach * 0.22 * open);
        canvas.drawLine(
          p,
          end,
          leaflet..color = Color.lerp(_deep, rib, side < 0 ? 0.55 : 0.95)!,
        );
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(bend.dx, bend.dy, tip.dx, tip.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = thin * 1.7
        ..color = rib,
    );
  }

  @override
  bool shouldRepaint(PalmPainter old) =>
      old.deeds != deeds ||
      old.finished != finished ||
      old.sway != sway ||
      old.small != small ||
      old.today.length != today.length ||
      !old.today.containsAll(today);
}
