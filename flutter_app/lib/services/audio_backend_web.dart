import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

class PlatformAudioBackend {
  web.HTMLAudioElement? _audio;
  web.HTMLAudioElement? _preloader;
  String? _preloadedUrl;
  web.SpeechSynthesisVoice? _cachedArabicVoice;
  web.SpeechSynthesisUtterance? _activeUtterance;
  Timer? _keepAliveTimer;
  Timer? _watchdogTimer;
  Completer<bool>? _activeCompleter;
  bool _voicesHooked = false;
  int _playToken = 0;

  PlatformAudioBackend() {
    _hookVoicesChanged();
  }

  /// Pre-fetches the next Dua/Quran MP3 in the browser cache so Next plays instantly.
  void preloadUrl(String url) {
    if (url.isEmpty || url == _preloadedUrl) return;
    _preloadedUrl = url;
    try {
      final el = _preloader ??= web.HTMLAudioElement();
      el.preload = 'auto';
      el.src = url;
      el.load();
    } catch (_) {}
  }

  void _hookVoicesChanged() {
    if (_voicesHooked) return;
    _voicesHooked = true;
    try {
      final synth = web.window.speechSynthesis;
      synth.onvoiceschanged = ((web.Event _) {
        _cachedArabicVoice = null;
      }).toJS;
      synth.getVoices();
    } catch (_) {}
  }

  web.SpeechSynthesisVoice? _findBestArabicVoice() {
    _hookVoicesChanged();
    if (_cachedArabicVoice != null) return _cachedArabicVoice;
    try {
      final voices = web.window.speechSynthesis.getVoices().toDart;
      if (voices.isEmpty) return null;

      for (final prefix in ['ar-sa', 'ar_sa', 'ar-eg', 'ar_eg', 'ar']) {
        for (final v in voices) {
          if (v.lang.toLowerCase().startsWith(prefix)) {
            _cachedArabicVoice = v;
            return v;
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> playUrl({
    required String url,
    String? localPath,
    double playbackSpeed = 1.0,
    required bool Function() isCancelled,
  }) async {
    if (isCancelled()) return false;
    final myToken = ++_playToken;

    // Detach and pause any previous audio element cleanly BEFORE creating the new one
    // so a stale onerror/AbortError can NEVER cancel the newly requested Dua.
    final prev = _audio;
    if (prev != null) {
      prev.onended = null;
      prev.onerror = null;
      try {
        prev.pause();
      } catch (_) {}
    }

    // Reuse the preloaded element if it already buffered this exact URL for instant start!
    final web.HTMLAudioElement el;
    if (_preloader != null && _preloadedUrl == url) {
      el = _preloader!;
      _preloader = null;
      _preloadedUrl = null;
      try {
        el.currentTime = 0;
      } catch (_) {}
    } else {
      el = web.HTMLAudioElement();
      el.preload = 'auto';
      el.setAttribute('playsinline', 'true');
      el.src = url;
    }
    _audio = el;

    final completer = Completer<bool>();
    _activeCompleter = completer;

    void finish(bool result) {
      el.onended = null;
      el.onerror = null;
      _watchdogTimer?.cancel();
      _watchdogTimer = null;
      if (!completer.isCompleted) completer.complete(result);
    }

    el.onended = ((web.Event _) => finish(true)).toJS;
    el.onerror = ((web.Event _) => finish(false)).toJS;
    el.playbackRate = playbackSpeed;

    Future<bool> attemptPlay() async {
      try {
        await el.play().toDart;
        return true;
      } catch (_) {
        return false;
      }
    }

    var started = await attemptPlay();
    if (!started && !isCancelled() && myToken == _playToken) {
      // Retry once after brief yield in case browser was finishing prior pause/load
      await Future<void>.delayed(const Duration(milliseconds: 70));
      if (!isCancelled() && myToken == _playToken) {
        started = await attemptPlay();
      }
    }

    if (!started || isCancelled() || myToken != _playToken) {
      finish(false);
      return false;
    }

    _watchdogTimer?.cancel();
    _watchdogTimer = Timer(const Duration(seconds: 60), () => finish(false));

    while (!completer.isCompleted) {
      if (isCancelled() || myToken != _playToken) {
        try {
          el.pause();
        } catch (_) {}
        finish(false);
        return false;
      }
      await Future.any([
        completer.future,
        Future<void>.delayed(const Duration(milliseconds: 120)),
      ]);
    }
    return await completer.future;
  }

  Future<bool> playAsset({
    required String assetPath,
    required bool Function() isCancelled,
  }) =>
      playUrl(
        url: 'assets/assets/$assetPath',
        isCancelled: isCancelled,
      );

  Future<bool> speakClauses({
    required List<String> clauses,
    required bool Function() isCancelled,
  }) async {
    if (clauses.isEmpty || isCancelled()) return false;
    _hookVoicesChanged();

    late final web.SpeechSynthesis synth;
    try {
      synth = web.window.speechSynthesis;
    } catch (_) {
      return false;
    }

    try {
      if (synth.paused) {
        synth.resume();
      }
    } catch (_) {}

    final chosenVoice = _findBestArabicVoice();

    _keepAliveTimer?.cancel();
    _keepAliveTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (isCancelled()) {
        _keepAliveTimer?.cancel();
        return;
      }
      try {
        if (synth.speaking && !synth.paused) {
          synth.resume();
        }
      } catch (_) {}
    });

    try {
      for (final clause in clauses) {
        if (isCancelled()) {
          synth.cancel();
          return false;
        }
        final ok = await _speakSingleClause(
          synth: synth,
          text: clause,
          voice: chosenVoice ?? _findBestArabicVoice(),
          isCancelled: isCancelled,
        );
        if (isCancelled()) {
          synth.cancel();
          return false;
        }
        if (!ok) {
          return false;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      return !isCancelled();
    } finally {
      _keepAliveTimer?.cancel();
      _keepAliveTimer = null;
    }
  }

  Future<bool> _speakSingleClause({
    required web.SpeechSynthesis synth,
    required String text,
    required web.SpeechSynthesisVoice? voice,
    required bool Function() isCancelled,
  }) async {
    final completer = Completer<bool>();
    _activeCompleter = completer;

    final utterance = web.SpeechSynthesisUtterance(text);
    _activeUtterance = utterance;
    if (voice != null) {
      utterance.voice = voice;
      utterance.lang = voice.lang.isNotEmpty ? voice.lang : 'ar-SA';
    } else {
      utterance.lang = 'ar-SA';
    }
    utterance.rate = 0.88;
    utterance.pitch = 0.92;
    utterance.volume = 1.0;

    final startedAt = DateTime.now();

    void finish(bool result) {
      utterance.onend = null;
      utterance.onerror = null;
      if (identical(_activeUtterance, utterance)) {
        _activeUtterance = null;
      }
      _watchdogTimer?.cancel();
      _watchdogTimer = null;
      if (!completer.isCompleted) completer.complete(result);
    }

    utterance.onend = ((web.Event _) {
      final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
      if (voice == null && text.length > 12 && elapsedMs < 400) {
        finish(false);
      } else {
        finish(true);
      }
    }).toJS;
    utterance.onerror = ((web.SpeechSynthesisErrorEvent _) {
      finish(false);
    }).toJS;

    final maxMs = (text.length * 145).clamp(4500, 26000);
    _watchdogTimer?.cancel();
    _watchdogTimer = Timer(Duration(milliseconds: maxMs), () {
      if (!completer.isCompleted) {
        finish(!isCancelled());
      }
    });

    try {
      synth.speak(utterance);
    } catch (_) {
      finish(false);
      return false;
    }

    while (!completer.isCompleted) {
      if (isCancelled()) {
        try {
          synth.cancel();
        } catch (_) {}
        finish(false);
        return false;
      }
      await Future.any([
        completer.future,
        Future<void>.delayed(const Duration(milliseconds: 120)),
      ]);
    }
    return await completer.future;
  }

  void _stopSync() {
    _playToken++;
    _keepAliveTimer?.cancel();
    _keepAliveTimer = null;
    _watchdogTimer?.cancel();
    _watchdogTimer = null;
    if (_activeCompleter != null && !_activeCompleter!.isCompleted) {
      _activeCompleter!.complete(false);
    }
    _activeCompleter = null;
    _activeUtterance = null;
    try {
      final el = _audio;
      if (el != null) {
        el.onended = null;
        el.onerror = null;
        el.pause();
        el.currentTime = 0;
      }
    } catch (_) {}
    try {
      final synth = web.window.speechSynthesis;
      if (synth.speaking || synth.pending) {
        synth.cancel();
      }
    } catch (_) {}
  }

  Future<void> stopAll() async {
    _stopSync();
  }

  void stopSync() => _stopSync();

  Future<void> dispose() async {
    await stopAll();
    _audio = null;
    _preloader = null;
  }
}
