import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/state/prayer_log.dart';
import 'package:umrah_duas/state/worship_log.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('worship days', () {
    final today = DateTime(2026, 12, 30);
    DateTime ago(int days) => DateTime(2026, 12, 30 - days);
    late PrayerLog prayers;
    late WorshipLog log;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prayers = PrayerLog();
      log = WorshipLog(prayers);
      await prayers.load();
      await log.load();
    });

    test('begins with nothing', () {
      expect(log.streak(today), 0);
      expect(log.longest(today), 0);
      expect(log.total, 0);
    });

    test('a row up to yesterday stands while today is open', () async {
      for (final d in [3, 2, 1]) {
        await log.record(ago(d), Deed.adhkar);
      }
      expect(log.streak(today), 3);
      await log.record(today, Deed.quran);
      expect(log.streak(today), 4);
    });

    test('a gap ends the row; the longest and the total stay', () async {
      for (final d in [9, 8, 7, 6, 1]) {
        await log.record(ago(d), Deed.quran);
      }
      expect(log.streak(today), 1);
      expect(log.longest(today), 4);
      expect(log.daysInAll, 5);
      expect(log.streak(ago(-2)), 0);
      expect(log.total, 5);
    });

    test('days without required prayer neither break the row nor count',
        () async {
      await log.record(ago(5), Deed.quran);
      for (final d in [4, 3, 2]) {
        await prayers.setDayOff(ago(d), true);
      }
      await log.record(ago(3), Deed.tasbih);
      await log.record(ago(1), Deed.quran);
      expect(log.streak(today), 3);
    });

    test('the prayers count once all five are prayed', () async {
      for (var i = 0; i < 4; i++) {
        await prayers.setMark(today, i, PrayerMark.prayed);
      }
      expect(log.on(today), isEmpty);
      expect(log.daysInAll, 0);
      await prayers.setMark(today, 4, PrayerMark.prayed);
      expect(log.on(today), {Deed.prayers});
      expect(log.streak(today), 1);
      // Only the tracker marks them.
      await log.toggle(today, Deed.prayers);
      expect(log.on(today), {Deed.prayers});
    });

    test('ticks are kept, and unticking the last one leaves no day', () async {
      await log.record(today, Deed.quran);
      await log.record(today, Deed.quran);
      await log.toggle(today, Deed.kindness);
      await log.setShowCard(false);
      final again = WorshipLog(prayers);
      await again.load();
      expect(again.on(today), {Deed.quran, Deed.kindness});
      expect(again.showCard, isFalse);
      await again.toggle(today, Deed.quran);
      await again.toggle(today, Deed.kindness);
      expect(again.daysInAll, 0);
    });

    test('what cannot be read is dropped, the rest stays', () async {
      SharedPreferences.setMockInitialValues({
        'rafik_worship_v1':
            '{"2026-12-30":"qzp","x":"q","2026-12-29":5,"2026-12-28":""}',
      });
      await log.load();
      expect(log.on(today), {Deed.quran});
      expect(log.daysInAll, 1);
    });
  });

  test('the palm only grows, and a full one stays in the garden', () {
    expect(Palm.of(0).growth, 0);
    expect(Palm.of(0).stage, 0);
    expect(Palm.of(1).stage, 1);
    expect(Palm.of(299).finished, 0);
    expect(Palm.of(300).growth, 1);
    expect(Palm.of(300).finished, 0);
    expect(Palm.of(300).stage, 5);
    expect(Palm.of(301).finished, 1);
    expect(Palm.of(301).stage, 1);
  });
}
