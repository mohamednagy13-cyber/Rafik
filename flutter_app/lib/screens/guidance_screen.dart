import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/guidance.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../widgets/pilgrim_sheet.dart';
import '../widgets/rite_drawing.dart';
import 'doors_sheet.dart';
import 'places_sheet.dart';

IconData guidanceIcon(String topicId) => switch (topicId) {
      'hajj_types' => Icons.alt_route_rounded,
      'miqat' => Icons.pin_drop_outlined,
      'ihram' => Icons.do_not_touch_outlined,
      'tawaf_sai' => Icons.rotate_left_rounded,
      'mistakes' => Icons.rule_rounded,
      'women' => Icons.woman_rounded,
      'madinah' => Icons.mosque_outlined,
      _ => Icons.menu_book_rounded,
    };

/// The topics that help at a step of the guide.
const kStepTopics = {
  'miqat': ['miqat', 'ihram'],
  'talbiyah': ['ihram'],
  'tawaf': ['tawaf_sai'],
  'sai_start': ['tawaf_sai'],
  'sai_laps': ['tawaf_sai'],
  'halq': ['mistakes'],
  'hajj_umrah_first': ['miqat', 'ihram'],
  'hajj_miqat': ['miqat', 'ihram'],
  'hajj_qudum': ['tawaf_sai'],
  'hajj_tarwiyah': ['ihram'],
  'hajj_arafah': ['mistakes'],
  'hajj_aqabah': ['mistakes'],
  'hajj_ifadah': ['tawaf_sai', 'women'],
};

Future<void> openGuidanceTopic(
  BuildContext context,
  AppController controller,
  String topicId,
) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            GuidanceTopicScreen(controller: controller, topicId: topicId),
      ),
    );

/// All the guidance topics, as a plain list.
class GuidanceScreen extends StatelessWidget {
  final AppController controller;

  const GuidanceScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final lang = context.appLang;
    final topics = controller.guidance.visible(lang);
    return _GuidancePage(
      title: context.l10n.guidanceTitle,
      children: [
        if (topics.any((t) => !t.reviewedIn(lang))) const _DraftNotice(),
        for (final (i, topic) in topics.indexed) ...[
          if (i > 0) Divider(height: 1, color: tokens.border),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => openGuidanceTopic(context, controller, topic.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                children: [
                  Icon(guidanceIcon(topic.id), size: 26, color: tokens.emerald),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic.title.of(lang),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: tokens.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          topic.intro.of(lang),
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            color: tokens.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right_rounded, color: tokens.textSecondary),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One topic: what to do, what to avoid, and the source of every line.
class GuidanceTopicScreen extends StatelessWidget {
  final AppController controller;
  final String topicId;

  const GuidanceTopicScreen({
    super.key,
    required this.controller,
    required this.topicId,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final lang = context.appLang;
    final l10n = context.l10n;
    final topic = controller.guidance.topic(topicId, lang);
    if (topic == null) {
      return _GuidancePage(title: l10n.guidanceTitle, children: const []);
    }
    final sources = {for (final item in topic.items) ...item.sources};
    return _GuidancePage(
      title: topic.title.of(lang),
      children: [
        if (!topic.reviewedIn(lang)) const _DraftNotice(),
        for (final section in topic.sections) ...[
          _heading(tokens, section.title.of(lang)),
          if (section.drawing case final drawing?) ...[
            RiteDrawing(
              kind: RiteDrawingKind.values.byName(drawing),
              caption: section.caption!.text.of(lang),
            ),
            const SizedBox(height: 14),
          ],
          for (final item in section.items)
            _GuidanceRow(item: item, guidance: controller.guidance),
        ],
        if (topicId == 'madinah') ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _sheetButton(context, tokens, Icons.door_front_door_outlined,
                  l10n.findDoor, () => const DoorsSheet()),
              _sheetButton(context, tokens, Icons.place_outlined,
                  l10n.placesToVisit, () => const PlacesSheet()),
            ],
          ),
        ],
        _heading(tokens, l10n.guidanceSources),
        Text(
          l10n.guidanceAskScholar,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.55,
            color: tokens.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        for (final key in sources) _sourceLink(context, tokens, key),
      ],
    );
  }

  Widget _heading(AppThemeTokens tokens, String text) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: Semantics(
          header: true,
          child: Text(
            text,
            style: TextStyle(
              fontSize: 18.5,
              fontWeight: FontWeight.w800,
              color: tokens.emerald,
            ),
          ),
        ),
      );

  Widget _sheetButton(
    BuildContext context,
    AppThemeTokens tokens,
    IconData icon,
    String label,
    Widget Function() sheet,
  ) =>
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.emerald,
          side: BorderSide(color: tokens.borderStrong),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: () => showPilgrimSheet(context, sheet()),
        icon: Icon(icon, size: 19),
        label: Text(label),
      );

  Widget _sourceLink(BuildContext context, AppThemeTokens tokens, String key) {
    final source = controller.guidance.source(key, context.appLang);
    return Semantics(
      link: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => openOrCopy(
          context,
          source.url,
          copy: '${source.url}',
          copiedMessage: context.l10n.guidanceLinkCopied,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  source.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.open_in_new_rounded,
                  size: 17, color: tokens.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidanceRow extends StatelessWidget {
  final GuidanceItem item;
  final Guidance guidance;

  const _GuidanceRow({required this.item, required this.guidance});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final text = item.text.of(lang);

    Widget line(IconData icon, Color color, String said, String body) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Icon(icon, size: 19, color: color, semanticLabel: said),
            ),
            const SizedBox(width: 11),
            Expanded(child: _body(tokens, body)),
          ],
        );

    final content = switch (item.kind) {
      GuidanceKind.doIt =>
        line(Icons.check_rounded, tokens.emerald, '', text),
      GuidanceKind.avoid =>
        line(Icons.block_rounded, tokens.danger, l10n.guidanceAvoid, text),
      GuidanceKind.note =>
        line(Icons.info_outline_rounded, tokens.textSecondary, '', text),
      GuidanceKind.mistake => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            line(Icons.close_rounded, tokens.danger, l10n.guidanceMistake,
                text),
            const SizedBox(height: 6),
            line(Icons.check_rounded, tokens.emerald, l10n.guidanceInstead,
                item.fix!.of(lang)),
          ],
        ),
      // The app does not choose between schools; the bar marks the place.
      GuidanceKind.differ => Container(
          padding: const EdgeInsetsDirectional.only(start: 13),
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: tokens.gold, width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.guidanceDiffer,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              _body(tokens, text),
            ],
          ),
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          content,
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: item.kind == GuidanceKind.differ ? 16 : 30,
              top: 3,
            ),
            child: Text(
              item.sources.map((s) => guidance.source(s, lang).title).join('\n'),
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: tokens.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// A short opening such as "Before the Tawaf of Umrah:" says whom the line is
  /// for, so it is set in bold.
  Widget _body(AppThemeTokens tokens, String text) {
    final colon = text.indexOf(': ');
    final lead = colon > 0 && colon <= 45 ? colon + 1 : 0;
    return Text.rich(
      TextSpan(
        children: [
          if (lead > 0)
            TextSpan(
              text: text.substring(0, lead),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          TextSpan(text: text.substring(lead)),
        ],
      ),
      style: TextStyle(fontSize: 15, height: 1.6, color: tokens.textPrimary),
    );
  }
}

class _DraftNotice extends StatelessWidget {
  const _DraftNotice();

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(top: 14, bottom: 6),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: tokens.dangerSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.guidanceDraft,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: tokens.danger,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.guidanceDraftBody,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: tokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// The app's header with the marble sheet under it, as in the tasbih screen.
class _GuidancePage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _GuidancePage({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Scaffold(
      backgroundColor: tokens.headerBg,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(
          title,
          style: const TextStyle(fontSize: 18.5, fontWeight: FontWeight.w800),
        ),
      ),
      body: Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: tokens.canvas,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  18, 4, 18, 28 + MediaQuery.paddingOf(context).bottom),
              child: Material(
                color: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
