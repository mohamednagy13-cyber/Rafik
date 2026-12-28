import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/holy_places.dart' show LocalText;
import '../theme/app_themes.dart';

enum RiteDrawingKind { miqats, tawaf, sai }

const _blackStone = LocalText(
    ar: 'الحجر الأسود', en: 'Black Stone', ur: 'حجر اسود', id: 'Hajar Aswad');
const _yemeniCorner = LocalText(
    ar: 'الركن اليماني',
    en: 'Yemeni Corner',
    ur: 'رکنِ یمانی',
    id: 'Rukun Yamani');
const _hijr = LocalText(ar: 'الحِجر', en: 'Hijr', ur: 'حطیم', id: 'Hijr');
const _door = LocalText(ar: 'الباب', en: 'Door', ur: 'دروازہ', id: 'Pintu');
const _maqam = LocalText(
    ar: 'مقام إبراهيم',
    en: 'Maqam Ibrahim',
    ur: 'مقامِ ابراہیم',
    id: 'Maqam Ibrahim');
const _kaaba =
    LocalText(ar: 'الكعبة', en: 'Kaaba', ur: 'کعبہ', id: "Ka'bah");
const _start =
    LocalText(ar: 'ابدأ هنا', en: 'Start here', ur: 'یہاں سے شروع', id: 'Mulai');
const _safa = LocalText(ar: 'الصفا', en: 'Safa', ur: 'صفا', id: 'Shafa');
const _marwah =
    LocalText(ar: 'المروة', en: 'Marwah', ur: 'مروہ', id: 'Marwah');
const _makkah = LocalText(ar: 'مكة', en: 'Makkah', ur: 'مکہ', id: 'Makkah');

/// Name, bearing from Makkah in degrees, and the Ministry's distance in km.
const _miqats = [
  (
    name: LocalText(
        ar: 'ذو الحليفة',
        en: 'Dhul Hulayfah',
        ur: 'ذوالحلیفہ',
        id: 'Dzulhulaifah'),
    bearing: -5.0,
    km: 420,
  ),
  (
    name: LocalText(ar: 'الجحفة', en: 'Al-Juhfah', ur: 'جحفہ', id: 'Al-Juhfah'),
    bearing: -26.0,
    km: 187,
  ),
  (
    name:
        LocalText(ar: 'ذات عرق', en: 'Dhat Irq', ur: 'ذات عرق', id: 'Dzatu Irq'),
    bearing: 48.0,
    km: 92,
  ),
  (
    name: LocalText(
        ar: 'قرن المنازل',
        en: 'Qarn al-Manazil',
        ur: 'قرن المنازل',
        id: 'Qarnul Manazil'),
    bearing: 78.0,
    km: 94,
  ),
  (
    name: LocalText(ar: 'يلملم', en: 'Yalamlam', ur: 'یلملم', id: 'Yalamlam'),
    bearing: 177.0,
    km: 115,
  ),
];

/// A simple drawing of a rite, painted here so that it works offline. It shows
/// real places, so it is never mirrored in right-to-left languages. The walk
/// plays once, and again when touched.
class RiteDrawing extends StatefulWidget {
  final RiteDrawingKind kind;

  /// The drawing in words, also read out by a screen reader.
  final String caption;

  const RiteDrawing({super.key, required this.kind, required this.caption});

  @override
  State<RiteDrawing> createState() => _RiteDrawingState();
}

class _RiteDrawingState extends State<RiteDrawing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _walk;
  ScrollPosition? _scroll;
  bool _started = false;

  bool get _moves => widget.kind != RiteDrawingKind.miqats;

  @override
  void initState() {
    super.initState();
    // Made here, not on first use: the miqats never move, so first use would
    // be in dispose(), where a ticker can no longer be made.
    _walk = AnimationController(
      vsync: this,
      duration: widget.kind == RiteDrawingKind.sai
          ? const Duration(seconds: 9)
          : const Duration(seconds: 6),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !_moves) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _started = true;
      _walk.value = 1;
      return;
    }
    _scroll?.removeListener(_startWhenSeen);
    _scroll = Scrollable.maybeOf(context)?.position
      ?..addListener(_startWhenSeen);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startWhenSeen());
  }

  /// The walk plays once, so it waits until the drawing is on the screen.
  void _startWhenSeen() {
    if (_started || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final middle = box.localToGlobal(Offset(0, box.size.height / 2)).dy;
    if (middle < 0 || middle > MediaQuery.sizeOf(context).height) return;
    _started = true;
    _walk.forward();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_startWhenSeen);
    // A still drawing never made one, and it is too late to make it here.
    if (_moves) _walk.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final caption = widget.caption;
    final still = MediaQuery.disableAnimationsOf(context);
    final replays = _moves && !still;

    CustomPainter painter() => switch (widget.kind) {
          RiteDrawingKind.miqats => _MiqatPainter(tokens, lang),
          RiteDrawingKind.tawaf => _TawafPainter(tokens, lang, _walk),
          RiteDrawingKind.sai => _SaiPainter(tokens, lang, _walk),
        };

    return Semantics(
      image: true,
      button: replays,
      label: caption,
      hint: replays ? l10n.drawingReplay : null,
      onTap: replays ? () => _walk.forward(from: 0) : null,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: replays ? () => _walk.forward(from: 0) : null,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: AspectRatio(
                  aspectRatio: widget.kind == RiteDrawingKind.sai ? 1.35 : 1.08,
                  child: CustomPaint(painter: painter()),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            replays ? '$caption ${l10n.drawingReplay}.' : caption,
            style: TextStyle(
              fontSize: 13,
              height: 1.55,
              color: tokens.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

abstract class _RitePainter extends CustomPainter {
  final AppThemeTokens tokens;
  final AppLang lang;
  final Animation<double>? walk;

  _RitePainter(this.tokens, this.lang, [this.walk]) : super(repaint: walk);

  Paint line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint fill(Color color) => Paint()..color = color;

  /// Writes [text] with [at] on the given side of it, kept inside the drawing.
  void label(
    Canvas canvas,
    Size size,
    String text,
    Offset at, {
    Alignment anchor = Alignment.center,
    double fontSize = 12.5,
    Color? color,
    FontWeight weight = FontWeight.w700,
    double maxWidth = 120,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'NotoSansArabic',
          fontSize: fontSize,
          height: 1.25,
          fontWeight: weight,
          color: color ?? tokens.textPrimary,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: lang.direction,
    )..layout(maxWidth: maxWidth);
    final corner = at -
        Offset(
          painter.width * (anchor.x + 1) / 2,
          painter.height * (anchor.y + 1) / 2,
        );
    painter.paint(
      canvas,
      Offset(
        corner.dx.clamp(6, math.max(6, size.width - painter.width - 6)),
        corner.dy.clamp(4, math.max(4, size.height - painter.height - 4)),
      ),
    );
    painter.dispose();
  }

  void arrow(Canvas canvas, Offset tip, double angle, Color color,
      [double length = 7]) {
    final path = Path()
      ..moveTo(tip.dx + math.cos(angle + 2.5) * length,
          tip.dy + math.sin(angle + 2.5) * length)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(tip.dx + math.cos(angle - 2.5) * length,
          tip.dy + math.sin(angle - 2.5) * length);
    canvas.drawPath(path, line(color, 2.4));
  }

  void walker(Canvas canvas, Offset at) {
    canvas.drawCircle(at, 9, fill(tokens.surface));
    canvas.drawCircle(at, 7, fill(tokens.goldStrong));
    canvas.drawCircle(at, 2.6, fill(tokens.gold));
  }

  @override
  bool shouldRepaint(covariant _RitePainter old) =>
      old.tokens != tokens || old.lang != lang || old.walk != walk;
}

/// The Kaaba from above, turned so that its door faces right. The order of the
/// corners is the real one: Black Stone, then the door, then the Hijr.
class _TawafPainter extends _RitePainter {
  _TawafPainter(super.tokens, super.lang, super.walk);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.47, size.height * 0.5);
    final half = size.shortestSide * 0.155;
    final kaaba = Rect.fromCenter(
      center: center.translate(0, half * 0.45),
      width: half * 1.8,
      height: half * 2.1,
    );
    final stone = kaaba.bottomRight;
    final yemeni = kaaba.bottomLeft;

    final orbit = Rect.fromCenter(
      center: center,
      width: size.shortestSide * 0.70,
      height: size.shortestSide * 0.76,
    );
    Offset on(double angle) => Offset(
          orbit.center.dx + orbit.width / 2 * math.cos(angle),
          orbit.center.dy + orbit.height / 2 * math.sin(angle),
        );
    double angleTo(Offset corner) => math.atan2(
          (corner.dy - orbit.center.dy) / orbit.height,
          (corner.dx - orbit.center.dx) / orbit.width,
        );
    final startAngle = angleTo(stone);
    final yemeniAngle = angleTo(yemeni);

    // The way round, with the last side in sandstone: the dua "Rabbana atina".
    canvas.drawOval(orbit, line(tokens.borderStrong, 2.5));
    canvas.drawArc(orbit, startAngle, yemeniAngle - startAngle, false,
        line(tokens.gold, 4));
    for (final angle in [0.0, -math.pi / 2, math.pi]) {
      final tangent = math.atan2(
        -math.cos(angle) * orbit.height,
        math.sin(angle) * orbit.width,
      );
      arrow(canvas, on(angle), tangent, tokens.goldStrong, 9);
    }
    arrow(canvas, on(math.pi / 2), 0, tokens.goldStrong, 9);

    // The start line runs outwards from the Black Stone.
    canvas.drawLine(
      stone,
      Offset.lerp(stone, on(startAngle), 1.28)!,
      line(tokens.goldStrong, 3),
    );

    // The Hijr, a low curved wall that belongs to the Kaaba.
    final hijr = Path()
      ..moveTo(kaaba.left + 5, kaaba.top - 5)
      ..arcToPoint(
        Offset(kaaba.right - 5, kaaba.top - 5),
        radius: Radius.circular((kaaba.width - 10) / 2),
      );
    canvas.drawPath(hijr, fill(tokens.primarySurface));
    canvas.drawPath(hijr, line(tokens.goldStrong, 3.5));

    const cloth = Color(0xFF14181B);
    canvas.drawRect(kaaba, fill(cloth));
    canvas.drawRect(kaaba, line(tokens.gold, 1.6));
    final door = Rect.fromLTWH(
        kaaba.right - 3, kaaba.bottom - kaaba.height * 0.42, 6, 14);
    canvas.drawRect(door, fill(tokens.gold));
    canvas.drawCircle(stone, 6.5, fill(tokens.surface));
    canvas.drawCircle(stone, 5, fill(cloth));
    canvas.drawCircle(stone, 5, line(tokens.gold, 1.4));
    final maqam = Offset(kaaba.right + half * 0.62, door.center.dy - 6);
    canvas.drawCircle(maqam, 4.5, fill(tokens.gold));

    label(canvas, size, _kaaba.of(lang), kaaba.center, color: Colors.white);
    label(canvas, size, _hijr.of(lang),
        Offset(kaaba.center.dx, kaaba.top - half * 0.40),
        fontSize: 11.5);
    label(canvas, size, _blackStone.of(lang), stone.translate(-6, 6),
        anchor: Alignment.topRight, maxWidth: 90, fontSize: 11.5);
    final outside = Offset.lerp(yemeni, on(yemeniAngle), 1.3)!;
    canvas.drawLine(yemeni.translate(-3, 3), outside, line(tokens.gold, 1));
    label(canvas, size, _yemeniCorner.of(lang), outside.translate(-2, 0),
        anchor: Alignment.topRight, maxWidth: 60, fontSize: 11.5);
    label(canvas, size, _maqam.of(lang), Offset(orbit.right + 8, maqam.dy - 34),
        anchor: Alignment.centerLeft, maxWidth: 62, fontSize: 11.5);
    canvas.drawLine(maqam.translate(6, -2),
        Offset(orbit.right + 6, maqam.dy - 30), line(tokens.gold, 1));
    label(canvas, size, _door.of(lang), door.centerRight.translate(4, 12),
        anchor: Alignment.centerLeft, fontSize: 11.5);
    label(
      canvas,
      size,
      _start.of(lang),
      Offset.lerp(stone, on(startAngle), 1.38)!,
      anchor: Alignment.topLeft,
      color: tokens.goldStrong,
      weight: FontWeight.w800,
    );

    // Anticlockwise: angles on a screen grow clockwise, so this one falls.
    final turned = 2 * math.pi * Curves.easeInOut.transform(walk!.value);
    canvas.drawArc(orbit, startAngle, -turned, false,
        line(tokens.goldStrong.withValues(alpha: 0.75), 4));
    walker(canvas, on(startAngle - turned));
  }
}

/// Seven lines for seven laps, so that going and coming back count separately.
class _SaiPainter extends _RitePainter {
  _SaiPainter(super.tokens, super.lang, super.walk);

  static const _green = Color(0xFF2E9E5B);

  @override
  void paint(Canvas canvas, Size size) {
    const laps = 7;
    final left = size.width * 0.13;
    final right = size.width * 0.87;
    final top = size.height * 0.21;
    final gap = (size.height * 0.91 - top) / (laps - 1);

    // The green markers stand nearer to Safa.
    final markers = Rect.fromLTRB(
      left + (right - left) * 0.20,
      top - gap * 0.55,
      left + (right - left) * 0.40,
      top + gap * (laps - 0.45),
    );
    canvas.drawRect(markers, fill(_green.withValues(alpha: 0.16)));
    for (final x in [markers.left, markers.right]) {
      canvas.drawLine(
          Offset(x, markers.top), Offset(x, markers.bottom), line(_green, 2.5));
    }

    label(canvas, size, _safa.of(lang), Offset(left, size.height * 0.075),
        fontSize: 14, weight: FontWeight.w800);
    label(canvas, size, _marwah.of(lang), Offset(right, size.height * 0.075),
        fontSize: 14, weight: FontWeight.w800);

    final progress = walk!.value * laps;
    for (var i = 0; i < laps; i++) {
      final y = top + gap * i;
      final forward = i.isEven;
      final from = Offset(forward ? left : right, y);
      final to = Offset(forward ? right : left, y);
      canvas.drawLine(from, to, line(tokens.borderStrong, 2));
      final done = (progress - i).clamp(0.0, 1.0);
      if (done > 0) {
        canvas.drawLine(
            from, Offset.lerp(from, to, done)!, line(tokens.goldStrong, 3));
      }
      arrow(canvas, to, forward ? 0 : math.pi,
          done == 1 ? tokens.goldStrong : tokens.textSecondary);
      // The lap's number stands where the lap begins.
      canvas.drawCircle(from, 9.5,
          fill(done > 0 ? tokens.goldStrong : tokens.surfaceElevated));
      label(canvas, size, '${i + 1}', from.translate(0, 1.5),
          fontSize: 11.5,
          weight: FontWeight.w800,
          color: done > 0 ? tokens.surface : tokens.textPrimary);
    }

    final lap = math.min(progress.floor(), laps - 1);
    final along = (progress - lap).clamp(0.0, 1.0);
    final x = lap.isEven
        ? left + (right - left) * along
        : right - (right - left) * along;
    walker(canvas, Offset(x, top + gap * lap));
  }
}

/// The five miqats by their true direction from Makkah, distances compressed.
class _MiqatPainter extends _RitePainter {
  _MiqatPainter(super.tokens, super.lang);

  @override
  void paint(Canvas canvas, Size size) {
    final makkah = Offset(size.width * 0.42, size.height * 0.62);
    final unit = size.height * 0.52 / math.sqrt(420);

    canvas.drawCircle(
        makkah, size.shortestSide * 0.085, fill(tokens.primarySurface));
    final kaaba = Rect.fromCenter(center: makkah, width: 17, height: 17);

    for (final m in _miqats) {
      final angle = (m.bearing - 90) * math.pi / 180;
      final way = Offset(math.cos(angle), math.sin(angle));
      final at = makkah + way * math.sqrt(m.km) * unit;
      canvas.drawLine(
          at, makkah + way * 26, line(tokens.borderStrong, 2));
      arrow(canvas, makkah + way * 24, angle + math.pi, tokens.goldStrong);
      canvas.drawCircle(at, 6, fill(tokens.gold));
      canvas.drawCircle(at, 6, line(tokens.surface, 1.5));
      final (anchor, shift) = switch (m.bearing) {
        > 20 && < 120 => (Alignment.centerLeft, const Offset(11, 0)),
        < -20 => (Alignment.centerRight, const Offset(-11, 0)),
        > 120 => (Alignment.centerLeft, const Offset(11, 4)),
        _ => (Alignment.centerLeft, const Offset(11, 0)),
      };
      label(canvas, size, '${m.name.of(lang)}\n${m.km}', at + shift,
          anchor: anchor, maxWidth: 104);
    }

    canvas.drawRect(kaaba, fill(const Color(0xFF14181B)));
    canvas.drawLine(kaaba.topLeft.translate(0, 5),
        kaaba.topRight.translate(0, 5), line(tokens.gold, 2));
    label(canvas, size, _makkah.of(lang), makkah.translate(-22, 16),
        anchor: Alignment.centerRight,
        color: tokens.goldStrong,
        fontSize: 14,
        weight: FontWeight.w800);
  }
}
