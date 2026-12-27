import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/l10n/card_labels.dart';
import 'package:umrah_duas/models/dua_about.dart';
import 'package:umrah_duas/models/dua_card.dart';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/data/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// id → the card as written, with its notes.
Map<String, (DuaSection, Map<String, dynamic>)> _cards() => {
  for (final name in ['duas', 'daily_duas'])
    for (final MapEntry(key: section, value: list) in _json(name).entries)
      for (final (i, card) in (list as List).indexed)
        '$section-${'${i + 1}'.padLeft(2, '0')}': (
          DuaSection.values.byName(section),
          card as Map<String, dynamic>,
        ),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final notes = _json('dua_notes');
  final about = notes['cards'] as Map<String, dynamic>;
  final cards = _cards();

  setUpAll(() async {
    await CardLabels.load();
    DuaAbout.loadCollections(notes['collections'] as Map<String, dynamic>);
  });
  tearDown(() => DuaAbout.showDrafts = true);

  test('every dua has a source and a note in every language', () {
    expect(about.keys.toSet(), cards.keys.toSet());
    for (final id in cards.keys) {
      final a = DuaAbout.fromJson(about[id] as Map<String, dynamic>);
      expect(DuaCard.sourceTypes, contains(a.type), reason: id);
      if (a.type != 'general') expect(a.refs, isNotEmpty, reason: id);
      for (final lang in ['en', 'ur', 'id']) {
        expect(a.notes[lang]?.trim(), isNotEmpty, reason: '$id $lang');
      }
      for (final r in a.references) {
        expect(
          r.isQuran || DuaAbout.collections.containsKey(r.collection),
          isTrue,
          reason: '$id ${r.collection}',
        );
      }
      final (_, card) = cards[id]!;
      expect((card['hint'] as String).trim(), isNotEmpty, reason: id);
    }
  });

  test('a dua from the Quran points to its own verses', () {
    for (final MapEntry(key: id, value: (_, card)) in cards.entries) {
      final sura = card['surahNum'];
      if (sura is! int || sura < 1) continue;
      final from = card['startAyah'];
      final to = card['endAyah'] ?? from;
      final a = DuaAbout.fromJson(about[id] as Map<String, dynamic>);
      expect(a.type, 'quran', reason: id);
      expect(
        a.refs.first,
        // fasting-01 also cites the next verse, which praises asking then.
        id == 'fasting-01'
            ? 'quran:3:16-17'
            : 'quran:$sura:$from${to == from ? '' : '-$to'}',
        reason: id,
      );
    }
  });

  test('links go to the verse or the hadith', () {
    expect(
      '${DuaReference('quran:2:285-286').url}',
      'https://quran.com/2/285-286',
    );
    expect(
      '${DuaReference('muslim:2720').url}',
      'https://sunnah.com/muslim:2720',
    );
    expect(DuaReference('hakim').url, isNull);
    expect(DuaReference('ahmad:15367').url, isNull);
  });

  group('review', () {
    DuaCard build(
      String id, {
      List<AppLang> approve = const [],
      String changed = '',
    }) {
      final (section, json) = cards[id]!;
      final entry = Map<String, dynamic>.from(about[id] as Map)
        ..['review'] = <String, dynamic>{};
      final plain = DuaCard.fromJson(
        json,
        section,
        about: DuaAbout.fromJson(entry),
      );
      entry['review'] = {
        for (final lang in approve)
          lang.code: {'text': plain.about!.wording(plain, lang) + changed},
      };
      return DuaCard.fromJson(json, section, about: DuaAbout.fromJson(entry));
    }

    setUp(() => DuaAbout.showDrafts = false);

    test('a new dua stays hidden until the language is approved', () {
      expect(build('sleep-01').visibleIn(AppLang.ar), isFalse);
      final arabic = build('sleep-01', approve: [AppLang.ar]);
      expect(arabic.visibleIn(AppLang.ar), isTrue);
      expect(arabic.visibleIn(AppLang.ur), isFalse);
      // A reader of Urdu alone does not replace the scholar.
      expect(
        build('sleep-01', approve: [AppLang.ur]).visibleIn(AppLang.ur),
        isFalse,
      );
      expect(
        build(
          'sleep-01',
          approve: [AppLang.ar, AppLang.ur],
        ).visibleIn(AppLang.ur),
        isTrue,
      );
    });

    test('a changed text loses its approval', () {
      expect(
        build('sleep-01', approve: [AppLang.ar], changed: ' x')
            .visibleIn(AppLang.ar),
        isFalse,
      );
    });

    test('an older dua shows, without its unapproved source and note', () {
      final card = build('sunnah-02');
      expect(card.visibleIn(AppLang.en), isTrue);
      expect(card.sourceLine(AppLang.en.l10n), isNull);
      expect(card.noteIn(AppLang.en), (card.hint, AppLang.ar));

      final ok = build('sunnah-02', approve: [AppLang.ar, AppLang.en]);
      expect(ok.sourceLine(AppLang.en.l10n), isNotNull);
      expect(ok.noteIn(AppLang.en).$2, AppLang.en);
      expect(ok.noteIn(AppLang.id).$2, AppLang.ar);
    });

    test('a verse always shows where it is from', () {
      expect(build('quran-01').sourceLine(AppLang.en.l10n), isNotNull);
    });
  });

  // The review scripts are in Python; what they approve has to be the text the
  // app compares with.
  test('the review scripts build the same wording', () {
    final ProcessResult result;
    try {
      result = Process.runSync(
        'python3',
        [
          '-B',
          '-c',
          'import json,sys; sys.path.insert(0,"../content_review"); '
              'from dua_review import load,wording,SHEETS; n,c,t=load(); '
              'print(json.dumps({k:[wording(s,d,a,l,t) for l in SHEETS] '
              'for k,s,d,a in c}))',
        ],
      );
    } on ProcessException {
      markTestSkipped('needs python3');
      return;
    }
    expect(result.exitCode, 0, reason: '${result.stderr}');
    final python = jsonDecode(result.stdout as String) as Map<String, dynamic>;
    for (final MapEntry(key: id, value: (section, json)) in cards.entries) {
      final card = DuaCard.fromJson(
        json,
        section,
        about: DuaAbout.fromJson(about[id] as Map<String, dynamic>),
      );
      expect(python[id], [
        for (final lang in [AppLang.ar, AppLang.en, AppLang.ur, AppLang.id])
          card.about!.wording(card, lang),
      ], reason: id);
    }
  });
}
