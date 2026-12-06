import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/state/app_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Controllers are not disposed: init() leaves an audio cache check running.
  Future<AppController> load(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    final controller = AppController();
    await controller.init();
    return controller;
  }

  test('every dua has its own favorite id', () async {
    final c = await load({});
    final ids = [
      for (final s in DuaSection.values)
        for (final card in c.sectionCards(s)) card.keyId,
    ];
    expect(ids.toSet().length, ids.length);
  });

  test('a favorite saved under a shared title keeps all its cards', () async {
    final probe = await load({});
    final quran = probe.sectionCards(DuaSection.quran);
    final shared = quran[1].legacyKeyId;
    final sameTitle = quran.where((c) => c.legacyKeyId == shared).toList();
    expect(sameTitle.length, greaterThan(1));

    final c = await load({
      'umrah_favorites_v1': <String>[shared],
    });
    expect(sameTitle.every(c.isFavorite), isTrue);
    expect(c.favoritesCount, sameTitle.length);
  });

  test('saving one Quran dua no longer saves its namesakes', () async {
    final c = await load({});
    c.openSectionAndCard(DuaSection.quran, 1);
    await c.toggleCurrentFavorite();
    expect(c.favoritesCount, 1);
    final quran = c.sectionCards(DuaSection.quran);
    expect(quran.where(c.isFavorite).length, 1);
  });
}
