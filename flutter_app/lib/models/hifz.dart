import 'quran.dart';

/// Which end of the goal to begin with. Beginners often start at the short
/// suras and go back.
enum HifzOrder { forward, backward }

/// What to memorize: the ayat from [from] to [to], both included, as positions
/// among all ayat.
class HifzGoal {
  final int from;
  final int to;
  final HifzOrder order;

  const HifzGoal({
    required this.from,
    required this.to,
    this.order = HifzOrder.forward,
  });

  static const whole = HifzGoal(from: 0, to: Quran.ayahTotal - 1);

  static HifzGoal? fromJson(Object? json) {
    if (json case {
      'from': final int from,
      'to': final int to,
      'order': final String order,
    } when from >= 0 && from <= to && to < Quran.ayahTotal) {
      return HifzGoal(
        from: from,
        to: to,
        order: order == HifzOrder.backward.name
            ? HifzOrder.backward
            : HifzOrder.forward,
      );
    }
    return null;
  }

  Map<String, Object> toJson() => {
        'from': from,
        'to': to,
        'order': order.name,
      };
}

/// A portion known by heart, always inside one sura, and when to review it.
class HifzPiece {
  /// Days until the next review, for each time it was known well.
  static const intervals = [1, 3, 7, 14, 30, 60];

  final int from;
  final int to;

  /// Place in [intervals].
  final int step;
  final DateTime due;

  /// Known before the plan and not reviewed in it yet.
  final bool before;

  const HifzPiece({
    required this.from,
    required this.to,
    required this.step,
    required this.due,
    this.before = false,
  });

  HifzPiece clip(int from, int to) => HifzPiece(
        from: from,
        to: to,
        step: step,
        due: due,
        before: before,
      );

  static HifzPiece? fromJson(Object? json) {
    if (json
        case [
          final int from,
          final int to,
          final int step,
          final String due,
          ...final more,
        ]
        when from >= 0 && from <= to && to < Quran.ayahTotal) {
      final date = DateTime.tryParse(due);
      if (date == null) return null;
      return HifzPiece(
        from: from,
        to: to,
        step: step.clamp(0, intervals.length - 1),
        due: DateTime(date.year, date.month, date.day),
        before: more.firstOrNull == 1,
      );
    }
    return null;
  }

  List<Object> toJson() =>
      [from, to, step, due.toIso8601String().substring(0, 10), if (before) 1];
}

/// Lengths of the text in mushaf pages. Ayat differ too much in length to be
/// counted.
class HifzMeasure {
  static final _made = Expando<HifzMeasure>();

  /// Letters before each ayah.
  final List<int> _before;

  HifzMeasure._(this._before);

  factory HifzMeasure.of(Quran quran) => _made[quran] ??= () {
        final before = [0];
        for (final sura in quran.suras) {
          for (var a = 1; a <= sura.ayahCount; a++) {
            before.add(
              before.last + quran.plainRange(sura.number, a, a).length,
            );
          }
        }
        return HifzMeasure._(before);
      }();

  double pages(int from, int to) =>
      (_before[to + 1] - _before[from]) / _before.last * Quran.pageTotal;
}
