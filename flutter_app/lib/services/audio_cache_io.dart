import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class AudioCacheStore {
  Directory? _cacheDir;

  Future<Directory> _ensureDir() async {
    if (_cacheDir != null) return _cacheDir!;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/umrah_quran_audio');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _cacheDir = dir;
    return dir;
  }

  Future<String?> getLocalAudioPath(String key) async {
    try {
      final dir = await _ensureDir();
      final file = File('${dir.path}/$key.mp3');
      if (await file.exists() && await file.length() > 512) {
        return file.path;
      }
    } catch (_) {}
    return null;
  }

  Future<int> countCachedItems() async {
    try {
      final dir = await _ensureDir();
      final files = await dir.list().toList();
      return files.whereType<File>().where((f) => f.path.endsWith('.mp3')).length;
    } catch (_) {
      return 0;
    }
  }

  Future<bool> cacheUrl(String key, String url) async {
    try {
      final dir = await _ensureDir();
      final file = File('${dir.path}/$key.mp3');
      if (await file.exists() && await file.length() > 512) {
        return true;
      }
      final resp = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 20),
          );
      if (resp.statusCode == 200 && resp.bodyBytes.length > 512) {
        await file.writeAsBytes(resp.bodyBytes, flush: true);
        return true;
      }
    } catch (_) {}
    return false;
  }
}
