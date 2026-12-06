import 'dart:async';
import 'package:flutter/foundation.dart';
import 'audio_backend.dart';
import 'audio_cache.dart';

class AudioItem {
  final String key;
  final String url;
  const AudioItem({required this.key, required this.url});
}

class DuaAudioService {
  static const String _hostedBaseUrl = 'https://umrah-duas-companion.web.app';

  final PlatformAudioBackend _backend = PlatformAudioBackend();
  final AudioCacheStore _cacheStore = AudioCacheStore();

  static String everyAyahUrl(int surah, int ayah) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/Alafasy_128kbps/$s$a.mp3';
  }

  static String duaAudioUrl(String audioId) {
    if (kIsWeb) {
      return 'audio/duas/$audioId.mp3';
    }
    return '$_hostedBaseUrl/audio/duas/$audioId.mp3';
  }

  /// Preloads a Dua or Quran ayah MP3 in the background so Next plays instantly.
  void preloadDua(String audioId) {
    final url = duaAudioUrl(audioId);
    if (kIsWeb) {
      _backend.preloadUrl(url);
    } else {
      unawaited(_cacheStore.cacheUrl('dua_$audioId', url));
    }
  }

  void preloadAyah(int surah, int ayah) {
    final url = everyAyahUrl(surah, ayah);
    if (kIsWeb) {
      _backend.preloadUrl(url);
    } else {
      unawaited(_cacheStore.cacheUrl('${surah}_$ayah', url));
    }
  }

  Future<bool> playDuaAudio({
    required String audioId,
    double playbackSpeed = 1.0,
    required bool Function() isCancelled,
  }) async {
    if (isCancelled()) return false;
    final key = 'dua_$audioId';
    final url = duaAudioUrl(audioId);
    final localPath = kIsWeb ? null : await _cacheStore.getLocalAudioPath(key);

    if (localPath == null && !kIsWeb) {
      unawaited(_cacheStore.cacheUrl(key, url));
    }

    return _backend.playUrl(
      url: url,
      localPath: localPath,
      playbackSpeed: playbackSpeed,
      isCancelled: isCancelled,
    );
  }

  Future<int> countCachedAudio() => _cacheStore.countCachedItems();

  /// Whether the file saved under [key] is on this device (never on web).
  Future<bool> isCached(String key) async =>
      await _cacheStore.getLocalAudioPath(key) != null;

  Future<void> downloadBatch(
    List<AudioItem> items, {
    required void Function(int completed, int total) onProgress,
  }) async {
    final total = items.length;
    var completed = 0;
    const batchSize = 6;

    for (var i = 0; i < items.length; i += batchSize) {
      final end = (i + batchSize < items.length) ? i + batchSize : items.length;
      final chunk = items.sublist(i, end);
      await Future.wait(chunk.map((item) async {
        await _cacheStore.cacheUrl(item.key, item.url);
        completed++;
      }));
      onProgress(completed, total);
    }
  }

  Future<bool> playAyah({
    required int surah,
    required int ayah,
    double playbackSpeed = 1.0,
    required bool Function() isCancelled,
  }) async {
    if (isCancelled()) return false;
    final key = '${surah}_$ayah';
    final url = everyAyahUrl(surah, ayah);
    final localPath = kIsWeb ? null : await _cacheStore.getLocalAudioPath(key);

    if (localPath == null && !kIsWeb) {
      unawaited(_cacheStore.cacheUrl(key, url));
    }

    return _backend.playUrl(
      url: url,
      localPath: localPath,
      playbackSpeed: playbackSpeed,
      isCancelled: isCancelled,
    );
  }

  List<String> _splitArabicIntoClauses(String text) {
    final parts = text.split(RegExp(r'(?<=[،؛.!؟\n])'));
    final chunks = <String>[];
    var current = '';
    for (final raw in parts) {
      final part = raw.trim();
      if (part.isEmpty) continue;
      if ((current.length + part.length) > 130 && current.length > 20) {
        chunks.add(current.trim());
        current = part;
      } else {
        current = current.isEmpty ? part : '$current $part';
      }
    }
    if (current.trim().isNotEmpty) chunks.add(current.trim());
    return chunks.isEmpty ? [text] : chunks;
  }

  Future<bool> playAsset({
    required String assetPath,
    required bool Function() isCancelled,
  }) =>
      _backend.playAsset(
        assetPath: assetPath,
        isCancelled: isCancelled,
      );

  Future<bool> speakArabic({
    required String text,
    required bool Function() isCancelled,
  }) async {
    if (text.trim().isEmpty || isCancelled()) return false;
    final clauses = _splitArabicIntoClauses(text);
    return _backend.speakClauses(
      clauses: clauses,
      isCancelled: isCancelled,
    );
  }

  void stopSync() => _backend.stopSync();

  Future<void> stopAll() => _backend.stopAll();

  Future<void> dispose() => _backend.dispose();
}
