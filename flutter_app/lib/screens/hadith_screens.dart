import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/hadith.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/paged_reader.dart';
import '../widgets/pilgrim_sheet.dart';
import 'search_screen.dart';

void _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// Loads the hadiths in the reader's language, or says that it failed.
class _WithBook extends StatefulWidget {
  final Widget Function(BuildContext context, HadithBook book) builder;

  const _WithBook({required this.builder});

  @override
  State<_WithBook> createState() => _WithBookState();
}

class _WithBookState extends State<_WithBook> {
  HadithBook? _book;
  AppLang? _lang;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.appLang;
    if (_lang == lang) return;
    _lang = lang;
    _book = HadithBook.ready(lang);
    if (_book == null) _load(lang);
  }

  Future<void> _load(AppLang lang) async {
    try {
      final book = await HadithBook.load(lang);
      if (mounted && _lang == lang) setState(() => _book = book);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    if (book != null) return widget.builder(context, book);
    return Center(
      child: _failed
          ? Text(context.l10n.hadithMissing)
          : const CircularProgressIndicator(),
    );
  }
}

/// A page of rows below a header.
class _RowsPage extends StatelessWidget {
  final AppController controller;
  final String title;
  final Widget Function(BuildContext context, HadithBook book) builder;

  const _RowsPage({
    required this.controller,
    required this.title,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: pageBar(
        tokens,
        title,
        actions: [
          IconButton(
            tooltip: context.l10n.searchApp,
            icon: const Icon(RafikIcons.search),
            onPressed: () => openSearch(context, controller),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListenableBuilder(
            listenable: controller.hadiths,
            builder: (context, _) => _WithBook(builder: builder),
          ),
        ),
      ),
    );
  }
}

EdgeInsets _padding(BuildContext context) =>
    EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom);

/// A topic or list with the number of its hadiths.
Widget _row(
  BuildContext context, {
  required String title,
  required int count,
  required VoidCallback onTap,
  IconData? icon,
}) {
  final tokens = Theme.of(context).extension<AppThemeTokens>()!;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: tokens.border)),
    ),
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 22, color: tokens.goldStrong),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: tokens.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 14,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: tokens.textSecondary,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                RafikIcons.chevronRight,
                size: 20,
                color: tokens.textSecondary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The main topics, with the saved hadiths first.
class HadithLibraryScreen extends StatelessWidget {
  final AppController controller;

  const HadithLibraryScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return _RowsPage(
      controller: controller,
      title: l10n.hadithTitle,
      builder: (context, book) {
        final saved = controller.hadiths.saved.length;
        return ListView(
          padding: _padding(context),
          children: [
            if (saved > 0)
              _row(
                context,
                icon: RafikIcons.bookmark,
                title: l10n.hadithSaved,
                count: saved,
                onTap: () => _push(
                  context,
                  HadithListScreen(
                    controller: controller,
                    title: l10n.hadithSaved,
                  ),
                ),
              ),
            for (final topic in book.within(0))
              _row(
                context,
                icon: RafikIcons.autoStories,
                title: topic.title,
                count: topic.hadiths.length,
                onTap: () => _push(
                  context,
                  HadithTopicScreen(controller: controller, topic: topic),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              l10n.sourceVersion('HadeethEnc.com', book.date),
              style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
            ),
          ],
        );
      },
    );
  }
}

/// The parts of a main topic, each with its own topics below it.
class HadithTopicScreen extends StatelessWidget {
  final AppController controller;
  final HadithTopic topic;

  const HadithTopicScreen({
    super.key,
    required this.controller,
    required this.topic,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    void open(HadithTopic topic) => _push(
      context,
      HadithListScreen(
        controller: controller,
        title: topic.title,
        ids: topic.hadiths,
      ),
    );
    return _RowsPage(
      controller: controller,
      title: topic.title,
      builder: (context, book) => ListView(
        padding: _padding(context),
        children: [
          for (final part in book.within(topic.id)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 2),
              child: Semantics(
                header: true,
                child: Text(
                  part.title,
                  style: AppThemes.heading(tokens.goldStrong, 18.5),
                ),
              ),
            ),
            for (final child in book.within(part.id))
              _row(
                context,
                title: child.title,
                count: child.hadiths.length,
                onTap: () => open(child),
              ),
            // Some hadiths are in the part itself and in none of its topics.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: tokens.goldStrong,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => open(part),
                child: Text(l10n.searchShowAll(part.hadiths.length)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The hadiths of a topic, or the saved ones when [ids] is null.
class HadithListScreen extends StatelessWidget {
  final AppController controller;
  final String title;
  final List<int>? ids;

  const HadithListScreen({
    super.key,
    required this.controller,
    required this.title,
    this.ids,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return _RowsPage(
      controller: controller,
      title: title,
      builder: (context, book) {
        final ids = this.ids ?? controller.hadiths.saved;
        return ListView.builder(
          padding: _padding(context),
          itemCount: ids.length,
          itemBuilder: (context, i) => _HadithBuilder(
            book: book,
            id: ids[i],
            builder: (context, hadith, _) => DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tokens.border)),
              ),
              child: InkWell(
                onTap: () => openHadith(context, controller, ids, i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        hadith.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textDirection: hadith.lang.direction,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.55,
                          fontWeight: FontWeight.w600,
                          color: tokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        hadith.attribution,
                        style: TextStyle(
                          fontSize: 13,
                          color: tokens.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The hadith [id] from [book] or, where that language does not have it, from
/// the Arabic one. The Arabic original comes with it once it is loaded.
class _HadithBuilder extends StatefulWidget {
  final HadithBook book;
  final int id;
  final bool withArabic;
  final Widget Function(BuildContext context, Hadith hadith, Hadith? arabic)
  builder;

  const _HadithBuilder({
    required this.book,
    required this.id,
    required this.builder,
    this.withArabic = false,
  });

  @override
  State<_HadithBuilder> createState() => _HadithBuilderState();
}

class _HadithBuilderState extends State<_HadithBuilder> {
  Hadith? _hadith;
  Hadith? _arabic;

  @override
  void initState() {
    super.initState();
    _find();
  }

  @override
  void didUpdateWidget(_HadithBuilder old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id || old.book != widget.book) _find();
  }

  void _find() {
    final id = widget.id;
    _hadith = widget.book.byId(id);
    _arabic = null;
    if (_hadith != null && !widget.withArabic) return;
    final arabic = HadithBook.ready(AppLang.ar);
    if (arabic != null) {
      _arabic = arabic.byId(id);
    } else {
      HadithBook.load(AppLang.ar).then((book) {
        if (mounted && widget.id == id) {
          setState(() => _arabic = book.byId(id));
        }
      }, onError: (_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final hadith = _hadith ?? _arabic;
    // An id that is no longer published takes no room.
    return hadith == null
        ? const SizedBox.shrink()
        : widget.builder(context, hadith, _arabic);
  }
}

void openHadith(
  BuildContext context,
  AppController controller,
  List<int> ids,
  int index,
) => _push(
  context,
  HadithScreen(controller: controller, ids: ids, index: index),
);

/// One hadith to a page, with its explanation.
class HadithScreen extends StatelessWidget {
  final AppController controller;
  final List<int> ids;
  final int index;

  const HadithScreen({
    super.key,
    required this.controller,
    required this.ids,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: controller.hadiths,
      builder: (context, _) => PagedReader(
        title: l10n.sourceHadith,
        count: ids.length,
        first: index,
        actions: (context, i) {
          final saved = controller.hadiths.isSaved(ids[i]);
          return [
            IconButton(
              tooltip: saved ? l10n.hadithUnsave : l10n.hadithSave,
              icon: Icon(saved ? RafikIcons.bookmark : RafikIcons.bookmarkAdd),
              onPressed: () => controller.hadiths.toggle(ids[i]),
            ),
          ];
        },
        pageBuilder: (context, i) => _WithBook(
          builder: (context, book) => _HadithBuilder(
            book: book,
            id: ids[i],
            withArabic: true,
            builder: _page,
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, Hadith hadith, Hadith? arabic) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final direction = hadith.lang.direction;
    final body = TextStyle(
      fontSize: 16.5,
      height: hadith.lang.isRtl ? 1.95 : 1.7,
      color: tokens.textPrimary,
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 6),
      child: Semantics(
        header: true,
        child: Text(text, style: AppThemes.heading(tokens.textPrimary, 18.5)),
      ),
    );
    final original = arabic ?? (hadith.lang == AppLang.ar ? hadith : null);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (original != null)
                SelectableText(
                  original.text,
                  textDirection: TextDirection.rtl,
                  style: AppThemes.duaTextStyle(tokens, controller.duaFontSize),
                ),
              if (hadith.lang != AppLang.ar) ...[
                const SizedBox(height: 12),
                Divider(height: 1, color: tokens.border),
                const SizedBox(height: 12),
                SelectableText(
                  hadith.text,
                  textDirection: direction,
                  style: body.copyWith(fontSize: 17.5),
                ),
              ] else if (context.appLang != AppLang.ar) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.hadithOtherLanguage,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: tokens.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                '${hadith.attribution}\n${hadith.grade}',
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.6,
                  fontWeight: FontWeight.w700,
                  color: tokens.goldStrong,
                ),
              ),
              if (hadith.explanation.isNotEmpty) ...[
                heading(l10n.hadithExplanation),
                SelectableText(
                  hadith.explanation,
                  textDirection: direction,
                  style: body,
                ),
              ],
              if (hadith.lessons.isNotEmpty) ...[
                heading(l10n.hadithLessons),
                for (final lesson in hadith.lessons)
                  Directionality(
                    textDirection: direction,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              top: body.fontSize! * body.height! / 2 - 3,
                              end: 11,
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: tokens.goldStrong,
                              ),
                              child: const SizedBox.square(dimension: 6),
                            ),
                          ),
                          Expanded(child: Text(lesson, style: body)),
                        ],
                      ),
                    ),
                  ),
              ],
              if (hadith.words.isNotEmpty) ...[
                heading(l10n.wordMeanings),
                for (final (word, meaning) in hadith.words)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$word: ',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: tokens.goldStrong,
                            ),
                          ),
                          TextSpan(text: meaning),
                        ],
                      ),
                      textDirection: TextDirection.rtl,
                      style: body,
                    ),
                  ),
              ],
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: tokens.goldStrong,
                    minimumSize: const Size(48, 48),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => openOrCopy(
                    context,
                    hadith.page,
                    copy: '${hadith.page}',
                    copiedMessage: l10n.guidanceLinkCopied,
                  ),
                  icon: const Icon(RafikIcons.openInNew, size: 18),
                  label: const Text('HadeethEnc.com'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
