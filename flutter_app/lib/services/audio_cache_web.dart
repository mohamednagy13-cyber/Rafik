import 'package:http/http.dart' as http;

class AudioCacheStore {
  final Set<String> _warmedKeys = {};

  Future<String?> getLocalAudioPath(String key) async {
    // Web streams directly from network / browser HTTP cache.
    return null;
  }

  /// The browser reports a dead line by itself.
  Future<bool> canReach(String url) async => true;

  Future<int> countCachedItems() async {
    return _warmedKeys.length;
  }

  Future<Map<String, int>> sizes(String folder) async => const {};

  Future<void> delete(Iterable<String> keys) async {}

  Future<bool> cacheUrl(String key, String url) async {
    try {
      final resp = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 15),
          );
      if (resp.statusCode == 200) {
        _warmedKeys.add(key);
        return true;
      }
    } catch (_) {}
    return false;
  }
}
