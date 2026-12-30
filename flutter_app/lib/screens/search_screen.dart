import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../services/app_search.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/ornament.dart';

void openSearch(
  BuildContext context,
  AppController controller, {
  String query = '',
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SearchScreen(controller: controller, query: query),
    ),
  );
}

/// The last row of a tab's own search: the same words in the whole app.
class SearchEverywhereRow extends StatelessWidget {
  final AppController controller;
  final String query;

  const SearchEverywhereRow({
    super.key,
    required this.controller,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        minTileHeight: 56,
        leading: Icon(RafikIcons.search, color: tokens.goldStrong),
        title: Text(
          context.l10n.searchApp,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: tokens.goldStrong,
          ),
        ),
        onTap: () => openSearch(context, controller, query: query),
      ),
    );
  }
}

/// One search over the whole app.
class SearchScreen extends StatefulWidget {
  final AppController controller;
  final String query;

  const SearchScreen({super.key, required this.controller, this.query = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _field = TextEditingController(text: widget.query);
  AppSearch? _search;
  Timer? _typing;

  /// The words the results belong to.
  late String _query = widget.query.trim();
  Map<SearchKind, List<SearchHit>> _found = const {};

  /// The one group shown in full, or null for the first few of each.
  SearchKind? _only;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = context.appLang;
    if (_search?.lang == lang) return;
    final search = _search = AppSearch(widget.controller, lang);
    _found = search.run(_query);
    search.prepare(() {
      if (!mounted || _search != search) return;
      setState(() => _found = search.run(_query));
    });
  }

  @override
  void dispose() {
    _typing?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _typed(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 250), () => _show(text));
    // The clear button comes and goes with the text.
    setState(() {});
  }

  void _show(String text) {
    _typing?.cancel();
    setState(() {
      _query = text.trim();
      _only = null;
      _found = _search!.run(_query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return PopScope(
      canPop: _only == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _only = null);
      },
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: AppBar(
          backgroundColor: tokens.headerBg,
          foregroundColor: tokens.onHeader,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          titleSpacing: 0,
          toolbarHeight: 66,
          title: Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: _input(tokens),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(GoldBand.height),
            child: GoldBand(),
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: _results(tokens),
          ),
        ),
      ),
    );
  }

  Widget _input(AppThemeTokens tokens) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(99),
      borderSide: BorderSide(color: tokens.borderStrong),
    );
    return SizedBox(
      height: 48,
      child: TextField(
        controller: _field,
        autofocus: widget.query.isEmpty,
        onChanged: _typed,
        onSubmitted: _show,
        textInputAction: TextInputAction.search,
        style: TextStyle(fontSize: 16, color: tokens.textPrimary),
        decoration: InputDecoration(
          hintText: context.l10n.searchApp,
          hintMaxLines: 1,
          hintStyle: TextStyle(fontSize: 15, color: tokens.textSecondary),
          prefixIcon: Icon(RafikIcons.search, color: tokens.goldStrong),
          suffixIcon: _field.text.isEmpty
              ? null
              : IconButton(
                  tooltip: context.l10n.close,
                  icon: const Icon(RafikIcons.close, size: 20),
                  color: tokens.textSecondary,
                  onPressed: () {
                    _field.clear();
                    _show('');
                  },
                ),
          filled: true,
          fillColor: tokens.surface,
          contentPadding: EdgeInsets.zero,
          border: outline,
          enabledBorder: outline,
          focusedBorder: outline.copyWith(
            borderSide: BorderSide(color: tokens.goldStrong, width: 1.6),
          ),
        ),
      ),
    );
  }

  String _label(SearchKind kind) {
    final l10n = context.l10n;
    return switch (kind) {
      SearchKind.place => l10n.searchInApp,
      SearchKind.sura => l10n.suraList,
      SearchKind.name => l10n.namesTitle,
      SearchKind.dua => l10n.duas,
      SearchKind.guide => l10n.searchGuide,
      SearchKind.ayah => l10n.searchAyat,
      SearchKind.meaning => l10n.searchMeaning,
      SearchKind.hadith => l10n.sourceHadith,
    };
  }

  Widget _results(AppThemeTokens tokens) {
    final l10n = context.l10n;
    final padding = EdgeInsets.fromLTRB(
      16,
      6,
      16,
      24 + MediaQuery.paddingOf(context).bottom,
    );
    if (_query.isEmpty) {
      final places = _search!.places();
      return ListView(
        padding: padding,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(
              l10n.searchAppHint,
              style: TextStyle(fontSize: 14.5, color: tokens.textSecondary),
            ),
          ),
          _heading(tokens, l10n.searchInApp),
          for (final hit in places) _row(tokens, hit),
        ],
      );
    }
    if (_found.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(32, 64, 32, 0),
        child: Column(
          children: [
            Text(
              l10n.searchNothing(_query),
              textAlign: TextAlign.center,
              style: AppThemes.heading(tokens.textPrimary, 19),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.searchNothingHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                color: tokens.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    final only = _only;
    if (only != null) {
      final hits = _found[only]!;
      return ListView.builder(
        key: ValueKey(only),
        padding: padding,
        itemCount: hits.length + 1,
        itemBuilder: (context, i) => i == 0
            ? _heading(tokens, '${_label(only)} (${hits.length})')
            : _row(tokens, hits[i - 1]),
      );
    }
    return ListView(
      key: ValueKey(_query),
      padding: padding,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        for (final MapEntry(key: kind, value: hits) in _found.entries) ...[
          _heading(tokens, _label(kind)),
          for (final hit in hits.take(3)) _row(tokens, hit),
          if (hits.length > 3)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: tokens.goldStrong,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => _only = kind);
                },
                child: Text(
                  l10n.searchShowAll(hits.length),
                  semanticsLabel:
                      '${_label(kind)}: ${l10n.searchShowAll(hits.length)}',
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _heading(AppThemeTokens tokens, String text) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 4),
      child: Text(text, style: AppThemes.heading(tokens.textPrimary, 18)),
    ),
  );

  Widget _row(AppThemeTokens tokens, SearchHit hit) {
    final ayah = hit.kind == SearchKind.ayah;
    final detail = ayah
        ? _search!.ayahStyle(tokens, 20)
        : TextStyle(fontSize: 14, height: 1.55, color: tokens.textSecondary);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: tokens.border)),
      ),
      child: InkWell(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          hit.open(context);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
            child: Row(
              children: [
                Icon(hit.icon, size: 22, color: tokens.goldStrong),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        hit.title,
                        style: TextStyle(
                          fontSize: ayah ? 13.5 : 16,
                          height: 1.45,
                          fontWeight: FontWeight.w700,
                          color: ayah
                              ? tokens.textSecondary
                              : tokens.textPrimary,
                        ),
                      ),
                      if (hit.detail.isNotEmpty)
                        Text.rich(
                          TextSpan(
                            children: [
                              for (final (word, match) in searchExcerpt(
                                hit.detail,
                                _query,
                                // An ayah is shown from its first word.
                                cut: !ayah,
                              ))
                                TextSpan(
                                  text: '$word ',
                                  style: match
                                      ? TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: tokens.goldStrong,
                                        )
                                      : null,
                                ),
                            ],
                          ),
                          maxLines: ayah ? 3 : 2,
                          overflow: TextOverflow.ellipsis,
                          textDirection:
                              hit.detailLang?.direction ?? TextDirection.rtl,
                          style: detail,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
