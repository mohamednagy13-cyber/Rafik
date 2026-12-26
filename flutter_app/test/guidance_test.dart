import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:umrah_duas/l10n/app_lang.dart';
import 'package:umrah_duas/models/guidance.dart';
import 'package:umrah_duas/models/hajj_step.dart';
import 'package:umrah_duas/screens/guidance_screen.dart';
import 'package:umrah_duas/screens/umrah_guide_tab.dart';
import 'package:umrah_duas/state/app_controller.dart';
import 'package:umrah_duas/widgets/rite_drawing.dart';

import 'support/app_host.dart';
import 'support/render_check.dart';

Map<String, dynamic> _json() => jsonDecode(
      File('assets/data/guidance.json').readAsStringSync(),
    ) as Map<String, dynamic>;

/// Every item of a topic, wherever it stands in the file.
Iterable<Map<String, dynamic>> _items(dynamic node) sync* {
  if (node is Map<String, dynamic>) {
    if (node.containsKey('kind')) yield node;
    yield* node.values.expand(_items);
  } else if (node is List) {
    yield* node.expand(_items);
  }
}

void _approve(Map<String, dynamic> item, String lang) {
  final fix = item['fix'] as Map<String, dynamic>?;
  final text = (item['text'] as Map<String, dynamic>)[lang] as String;
  (item['review'] as Map<String, dynamic>)[lang] = {
    'by': 'Test',
    'on': '2026-12-26',
    'text': fix == null ? text : '$text\n${fix[lang]}',
  };
}

Map<String, dynamic> _topic(Map<String, dynamic> json, String id) =>
    (json['topics'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((t) => t['id'] == id);

List<String> _visible(Map<String, dynamic> json, AppLang lang) =>
    Guidance.fromJson(json, drafts: false).visible(lang).map((t) => t.id).toList();

Widget _guide(AppController c) =>
    UmrahGuideTab(controller: c, onOpenWasiyya: () {});

void main() {
  setUpAll(() => loadFonts('assets/fonts/NotoSansArabic-Regular.ttf'));

  group('content', () {
    final guidance = Guidance.fromJson(_json(), drafts: true);

    test('every item has four languages and a source that resolves', () {
      final ids = <String>{};
      for (final item in guidance.topics.expand((t) => t.items)) {
        expect(ids.add(item.id), isTrue, reason: 'repeated ${item.id}');
        expect(item.sources, isNotEmpty, reason: item.id);
        expect(item.fix != null, item.kind == GuidanceKind.mistake,
            reason: item.id);
        for (final lang in AppLang.values) {
          expect(item.text.of(lang).trim(), isNotEmpty, reason: item.id);
          for (final key in item.sources) {
            final source = guidance.source(key, lang);
            expect(source.title, isNotEmpty);
            expect(source.url.scheme, 'https');
          }
        }
      }
      expect(ids.length, greaterThan(100));
    });

    test('drawings and step links name things that exist', () {
      final topics = {for (final t in guidance.topics) t.id};
      expect(topics, containsAll({...kStepTopics.values.expand((t) => t)}));
      final drawings = guidance.topics
          .expand((t) => t.sections)
          .map((s) => s.drawing)
          .nonNulls;
      expect(drawings.toSet(), {'miqats', 'tawaf', 'sai'});
      for (final s in guidance.topics.expand((t) => t.sections)) {
        expect(s.caption != null, s.drawing != null, reason: s.id);
      }
      expect(RiteDrawingKind.values.map((k) => k.name),
          containsAll(drawings.toSet()));
    });
  });

  group('release gate', () {
    test('nothing without an approval is shown', () {
      final json = _json();
      for (final item in _items(json)) {
        item['review'] = <String, dynamic>{};
      }
      for (final lang in AppLang.values) {
        expect(_visible(json, lang), isEmpty);
      }
    });

    test('what the file says is approved was approved by someone', () {
      for (final item in _items(_json())) {
        for (final review in (item['review'] as Map<String, dynamic>).values) {
          expect((review as Map<String, dynamic>)['by'], isNotEmpty,
              reason: '${item['id']}');
          expect(review['on'], isNotEmpty, reason: '${item['id']}');
        }
      }
    });

    test('a topic shows once all of it is approved, not before', () {
      final json = _json();
      final items = _items(_topic(json, 'women')).toList();
      for (final item in items) {
        item['review'] = <String, dynamic>{};
      }
      for (final item in items.skip(1)) {
        _approve(item, 'ar');
      }
      expect(_visible(json, AppLang.ar), isNot(contains('women')));
      _approve(items.first, 'ar');
      expect(_visible(json, AppLang.ar), contains('women'));
    });

    test('a translation needs its own approval, besides the Arabic', () {
      final json = _json();
      final items = _items(_topic(json, 'ihram')).toList();
      for (final item in items) {
        item['review'] = <String, dynamic>{};
        _approve(item, 'ur');
      }
      expect(_visible(json, AppLang.ur), isNot(contains('ihram')));
      for (final item in items) {
        _approve(item, 'ar');
      }
      expect(_visible(json, AppLang.ur), contains('ihram'));
      expect(_visible(json, AppLang.id), isNot(contains('ihram')));
    });

    test('changing a text or a correction cancels its approval', () {
      for (final part in ['text', 'fix']) {
        final json = _json();
        final items = _items(_topic(json, 'mistakes')).toList();
        for (final item in items) {
          _approve(item, 'ar');
        }
        expect(_visible(json, AppLang.ar), contains('mistakes'));
        (items.first[part] as Map<String, dynamic>)['ar'] = 'نص آخر';
        expect(_visible(json, AppLang.ar), isNot(contains('mistakes')));
      }
    });
  });

  group('three kinds of Hajj', () {
    List<String> steps(HajjType type) => Guidance.fromJson(_json(), drafts: true)
        .hajjPaths(AppLang.en)
        .firstWhere((p) => p.type == type)
        .steps
        .map((s) => s.id)
        .toList();
    final shared = [for (final s in kHajjGuideSteps) s.id];

    test('each has its own opening steps and the shared ones in order', () {
      expect(steps(HajjType.tamattu), ['hajj_umrah_first', ...shared]);
      for (final type in [HajjType.qiran, HajjType.ifrad]) {
        expect(steps(type), ['hajj_miqat', 'hajj_qudum', ...shared]);
      }
    });

    testWidgets('choosing one keeps the ticks and is remembered',
        (tester) async {
      final c = await startController(tester, {
        'hajj_completed_steps_v1': ['hajj_tarwiyah'],
      });
      expect(c.hajjSteps, kHajjGuideSteps);
      await c.setHajjType(HajjType.tamattu);
      expect(c.hajjSteps.length, 11);
      expect(c.hajjStepsDone, 1);
      await c.toggleHajjStep('hajj_umrah_first');
      expect(c.hajjStepsDone, 2);

      // A tick on a Tamattu step does not count towards Ifrad.
      await c.setHajjType(HajjType.ifrad);
      expect(c.hajjSteps.length, 12);
      expect(c.hajjStepsDone, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('hajj_type_v1'), 'ifrad');
    });

    testWidgets('the timeline follows the choice', (tester) async {
      final c = await startController(tester, {'umrah_guide_mode_v1': 'hajj'});
      await showScreen(tester, c, () => _guide(c));
      expect(find.text('Which Hajj are you doing?'), findsOneWidget);
      expect(find.text(AppLang.en.l10n.stepsDone(0, 10)), findsOneWidget);

      await tester.tap(find.text('Ifrad'));
      await tester.pumpAndSettle();
      expect(find.text(AppLang.en.l10n.stepsDone(0, 12)), findsOneWidget);
      expect(find.text('Enter ihram for Hajj'), findsOneWidget);

      await tester.tap(find.text('Qiran'));
      await tester.pumpAndSettle();
      expect(find.text('Enter ihram for Umrah and Hajj together'),
          findsOneWidget);
    });
  });

  testWidgets('a step opens the guidance that helps there', (tester) async {
    final c = await startController(tester);
    await showScreen(tester, c, () => _guide(c));
    await tester.ensureVisible(find.text('What ihram forbids'));
    await tester.tap(find.text('What ihram forbids'));
    await tester.pumpAndSettle();
    expect(find.text('Not allowed for anyone'), findsOneWidget);
    expect(find.text(AppLang.en.l10n.guidanceDraft), findsOneWidget);
  });

  testWidgets('the walk stands still when motion is reduced', (tester) async {
    final c = await startController(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await showScreen(tester, c,
        () => GuidanceTopicScreen(controller: c, topicId: 'tawaf_sai'),
        inScaffold: false);
    expect(tester.binding.transientCallbackCount, 0);
    expect(find.textContaining(AppLang.en.l10n.drawingReplay), findsNothing);
  });

  for (final lang in AppLang.values) {
    testWidgets('all pages fit a 320 dp phone in ${lang.code}', (tester) async {
      final c = await startController(tester, {'umrah_app_lang': lang.code});
      await showScreen(tester, c, () => GuidanceScreen(controller: c),
          lang: lang, size: const Size(320, 640), inScaffold: false);
      for (final topic in c.guidance.topics) {
        expect(find.text(topic.title.of(lang)), findsOneWidget);
        await showScreen(
          tester,
          c,
          () => GuidanceTopicScreen(controller: c, topicId: topic.id),
          lang: lang,
          size: const Size(320, 640),
          inScaffold: false,
        );
        expect(tester.takeException(), isNull, reason: topic.id);
        await showScreen(tester, c, () => GuidanceScreen(controller: c),
            lang: lang, size: const Size(320, 640), inScaffold: false);
      }
      await c.setGuideMode('hajj');
      for (final type in HajjType.values) {
        await c.setHajjType(type);
        await showScreen(tester, c, () => _guide(c),
            lang: lang, size: const Size(320, 640));
        expect(tester.takeException(), isNull, reason: type.name);
      }
    });
  }
}
