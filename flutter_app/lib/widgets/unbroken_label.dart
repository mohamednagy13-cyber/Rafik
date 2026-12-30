import 'package:flutter/material.dart';

/// A short name in a narrow column. It wraps between words, and when one word
/// alone is wider than the column the text is made smaller instead of being
/// broken in the middle of the word ("Emergenc-y").
class UnbrokenLabel extends StatelessWidget {
  final String text;
  final TextStyle style;
  final int maxLines;

  const UnbrokenLabel(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 2,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final base = DefaultTextStyle.of(context).style.merge(style);
      final scaler = MediaQuery.textScalerOf(context);
      final painter = TextPainter(
        text: TextSpan(text: text, style: base),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      // The widest single word.
      final word = painter.minIntrinsicWidth;
      painter.dispose();
      final room = constraints.maxWidth;
      final scale = word > room ? (room / word * 0.98).clamp(0.6, 1.0) : 1.0;
      return Text(
        text,
        textAlign: TextAlign.center,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style.copyWith(fontSize: style.fontSize! * scale),
      );
    },
  );
}
