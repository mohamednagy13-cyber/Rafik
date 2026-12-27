import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/services/android_widget_reminder_service.dart';
import 'package:umrah_duas/services/compass_service.dart';
import 'package:umrah_duas/state/app_controller.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('the iPhone gets the same settings as Android at startup', () async {
    SharedPreferences.setMockInitialValues({'rafik_azan_enabled_v1': true});
    final calls = <String, dynamic>{};
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.umrahduas/native_android'),
      (call) async {
        calls[call.method] = call.arguments;
        return call.method.startsWith('consume') ? null : true;
      },
    );
    expect(AndroidWidgetReminderService.isSupported, isTrue);
    final controller = AppController();
    await controller.init();
    await pumpEventQueue();
    expect(calls['scheduleAzanReminders']['enabled'], isTrue);
    expect(calls['updatePrayerWidget']['adjustments'], hasLength(5));
    expect(calls.keys, contains('setLanguage'));
    controller.dispose();
  });

  test('the compass on iPhone passes on the heading that iOS gives', () async {
    messenger.setMockStreamHandler(
      const EventChannel('com.umrahduas/heading'),
      MockStreamHandler.inline(
        onListen: (_, events) => events
          ..success(12)
          ..success(359.5),
      ),
    );
    final compass = createCompassBackend();
    final headings = compass.headingStream.take(2).toList();
    expect(await compass.start(), isTrue);
    expect(await headings, [12.0, 359.5]);
    compass.stop();
  });
}
