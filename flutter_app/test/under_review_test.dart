import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/divine_names.dart';
import 'package:umrah_duas/models/dua_about.dart';
import 'package:umrah_duas/models/guidance.dart';

/// Run with `--dart-define=DUA_DRAFTS=false` too: that is what a release build
/// uses, and a plain test run cannot tell the two apart.
void main() {
  test('names and guidance show while they wait for review', () {
    final names = DivineNames.parse(
      File('assets/data/names.json').readAsStringSync(),
    );
    final guidance = Guidance.fromJson(
      jsonDecode(File('assets/data/guidance.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    for (final lang in AppLang.values) {
      expect(names.visible(lang), hasLength(99), reason: lang.code);
      expect(guidance.visible(lang), guidance.topics, reason: lang.code);
    }
  });

  test('unreviewed duas keep their own switch', () {
    expect(
      DuaAbout.showDrafts,
      const bool.fromEnvironment('DUA_DRAFTS', defaultValue: true),
    );
  });
}
