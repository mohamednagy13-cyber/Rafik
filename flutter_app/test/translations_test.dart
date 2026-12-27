import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/l10n/card_labels.dart';
import 'package:umrah_duas/l10n/translations.dart';
import 'package:umrah_duas/models/dua_card.dart';
import 'package:umrah_duas/models/quran_edition.dart';

/// The languages whose content comes from assets/data/lang.
final fileLangs = AppLang.values.where(Translations.uses).toList();

Map<String, dynamic> file(AppLang lang) => jsonDecode(
      File('assets/data/lang/${lang.code}.json').readAsStringSync(),
    ) as Map<String, dynamic>;

Iterable<DuaCard> cards() sync* {
  final data = jsonDecode(File('assets/data/duas.json').readAsStringSync())
      as Map<String, dynamic>;
  for (final section in DuaSection.values) {
    for (final raw in data[section.jsonKey] as List<dynamic>? ?? const []) {
      yield DuaCard.fromJson(raw as Map<String, dynamic>, section);
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await CardLabels.load();
    for (final lang in fileLangs) {
      await Translations.load(lang);
    }
  });

  test('translations keep numbers, signs and script', () {
    final arabicLetters = RegExp('[ء-ي]');
    final count = RegExp(r'[(×]\d+\)');
    for (final lang in fileLangs) {
      final texts = (file(lang)['texts'] as Map<String, dynamic>)
          .cast<String, String>();
      for (final MapEntry(key: english, value: text) in texts.entries) {
        final reason = '${lang.code}: $english';
        expect(text.trim(), isNotEmpty, reason: reason);
        expect(arabicLetters.hasMatch(text), isFalse, reason: reason);
        expect('#'.allMatches(text).length, '#'.allMatches(english).length,
            reason: reason);
        expect('ﷺ'.allMatches(text).length, 'ﷺ'.allMatches(english).length,
            reason: reason);
        expect(count.allMatches(text).map((m) => m[0]).toSet(),
            count.allMatches(english).map((m) => m[0]).toSet(),
            reason: reason);
      }
    }
  });

  test('a missing translation is shown in English', () {
    expect(Translations.of(AppLang.fr, 'Not in the file'), 'Not in the file');
    expect(Translations.of(AppLang.fr, ['Kaaba', 'Not in the file']),
        ['Kaaba', 'Not in the file']);
    expect(AppLang.tr.pick(ar: 'مصر', en: 'Egypt', ur: 'مصر', id: 'Mesir'),
        'Mısır');
  });

  test('numbers are carried into labels from a file', () {
    expect(CardLabels.badge('صحيح مسلم (2720)', AppLang.bn),
        'সহীহ মুসলিম (2720)');
    expect(CardLabels.badge('الآية 26 - 27', AppLang.fr), 'Versets 26 - 27');
  });

  test('every dua has its meaning in every language', () {
    for (final lang in TranslationLang.values) {
      if (lang == TranslationLang.off) continue;
      for (final card in cards()) {
        expect(card.translationFor(lang), isNotNull,
            reason: '${lang.code} ${card.keyId}');
      }
    }
  });

  test('Quran cards quote the published edition word for word', () {
    for (final lang in fileLangs) {
      final edition = QuranEdition.forLang(lang);
      if (edition.lang != lang) continue;
      final ayat = (jsonDecode(
        File('assets/data/quran/editions/${edition.key}.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>)['ayat'] as List<dynamic>;
      final published = ayat
          .map((a) => ((a as List<dynamic>)[0] as String)
              .replaceAll(RegExp(r'\s*\[[\d০-৯]+\]'), ''))
          .toSet();
      final quran = file(lang)['quran'] as Map<String, dynamic>;
      expect(quran, isNotEmpty);
      for (final card in cards().where((c) => c.hasQuranAudio)) {
        if (card.startAyah != (card.endAyah ?? card.startAyah)) continue;
        final meaning = quran[
            '${card.surahNum}:${card.startAyah}-${card.startAyah}'] as String;
        expect(published.any((p) => p.contains(meaning)), isTrue,
            reason: '${lang.code} ${card.keyId}: $meaning');
      }
    }
  });

  test('Android widgets and notifications speak every language', () {
    final names = RegExp('name="([^"]+)"');
    Set<String?> keys(String dir) => names
        .allMatches(File('android/app/src/main/res/$dir/strings.xml')
            .readAsStringSync())
        .map((m) => m[1])
        .toSet();
    final english = keys('values');
    for (final lang in AppLang.values) {
      if (lang == AppLang.en) continue;
      // Android still uses the old code for Indonesian.
      expect(keys('values-${lang == AppLang.id ? 'in' : lang.code}'), english,
          reason: lang.code);
    }
    final kotlin = File('android/app/src/main/kotlin/com/umrahduas/'
            'umrah_duas/AppLanguage.kt')
        .readAsStringSync();
    for (final lang in AppLang.values) {
      expect(kotlin, contains('"${lang.code}"'));
    }
  });
}
