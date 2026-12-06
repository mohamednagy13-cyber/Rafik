import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/dua_card.dart';

void main() {
  DuaCard card(Map<String, dynamic> extra, [DuaSection s = DuaSection.sunnah]) =>
      DuaCard.fromJson({'title': 't', 'dua': 'd', ...extra}, s);

  test('an unreviewed dua shows no source line', () {
    expect(card({}).sourceLine(AppLang.ar.l10n), isNull);
    expect(card({'reference': 'x'}).sourceLine(AppLang.en.l10n), isNull);
    expect(card({'sourceType': 'unknown'}).sourceLine(AppLang.en.l10n), isNull);
  });

  test('a reviewed dua shows its type and reference', () {
    final c = card({'sourceType': 'hadith', 'reference': 'صحيح مسلم (2720)'});
    expect(c.sourceLine(AppLang.ar.l10n), 'حديث · صحيح مسلم (2720)');
    expect(c.sourceLine(AppLang.en.l10n), 'Hadith · صحيح مسلم (2720)');
    expect(card({'sourceType': 'general'}).sourceLine(AppLang.en.l10n),
        'General supplication');
  });

  test('the source survives the morning/evening switch', () {
    final c = card(
      {'sourceType': 'hadith', 'reference': 'r'},
      DuaSection.adhkar,
    ).resolveForTime(AdhkarTimeMode.evening);
    expect(c.sourceLine(AppLang.en.l10n), 'Hadith · r');
  });

  test('every source in duas.json is well formed', () {
    final data = jsonDecode(File('assets/data/duas.json').readAsStringSync())
        as Map<String, dynamic>;
    for (final section in data.entries) {
      for (final raw in section.value as List<dynamic>) {
        final c = raw as Map<String, dynamic>;
        final type = c['sourceType'] as String?;
        final ref = (c['reference'] as String?)?.trim() ?? '';
        final where = '${section.key}: ${c['title']}';
        if (type == null) {
          expect(ref, isEmpty, reason: '$where has a reference but no type');
          continue;
        }
        expect(DuaCard.sourceTypes, contains(type), reason: where);
        if (type != 'general') {
          expect(ref, isNotEmpty, reason: '$where needs a reference');
        }
      }
    }
  });
}
