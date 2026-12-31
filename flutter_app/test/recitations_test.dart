import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/models/quran.dart';
import 'package:umrah_duas/models/reciter.dart';
import 'package:umrah_duas/services/audio_cache.dart';
import 'package:umrah_duas/services/audio_cache_io.dart' as phone_store;
import 'package:umrah_duas/state/recitations.dart';

String _read(String path) => File(path).readAsStringSync();

final Quran quran = Quran.parse(
  uthmani: _read('assets/data/quran/quran-uthmani.txt'),
  simpleClean: _read('assets/data/quran/quran-simple-clean.txt'),
  metaJson: _read('assets/data/quran/quran-meta.json'),
);

/// Files in memory. [offline] makes every download fail.
class _Store extends AudioCacheStore {
  final Map<String, String> files = {};
  bool offline = false;
  int failOnce = 0;
  void Function()? onFetch;

  @override
  Future<bool> cacheUrl(String key, String url) async {
    onFetch?.call();
    if (offline) return false;
    if (failOnce > 0) {
      failOnce--;
      return false;
    }
    files[key] = url;
    return true;
  }

  @override
  Future<Map<String, int>> sizes(String folder) async => {
    for (final key in files.keys)
      if (folder.isEmpty ? !key.contains('/') : key.startsWith(folder))
        key: 1000,
  };

  @override
  Future<void> delete(Iterable<String> keys) async =>
      keys.toList().forEach(files.remove);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Store store;
  late Recitations r;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = _Store();
    r = Recitations(store, keep: () => {'112_1'});
  });

  test('each reciter has its own files; Alafasy keeps the old names', () {
    expect(Reciter.alafasy.key(2, 255), '2_255');
    expect(
      Reciter.alafasy.url(2, 255),
      'https://everyayah.com/data/Alafasy_128kbps/002255.mp3',
    );
    final keys = {for (final v in Reciter.values) v.key(1, 1)};
    expect(keys, hasLength(Reciter.values.length));
    expect(Reciter.fromName('gone'), Reciter.alafasy);
  });

  test(
    'a surah is saved for one reciter, and a second save fetches nothing',
    () async {
      expect(await r.save(quran, Reciter.ayyoub, [108, 112]), SaveResult.done);
      expect(r.saved(Reciter.ayyoub).suras, {108, 112});
      expect(r.saved(Reciter.ayyoub).bytes, 7000);
      expect(r.saved(Reciter.alafasy).suras, isEmpty);
      expect(r.saving, isNull);

      store.onFetch = () => fail('fetched again');
      expect(await r.save(quran, Reciter.ayyoub, [108]), SaveResult.done);
    },
  );

  test('one failed file is tried again; no internet stops the save', () async {
    store.failOnce = 1;
    expect(await r.save(quran, Reciter.basfar, [112]), SaveResult.done);
    store.offline = true;
    expect(await r.save(quran, Reciter.basfar, [1]), SaveResult.failed);
    expect(r.isSaved(Reciter.basfar, 1), isFalse);
    expect(r.saving, isNull);
  });

  test('a stopped save goes on where it was', () async {
    store.onFetch = r.stopSaving;
    expect(await r.save(quran, Reciter.akhdar, [2]), SaveResult.stopped);
    expect(store.files, hasLength(6));
    store.onFetch = null;
    expect(await r.save(quran, Reciter.akhdar, [2]), SaveResult.done);
    expect(r.total, 280);
    expect(r.isSaved(Reciter.akhdar, 2), isTrue);
  });

  test('deleting leaves other reciters and the audio of the duas', () async {
    await r.save(quran, Reciter.alafasy, [112]);
    await r.save(quran, Reciter.hudhaify, [112]);
    store.files['dua_x'] = '';
    await r.delete(quran, Reciter.alafasy);
    expect(store.files.keys.where((k) => !k.contains('/')), {'112_1', 'dua_x'});
    expect(r.isSaved(Reciter.hudhaify, 112), isTrue);
  });

  test('no internet is noticed before the player starts to wait', () async {
    const url = 'https://everyayah.com/data/Alafasy_128kbps/002255.mp3';
    final phone = phone_store.AudioCacheStore();
    expect(
      await phone.canReach(
        url,
        lookup: (host) async {
          expect(host, 'everyayah.com');
          return [InternetAddress('192.0.2.1')];
        },
      ),
      isTrue,
    );
    expect(
      await phone.canReach(
        url,
        lookup: (_) async => throw const SocketException('no network'),
      ),
      isFalse,
    );
    expect(
      await phone.canReach(
        url,
        wait: const Duration(milliseconds: 10),
        lookup: (_) => Completer<List<InternetAddress>>().future,
      ),
      isFalse,
    );
  });

  test('the chosen reciter is remembered', () async {
    await r.choose(Reciter.hudhaify);
    final again = Recitations(store, keep: () => {});
    await again.load();
    expect(again.reciter, Reciter.hudhaify);
  });

  test('a reciter is found whichever way the name is spelled', () {
    List<Reciter> found(String q) => [
      for (final v in Reciter.values)
        if (v.matches(q)) v,
    ];
    const minshawi = [Reciter.minshawi, Reciter.minshawiMujawwad];
    for (final q in [
      'Minshawy', 'menshawi', 'el-minshawi', 'المنشاوى', 'منشاوي', //
      'صديق المنشاوي', 'mohammed minsh',
    ]) {
      expect(found(q), minshawi, reason: q);
    }
    expect(found('Sudais'), [Reciter.sudais]);
    expect(found('السديس'), [Reciter.sudais]);
    expect(found('ayoub'), [Reciter.ayyoub]);
    expect(found('أيوب'), [Reciter.ayyoub]);
    expect(found('  '), Reciter.values);
    expect(found('zzz'), isEmpty);
    // Names written as one word, the article joined on, or half typed.
    const abdulBasit = [Reciter.abdulBasit, Reciter.abdulBasitMujawwad];
    for (final q in [
      'Abdulbasit',
      'عبدالباسط',
      'عبد الباسط',
      'عبدالباسط عبدالصمد',
    ]) {
      expect(found(q), abdulBasit, reason: q);
    }
    for (final q in [
      'Alsudais', 'al sudais', 'Abdulrahman', 'عبدالرحمن السديس', 'السد', //
      // As an Urdu keyboard writes it.
      'السدیس',
    ]) {
      expect(found(q), [Reciter.sudais], reason: q);
    }
    expect(found('الس'), contains(Reciter.sudais));
    expect(found('Alghamdi'), [Reciter.ghamdi]);
    expect(found('عبدالله بصفر'), [Reciter.basfar]);
    expect(found('مشاري راشد'), [Reciter.alafasy]);
    expect(found('Mashari Rashed'), [Reciter.alafasy]);
    expect(found('Şureym'), [Reciter.shuraym]);
    // Letters no name is written in are not the same as an empty box.
    expect(found('मिशारी'), isEmpty);
  });

  test('the folders and the styles', () {
    expect({
      for (final v in Reciter.values) v.source,
    }, hasLength(Reciter.values.length));
    expect(
      [
        for (final v in Reciter.values)
          if (v.style == RecitationStyle.mujawwad) v,
      ],
      [
        Reciter.husaryMujawwad,
        Reciter.minshawiMujawwad,
        Reciter.abdulBasitMujawwad,
      ],
    );
  });

  test('favourites are remembered, and one that is gone is left out', () async {
    SharedPreferences.setMockInitialValues({
      'quran_reciter_favourites_v1': ['gone', 'basfar'],
    });
    await r.load();
    expect(r.favourites, {Reciter.basfar});
    await r.toggleFavourite(Reciter.sudais);
    await r.toggleFavourite(Reciter.basfar);
    final again = Recitations(store, keep: () => {});
    await again.load();
    expect(again.favourites, {Reciter.sudais});
  });
}
