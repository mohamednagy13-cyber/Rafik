import 'package:flutter/services.dart';

import 'android_widget_reminder_service.dart';

/// The phone's own file picker, so the user can choose Downloads, Drive, iCloud
/// or a memory card and the app needs no storage permission.
class BackupFiles {
  static const _channel = MethodChannel('com.umrahduas/native_android');

  static bool get isSupported => AndroidWidgetReminderService.isSupported;

  /// False when the user cancels. Throws a [PlatformException] when the file
  /// could not be written.
  static Future<bool> save(String text, String filename) async =>
      await _channel.invokeMethod<bool>(
        'saveTextFile',
        {'text': text, 'filename': filename},
      ) ??
      false;

  /// Null when the user cancels. Throws a [PlatformException] when the file
  /// could not be read or is too large to be a backup.
  static Future<String?> open() =>
      _channel.invokeMethod<String>('openTextFile');
}
