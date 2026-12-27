import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/services/prayer_calculator.dart';

/// The iPhone's widgets and notifications have their own copy of the Android
/// text and of the prayer calculation. These tests keep the copies the same.
void main() {
  test('the iPhone text is up to date with the Android text', () {
    final file = File('ios/Shared/native_text.json');
    final before = file.readAsStringSync();
    final run = Process.runSync('python3', ['tool/export_ios_text.py']);
    expect(run.exitCode, 0, reason: '${run.stderr}');
    final after = file.readAsStringSync();
    file.writeAsStringSync(before);
    expect(
      before == after,
      isTrue,
      reason: 'Run python3 tool/export_ios_text.py and commit the result',
    );
  }, onPlatform: const {'windows': Skip('needs python3')});

  test('the prayer times that the iPhone is tested with are the app\'s own',
      () {
    final rows = [
      for (final city in kCityPresets)
        for (final (year, month, day) in const [
          (2026, 6, 21),
          (2026, 12, 21),
          (2027, 2, 15), // Ramadan
          (2027, 5, 16), // Hajj
          (2028, 2, 29),
        ])
          for (final madhab in AsrMadhab.values)
            _row(city, DateTime(year, month, day), madhab),
    ];
    final expected = '[\n${rows.map(jsonEncode).join(',\n')}\n]\n';
    final file = File('ios/RunnerTests/prayer_times.json');
    if (Platform.environment['UPDATE_IOS_FIXTURE'] == '1') {
      file.writeAsStringSync(expected);
    }
    expect(
      file.readAsStringSync() == expected,
      isTrue,
      reason: 'The calculation changed. Change PrayerTimeEngine.swift too, '
          'then run this test with UPDATE_IOS_FIXTURE=1',
    );
  });
}

Map<String, Object> _row(CityPreset city, DateTime date, AsrMadhab madhab) {
  final day = PrayerCalculator.calculate(
    date: date,
    lat: city.lat,
    lng: city.lng,
    utcOffsetHours: city.utcOffsetHours,
    method: city.defaultMethod,
    madhab: madhab,
  );
  final hijri = day.hijriDate;
  return {
    'city': city.id,
    'date': [date.year, date.month, date.day],
    'lat': city.lat,
    'lng': city.lng,
    'utcOffset': city.utcOffsetHours,
    'method': city.defaultMethod.key,
    'madhab': madhab.key,
    'hijri': [hijri.year, hijri.month, hijri.day],
    'minutes': [
      for (final (_, time) in day.fivePrayers) time.difference(date).inMinutes,
    ],
  };
}
