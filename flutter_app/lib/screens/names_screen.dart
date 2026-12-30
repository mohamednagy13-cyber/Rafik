import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/divine_names.dart';
import '../models/quran.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/draft_notice.dart';
import '../widgets/edition_builder.dart';
import '../widgets/ayah_sheet.dart' show MeaningText;
import '../widgets/ornament.dart';
import '../widgets/pilgrim_sheet.dart';
import 'quran_reader.dart';

void openDivineName(BuildContext context, AppController controller, int index) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NameScreen(controller: controller, index: index),
      ),
    );

PreferredSizeWidget _bar(AppThemeTokens tokens, String title) => AppBar(
  backgroundColor: tokens.headerBg,
  foregroundColor: tokens.onHeader,
  surfaceTintColor: Colors.transparent,
  scrolledUnderElevation: 0,
  title: FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(title, style: AppThemes.heading(tokens.onHeader, 20)),
  ),
  bottom: const PreferredSize(
    preferredSize: Size.fromHeight(GoldBand.height),
    child: GoldBand(),
  ),
);

/// The 99 Names as a grid.
class NamesScreen extends StatelessWidget {
  final AppController controller;

  const NamesScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final names = controller.divineNames.visible(lang);
    // Names must not shrink to fit when the phone's text is large.
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: _bar(tokens, l10n.namesTitle),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                sliver: SliverList.list(
                  children: [
                    if (!controller.divineNames.reviewedIn(lang))
                      const DraftNotice(),
                    const SizedBox(height: 6),
                    Text(
                      l10n.namesListNote,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.55,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 130 * scale.clamp(1, 1.6),
                    mainAxisExtent: 74 + 42 * scale,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: names.length,
                  itemBuilder: (context, i) => _tile(context, tokens, names[i]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, AppThemeTokens tokens, DivineName name) {
    final arabicReader = context.appLang.isRtl;
    return Material(
      color: tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: tokens.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openDivineName(context, controller, name.number - 1),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 7, 8, 9),
          child: Column(
            children: [
              Text(
                '${name.number}',
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.2,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: tokens.textSecondary,
                ),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name.arabic,
                      locale: const Locale('ar'),
                      textDirection: TextDirection.rtl,
                      style: AppThemes.duaTextStyle(tokens, 27).copyWith(
                        height: 1.6,
                        fontWeight: FontWeight.w700,
                        color: tokens.goldStrong,
                      ),
                    ),
                  ),
                ),
              ),
              if (!arabicReader)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name.latin,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One name to a page; swiping turns to the next.
class NameScreen extends StatefulWidget {
  final AppController controller;
  final int index;

  const NameScreen({super.key, required this.controller, required this.index});

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  late final _pages = PageController(initialPage: widget.index);
  late int _index = widget.index;
  Quran? _quran;

  @override
  void initState() {
    super.initState();
    Quran.load().then((quran) {
      if (mounted) setState(() => _quran = quran);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _turn(int to) => MediaQuery.disableAnimationsOf(context)
      ? _pages.jumpToPage(to)
      : _pages.animateToPage(
          to,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final names = widget.controller.divineNames.visible(context.appLang);
    Widget arrow(IconData icon, String tip, int to) => IconButton(
      tooltip: tip,
      iconSize: 26,
      color: tokens.goldStrong,
      constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
      icon: Icon(icon),
      onPressed: to < 0 || to >= names.length ? null : () => _turn(to),
    );
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: _bar(tokens, l10n.namesTitle),
      body: PageView.builder(
        controller: _pages,
        itemCount: names.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, i) => _page(context, tokens, names[i]),
      ),
      bottomNavigationBar: Material(
        color: tokens.surface,
        shape: Border(top: BorderSide(color: tokens.border)),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              arrow(RafikIcons.arrowBack, l10n.previous, _index - 1),
              Text(
                l10n.positionOfTotal(_index + 1, names.length),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: tokens.textSecondary,
                ),
              ),
              arrow(RafikIcons.arrowForward, l10n.next, _index + 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, AppThemeTokens tokens, DivineName name) {
    final lang = context.appLang;
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 250,
                decoration: const BoxDecoration(gradient: Gilt.cloth),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Opacity(
                      opacity: 0.35,
                      child: StarPlate(
                        size: 236,
                        outlined: true,
                        child: SizedBox.shrink(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          name.arabic,
                          locale: const Locale('ar'),
                          textDirection: TextDirection.rtl,
                          style: AppThemes.duaTextStyle(tokens, 62).copyWith(
                            height: 1.7,
                            fontWeight: FontWeight.w700,
                            color: Gilt.onClothGold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!lang.isRtl)
                      Text(
                        name.latin,
                        style: AppThemes.heading(tokens.goldStrong, 23),
                      ),
                    Text(
                      name.meaning(lang),
                      style: TextStyle(
                        fontSize: 18.5,
                        height: 1.6,
                        fontWeight: FontWeight.w600,
                        color: tokens.textPrimary,
                      ),
                    ),
                    if (!name.approvedIn(lang)) const DraftNotice(),
                    const SizedBox(height: 14),
                    Divider(height: 1, color: tokens.border),
                    const SizedBox(height: 14),
                    ..._evidence(context, tokens, name),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _evidence(
    BuildContext context,
    AppThemeTokens tokens,
    DivineName name,
  ) {
    final l10n = context.l10n;
    final lang = context.appLang;
    Widget heading(String text) => Semantics(
      header: true,
      child: Text(text, style: AppThemes.heading(tokens.textPrimary, 18)),
    );
    final link = TextButton.styleFrom(
      foregroundColor: tokens.goldStrong,
      minimumSize: const Size(48, 48),
      padding: EdgeInsets.zero,
      alignment: AlignmentDirectional.centerStart,
    );

    final ayah = name.ayah;
    if (ayah == null) {
      final ref = name.ref;
      if (ref == null) {
        return [
          Text(
            l10n.nameOnlyInList,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: tokens.textSecondary,
            ),
          ),
        ];
      }
      final source = widget.controller.guidance.source(ref, lang);
      return [
        heading(l10n.nameInHadith),
        TextButton.icon(
          style: link,
          onPressed: () => openOrCopy(
            context,
            source.url,
            copy: '${source.url}',
            copiedMessage: l10n.guidanceLinkCopied,
          ),
          icon: const Icon(RafikIcons.openInNew, size: 18),
          label: Text(source.title),
        ),
      ];
    }

    final quran = _quran;
    if (quran == null) return const [SizedBox(height: 120)];
    final library = widget.controller.quranLibrary;
    final writing = library.writing(quran);
    final edition = library.editionFor(lang);
    return [
      heading(
        name.found == NameFound.name ? l10n.nameInAyah : l10n.nameSenseInAyah,
      ),
      const SizedBox(height: 2),
      Text(
        writing.text(ayah.sura, ayah.aya),
        textDirection: TextDirection.rtl,
        style: writing.style(tokens, widget.controller.duaFontSize),
      ),
      if (edition != null && !edition.isTafsir)
        EditionBuilder(
          edition: edition,
          builder: (context, meaning, _) => meaning == null
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    MeaningText(
                      text: meaning,
                      index: quran.index(ayah.sura, ayah.aya),
                      fontSize: 15.5,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meaning.edition.title,
                      textDirection: meaning.edition.lang.direction,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
        ),
      const SizedBox(height: 4),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          style: link,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => QuranReader(
                controller: widget.controller,
                quran: quran,
                sura: ayah.sura,
                startAya: ayah.aya,
              ),
            ),
          ),
          icon: const Icon(RafikIcons.menuBook, size: 20),
          label: Text('${l10n.openAyah}: ${quran.place(ayah, lang)}'),
        ),
      ),
    ];
  }
}
