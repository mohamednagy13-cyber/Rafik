import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/quran.dart';
import '../models/reciter.dart';
import '../services/audio_cache.dart';

enum SaveResult { done, stopped, failed }

/// What of a reciter's audio is on this phone.
typedef SavedAudio = ({Set<int> suras, int bytes});

/// The chosen reciter, and the recitations kept on this phone.
class Recitations extends ChangeNotifier {
  static const _reciterKey = 'quran_reciter_v1';
  static const _favouritesKey = 'quran_reciter_favourites_v1';
  static const _atOnce = 6;

  final AudioCacheStore _store;

  /// Files that also belong to the duas, which deleting must leave.
  final Set<String> Function() _keep;

  Recitations(this._store, {required this._keep});

  Reciter _reciter = Reciter.alafasy;
  final Map<Reciter, SavedAudio> _saved = {};
  Reciter? _saving;
  int _done = 0;
  int _total = 0;
  bool _stop = false;
  bool _disposed = false;

  Reciter get reciter => _reciter;

  final Set<Reciter> _favourites = {};
  Set<Reciter> get favourites => Set.unmodifiable(_favourites);

  SavedAudio saved(Reciter reciter) =>
      _saved[reciter] ?? (suras: const {}, bytes: 0);

  bool isSaved(Reciter reciter, int sura) =>
      saved(reciter).suras.contains(sura);

  /// Whose audio is being saved now, or null.
  Reciter? get saving => _saving;
  int get done => _done;
  int get total => _total;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _reciter = Reciter.fromName(prefs.getString(_reciterKey));
      _favourites
        ..clear()
        ..addAll([
          for (final name
              in prefs.getStringList(_favouritesKey) ?? const <String>[])
            ?Reciter.find(name),
        ]);
    } catch (_) {}
    _notify();
  }

  Future<void> choose(Reciter reciter) async {
    _reciter = reciter;
    _notify();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_reciterKey, reciter.name);
    } catch (_) {}
  }

  Future<void> toggleFavourite(Reciter reciter) async {
    if (!_favourites.remove(reciter)) _favourites.add(reciter);
    _notify();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favouritesKey, [
        for (final r in _favourites) r.name,
      ]);
    } catch (_) {}
  }

  /// Looks at the files again: listening saves ayat too.
  Future<void> refresh(Quran quran) async {
    for (final reciter in Reciter.values) {
      await _look(quran, reciter);
    }
    _notify();
  }

  static final _ayahFile = RegExp(r'(^|/)\d+_\d+$');

  Future<Map<String, int>> _files(Reciter reciter) async =>
      (await _store.sizes(reciter.folder))
        ..removeWhere((key, _) => !_ayahFile.hasMatch(key));

  Future<void> _look(Quran quran, Reciter reciter) async {
    final files = await _files(reciter);
    var bytes = 0;
    for (final size in files.values) {
      bytes += size;
    }
    _saved[reciter] = (
      suras: {
        for (final sura in quran.suras)
          if (_has(files, reciter, sura)) sura.number,
      },
      bytes: bytes,
    );
  }

  static bool _has(Map<String, int> files, Reciter reciter, QuranSura sura) {
    for (var a = 1; a <= sura.ayahCount; a++) {
      if (!files.containsKey(reciter.key(sura.number, a))) return false;
    }
    return true;
  }

  /// Keeps [suras] on this phone, skipping what is there already, so a save
  /// that was stopped goes on where it was.
  Future<SaveResult> save(
    Quran quran,
    Reciter reciter,
    Iterable<int> suras,
  ) async {
    if (_saving != null) return SaveResult.stopped;
    _saving = reciter;
    _stop = false;
    _done = 0;
    _total = 0;
    _notify();
    try {
      final there = await _files(reciter);
      final missing = [
        for (final s in suras)
          for (var a = 1; a <= quran.sura(s).ayahCount; a++)
            if (!there.containsKey(reciter.key(s, a))) (s, a),
      ];
      _total = missing.length;
      for (var i = 0; i < missing.length; i += _atOnce) {
        if (_stop) return SaveResult.stopped;
        final got = await Future.wait([
          for (final (s, a) in missing.skip(i).take(_atOnce))
            _fetch(reciter, s, a),
        ]);
        // One ayah missing leaves the sura unfinished: stop and say so now,
        // not after thousands of files.
        if (got.contains(false)) return SaveResult.failed;
        _done += got.length;
        _notify();
      }
      return SaveResult.done;
    } finally {
      await _look(quran, reciter);
      _saving = null;
      _notify();
    }
  }

  /// Tries twice: among thousands of files, one often fails for a moment.
  Future<bool> _fetch(Reciter reciter, int sura, int aya) async {
    final key = reciter.key(sura, aya);
    final url = reciter.url(sura, aya);
    return await _store.cacheUrl(key, url) || await _store.cacheUrl(key, url);
  }

  void stopSaving() => _stop = true;

  Future<void> delete(Quran quran, Reciter reciter) async {
    final keep = _keep();
    final files = await _files(reciter);
    await _store.delete(files.keys.where((key) => !keep.contains(key)));
    await _look(quran, reciter);
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stop = true;
    super.dispose();
  }
}
