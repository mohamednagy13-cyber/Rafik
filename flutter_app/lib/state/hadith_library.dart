import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The hadiths the reader saved, the latest first.
class HadithLibrary extends ChangeNotifier {
  static const _key = 'hadith_saved_v1';

  List<int> _saved = const [];

  List<int> get saved => _saved;

  bool isSaved(int id) => _saved.contains(id);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _saved = [
      for (final id in prefs.getStringList(_key) ?? const <String>[])
        ?int.tryParse(id),
    ];
    notifyListeners();
  }

  Future<void> toggle(int id) async {
    _saved = isSaved(id) ? [..._saved.where((s) => s != id)] : [id, ..._saved];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [for (final s in _saved) '$s']);
  }
}
