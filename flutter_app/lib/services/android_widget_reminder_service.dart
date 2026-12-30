import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class WidgetHandoff {
  final bool wasPlaying;
  final bool isMorning;
  final String mode; // 'morning', 'afterPrayer', or 'evening'
  final int index;
  final int currentRep;

  const WidgetHandoff({
    required this.wasPlaying,
    required this.isMorning,
    this.mode = 'morning',
    required this.index,
    required this.currentRep,
  });

  static WidgetHandoff? fromMap(dynamic raw) {
    if (raw is! Map) return null;
    final isMorning = raw['isMorning'] != false;
    final rawMode = raw['mode']?.toString();
    final mode = (rawMode == 'morning' ||
            rawMode == 'afterPrayer' ||
            rawMode == 'evening')
        ? rawMode!
        : (isMorning ? 'morning' : 'evening');
    return WidgetHandoff(
      wasPlaying: raw['wasPlaying'] == true,
      isMorning: mode == 'morning',
      mode: mode,
      index: (raw['index'] as num?)?.toInt() ?? 0,
      currentRep: ((raw['currentRep'] as num?)?.toInt() ?? 1).clamp(1, 1000),
    );
  }
}

/// Bridges Flutter to the native widgets, offline reminders, azan, khatma
/// notifications and share sheets: MainActivity.kt on Android and
/// NativeBridge.swift on iPhone. Does nothing on the web.
class AndroidWidgetReminderService {
  static const MethodChannel _channel =
      MethodChannel('com.umrahduas/native_android');

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// iOS plays only the first 30 seconds or less of the azan with an alert, and
  /// the full azan once the user taps it.
  static bool get isIPhone =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static void Function(WidgetHandoff handoff)? _onHandoff;
  static void Function(String tab)? _onOpenTab;

  static void _attachHandler() {
    if (!isSupported) return;
    if (_onHandoff == null && _onOpenTab == null) {
      _channel.setMethodCallHandler(null);
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onWidgetHandoff') {
        final handoff = WidgetHandoff.fromMap(call.arguments);
        if (handoff != null) _onHandoff?.call(handoff);
      } else if (call.method == 'onOpenTab') {
        final tab = call.arguments?.toString();
        if (tab != null && tab.isNotEmpty) _onOpenTab?.call(tab);
      }
    });
  }

  static void setWidgetHandoffListener(
    void Function(WidgetHandoff handoff)? onHandoff,
  ) {
    _onHandoff = onHandoff;
    _attachHandler();
  }

  static void setOpenTabListener(void Function(String tab)? onOpenTab) {
    _onOpenTab = onOpenTab;
    _attachHandler();
  }

  static Future<WidgetHandoff?> consumePendingWidgetHandoff() async {
    if (!isSupported) return null;
    try {
      final raw = await _channel.invokeMethod<dynamic>(
        'consumePendingWidgetHandoff',
      );
      return WidgetHandoff.fromMap(raw);
    } catch (_) {
      return null;
    }
  }

  static Future<String?> consumePendingOpenTab() async {
    if (!isSupported) return null;
    try {
      return await _channel.invokeMethod<String>('consumePendingOpenTab');
    } catch (_) {
      return null;
    }
  }

  static Future<bool> stopWidgetAutoplay() async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('stopWidgetAutoplay');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Widgets and notifications follow the app's language, not the phone's.
  static Future<bool> setLanguage(String code) async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('setLanguage', {'code': code});
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Opens the dialler (tel:) or a web page (https:). False on the web or if nothing can handle it, so callers can copy instead.
  static Future<bool> openLink(Uri uri) async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'openLink',
            {'uri': uri.toString()},
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Opens the share chooser with a PNG. Android also saves it to
  /// Pictures/Rafiqy; on iPhone, saving is one of the choices.
  /// Returns false where that is not possible (web, before Android 10).
  static Future<bool> shareImage(Uint8List png, String filename) async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'shareImage',
            {'png': png, 'filename': filename},
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Puts [png] on the lock screen, on Android only. False when the phone does
  /// not allow it.
  static Future<bool> setLockScreen(Uint8List png) async {
    if (!isSupported || isIPhone) return false;
    try {
      return await _channel.invokeMethod<bool>('setLockScreen', {
            'png': png,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Opens the native share chooser with [text]. Returns false on the web.
  static Future<bool> shareText({
    required String text,
    String subject = '',
  }) async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('shareText', {
            'text': text,
            'subject': subject,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> setWidgetFontSize(double fontSize) async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>(
        'setWidgetFontSize',
        {'fontSize': fontSize},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> updateHomeWidget({
    String badge = '',
    String title = '',
    String dua = '',
  }) async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('updateHomeWidget', {
        'badge': badge,
        'title': title,
        'dua': dua,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> updatePrayerWidget({
    required double lat,
    required double lng,
    required double utcOffset,
    required bool useDeviceTz,
    required String cityLabel,
    required String methodKey,
    required String madhabKey,
    required List<int> adjustments,
    required int hijriAdjustment,
  }) async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('updatePrayerWidget', {
        'lat': lat,
        'lng': lng,
        'utcOffset': utcOffset,
        'useDeviceTz': useDeviceTz,
        'cityLabel': cityLabel,
        'methodKey': methodKey,
        'madhabKey': madhabKey,
        'adjustments': adjustments,
        'hijriAdjustment': hijriAdjustment,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> scheduleReminders({
    required bool morningEnabled,
    required int morningHour,
    required int morningMinute,
    required bool eveningEnabled,
    required int eveningHour,
    required int eveningMinute,
    required bool fridayEnabled,
  }) async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('scheduleReminders', {
        'morningEnabled': morningEnabled,
        'morningHour': morningHour,
        'morningMinute': morningMinute,
        'eveningEnabled': eveningEnabled,
        'eveningHour': eveningHour,
        'eveningMinute': eveningMinute,
        'fridayEnabled': fridayEnabled,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> scheduleAzanReminders({
    required bool enabled,
    required List<bool> prayers,
    required int preMinutes,
    required String muadhinId,
  }) async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('scheduleAzanReminders', {
        'enabled': enabled,
        'prayers': prayers,
        'preMinutes': preMinutes,
        'muadhinId': muadhinId,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> testAzan(String muadhinId) async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('testAzan', {'muadhinId': muadhinId});
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> stopAzan() async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('stopAzan');
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> scheduleKhatmaReminder({
    required bool active,
    required bool enabled,
    required int hour,
    required int minute,
    required int dayNumber,
    required int totalDays,
    required String targetPlace,
    required String remainingJuzText,
    required bool todayDone,
  }) async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('scheduleKhatmaReminder', {
        'active': active,
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
        'dayNumber': dayNumber,
        'totalDays': totalDays,
        'targetPlace': targetPlace,
        'remainingJuzText': remainingJuzText,
        'todayDone': todayDone,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Reminders on the evening before each of [fasts], given as "2027-02-08
  /// weekly": the day of the fast and the name of its FastKind.
  static Future<bool> scheduleFastingReminders({
    required int hour,
    required int minute,
    required List<String> fasts,
  }) async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('scheduleFastingReminders', {
        'hour': hour,
        'minute': minute,
        'fasts': fasts,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> sendTestNotification() async {
    if (!isSupported) return false;
    try {
      await _channel.invokeMethod<bool>('sendTestNotification');
      return true;
    } catch (_) {
      return false;
    }
  }
}
