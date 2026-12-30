import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_themes.dart';

/// Two squares crossed into an eight-point star, [r] from centre to tip.
void paintStar(Canvas canvas, Offset centre, double r, Paint paint) {
  final corner = Radius.circular(r * 0.08);
  final square = RRect.fromRectAndRadius(
    Rect.fromCircle(center: Offset.zero, radius: r * math.sqrt1_2),
    corner,
  );
  for (final turn in [0.0, math.pi / 4]) {
    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    canvas.rotate(turn);
    canvas.drawRRect(square, paint);
    canvas.restore();
  }
}

void paintStar(Canvas canvas, Offset centre, double r, Paint paint) =>
    _star(canvas, centre, r, paint);

/// The band between the header and the page: gold stars on black, as on the
/// Kaaba's cloth. It carries no lettering, on purpose.
class GoldBand extends StatelessWidget {
  static const height = 20.0;

  const GoldBand({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size(double.infinity, height),
        painter: _BandPainter(tokens.headerBg),
      ),
    );
  }
}

class _BandPainter extends CustomPainter {
  final Color cloth;

  const _BandPainter(this.cloth);

  static const _gold = Color(0xFFC99A4B);
  static const _light = Color(0xFFF5E0AE);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = cloth);
    final y = size.height / 2;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _gold;
    const step = 42.0;
    // A star at the middle, whatever the width.
    final count = (size.width / 2 / step).ceil();
    for (var i = -count; i <= count; i++) {
      final c = Offset(size.width / 2 + i * step, y);
      paintStar(canvas, c, 7.4, line);
      canvas.drawCircle(c, 1.7, Paint()..color = _light);
      final from = c.dx + 9.5;
      final to = c.dx + step - 9.5;
      canvas.drawPath(
        Path()
          ..moveTo(from, y)
          ..lineTo((from + to) / 2, y - 3.6)
          ..lineTo(to, y)
          ..lineTo((from + to) / 2, y + 3.6)
          ..close(),
        line,
      );
    }
    final edge = Paint()..color = _gold;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 1.4), edge);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - 1.4, size.width, 1.4),
      edge,
    );
  }

  @override
  bool shouldRepaint(covariant _BandPainter old) => old.cloth != cloth;
}

/// An icon or a number on an eight-point star.
class StarPlate extends StatelessWidget {
  final double size;
  final Widget child;

  /// Only the outline, for rows where a filled star would be too heavy.
  final bool outlined;

  /// Instead of the usual tint.
  final Color? fill;

  const StarPlate({
    super.key,
    this.size = 50,
    this.outlined = false,
    this.fill,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return CustomPaint(
      painter: _PlatePainter(
        outlined ? null : fill ?? tokens.primarySurface,
        tokens.gold,
      ),
      child: SizedBox.square(dimension: size, child: Center(child: child)),
    );
  }
}

class _PlatePainter extends CustomPainter {
  final Color? fill;
  final Color line;

  const _PlatePainter(this.fill, this.line);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 0.5;
    if (fill case final fill?) paintStar(canvas, c, r, Paint()..color = fill);
    paintStar(
      canvas,
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = line.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant _PlatePainter old) =>
      old.fill != fill || old.line != line;
}

/// A choice between a few views on the black header, the open one gilded.
class GiltSwitch<T> extends StatelessWidget {
  final T value;
  final List<({T value, String label, IconData? icon, bool enabled})> options;
  final ValueChanged<T> onChanged;

  const GiltSwitch({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.headerSurface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: _choice(tokens, option, chosen: option.value == value),
            ),
        ],
      ),
    );
  }

  Widget _choice(
    AppThemeTokens tokens,
    ({T value, String label, IconData? icon, bool enabled}) option, {
    required bool chosen,
  }) {
    final color = chosen
        ? Gilt.ink
        : tokens.onHeader.withValues(alpha: option.enabled ? 1 : 0.45);
    return Semantics(
      button: true,
      selected: chosen,
      enabled: option.enabled,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            gradient: chosen ? Gilt.gradient : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: option.enabled && !chosen
                ? () => onChanged(option.value)
                : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (option.icon case final icon?) ...[
                      Icon(icon, size: 18, color: color),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        option.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The gilded button on dark cloth.
class GiltButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const GiltButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          gradient: Gilt.gradient,
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: Gilt.ink),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Gilt.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
