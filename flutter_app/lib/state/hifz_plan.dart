import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/hifz.dart';
import '../models/quran.dart';

/// The plan to memorize, what is known by heart and when to review it. Kept on
/// this phone only.
///
/// Nothing falls behind: the next portion is the first one not yet known, and
/// one day's review has a limit however long the app stayed closed.
class HifzPlan extends ChangeNotifier {
  static const _key = 'rafik_hifz_v1';

  /// New each day, in quarters of a page.
  static const sizes = [1, 2, 4, 8];

  HifzGoal? _goal;
  int _size = 2;

  /// In the order of the mushaf, never overlapping.
  List<HifzPiece> _pieces = [];

  // Pages done on [_day].
  DateTime? _day;
  double _newPages = 0;
  double _reviewPages = 0;

  int _change = 0;

  /// Called when a portion was learned or reviewed.
  void Function()? onPractised;

  HifzGoal? get goal => _goal;
  int get size => _size;
  double get _sizePages => _size / 4;
  List<HifzPiece> get pieces => List.unmodifiable(_pieces);

  static DateTime _date(DateTime d, [int plus = 0]) =>
      DateTime(d.year, d.month, d.day + plus);

  Future<void> load() async {
    _goal = null;
    _size = 2;
    _pieces = [];
    _day = null;
    _newPages = 0;
    _reviewPages = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonDecode(prefs.getString(_key) ?? '{}');
      if (json is Map) {
        _goal = HifzGoal.fromJson(json['goal']);
        if (json['size'] case final num size when sizes.contains(size)) {
          _size = size.toInt();
        }
        if (json['pieces'] case final List<dynamic> list) {
          final read = [for (final p in list) ?HifzPiece.fromJson(p)]
            ..sort((a, b) => a.from.compareTo(b.from));
          for (final p in read) {
            if (_pieces.isEmpty || p.from > _pieces.last.to) _pieces.add(p);
          }
        }
        if (json['done'] case [
          final String day,
          final num added,
          final num again,
        ]) {
          _day = DateTime.tryParse(day);
          _newPages = added.toDouble();
          _reviewPages = again.toDouble();
        }
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> _changed() async {
    _change++;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'goal': _goal?.toJson(),
          'size': _size,
          'pieces': _pieces,
          if (_day case final day?)
            'done': [day.toIso8601String(), _newPages, _reviewPages],
        }),
      );
    } catch (_) {}
  }

  Future<void> start(HifzGoal goal, int size) {
    _goal = goal;
    _size = size;
    return _changed();
  }

  /// Ends the plan; what is known by heart stays, with its reviews.
  Future<void> stop() {
    _goal = null;
    return _changed();
  }

  /// Remembers what is known now. Calling the result brings it back, unless
  /// more than the next change was made since.
  Future<void> Function() undoPoint() {
    final pieces = [..._pieces];
    final (day, added, again) = (_day, _newPages, _reviewPages);
    final change = _change;
    return () async {
      if (_change != change + 1) return;
      _pieces = pieces;
      _day = day;
      _newPages = added;
      _reviewPages = again;
      await _changed();
    };
  }

  // What is known

  HifzPiece? _pieceAt(int index) {
    var low = 0, high = _pieces.length - 1;
    while (low <= high) {
      final mid = (low + high) ~/ 2;
      final p = _pieces[mid];
      if (index < p.from) {
        high = mid - 1;
      } else if (index > p.to) {
        low = mid + 1;
      } else {
        return p;
      }
    }
    return null;
  }

  bool knows(int index) => _pieceAt(index) != null;

  /// How many of the ayat from [from] to [to] are known.
  int known(int from, int to) {
    var count = 0;
    for (final p in _pieces) {
      final first = math.max(p.from, from);
      final last = math.min(p.to, to);
      if (first <= last) count += last - first + 1;
    }
    return count;
  }

  double knownPages(Quran quran) {
    final measure = HifzMeasure.of(quran);
    return _pieces.fold(0, (sum, p) => sum + measure.pages(p.from, p.to));
  }

  // New

  /// The parts of the goal, one for each sura, in the order to learn them.
  Iterable<(int, int)> _parts(Quran quran, HifzGoal goal) {
    final parts = [
      for (final s in quran.suras)
        if (s.start <= goal.to && s.start + s.ayahCount > goal.from)
          (
            math.max(s.start, goal.from),
            math.min(s.start + s.ayahCount - 1, goal.to),
          ),
    ];
    return goal.order == HifzOrder.forward ? parts : parts.reversed;
  }

  /// The next portion to learn, or null when there is no plan or all of it is
  /// known.
  ({int from, int to})? next(Quran quran) {
    final goal = _goal;
    if (goal == null) return null;
    final measure = HifzMeasure.of(quran);
    for (final (first, last) in _parts(quran, goal)) {
      var from = first;
      while (from <= last) {
        final p = _pieceAt(from);
        if (p == null) break;
        from = p.to + 1;
      }
      if (from > last) continue;
      var open = from;
      while (open < last && !knows(open + 1)) {
        open++;
      }
      var to = from;
      // Half of the next ayah may go over, so that portions average the size.
      while (to < open &&
          measure.pages(from, to) + measure.pages(to + 1, to + 1) / 2 <=
              _sizePages) {
        to++;
      }
      if (to < open && measure.pages(to + 1, open) < _sizePages * 0.3) {
        to = open;
      }
      return (from: from, to: to);
    }
    return null;
  }

  /// Whether today's new portion is learned. Suras can be shorter than a
  /// portion, so it can take more than one.
  bool newDone(DateTime today) =>
      _day == _date(today) && _newPages >= _sizePages * 0.7;

  Future<void> learned(Quran quran, int from, int to, DateTime today) {
    _startDay(today);
    _newPages += HifzMeasure.of(quran).pages(from, to);
    _insert([
      HifzPiece(from: from, to: to, step: 0, due: _date(today, 1)),
    ]);
    onPractised?.call();
    return _changed();
  }

  /// Days of learning left at the chosen size.
  int daysLeft(Quran quran) {
    final goal = _goal;
    return goal == null ? 0 : daysFor(quran, goal, _size);
  }

  int daysFor(Quran quran, HifzGoal goal, int size) {
    final measure = HifzMeasure.of(quran);
    var pages = measure.pages(goal.from, goal.to);
    for (final p in _pieces) {
      final from = math.max(p.from, goal.from);
      final to = math.min(p.to, goal.to);
      if (from <= to) pages -= measure.pages(from, to);
    }
    return pages < 0.001 ? 0 : math.max(1, (pages * 4 / size).ceil());
  }

  // Review

  /// Pages of review in one day: enough for all that is known to come round in
  /// about a month.
  double _reviewLimit(double known) =>
      math.max(math.max(3, _sizePages * 4), known / 30);

  List<HifzPiece> _due(DateTime today) {
    final day = _date(today);
    return _pieces.where((p) => !p.due.isAfter(day)).toList()
      ..sort((a, b) {
        final byDate = a.due.compareTo(b.due);
        return byDate != 0 ? byDate : a.from.compareTo(b.from);
      });
  }

  /// Today's review, the longest waiting first, up to the day's limit.
  List<HifzPiece> review(Quran quran, DateTime today) {
    final measure = HifzMeasure.of(quran);
    var pages = _day == _date(today) ? _reviewPages : 0.0;
    final limit = _reviewLimit(knownPages(quran));
    final list = <HifzPiece>[];
    for (final p in _due(today)) {
      if (pages >= limit) break;
      pages += measure.pages(p.from, p.to);
      list.add(p);
    }
    return list;
  }

  /// Due portions that today's limit leaves for later.
  List<HifzPiece> waiting(Quran quran, DateTime today) =>
      _due(today).skip(review(quran, today).length).toList();

  Future<void> reviewed(
    Quran quran,
    HifzPiece piece,
    bool well,
    DateTime today,
  ) {
    final i = _pieces.indexWhere(
      (p) => p.from == piece.from && p.to == piece.to,
    );
    if (i < 0) return Future.value();
    _startDay(today);
    _reviewPages += HifzMeasure.of(quran).pages(piece.from, piece.to);
    final step =
        well ? math.min(piece.step + 1, HifzPiece.intervals.length - 1) : 0;
    _pieces[i] = HifzPiece(
      from: piece.from,
      to: piece.to,
      step: step,
      due: _date(today, HifzPiece.intervals[step]),
    );
    onPractised?.call();
    return _changed();
  }

  void _startDay(DateTime today) {
    final day = _date(today);
    if (_day == day) return;
    _day = day;
    _newPages = 0;
    _reviewPages = 0;
  }

  // Known before

  static const _stepBefore = 3;

  /// Adds what was memorized before the plan, page by page, with the first
  /// reviews spread so that no day has more than its limit.
  Future<void> addKnown(Quran quran, int from, int to, DateTime today) {
    final added = <HifzPiece>[];
    var i = from;
    while (i <= to) {
      if (_pieceAt(i) case final p?) {
        i = p.to + 1;
        continue;
      }
      final sura = quran.sura(quran.ref(i).sura);
      final page = quran.pageOf(i);
      var last = i;
      while (last < to &&
          last + 1 < sura.start + sura.ayahCount &&
          quran.pageOf(last + 1) == page &&
          !knows(last + 1)) {
        last++;
      }
      added.add(
        HifzPiece(
          from: i,
          to: last,
          step: _stepBefore,
          due: _date(today, 1),
          before: true,
        ),
      );
      i = last + 1;
    }
    _insert(added);
    _spread(quran, today);
    return _changed();
  }

  /// Gives every portion known before, that has not come up yet, a day for its
  /// first review. All of them together, as they are ticked a sura or a juz at
  /// a time.
  void _spread(Quran quran, DateTime today) {
    final measure = HifzMeasure.of(quran);
    final day = _date(today);
    bool open(HifzPiece p) => p.before && p.due.isAfter(day);
    final all = _pieces
        .where(open)
        .fold(0.0, (sum, p) => sum + measure.pages(p.from, p.to));
    final perDay = math.min(
      _reviewLimit(knownPages(quran)) * 0.7,
      math.max(all / HifzPiece.intervals[_stepBefore], 0.5),
    );
    var pages = 0.0;
    _pieces = [
      for (final p in _pieces)
        if (open(p))
          () {
            final due = _date(today, 1 + pages ~/ perDay);
            pages += measure.pages(p.from, p.to);
            return HifzPiece(
              from: p.from,
              to: p.to,
              step: p.step,
              due: due,
              before: true,
            );
          }()
        else
          p,
    ];
  }

  /// Takes the ayat from [from] to [to] out of what is known.
  Future<void> forget(int from, int to) {
    _remove(from, to);
    return _changed();
  }

  void _remove(int from, int to) {
    _pieces = [
      for (final p in _pieces)
        if (p.to < from || p.from > to)
          p
        else ...[
          if (p.from < from) p.clip(p.from, from - 1),
          if (p.to > to) p.clip(to + 1, p.to),
        ],
    ];
  }

  void _insert(List<HifzPiece> added) {
    for (final p in added) {
      _remove(p.from, p.to);
      _pieces.add(p);
    }
    _pieces.sort((a, b) => a.from.compareTo(b.from));
  }
}
