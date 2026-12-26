import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bespoke architectural vector icons for Rafik's 5-tab Material 3 bottom bar.
/// Designed on a crisp 24x24 optical grid with clean stroked outlines when
/// unselected and two-tone Haram-teal + warm sandstone fills when selected.
enum RafikNavIconKind {
  /// Sun rising over the horizon for Today.
  today,

  /// Cupped praying hands for Duas & Adhkar.
  duas,

  /// Open Mushaf resting on a classic wooden Rahl stand for Holy Quran.
  quran,

  /// Holy Mosque (Al-Masjid al-Haram): Kaaba with Kiswah band framed by
  /// twin Haram minarets and sanctuary arch for Umrah & Hajj Guide.
  holyMosque,

  /// 7-bead Tasbih / Tawaf lap ring with sandstone focal bead for Counter.
  counter,

  /// Architectural Qibla Mihrab compass with directional needle.
  qibla,
}

class RafikNavIcon extends StatelessWidget {
  final RafikNavIconKind kind;
  final bool selected;
  final Color color;
  final Color accentColor;
  final double size;

  const RafikNavIcon({
    super.key,
    required this.kind,
    required this.selected,
    required this.color,
    required this.accentColor,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RafikNavIconPainter(
          kind: kind,
          selected: selected,
          color: color,
          accentColor: accentColor,
        ),
      ),
    );
  }
}

class _RafikNavIconPainter extends CustomPainter {
  final RafikNavIconKind kind;
  final bool selected;
  final Color color;
  final Color accentColor;

  _RafikNavIconPainter({
    required this.kind,
    required this.selected,
    required this.color,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    switch (kind) {
      case RafikNavIconKind.today:
        _paintToday(canvas);
        break;
      case RafikNavIconKind.duas:
        _paintDuas(canvas);
        break;
      case RafikNavIconKind.quran:
        _paintQuran(canvas);
        break;
      case RafikNavIconKind.holyMosque:
        _paintHolyMosque(canvas);
        break;
      case RafikNavIconKind.counter:
        _paintCounter(canvas);
        break;
      case RafikNavIconKind.qibla:
        _paintQibla(canvas);
        break;
    }

    canvas.restore();
  }

  Paint _stroke(Color c, {double width = 1.7}) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _fill(Color c) => Paint()
    ..color = c
    ..style = PaintingStyle.fill;

  /// Sun rising over the horizon (Today)
  void _paintToday(Canvas canvas) {
    final line = _stroke(color, width: selected ? 1.8 : 1.65);
    const sun = Rect.fromLTWH(7.4, 11.4, 9.2, 9.2);
    canvas.drawArc(
      sun,
      math.pi,
      math.pi,
      false,
      selected ? _fill(accentColor) : line,
    );
    if (selected) canvas.drawArc(sun, math.pi, math.pi, false, line);
    canvas.drawLine(const Offset(2.8, 16.0), const Offset(21.2, 16.0), line);
    canvas.drawLine(const Offset(7.0, 19.6), const Offset(17.0, 19.6), line);

    // Five rays, one for each prayer.
    for (var i = 0; i < 5; i++) {
      final angle = math.pi + math.pi * (i + 0.5) / 5;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        sun.center + direction * 7.4,
        sun.center + direction * 9.6,
        line,
      );
    }
  }

  /// 1. Cupped Supplication Hands (Duas)
  void _paintDuas(Canvas canvas) {
    // Left cupped palm
    final leftHand = Path()
      ..moveTo(11.3, 19.2)
      ..lineTo(11.3, 10.6)
      ..cubicTo(11.3, 8.6, 9.6, 7.6, 8.7, 9.0)
      ..lineTo(6.3, 12.6)
      ..cubicTo(4.7, 15.0, 5.2, 18.6, 8.4, 19.8)
      ..lineTo(11.3, 19.2)
      ..close();

    // Right cupped palm (mirrored)
    final rightHand = Path()
      ..moveTo(12.7, 19.2)
      ..lineTo(12.7, 10.6)
      ..cubicTo(12.7, 8.6, 14.4, 7.6, 15.3, 9.0)
      ..lineTo(17.7, 12.6)
      ..cubicTo(19.3, 15.0, 18.8, 18.6, 15.6, 19.8)
      ..lineTo(12.7, 19.2)
      ..close();

    if (selected) {
      canvas.drawPath(leftHand, _fill(color.withValues(alpha: 0.16)));
      canvas.drawPath(rightHand, _fill(color.withValues(alpha: 0.16)));
    }
    canvas.drawPath(leftHand, _stroke(color, width: selected ? 1.8 : 1.65));
    canvas.drawPath(rightHand, _stroke(color, width: selected ? 1.8 : 1.65));

    // Subtle light rays above cupped palms
    final rayPaint = _stroke(selected ? accentColor : color, width: 1.5);
    canvas.drawLine(const Offset(12.0, 3.6), const Offset(12.0, 5.8), rayPaint);
    canvas.drawLine(const Offset(8.2, 4.9), const Offset(9.3, 6.4), rayPaint);
    canvas.drawLine(
      const Offset(15.8, 4.9),
      const Offset(14.7, 6.4),
      rayPaint,
    );
  }

  /// 2. Open Mushaf on Classic Wooden Rahl Stand (Quran)
  void _paintQuran(Canvas canvas) {
    // Open book left & right pages resting in a V-spread
    final leftPage = Path()
      ..moveTo(12.0, 14.2)
      ..lineTo(4.0, 10.8)
      ..lineTo(4.0, 5.4)
      ..quadraticBezierTo(8.2, 6.2, 12.0, 8.6)
      ..close();

    final rightPage = Path()
      ..moveTo(12.0, 14.2)
      ..lineTo(20.0, 10.8)
      ..lineTo(20.0, 5.4)
      ..quadraticBezierTo(15.8, 6.2, 12.0, 8.6)
      ..close();

    if (selected) {
      canvas.drawPath(leftPage, _fill(color.withValues(alpha: 0.16)));
      canvas.drawPath(rightPage, _fill(color.withValues(alpha: 0.16)));
    }
    canvas.drawPath(leftPage, _stroke(color, width: selected ? 1.75 : 1.6));
    canvas.drawPath(rightPage, _stroke(color, width: selected ? 1.75 : 1.6));

    // Classic crossed wooden Rahl legs beneath the spine
    final rahlPaint = _stroke(selected ? accentColor : color, width: 1.7);
    canvas.drawLine(const Offset(8.5, 13.0), const Offset(16.8, 20.0), rahlPaint);
    canvas.drawLine(
      const Offset(15.5, 13.0),
      const Offset(7.2, 20.0),
      rahlPaint,
    );

    // Delicate script line hints on the pages
    final linePaint = _stroke(color.withValues(alpha: 0.7), width: 1.2);
    canvas.drawLine(const Offset(6.2, 8.2), const Offset(9.8, 9.6), linePaint);
    canvas.drawLine(
      const Offset(17.8, 8.2),
      const Offset(14.2, 9.6),
      linePaint,
    );
  }

  /// 3. Holy Mosque / Al-Masjid al-Haram (Kaaba + Twin Minarets & Arch)
  void _paintHolyMosque(Canvas canvas) {
    final sPaint = _stroke(color, width: selected ? 1.7 : 1.55);

    // Twin slender Haram minarets flanking the Kaaba
    // Left minaret
    canvas.drawLine(const Offset(4.4, 20.2), const Offset(4.4, 8.2), sPaint);
    canvas.drawLine(const Offset(4.4, 8.2), const Offset(4.4, 5.8), sPaint);
    canvas.drawLine(const Offset(3.2, 9.6), const Offset(5.6, 9.6), sPaint);
    canvas.drawCircle(
      const Offset(4.4, 5.2),
      0.85,
      _fill(selected ? accentColor : color),
    );

    // Right minaret
    canvas.drawLine(const Offset(19.6, 20.2), const Offset(19.6, 8.2), sPaint);
    canvas.drawLine(const Offset(19.6, 8.2), const Offset(19.6, 5.8), sPaint);
    canvas.drawLine(const Offset(18.4, 9.6), const Offset(20.8, 9.6), sPaint);
    canvas.drawCircle(
      const Offset(19.6, 5.2),
      0.85,
      _fill(selected ? accentColor : color),
    );

    // Subtle Haram sanctuary arch behind the Kaaba
    final arch = Path()
      ..moveTo(4.4, 13.8)
      ..quadraticBezierTo(12.0, 2.2, 19.6, 13.8);
    canvas.drawPath(
      arch,
      _stroke(color.withValues(alpha: selected ? 0.55 : 0.45), width: 1.3),
    );

    // Central Kaaba cube in foreground
    final kaabaRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(7.6, 10.6, 8.8, 9.6),
      const Radius.circular(1.4),
    );
    if (selected) {
      canvas.drawRRect(kaabaRect, _fill(color));
      // Iconic horizontal golden/sandstone Kiswah belt
      canvas.drawLine(
        const Offset(8.2, 13.8),
        const Offset(15.8, 13.8),
        _stroke(accentColor, width: 1.85),
      );
      // Small Kaaba door detail
      canvas.drawRect(
        const Rect.fromLTWH(11.1, 16.0, 1.8, 2.5),
        _fill(accentColor),
      );
    } else {
      canvas.drawRRect(kaabaRect, _stroke(color, width: 1.7));
      // Kiswah belt hairline
      canvas.drawLine(
        const Offset(7.8, 13.8),
        const Offset(16.2, 13.8),
        _stroke(color, width: 1.45),
      );
    }

    // Ground marble plinth connecting minarets and Kaaba
    canvas.drawLine(const Offset(2.6, 20.2), const Offset(21.4, 20.2), sPaint);
  }

  /// 4. Tasbih / 7-Lap Bead Ring (Counter)
  void _paintCounter(Canvas canvas) {
    const center = Offset(12.0, 12.6);
    const radius = 7.4;
    const beadCount = 7;

    // Subtle connecting cord
    canvas.drawCircle(
      center,
      radius,
      _stroke(color.withValues(alpha: 0.35), width: 1.15),
    );

    // 7 crisp beads representing 7 Tawaf/Sa'i/Jamarat laps & Tasbih
    for (int i = 0; i < beadCount; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / beadCount);
      final pos = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final isFocal = i == 0;
      final r = isFocal ? 2.45 : 1.75;

      if (isFocal) {
        canvas.drawCircle(
          pos,
          r,
          selected ? _fill(accentColor) : _stroke(color, width: 1.7),
        );
        // Tiny tassel crown above the imam bead
        canvas.drawLine(
          const Offset(12.0, 2.6),
          const Offset(12.0, 3.8),
          _stroke(selected ? accentColor : color, width: 1.6),
        );
      } else {
        if (selected) {
          canvas.drawCircle(pos, r, _fill(color));
        } else {
          canvas.drawCircle(pos, r, _fill(color.withValues(alpha: 0.10)));
          canvas.drawCircle(pos, r, _stroke(color, width: 1.55));
        }
      }
    }
  }

  /// 5. Qibla Mihrab Compass (Prayer & Qibla)
  void _paintQibla(Canvas canvas) {
    const center = Offset(12.0, 12.0);
    const radius = 8.8;

    // Outer compass dial
    if (selected) {
      canvas.drawCircle(center, radius, _fill(color.withValues(alpha: 0.12)));
    }
    canvas.drawCircle(
      center,
      radius,
      _stroke(color, width: selected ? 1.8 : 1.65),
    );

    // Cardinal ticks
    final tickPaint = _stroke(color.withValues(alpha: 0.6), width: 1.3);
    canvas.drawLine(const Offset(12.0, 4.4), const Offset(12.0, 5.7), tickPaint);
    canvas.drawLine(
      const Offset(12.0, 18.3),
      const Offset(12.0, 19.6),
      tickPaint,
    );
    canvas.drawLine(const Offset(4.4, 12.0), const Offset(5.7, 12.0), tickPaint);
    canvas.drawLine(
      const Offset(18.3, 12.0),
      const Offset(19.6, 12.0),
      tickPaint,
    );

    // Angled Qibla diamond needle pointing NE (toward Makkah)
    final topHalf = Path()
      ..moveTo(16.4, 7.6)
      ..lineTo(13.5, 13.5)
      ..lineTo(10.5, 10.5)
      ..close();
    final bottomHalf = Path()
      ..moveTo(7.6, 16.4)
      ..lineTo(13.5, 13.5)
      ..lineTo(10.5, 10.5)
      ..close();

    canvas.drawPath(topHalf, _fill(selected ? accentColor : color));
    if (selected) {
      canvas.drawPath(bottomHalf, _fill(color.withValues(alpha: 0.35)));
    }
    canvas.drawPath(bottomHalf, _stroke(color, width: 1.35));
    canvas.drawCircle(center, 1.0, _fill(Colors.white));
  }

  @override
  bool shouldRepaint(covariant _RafikNavIconPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.selected != selected ||
      oldDelegate.color != color ||
      oldDelegate.accentColor != accentColor;
}
