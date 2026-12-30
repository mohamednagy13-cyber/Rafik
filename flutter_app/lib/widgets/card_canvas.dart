import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Bidi;

import '../l10n/app_lang.dart';
import '../models/card_backdrop.dart';
import '../theme/app_themes.dart';
import 'ornament.dart';

enum CardShape { square, story, lockScreen }

/// The words on a card, from the top down.
class CardContent {
  /// Arabic: the ayah, or a greeting's headline.
  final String main;

  /// The font of [main] at a size, without its colour.
  final TextStyle Function(double size) mainStyle;

  /// The meaning or the message, in [bodyLang].
  final String? body;
  final AppLang bodyLang;

  /// In gold: the place of the ayah, or the sender's name.
  final String? title;

  /// Who published [body]. Shown only with it.
  final String? credit;

  const CardContent({
    required this.main,
    required this.mainStyle,
    this.body,
    required this.bodyLang,
    this.title,
    this.credit,
  });
}

/// How large the text of a card is and how tall that makes the card, in units
/// of a card [width] wide. No text is ever cut: it is made smaller, then a
/// card for sharing grows. A lock screen can't grow.
class CardLayout {
  static const width = 360.0;
  static const smallest = 0.58;
  static const largest = 1.5;

  static const _side = 34.0;
  static const _textWidth = width - 2 * _side;

  /// Above the text, for the star, and below it, for the app's name.
  static const _top = 58.0;
  static const _bottom = 56.0;

  /// The parts of a lock screen that stay clear for the clock above and the
  /// phone's own buttons below.
  static const _lockTop = 0.34;
  static const _lockBottom = 0.16;

  static const _steps = 32;

  final double scale;
  final double height;

  /// Whether the meaning or message is on the card.
  final bool body;

  const CardLayout._(this.scale, this.height, this.body);

  /// The layout with the text at [wanted] or as near below it as fits. Null
  /// when the text is too long for a lock screen even alone. [lockAspect] is
  /// the phone's height over its width.
  static CardLayout? fit(
    CardContent content,
    CardShape shape, {
    required double lockAspect,
    required double wanted,
  }) {
    final height = switch (shape) {
      CardShape.square => width,
      CardShape.story => width * 16 / 9,
      CardShape.lockScreen => width * lockAspect,
    };
    final room = shape == CardShape.lockScreen
        ? height * (1 - _lockTop - _lockBottom)
        : height - _top - _bottom;
    final hasBody = content.body != null;

    for (final body in [if (hasBody) true, false]) {
      if (_measure(content, smallest, body) <= room) {
        return CardLayout._(
          _largestFitting(content, body, room, wanted),
          height,
          body,
        );
      }
      if (shape != CardShape.lockScreen) {
        final text = _measure(content, smallest, body);
        return CardLayout._(smallest, _top + text + _bottom, body);
      }
    }
    return null;
  }

  static double _largestFitting(
    CardContent content,
    bool body,
    double room,
    double wanted,
  ) {
    if (_measure(content, wanted, body) <= room) return wanted;
    // Steps from the smallest, which fits, to the wanted, which does not.
    var low = 0, high = _steps;
    double at(int step) => smallest + (wanted - smallest) * step / _steps;
    while (high - low > 1) {
      final middle = (low + high) ~/ 2;
      if (_measure(content, at(middle), body) <= room) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return at(low);
  }

  static double _measure(CardContent content, double scale, bool body) {
    var height = 0.0;
    for (final line in _lines(content, scale, body)) {
      final painter = TextPainter(
        text: TextSpan(text: line.text, style: line.style, locale: line.locale),
        textAlign: TextAlign.center,
        textDirection: line.direction,
        locale: line.locale,
      )..layout(maxWidth: _textWidth);
      height += line.gap + painter.height.ceilToDouble();
      painter.dispose();
    }
    return height;
  }
}

typedef _Line = ({
  String text,
  TextStyle style,
  TextDirection direction,
  Locale? locale,
  double gap,
  bool gold,
});

TextDirection _direction(String text) =>
    Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;

/// The same lines are measured and drawn.
List<_Line> _lines(CardContent content, double scale, bool body) {
  TextStyle plain(double size, double height, [FontWeight? weight]) =>
      TextStyle(
        fontFamily: 'NotoSansArabic',
        fontSize: size,
        height: height,
        fontWeight: weight ?? FontWeight.w500,
      );
  return [
    (
      text: content.main,
      style: content.mainStyle(30 * scale),
      direction: TextDirection.rtl,
      locale: const Locale('ar'),
      gap: 0,
      gold: false,
    ),
    if (body)
      if (content.body case final text?)
        (
          text: text,
          style: plain(
            math.max(11, 15 * scale),
            content.bodyLang.isRtl ? 1.85 : 1.5,
          ),
          direction: _direction(text),
          locale: content.bodyLang.locale,
          gap: 10,
          gold: false,
        ),
    if (content.title case final text?)
      (
        text: text,
        style: plain(math.max(12, 14 * scale), 1.5, FontWeight.w700),
        direction: _direction(text),
        locale: content.bodyLang.locale,
        gap: 12,
        gold: true,
      ),
    if (body && content.body != null)
      if (content.credit case final text?)
        (
          text: text,
          style: plain(10.5, 1.5),
          direction: _direction(text),
          locale: content.bodyLang.locale,
          gap: 2,
          gold: false,
        ),
  ];
}

/// The card itself, [CardLayout.width] wide whatever the phone and its text
/// size, so that the picture is the same everywhere.
class CardCanvas extends StatelessWidget {
  final CardContent content;
  final CardLayout layout;
  final CardShape shape;
  final CardBackdrop backdrop;

  const CardCanvas({
    super.key,
    required this.content,
    required this.layout,
    required this.shape,
    required this.backdrop,
  });

  @override
  Widget build(BuildContext context) {
    final lock = shape == CardShape.lockScreen;
    final ink = backdrop.light ? const Color(0xFF17130D) : Colors.white;
    final gold = backdrop.light ? const Color(0xFF80591A) : Gilt.onClothGold;
    return MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.noScaling, boldText: false),
      child: SizedBox(
        width: CardLayout.width,
        height: layout.height,
        child: DefaultTextStyle(
          style: const TextStyle(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CardGround(backdrop: backdrop),
              if (!lock) CustomPaint(painter: _FramePainter(gold: gold)),
              if (!lock)
                Positioned(
                  left: CardLayout._side,
                  right: CardLayout._side,
                  bottom: 24,
                  height: 16,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.shareBrand,
                      style: TextStyle(
                        fontFamily: 'NotoSansArabic',
                        fontSize: 10.5,
                        height: 1.4,
                        color: ink.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: CardLayout._side,
                right: CardLayout._side,
                top: lock
                    ? layout.height * CardLayout._lockTop
                    : CardLayout._top,
                bottom: lock
                    ? layout.height * CardLayout._lockBottom
                    : CardLayout._bottom,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final line in _lines(
                      content,
                      layout.scale,
                      layout.body,
                    ))
                      Padding(
                        padding: EdgeInsets.only(top: line.gap),
                        child: Text(
                          line.text,
                          textAlign: TextAlign.center,
                          textDirection: line.direction,
                          locale: line.locale,
                          style: line.style.copyWith(
                            color: line.gold ? gold : ink,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The ground of a card without its words.
class CardGround extends StatelessWidget {
  final CardBackdrop backdrop;

  /// Decodes the photograph no wider than this, for small copies.
  final int? cacheWidth;

  const CardGround({super.key, required this.backdrop, this.cacheWidth});

  @override
  Widget build(BuildContext context) {
    final asset = backdrop.asset;
    if (asset == null) {
      return CustomPaint(
        painter: backdrop.light
            ? const _MarblePainter()
            : const _ClothPainter(),
        child: const SizedBox.expand(),
      );
    }
    final image = AssetImage(asset);
    // Bright and busy just where the words stand.
    final shade =
        backdrop == CardBackdrop.lanterns || backdrop == CardBackdrop.kaaba
        ? const Color(0xB8000000)
        : const Color(0x94000000);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1813),
        image: DecorationImage(
          image: ResizeImage.resizeIfNeeded(cacheWidth, null, image),
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          onError: (_, _) {},
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0x73000000), shade, shade],
            stops: const [0, 0.35, 1],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// A thin gold frame, parted at the top by the eight-point star.
class _FramePainter extends CustomPainter {
  final Color gold;

  const _FramePainter({required this.gold});

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = gold.withValues(alpha: 0.75);
    const inset = 14.0, gap = 20.0;
    final middle = size.width / 2;
    canvas.drawPath(
      Path()
        ..moveTo(middle - gap, inset)
        ..lineTo(inset, inset)
        ..lineTo(inset, size.height - inset)
        ..lineTo(size.width - inset, size.height - inset)
        ..lineTo(size.width - inset, inset)
        ..lineTo(middle + gap, inset),
      line,
    );
    final centre = Offset(middle, inset + 8);
    paintStar(canvas, centre, 13, line);
    canvas.drawCircle(centre, 2.6, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant _FramePainter old) => old.gold != gold;
}

class _ClothPainter extends CustomPainter {
  const _ClothPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.clipRect(area);
    canvas.drawRect(
      area,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.35),
          radius: 1.1,
          colors: [Color(0xFF33291A), Color(0xFF100D08)],
        ).createShader(area),
    );
    // The weave of the cloth: stars barely lighter than the black.
    final weave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width / 450
      ..color = const Color(0x12F0D59B);
    final step = size.width / 6;
    for (var row = 0; row * step < size.height + step; row++) {
      for (var i = 0; i <= 6; i++) {
        paintStar(
          canvas,
          Offset((i + (row.isOdd ? 0.5 : 0)) * step, row * step),
          step * 0.42,
          weave,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ClothPainter old) => false;
}

class _MarblePainter extends CustomPainter {
  const _MarblePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.clipRect(area);
    canvas.drawRect(
      area,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBFAF7), Color(0xFFEFECE5), Color(0xFFF8F6F2)],
        ).createShader(area),
    );
    // Always the same veins: the picture must not change between two looks.
    final random = math.Random(7);
    final unit = size.width;
    final count = (size.height / unit * 5).ceil();
    for (var i = 0; i < count; i++) {
      var x = -0.1 * unit;
      var y = (i + random.nextDouble()) * size.height / count;
      final path = Path()..moveTo(x, y);
      while (x < unit * 1.1) {
        final dx = unit * (0.12 + random.nextDouble() * 0.16);
        final dy = unit * (random.nextDouble() * 0.2 - 0.13);
        path.quadraticBezierTo(x + dx * 0.4, y + dy * 1.3, x + dx, y + dy);
        x += dx;
        y += dy;
      }
      for (final (width, alpha) in [(0.045, 0x0B), (0.004, 0x24)]) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = unit * width
            ..color = const Color(0xFF6E675B).withAlpha(alpha),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MarblePainter old) => false;
}
