import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../models/quran_edition.dart';
import '../models/quran_writing.dart';

/// How the reader likes the Quran shown, and the ayat they saved. Kept on this
/// phone only. Where they stopped reading is in QuranProgress.
class QuranLibrary extends ChangeNotifier {
  static const _editionKey = 'quran_edition_v1';
  static const _continuousKey = 'quran_continuous_v1';
  static const _scriptKey = 'quran_script_v1';
  static const _savedKey = 'quran_saved_ayat_v1';
  static const _off = 'off';

  /// An edition key, [_off], or null to follow the app's language.
  String? _edition;
  bool? _continuous;

  /// Loaded only for who reads the IndoPak script.
  IndoPakText? _indopak;
  QuranScript _script = QuranScript.uthmani;

  /// Newest first.
  List<int> _saved = [];

  List<int> get saved => List.unmodifiable(_saved);
  bool isSaved(int index) => _saved.contains(index);

  /// The translation or tafsir to show, or null when turned off.
  QuranEdition? editionFor(AppLang lang) => _edition == _off
      ? null
      : QuranEdition.fromKey(_edition) ?? QuranEdition.forLang(lang);

  /// Ayat run on as in a mushaf, or one by one with the meaning. Until chosen,
  /// Arabic readers get the first and others the second.
  bool continuousFor(AppLang lang) => _continuous ?? lang == AppLang.ar;

  QuranScript get script => _script;

  QuranWriting writing(Quran quran) => switch ((_script, _indopak)) {
        (QuranScript.indopak, final text?) => IndoPakWriting(quran, text),
        _ => UthmaniWriting(quran),
      };

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _edition = prefs.getString(_editionKey);
      _continuous = prefs.getBool(_continuousKey);
      await _use(
        QuranScript.values.asNameMap()[prefs.getString(_scriptKey)] ??
            QuranScript.uthmani,
      );
      _saved = [
        for (final s in prefs.getStringList(_savedKey) ?? const <String>[])
          if (int.tryParse(s) case final i? when i >= 0 && i < Quran.ayahTotal)
            i,
      ];
    } catch (_) {}
    notifyListeners();
  }

  /// Null turns the meaning off.
  Future<void> setEdition(QuranEdition? edition) async {
    _edition = edition?.key ?? _off;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_editionKey, _edition!);
    } catch (_) {}
  }

  Future<void> setContinuous(bool value) async {
    _continuous = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_continuousKey, value);
    } catch (_) {}
  }

  /// The script and its text change together, so nothing is drawn with the
  /// other script's font.
  Future<void> _use(QuranScript script) async {
    if (script == QuranScript.indopak) _indopak ??= await IndoPakText.load();
    _script = script;
  }

  Future<void> setScript(QuranScript script) async {
    try {
      await _use(script);
    } catch (e) {
      debugPrint('Quran script: $e');
      return;
    }
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_scriptKey, script.name);
    } catch (_) {}
  }

  Future<void> toggleSaved(int index) async {
    if (!_saved.remove(index)) _saved.insert(0, index);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_savedKey, [for (final i in _saved) '$i']);
    } catch (_) {}
  }
}
