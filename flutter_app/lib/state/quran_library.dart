import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../models/quran_edition.dart';
import '../models/quran_writing.dart';
import '../models/tafsir.dart';

/// How the reader lays the Quran out.
enum QuranView {
  /// The pages of the Madinah mushaf, line for line.
  pages,

  /// Continuous text in a size of the reader's choice.
  continuous,

  /// Ayah by ayah, with the meaning.
  ayat,
}

/// How the reader likes the Quran shown, and the ayat they saved. Kept on this
/// phone only. Where they stopped reading is in QuranProgress.
class QuranLibrary extends ChangeNotifier {
  static const _editionKey = 'quran_edition_v1';
  static const _viewKey = 'quran_view_v1';

  /// The choice between two views, before there were pages. Read, not written.
  static const _continuousKey = 'quran_continuous_v1';
  static const _scriptKey = 'quran_script_v1';
  static const _tafsirKey = 'quran_tafsir_v1';
  static const _savedKey = 'quran_saved_ayat_v1';
  static const _off = 'off';

  /// An edition key, [_off], or null to follow the app's language.
  String? _edition;
  QuranView? _view;

  /// Loaded only for who reads the IndoPak script.
  IndoPakText? _indopak;
  QuranScript _script = QuranScript.uthmani;

  /// Null until the reader chooses one.
  TafsirBook? _tafsir;

  bool get choseTafsir => _tafsir != null;
  TafsirBook tafsirFor(AppLang lang) => _tafsir ?? TafsirBook.forLang(lang);

  /// Newest first.
  List<int> _saved = [];

  List<int> get saved => List.unmodifiable(_saved);
  bool isSaved(int index) => _saved.contains(index);

  /// The translation or tafsir to show, or null when turned off.
  QuranEdition? editionFor(AppLang lang) => _edition == _off
      ? null
      : QuranEdition.fromKey(_edition) ?? QuranEdition.forLang(lang);

  /// Until chosen, Arabic readers get the mushaf and others the meaning.
  QuranView viewFor(AppLang lang) =>
      _view ?? (lang == AppLang.ar ? QuranView.pages : QuranView.ayat);

  QuranScript get script => _script;

  QuranWriting writing(Quran quran) => switch ((_script, _indopak)) {
        (QuranScript.indopak, final text?) => IndoPakWriting(quran, text),
        _ => UthmaniWriting(quran),
      };

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _edition = prefs.getString(_editionKey);
      _view = QuranView.values.asNameMap()[prefs.getString(_viewKey)] ??
          switch (prefs.getBool(_continuousKey)) {
            true => QuranView.continuous,
            false => QuranView.ayat,
            null => null,
          };
      await _use(
        QuranScript.values.asNameMap()[prefs.getString(_scriptKey)] ??
            QuranScript.uthmani,
      );
      _tafsir = TafsirBook.fromKey(prefs.getString(_tafsirKey));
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

  Future<void> setView(QuranView view) async {
    _view = view;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_viewKey, view.name);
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

  Future<void> setTafsir(TafsirBook book) async {
    _tafsir = book;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tafsirKey, book.key);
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
