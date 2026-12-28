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

  /// Whether the server of [url] can be found. Without internet this says no at
  /// once, and after [wait] on a network that leads nowhere.
  Future<bool> canReach(
    String url, {
    Duration wait = const Duration(seconds: 8),
    Future<List<InternetAddress>> Function(String host) lookup =
        InternetAddress.lookup,
  }) async {
    try {
      return (await lookup(Uri.parse(url).host).timeout(wait)).isNotEmpty;
    } catch (_) {
      return false;
    }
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

  /// Size in bytes of each file directly in [folder] ('' or 'name/'), by key.
  Future<Map<String, int>> sizes(String folder) async {
    final out = <String, int>{};
    try {
      final dir = Directory('${(await _ensureDir()).path}/$folder');
      if (!await dir.exists()) return out;
      await for (final file in dir.list()) {
        if (file is! File || !file.path.endsWith('.mp3')) continue;
        final name = file.uri.pathSegments.last;
        final size = await file.length();
        if (size > 512) {
          out['$folder${name.substring(0, name.length - 4)}'] = size;
        }
      }
    } catch (_) {}
    return out;
  }

  Future<void> delete(Iterable<String> keys) async {
    for (final key in keys) {
      try {
        await File('${(await _ensureDir()).path}/$key.mp3').delete();
      } catch (_) {}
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
        await file.parent.create(recursive: true);
        // Renamed once whole, so an app closed halfway leaves no cut-off ayah
        // that would count as saved.
        final part = File('${file.path}.${_parts++}.part');
        await part.writeAsBytes(resp.bodyBytes, flush: true);
        await part.rename(file.path);
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Two downloads of the same file must not write to the same place.
  int _parts = 0;
}
