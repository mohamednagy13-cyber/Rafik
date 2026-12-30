import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/services/app_backup.dart';
import 'package:umrah_duas/services/pilgrim_store.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/widgets/backup_card.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

const _oldPhone = <String, Object>{
  'umrah_app_lang': 'id',
  'pilgrim_contacts_v1': '[{"name":"Ahmad","phone":"+966500000000"}]',
  'pilgrim_lost_card_v1': '{"hotel":"فندق"}',
  'umrah_wasiyya_v1': '[{"id":"1","personName":"Ibu","requestText":"Doa"}]',
  'quran_bookmark_v1': 292,
  'quran_khatma_v1': '{"start":"2026-12-20","days":30}',
  'umrah_font_size': 28.0,
  'rafik_azan_prayers_v1': ['1', '0', '1', '1', '1'],
  'umrah_rem_morning_on': true,
};

Matcher _problem(BackupProblem problem) => throwsA(
    isA<BackupException>().having((e) => e.problem, 'problem', problem));

String _file({Object? format = 1, Object? values = const {}}) => jsonEncode({
      'app': 'rafik',
      'format': format,
      'createdAt': '2026-12-26T10:00:00.000',
      'values': values,
    });

void main() {
  setUpAll(() => loadFonts(robotoPath));

  test('every setting in the source is backed up or left out on purpose', () {
    final found = <String>{};
    for (final dir in ['lib/state', 'lib/services', 'lib/models']) {
      for (final f in Directory(dir).listSync().whereType<File>()) {
        if (f.path.endsWith('app_backup.dart')) continue;
        final source = f.readAsStringSync();
        for (final m in RegExp(
          r"(?:prefs\s*\.\s*\w+\(\s*|\w*[kK]ey(?:\([^)]*\))? = |=>\s*)"
          r"'([a-z]+_[a-z0-9_]*(?:\$\{id\}[a-z0-9_]*)?)'",
        ).allMatches(source)) {
          final key = m[1]!;
          key.contains(r'${id}')
              ? found.addAll([
                  for (final id in ['hotel', 'tent'])
                    key.replaceAll(r'${id}', id),
                ])
              : found.add(key);
        }
      }
    }
    expect(found, {...AppBackup.keys.keys, ...AppBackup.leftOut});
  });

  test('a backup brings everything back and removes what it lacks', () async {
    SharedPreferences.setMockInitialValues(_oldPhone);
    final backup = await AppBackup.capture(now: DateTime(2026, 12, 26, 13));
    expect(backup.filename, 'rafiqy-backup-2026-12-26.json');
    final text = backup.encode();

    SharedPreferences.setMockInitialValues({
      'umrah_app_lang': 'en',
      'pilgrim_place_tent_v1': '{"lat":1,"lng":1}',
      'umrah_last_index': 4,
    });
    await AppBackup.decode(text).restore();
    final prefs = await SharedPreferences.getInstance();
    expect({for (final k in prefs.getKeys()) k: prefs.get(k)},
        {..._oldPhone, 'umrah_last_index': 4});
  });

  test('whole numbers written by a browser come back as decimals', () {
    final backup = AppBackup.decode(_file(values: {'umrah_font_size': 28}));
    expect(backup.values['umrah_font_size'], isA<double>());
  });

  test('files that are no use are refused', () {
    for (final text in [
      '',
      'not json',
      '[]',
      '{"app":"other"}',
      _file(format: 'x'),
      _file(),
      _file(values: {'unknown': 1}),
      _file(values: {'quran_bookmark_v1': 'text'}),
      _file(values: {'umrah_prayer_lat': 900.0}),
      _file(values: {'umrah_wasiyya_v1': '[1]'}),
      _file(values: {'umrah_wasiyya_v1': '{'}),
    ]) {
      expect(() => AppBackup.decode(text), _problem(BackupProblem.notABackup),
          reason: text);
    }
    expect(() => AppBackup.decode(_file(format: 2)),
        _problem(BackupProblem.tooNew));
  });

  Future<AppController> settings(
    WidgetTester tester, {
    Future<bool> Function(String, String)? save,
    Future<String?> Function()? open,
    Map<String, Object> prefs = const {},
  }) async {
    final c = await startController(tester, prefs);
    await showScreen(
      tester,
      c,
      () => SingleChildScrollView(
        child: BackupCard(
          controller: c,
          save: save ?? (_, _) async => true,
          open: open ?? () async => null,
        ),
      ),
    );
    return c;
  }

  final l10n = AppLang.en.l10n;

  testWidgets('restoring asks first, then the running app has the data', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(_oldPhone);
    final text = (await AppBackup.capture()).encode();
    final c = await settings(tester,
        open: () async => text,
        prefs: {
          'umrah_favorites_v1': ['x'],
          'rafik_tasbih_target_v1': 100,
        });

    await tester.tap(find.text(l10n.backupRestore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(c.lang, AppLang.en);

    await tester.tap(find.text(l10n.backupRestore));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, l10n.backupRestore));
    await tester.pumpAndSettle();
    expect(find.text(AppLang.id.l10n.backupRestored), findsOneWidget);
    expect(c.lang, AppLang.id);
    expect(c.wasiyyaItems.single.personName, 'Ibu');
    expect(c.quranProgress.bookmark, 292);
    expect(c.quranProgress.khatma!.days, 30);
    expect(c.duaFontSize, 28);
    expect(c.azanPrayers, [true, false, true, true, true]);
    expect(c.morningReminderEnabled, isTrue);
    expect(c.favoritesCount, 0);
    expect(c.tasbih.target, 33);
    expect((await PilgrimStore.loadContacts()).single.name, 'Ahmad');
  });

  testWidgets('a restore clears a khatma and requests the backup lacks', (
    tester,
  ) async {
    final c = await settings(tester,
        open: () async => _file(values: {'umrah_app_lang': 'en'}),
        prefs: {
          'quran_khatma_v1': _oldPhone['quran_khatma_v1']!,
          'umrah_wasiyya_v1': _oldPhone['umrah_wasiyya_v1']!,
          'rafik_azan_prayers_v1': ['0', '0', '0', '0', '0'],
        });
    expect(c.quranProgress.khatma, isNotNull);
    await tester.tap(find.text(l10n.backupRestore));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, l10n.backupRestore));
    await tester.pumpAndSettle();
    expect(c.quranProgress.khatma, isNull);
    expect(c.wasiyyaItems, isEmpty);
    expect(c.azanPrayers, everyElement(isTrue));
  });

  testWidgets('a wrong file says so and changes nothing', (tester) async {
    final c = await settings(tester,
        open: () async => 'a photo', prefs: {'quran_bookmark_v1': 5});
    await tester.tap(find.text(l10n.backupRestore));
    await tester.pumpAndSettle();
    expect(find.text(l10n.backupNotValid), findsOneWidget);
    expect(c.quranProgress.bookmark, 5);
  });

  testWidgets('saving reports success, cancelling and failure', (tester) async {
    var answer = true;
    var broken = false;
    String? text;
    await settings(tester, save: (t, _) async {
      if (broken) throw PlatformException(code: 'file_failed');
      text = t;
      return answer;
    });
    await tester.tap(find.text(l10n.backupSave));
    await tester.pumpAndSettle();
    expect(find.text(l10n.backupSaved), findsOneWidget);
    expect(AppBackup.decode(text!).values['umrah_app_lang'], 'en');

    answer = false;
    await tester.tap(find.text(l10n.backupSave));
    await tester.pumpAndSettle();
    expect(find.text(l10n.backupSaved), findsNothing);

    broken = true;
    await tester.tap(find.text(l10n.backupSave));
    await tester.pumpAndSettle();
    expect(find.text(l10n.backupSaveFailed), findsOneWidget);
  });
}
