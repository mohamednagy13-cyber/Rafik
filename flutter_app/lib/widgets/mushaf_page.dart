import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../l10n/app_lang.dart';
import '../models/mushaf.dart';
import '../models/quran.dart';
import '../theme/app_themes.dart';

/// What the reader has marked, and what is being recited.
class MushafMarks {
  final AyahRef? playing;
  final int? bookmark;
  final List<int> saved;

  const MushafMarks({this.playing, this.bookmark, this.saved = const []});
}

/// One page of the mushaf, its lines filled from edge to edge as in print.
/// The letters take the size that fits the width; where the height is short,
/// as on a phone held sideways, the page scrolls.
class MushafPage extends StatelessWidget {
  final Mushaf mushaf;
  final int number;
  final MushafMarks marks;
  final void Function(AyahRef ayah) onTapAyah;
  final VoidCallback onTapNumber;

  const MushafPage({
    super.key,
    required this.mushaf,
    required this.number,
    required this.marks,
    required this.onTapAyah,
    required this.onTapNumber,
  });

  static const double _strip = 34;
  static const double _side = 12;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final quran = mushaf.quran;
    final first = quran.pageStart(number);
    final small = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: tokens.textSecondary,
    );

    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxHeight - _strip - 48;
        // On a wide screen the page keeps the shape it has on paper.
        final width = math.min(
          box.maxWidth - 2 * _side,
          math.max(560.0, room / 15 / _Sheet.leading * _Sheet.ems),
        );
        final height = math.max(room, width / _Sheet.ems * _Sheet.leading * 15);
        return SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  SizedBox(
                    height: _strip,
                    child: Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        Expanded(
                          child: Text(
                            quran.sura(quran.ref(first).sura).name(lang),
                            textAlign: TextAlign.right,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                        ),
                        Text(l10n.juzN(quran.juzOf(first)), style: small),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: width,
                    height: height,
                    child: _Sheet(
                      mushaf: mushaf,
                      number: number,
                      size: Size(width, height),
                      marks: marks,
                      tokens: tokens,
                      onTapAyah: onTapAyah,
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: '${l10n.pageN(number)}. ${l10n.goToPage}',
                    excludeSemantics: true,
                    onTap: onTapNumber,
                    child: InkWell(
                      onTap: onTapNumber,
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 96,
                        height: 48,
                        child: Center(
                          child: Text(
                            lang.isRtl ? arabicNumber(number) : '$number',
                            style: small.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: tokens.goldStrong,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

String arabicNumber(int n) =>
    '$n'.split('').map((d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();

/// The width each justified line of a page takes, set on a sheet [width] wide.
@visibleForTesting
List<double> mushafLineWidths(
  Mushaf mushaf,
  int page,
  double width,
  AppThemeTokens tokens,
) => [
  for (final line in mushaf.page(page))
    if (line is TextLine && line.width == null)
      _SetLine.of(
        line,
        Rect.fromLTWH(0, 0, width, 40),
        width / _Sheet.ems,
        tokens,
        mushaf.quran,
      ).width,
];

/// The 15 lines. Set once for a size and theme, then only painted.
class _Sheet extends StatefulWidget {
  /// Width of a line in letter sizes, and the least height of one: the
  /// proportions of the printed page.
  static const double ems = 17;
  static const double leading = 1.72;

  final Mushaf mushaf;
  final int number;
  final Size size;
  final MushafMarks marks;
  final AppThemeTokens tokens;
  final void Function(AyahRef ayah) onTapAyah;

  const _Sheet({
    required this.mushaf,
    required this.number,
    required this.size,
    required this.marks,
    required this.tokens,
    required this.onTapAyah,
  });

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  List<_SetLine> _lines = const [];

  @override
  void initState() {
    super.initState();
    _set();
  }

  @override
  void didUpdateWidget(_Sheet old) {
    super.didUpdateWidget(old);
    if (old.size != widget.size ||
        old.tokens != widget.tokens ||
        old.number != widget.number) {
      _set();
    }
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  void _clear() {
    for (final line in _lines) {
      line.painter.dispose();
    }
  }

  void _set() {
    _clear();
    final page = widget.mushaf.page(widget.number);
    final row = widget.size.height / 15;
    final em = widget.size.width / _Sheet.ems;
    // The first two pages have eight lines, in the middle.
    final top = (15 - page.length) * row / 2;
    _lines = [
      for (final (i, line) in page.indexed)
        _SetLine.of(
          line,
          Rect.fromLTWH(0, top + i * row, widget.size.width, row),
          em,
          widget.tokens,
          widget.mushaf.quran,
        ),
    ];
  }

  void _tap(TapUpDetails details) {
    final at = details.localPosition;
    _SetLine? near;
    for (final line in _lines) {
      if (line.source is! TextLine) continue;
      if (near == null ||
          (line.row.center.dy - at.dy).abs() <
              (near.row.center.dy - at.dy).abs()) {
        near = line;
      }
    }
    final index = near?.ayahAt(at);
    if (index != null) widget.onTapAyah(widget.mushaf.quran.ref(index));
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTapUp: _tap,
    child: CustomPaint(
      size: widget.size,
      painter: _SheetPainter(
        lines: _lines,
        marks: widget.marks,
        tokens: widget.tokens,
        quran: widget.mushaf.quran,
        onTapAyah: widget.onTapAyah,
      ),
    ),
  );
}

/// A line set to its width.
class _SetLine {
  final MushafLine source;
  final Rect row;
  final TextPainter painter;

  /// How far the letters are drawn wider or narrower than designed.
  final double scale;
  final double em;

  _SetLine(this.source, this.row, this.painter, this.scale, this.em);

  static const _baseline = 0.62;

  /// Room between words beyond the font's own narrow space, in letter sizes.
  static const _apart = 0.07;

  /// Reads the whole line right to left, the numbers in the ayah signs too.
  /// Without it Flutter leaves the spaces beside a sign out when it widens
  /// the gaps between words. Offsets in the painter are one further on.
  static const _rightToLeft = '\u202e';

  double get width => painter.width * scale;

  /// Left edge and baseline of the text.
  Offset get origin =>
      Offset(row.center.dx - width / 2, row.top + row.height * _baseline);

  factory _SetLine.of(
    MushafLine line,
    Rect row,
    double em,
    AppThemeTokens tokens,
    Quran quran,
  ) {
    TextPainter lay(InlineSpan span) =>
        TextPainter(text: span, textDirection: TextDirection.rtl, maxLines: 1)
          ..layout();

    if (line is SuraLine) {
      return _SetLine(
        line,
        row,
        lay(
          TextSpan(
            text: 'سورة ${quran.sura(line.sura).nameArabic}',
            style: AppThemes.duaTextStyle(
              tokens,
              em * 1.02,
            ).copyWith(fontWeight: FontWeight.w700, height: 1),
          ),
        ),
        1,
        em,
      );
    }

    final style = TextStyle(
      fontFamily: Mushaf.fontFamily,
      fontSize: em,
      color: tokens.textDua,
    );
    if (line is BasmalaLine) {
      return _SetLine(
        line,
        row,
        lay(
          TextSpan(
            text: line.text,
            style: style.copyWith(wordSpacing: em * _apart),
          ),
        ),
        1,
        em,
      );
    }

    line as TextLine;
    final full = row.width * (line.width ?? 1);
    TextPainter set(String? feature, {double space = 0}) => lay(
      TextSpan(
        style: style.copyWith(
          wordSpacing: space,
          fontFeatures: [if (feature != null) FontFeature.enable(feature)],
        ),
        children: [
          const TextSpan(text: _rightToLeft),
          for (final part in line.parts) ...[
            if (line.text.indexOf('۝', part.start) case final sign
                when sign >= 0 && sign < part.end) ...[
              TextSpan(text: line.text.substring(part.start, sign)),
              TextSpan(
                text: line.text.substring(sign, part.end),
                style: TextStyle(color: tokens.goldStrong),
              ),
            ] else
              TextSpan(text: line.text.substring(part.start, part.end)),
          ],
        ],
      ),
    );

    // The font has wider and narrower forms of its letters, as the
    // calligrapher uses to fill a line. The widest that leaves the words
    // apart is taken. What is left goes between the words, and a line still
    // too long is drawn narrower.
    final gaps = ' '.allMatches(line.text).length;
    const forms = ['jalt', null, 'shr1'];
    var form = 0;
    var text = set(forms[form]);
    while (text.width + gaps * em * _apart > full && form < forms.length - 1) {
      text.dispose();
      text = set(forms[++form]);
    }
    final scale = math.min(full / text.width, 1.03);
    final left = full / scale - text.width;
    if (left > 0.5 && gaps > 0) {
      final spaced = set(forms[form], space: left / gaps);
      text.dispose();
      text = spaced;
    }
    return _SetLine(line, row, text, scale, em);
  }

  /// The ayah at [point], which may be beside the text.
  int? ayahAt(Offset point) {
    final line = source;
    if (line is! TextLine) return null;
    final at =
        painter
            .getPositionForOffset(
              Offset((point.dx - origin.dx) / scale, painter.height / 2),
            )
            .offset -
        _rightToLeft.length;
    for (final part in line.parts) {
      if (at < part.end) return part.index;
    }
    return line.parts.last.index;
  }

  /// Left and right of the text from [start] to [end].
  (double, double)? extent(int start, int end) {
    final boxes = painter.getBoxesForSelection(
      TextSelection(
        baseOffset: start + _rightToLeft.length,
        extentOffset: end + _rightToLeft.length,
      ),
    );
    if (boxes.isEmpty) return null;
    var left = double.infinity, right = double.negativeInfinity;
    for (final box in boxes) {
      left = math.min(left, box.left);
      right = math.max(right, box.right);
    }
    return (origin.dx + left * scale, origin.dx + right * scale);
  }
}

class _SheetPainter extends CustomPainter {
  final List<_SetLine> lines;
  final MushafMarks marks;
  final AppThemeTokens tokens;
  final Quran quran;
  final void Function(AyahRef ayah) onTapAyah;

  const _SheetPainter({
    required this.lines,
    required this.marks,
    required this.tokens,
    required this.quran,
    required this.onTapAyah,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final line in lines) {
      switch (line.source) {
        case SuraLine():
          _frame(canvas, line);
        case TextLine(:final parts, :final text):
          _marks(canvas, line, parts, text);
        case BasmalaLine():
      }
      final at = line.origin;
      final painter = line.painter;
      final baseline = painter.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(line.scale, 1);
      painter.paint(canvas, Offset(0, -baseline));
      canvas.restore();
    }
  }

  void _marks(Canvas canvas, _SetLine line, List<AyahPart> parts, String text) {
    final row = line.row;
    for (final part in parts) {
      if (marks.playing == quran.ref(part.index)) {
        if (line.extent(part.start, part.end) case (final l, final r)) {
          canvas.drawRRect(
            RRect.fromLTRBR(
              l,
              row.top + row.height * 0.03,
              r,
              row.bottom - row.height * 0.03,
              const Radius.circular(6),
            ),
            Paint()..color = tokens.primarySurface,
          );
        }
      }
      final sign = text.indexOf('۝', part.start);
      if (sign < 0 || sign >= part.end) continue;
      final color = marks.bookmark == part.index
          ? tokens.gold
          : marks.saved.contains(part.index)
          ? tokens.goldStrong
          : null;
      if (color == null) continue;
      final end = text.indexOf(' ', sign);
      if (line.extent(sign, end < 0 ? text.length : end) case (
        final l,
        final r,
      )) {
        canvas.drawCircle(
          Offset((l + r) / 2, line.origin.dy - line.em * 0.28),
          line.em * 0.62,
          Paint()..color = color.withValues(alpha: 0.38),
        );
      }
    }
  }

  /// The band around a sura's name: a double line, pointed at both ends.
  void _frame(Canvas canvas, _SetLine line) {
    final band = Rect.fromCenter(
      center: line.row.center,
      width: line.row.width,
      height: math.min(line.row.height * 0.84, line.em * 1.7),
    );
    Path outline(Rect r) {
      final tip = r.height * 0.34;
      return Path()
        ..moveTo(r.left, r.center.dy)
        ..lineTo(r.left + tip, r.top)
        ..lineTo(r.right - tip, r.top)
        ..lineTo(r.right, r.center.dy)
        ..lineTo(r.right - tip, r.bottom)
        ..lineTo(r.left + tip, r.bottom)
        ..close();
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = tokens.gold;
    canvas
      ..drawPath(outline(band), Paint()..color = tokens.surfaceSubtle)
      ..drawPath(outline(band), stroke..strokeWidth = 1.2)
      ..drawPath(outline(band.deflate(3.5)), stroke..strokeWidth = 0.6);
  }

  /// One node per ayah, so a screen reader reads ayat and not lines.
  @override
  SemanticsBuilderCallback get semanticsBuilder => (_) {
    final rects = <int, Rect>{};
    for (final line in lines) {
      final source = line.source;
      if (source is! TextLine) continue;
      for (final part in source.parts) {
        if (line.extent(part.start, part.end) case (final l, final r)) {
          final box = Rect.fromLTRB(l, line.row.top, r, line.row.bottom);
          rects.update(
            part.index,
            (b) => b.expandToInclude(box),
            ifAbsent: () => box,
          );
        }
      }
    }
    return [
      for (final (i, entry) in rects.entries.indexed)
        CustomPainterSemantics(
          rect: entry.value,
          properties: SemanticsProperties(
            sortKey: OrdinalSortKey(i.toDouble()),
            button: true,
            textDirection: TextDirection.rtl,
            label: _spoken(entry.key),
            onTap: () => onTapAyah(quran.ref(entry.key)),
          ),
        ),
    ];
  };

  String _spoken(int index) {
    final ref = quran.ref(index);
    return '${quran.forDisplay(ref.sura, ref.aya).text} '
        '${arabicNumber(ref.aya)}';
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.lines != lines ||
      old.marks.playing != marks.playing ||
      old.marks.bookmark != marks.bookmark ||
      old.marks.saved.length != marks.saved.length ||
      old.tokens != tokens;

  @override
  bool shouldRebuildSemantics(_SheetPainter old) => old.lines != lines;
}
