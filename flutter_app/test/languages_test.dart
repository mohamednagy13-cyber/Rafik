import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/l10n/card_labels.dart';
import 'package:umrah_duas/models/hajj_step.dart';
import 'package:umrah_duas/models/umrah_step.dart';

Map<String, dynamic> arb(AppLang lang) => jsonDecode(
      File('lib/l10n/app_${lang.code}.arb').readAsStringSync(),
    ) as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every language has every text with the same placeholders', () {
    final english = arb(AppLang.en);
    final keys = english.keys.where((k) => !k.startsWith('@')).toSet();
    final placeholder = RegExp(r'\{\w+\}');
    // Names only: a plural text repeats its placeholder in each form.
    List<String> holes(String s) =>
        placeholder.allMatches(s).map((m) => m.group(0)!).toSet().toList()
          ..sort();
    for (final lang in AppLang.values) {
      final data = arb(lang);
      expect(data.keys.where((k) => !k.startsWith('@')).toSet(), keys,
          reason: lang.code);
      for (final key in keys) {
        expect(holes(data[key] as String), holes(english[key] as String),
            reason: '${lang.code} $key');
      }
    }
  });

  test('every dua title and label has a translation', () async {
    await CardLabels.load();
    final data = {
      for (final name in ['duas', 'daily_duas'])
        ...jsonDecode(File('assets/data/$name.json').readAsStringSync())
            as Map<String, dynamic>,
    };
    final arabicLetters = RegExp(r'[ء-ي]');
    for (final cards in data.values) {
      for (final raw in cards as List<dynamic>) {
        final card = raw as Map<String, dynamic>;
        for (final field in ['title', 'titleMorning', 'titleEvening']) {
          final title = card[field] as String?;
          if (title == null) continue;
          expect(CardLabels.title(title, AppLang.ur), isNot(title));
          // Some English titles keep the honorific sign ﷺ, not letters.
          expect(arabicLetters.hasMatch(CardLabels.title(title, AppLang.en)),
              isFalse,
              reason: title);
        }
        final badge = card['badge'] as String;
        expect(arabicLetters.hasMatch(CardLabels.badge(badge, AppLang.id)),
            isFalse,
            reason: badge);
      }
    }
  });

  test('numbers are carried into translated labels', () async {
    await CardLabels.load();
    expect(CardLabels.badge('صحيح مسلم (2720)', AppLang.en),
        'Sahih Muslim (2720)');
    expect(CardLabels.badge('الآية 26 - 27', AppLang.id), 'Ayat 26 - 27');
    expect(CardLabels.badge('صحيح مسلم (2720)', AppLang.ar),
        'صحيح مسلم (2720)');
  });

  test('guide steps are complete in all four languages', () {
    for (final lang in AppLang.values) {
      for (final step in kUmrahGuideSteps) {
        expect(step.rulings(lang).length, step.rulingsAr.length);
      }
      for (final step in kHajjGuideSteps) {
        expect(step.title(lang), isNotEmpty);
        expect(step.rulings(lang).length, step.rulingsAr.length);
      }
    }
  });
}
