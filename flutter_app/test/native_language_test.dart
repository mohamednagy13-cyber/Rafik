import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/state/app_controller.dart';

/// Android widgets and notifications only know the language the app sends.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.umrahduas/native_android');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'consumePendingWidgetHandoff' ? null : true;
    });
  });

  String lastLanguage() =>
      calls.lastWhere((c) => c.method == 'setLanguage').arguments['code']
          as String;
  String lastCity() => calls
      .lastWhere((c) => c.method == 'updatePrayerWidget')
      .arguments['cityLabel'] as String;

  test('the saved language reaches Android at startup and on every change',
      () async {
    SharedPreferences.setMockInitialValues({'umrah_app_lang': 'ur'});
    final controller = AppController();
    await controller.init();
    await pumpEventQueue();
    expect(lastLanguage(), 'ur');
    expect(lastCity(), 'مکہ مکرمہ');

    const city = {
      AppLang.ar: 'مكة المكرمة',
      AppLang.en: 'Makkah',
      AppLang.id: 'Makkah',
      AppLang.ur: 'مکہ مکرمہ',
    };
    for (final lang in city.keys) {
      await controller.setLanguage(lang);
      expect(lastLanguage(), lang.code);
      expect(lastCity(), city[lang]);
    }
  });

  test('adjusted prayer times reach the azan alarms and widgets', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppController();
    await controller.init();
    await controller.setPrayerAdjustment(3, 4);
    await pumpEventQueue();
    expect(
      calls.lastWhere((c) => c.method == 'updatePrayerWidget').arguments['adjustments'],
      [0, 0, 0, 4, 0],
    );
  });
}
