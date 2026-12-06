import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class PlatformAudioBackend {
  AudioPlayer? _player;
  FlutterTts? _tts;
  bool _ttsInitialized = false;
  StreamSubscription<void>? _playerCompleteSub;
  int _playToken = 0;
  Future<void>? _pendingStop;

  AudioPlayer _getPlayer() => _player ??= AudioPlayer();
  FlutterTts _getTts() => _tts ??= FlutterTts();

  void preloadUrl(String url) {
    // On mobile, AudioCacheStore handles local file pre-caching in DuaAudioService.
  }

  Future<void> _initTts() async {
    if (_ttsInitialized) return;
    _ttsInitialized = true;
    final tts = _getTts();
    try {
      await tts.setLanguage('ar-SA');
      await tts.setSpeechRate(0.46);
      await tts.setPitch(0.94);
      await tts.awaitSpeakCompletion(true);
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await tts.setSharedInstance(true);
        await tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playback,
          [
            IosTextToSpeechAudioCategoryOptions.allowBluetooth,
            IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
            IosTextToSpeechAudioCategoryOptions.mixWithOthers,
          ],
          IosTextToSpeechAudioMode.voicePrompt,
        );
      }
    } catch (_) {}
  }

  Future<bool> playUrl({
    required String url,
    String? localPath,
    double playbackSpeed = 1.0,
    required bool Function() isCancelled,
  }) async {
    if (isCancelled()) return false;
    final myToken = ++_playToken;

    // Wait for any in-flight stop() before starting the new track so an old stop
    // can never kill the newly started playback.
    if (_pendingStop != null) {
      try {
        await _pendingStop;
      } catch (_) {}
    }
    if (isCancelled() || myToken != _playToken) return false;

    final player = _getPlayer();
    final completer = Completer<bool>();
    await _playerCompleteSub?.cancel();
    _playerCompleteSub = player.onPlayerComplete.listen((_) {
      if (!completer.isCompleted) completer.complete(true);
    });

    try {
      // Stop and release before setting source so audioplayers v6 always clears
      // its cached source and creates a fresh MediaPlayer on every repetition.
      try {
        await player.stop();
      } catch (_) {}
      try {
        await player.release();
      } catch (_) {}
      if (isCancelled() || myToken != _playToken) return false;

      await player.setReleaseMode(ReleaseMode.stop);
      final source =
          localPath != null ? DeviceFileSource(localPath) : UrlSource(url);
      await player.setSource(source);
      if (isCancelled() || myToken != _playToken) return false;

      if ((playbackSpeed - 1.0).abs() > 0.01) {
        try {
          await player.setPlaybackRate(playbackSpeed);
        } catch (_) {}
      }
      await player.resume();
    } catch (_) {
      if (!completer.isCompleted) completer.complete(false);
    }

    final watchdog = Timer(const Duration(seconds: 60), () {
      if (!completer.isCompleted) completer.complete(false);
    });

    try {
      while (!completer.isCompleted) {
        if (isCancelled() || myToken != _playToken) {
          if (myToken == _playToken) {
            await player.stop();
          }
          return false;
        }
        await Future.any([
          completer.future,
          Future<void>.delayed(const Duration(milliseconds: 120)),
        ]);
      }
      return await completer.future;
    } finally {
      watchdog.cancel();
    }
  }

  Future<bool> playAsset({
    required String assetPath,
    required bool Function() isCancelled,
  }) async {
    if (isCancelled()) return false;
    final myToken = ++_playToken;
    if (_pendingStop != null) {
      try {
        await _pendingStop;
      } catch (_) {}
    }
    if (isCancelled() || myToken != _playToken) return false;

    final player = _getPlayer();
    final completer = Completer<bool>();
    await _playerCompleteSub?.cancel();
    _playerCompleteSub = player.onPlayerComplete.listen((_) {
      if (!completer.isCompleted) completer.complete(true);
    });

    try {
      try {
        await player.stop();
      } catch (_) {}
      try {
        await player.release();
      } catch (_) {}
      if (isCancelled() || myToken != _playToken) return false;

      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(AssetSource(assetPath));
      if (isCancelled() || myToken != _playToken) return false;
      await player.resume();
    } catch (_) {
      if (!completer.isCompleted) completer.complete(false);
    }

    final watchdog = Timer(const Duration(seconds: 260), () {
      if (!completer.isCompleted) completer.complete(false);
    });

    try {
      while (!completer.isCompleted) {
        if (isCancelled() || myToken != _playToken) {
          if (myToken == _playToken) {
            await player.stop();
          }
          return false;
        }
        await Future.any([
          completer.future,
          Future<void>.delayed(const Duration(milliseconds: 120)),
        ]);
      }
      return await completer.future;
    } finally {
      watchdog.cancel();
    }
  }

  Future<bool> speakClauses({
    required List<String> clauses,
    required bool Function() isCancelled,
  }) async {
    if (clauses.isEmpty || isCancelled()) return false;
    final myToken = ++_playToken;
    if (_pendingStop != null) {
      try {
        await _pendingStop;
      } catch (_) {}
    }
    if (isCancelled() || myToken != _playToken) return false;

    await _initTts();
    final tts = _getTts();
    try {
      for (final clause in clauses) {
        if (isCancelled() || myToken != _playToken) {
          await tts.stop();
          return false;
        }
        await tts.speak(clause);
        if (isCancelled() || myToken != _playToken) {
          await tts.stop();
          return false;
        }
        await Future<void>.delayed(const Duration(milliseconds: 90));
      }
      return !isCancelled() && myToken == _playToken;
    } catch (_) {
      return false;
    }
  }

  void stopSync() {
    final stopToken = ++_playToken;
    _pendingStop = _stopIfStillCurrent(stopToken);
  }

  Future<void> _stopIfStillCurrent(int stopToken) async {
    if (stopToken != _playToken) return;
    await _playerCompleteSub?.cancel();
    _playerCompleteSub = null;
    try {
      if (stopToken == _playToken) await _player?.stop();
    } catch (_) {}
    try {
      if (stopToken == _playToken) await _tts?.stop();
    } catch (_) {}
  }

  Future<void> stopAll() async {
    final stopToken = ++_playToken;
    await _stopIfStillCurrent(stopToken);
  }

  Future<void> dispose() async {
    await stopAll();
    try {
      await _player?.dispose();
    } catch (_) {}
  }
}
