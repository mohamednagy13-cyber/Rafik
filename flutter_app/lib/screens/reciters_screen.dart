import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../models/reciter.dart';
import '../state/app_controller.dart';
import '../state/recitations.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/ornament.dart';
import '../widgets/pilgrim_sheet.dart';
import '../widgets/reciter_portrait.dart';
import 'quran_reader.dart';

enum _Show { all, favourites, mujawwad, saved }

/// Whose voice recites, and what is kept on the phone.
class RecitersScreen extends StatefulWidget {
  final AppController controller;
  final Quran quran;

  /// The sura open in the reader, offered for playing and saving.
  final int sura;

  /// Null when no reader is open behind this page: Play then opens one.
  final VoidCallback? onPlay;

  const RecitersScreen({
    super.key,
    required this.controller,
    required this.quran,
    required this.sura,
    required this.onPlay,
  });

  /// From outside the reader, with the sura that is to be read next.
  factory RecitersScreen.standalone({
    required AppController controller,
    required Quran quran,
  }) => RecitersScreen(
    controller: controller,
    quran: quran,
    sura: controller.quranProgress.nextToRead(quran).sura,
    onPlay: null,
  );

  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  Recitations get _r => widget.controller.recitations;
  final _search = TextEditingController();
  final _scroll = ScrollController();
  _Show _show = _Show.all;

  /// Whose audio could not be saved, until the next try.
  Reciter? _failed;

  /// Favourites first, as they were when the page opened: a row must not jump
  /// away under the finger that stars it.
  late final List<Reciter> _order = [
    ...Reciter.values.where(_r.favourites.contains),
    ...Reciter.values.where((r) => !_r.favourites.contains(r)),
  ];

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) _r.refresh(widget.quran);
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The chosen reciter moves to the top, with what can be done.
  void _choose(Reciter reciter) {
    FocusScope.of(context).unfocus();
    if (reciter != _r.reciter) {
      widget.controller.stopAllPlayback(silentStatus: true);
      _r.choose(reciter);
    }
    setState(() {
      _show = _Show.all;
      _search.clear();
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _save(Iterable<int> suras) async {
    final reciter = _r.reciter;
    setState(() => _failed = null);
    final result = await _r.save(widget.quran, reciter, suras);
    if (mounted && result == SaveResult.failed) {
      setState(() => _failed = reciter);
    }
  }

  Future<void> _saveAll() async {
    final l10n = context.l10n;
    final reciter = _r.reciter;
    final yes = await confirmAction(
      context,
      message: l10n.saveWholeQuranConfirm(
        reciter.label(context.appLang),
        '${reciter.gigabytes} GB',
      ),
      action: l10n.startSaving,
    );
    if (yes) await _save([for (var s = 1; s <= 114; s++) s]);
  }

  Future<void> _delete(Reciter reciter) async {
    final l10n = context.l10n;
    final yes = await confirmAction(
      context,
      message: l10n.deleteAudioConfirm(reciter.label(context.appLang)),
      action: l10n.deleteAudio,
    );
    if (yes) await _r.delete(widget.quran, reciter);
  }

  /// The recitation belongs to the reader, which also stops it when left.
  void _openReader() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => QuranReader(
        controller: widget.controller,
        quran: widget.quran,
        sura: widget.sura,
        startAya: 1,
        play: true,
      ),
    ),
  );

  static String _size(int bytes) => bytes >= 1e9
      ? '${(bytes / 1e9).toStringAsFixed(1)} GB'
      : '${(bytes / 1e6).ceil()} MB';

  String _style(Reciter r) => switch (r.style) {
    RecitationStyle.murattal => context.l10n.reciterMurattal,
    RecitationStyle.mujawwad => context.l10n.reciterMujawwad,
    RecitationStyle.teaching => context.l10n.reciterTeaching,
  };

  /// "Mujawwad · 3 surahs saved, 40 MB".
  String _detail(Reciter r) {
    final l10n = context.l10n;
    final saved = _r.saved(r);
    return [
      _style(r),
      if (saved.bytes > 0)
        [
          saved.suras.length == 114
              ? l10n.wholeQuranSaved
              : saved.suras.isEmpty
              ? l10n.savedAyat
              : l10n.surasSaved(saved.suras.length),
          _size(saved.bytes),
        ].join(context.appLang.isRtl ? '، ' : ', '),
    ].join(' · ');
  }

  bool _listed(Reciter r) => switch (_show) {
    _Show.all => true,
    _Show.favourites => _r.favourites.contains(r),
    _Show.mujawwad => r.style == RecitationStyle.mujawwad,
    _Show.saved => _r.saved(r).bytes > 0,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(
          l10n.reciters,
          style: AppThemes.heading(tokens.onHeader, 20),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([_r, widget.controller, _search]),
        builder: (context, _) {
          final query = _search.text.trim();
          final browsing = _show == _Show.all && query.isEmpty;
          final found = [
            for (final r in _order)
              if (_listed(r) &&
                  r.matches(query) &&
                  !(browsing && r == _r.reciter))
                r,
          ];
          return Column(
            children: [
              const GoldBand(),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    14,
                    16,
                    24 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    _searchField(tokens),
                    const SizedBox(height: 10),
                    _filters(tokens),
                    const SizedBox(height: 14),
                    if (_r.saving case final saving?
                        when !browsing || saving != _r.reciter) ...[
                      PilgrimCard(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
                          child: _progress(
                            tokens.textPrimary,
                            tokens.goldStrong,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    if (_failed case final failed?
                        when !browsing || failed != _r.reciter)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                        child: Text(
                          '${failed.label(context.appLang)}\n'
                          '${l10n.saveAudioFailed}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    if (browsing) ...[
                      _chosenCard(),
                      const SizedBox(height: 14),
                    ],
                    if (found.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 26, 12, 26),
                        child: Text(
                          switch (_show) {
                            _Show.favourites when query.isEmpty =>
                              l10n.reciterNoFavourites,
                            _Show.saved when query.isEmpty =>
                              l10n.reciterNothingSaved,
                            _ => l10n.reciterNotFound,
                          },
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: tokens.textSecondary,
                          ),
                        ),
                      )
                    else
                      PilgrimCard(
                        child: Column(
                          children: [
                            for (final (i, r) in found.indexed) ...[
                              if (i > 0)
                                Divider(
                                  height: 1,
                                  indent: 76,
                                  color: tokens.border,
                                ),
                              _row(tokens, r),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.recitersNote,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: tokens.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _searchField(AppThemeTokens tokens) {
    final l10n = context.l10n;
    OutlineInputBorder line(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      controller: _search,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        filled: true,
        fillColor: tokens.surface,
        hintText: l10n.reciterSearch,
        hintStyle: TextStyle(color: tokens.textSecondary),
        prefixIcon: Icon(RafikIcons.search, color: tokens.goldStrong),
        suffixIcon: _search.text.isEmpty
            ? null
            : IconButton(
                tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                icon: Icon(RafikIcons.close, color: tokens.textSecondary),
                onPressed: _search.clear,
              ),
        enabledBorder: line(tokens.border),
        focusedBorder: line(tokens.goldStrong),
      ),
    );
  }

  Widget _filters(AppThemeTokens tokens) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      children: [
        for (final (show, name) in [
          (_Show.all, l10n.reciterAll),
          (_Show.favourites, l10n.favorites),
          (_Show.mujawwad, l10n.reciterMujawwad),
          if (!kIsWeb) (_Show.saved, l10n.savedAyat),
        ])
          ChoiceChip(
            label: Text(name),
            selected: _show == show,
            showCheckmark: false,
            backgroundColor: tokens.surface,
            selectedColor: tokens.primary,
            side: BorderSide(
              color: _show == show ? tokens.primary : tokens.border,
            ),
            shape: const StadiumBorder(),
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: _show == show ? tokens.onPrimary : tokens.textPrimary,
            ),
            onSelected: (_) => setState(() => _show = show),
          ),
      ],
    );
  }

  Widget _row(AppThemeTokens tokens, Reciter r) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final chosen = r == _r.reciter;
    final starred = _r.favourites.contains(r);
    return ListTile(
      selected: chosen,
      selectedColor: tokens.goldStrong,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
      leading: ReciterPortrait(r),
      title: Text(
        r.label(lang),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: chosen ? tokens.goldStrong : tokens.textPrimary,
        ),
      ),
      subtitle: Text(
        _detail(r),
        style: TextStyle(fontSize: 13, color: tokens.textSecondary),
      ),
      trailing: _show == _Show.saved
          ? _r.saving == r
                ? null
                : IconButton(
                    tooltip: l10n.deleteAudio,
                    icon: Icon(
                      RafikIcons.deleteOutline,
                      color: tokens.textSecondary,
                    ),
                    onPressed: () => _delete(r),
                  )
          : IconButton(
              tooltip: starred
                  ? l10n.reciterUnfavourite
                  : l10n.reciterFavourite,
              icon: Icon(
                starred ? RafikIcons.star : RafikIcons.starOutline,
                color: starred ? tokens.goldStrong : tokens.textSecondary,
              ),
              onPressed: () => _r.toggleFavourite(r),
            ),
      onTap: () => _choose(r),
    );
  }

  /// The reciter in use, on the cloth.
  Widget _chosenCard() {
    final l10n = context.l10n;
    final lang = context.appLang;
    final r = _r.reciter;
    final starred = _r.favourites.contains(r);
    final playing = widget.controller.quranPlayingAyah != null;
    final sura = widget.quran.sura(widget.sura).name(lang);
    final quiet = Gilt.onCloth.withValues(alpha: 0.78);
    final outlined = OutlinedButton.styleFrom(
      foregroundColor: Gilt.onClothGold,
      side: BorderSide(color: Gilt.onClothGold.withValues(alpha: 0.5)),
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: Gilt.cloth,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFB98A3B)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ReciterPortrait(r, size: 72),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.reciterYours,
                          style: TextStyle(fontSize: 13, color: quiet),
                        ),
                        Text(
                          r.label(lang),
                          style: AppThemes.heading(Gilt.onCloth, 20),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _detail(r),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Gilt.onClothGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: starred
                        ? l10n.reciterUnfavourite
                        : l10n.reciterFavourite,
                    icon: Icon(
                      starred ? RafikIcons.star : RafikIcons.starOutline,
                      color: Gilt.onClothGold,
                    ),
                    onPressed: () => _r.toggleFavourite(r),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GiltButton(
                icon: playing ? RafikIcons.stop : RafikIcons.playArrow,
                label: playing ? l10n.stopAudio : l10n.reciterPlay(sura),
                onPressed: playing
                    ? () => widget.controller.stopAllPlayback()
                    : widget.onPlay ?? _openReader,
              ),
              if (!kIsWeb) ...[
                const SizedBox(height: 10),
                if (_r.saving == r)
                  _progress(Gilt.onCloth, Gilt.onClothGold)
                else if (_r.saving == null) ...[
                  if (_failed == r)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        l10n.saveAudioFailed,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFF2A599)),
                      ),
                    ),
                  if (_r.isSaved(r, widget.sura))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            RafikIcons.downloadDone,
                            size: 20,
                            color: Gilt.onClothGold,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.suraSaved(sura),
                              style: const TextStyle(color: Gilt.onCloth),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    OutlinedButton.icon(
                      style: outlined,
                      onPressed: () => _save([widget.sura]),
                      icon: const Icon(RafikIcons.download, size: 20),
                      label: Text(l10n.saveThisSura(sura)),
                    ),
                  if (_r.saved(r).suras.length < 114)
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: quiet,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: _saveAll,
                      child: Text(l10n.saveWholeQuran),
                    ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _progress(Color ink, Color gold) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_r.saving!.label(context.appLang)}\n'
          '${l10n.savingAyat(_r.done, _r.total)}',
          textAlign: TextAlign.center,
          style: TextStyle(color: ink),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: _r.total == 0 ? 0 : _r.done / _r.total,
          color: gold,
          backgroundColor: ink.withValues(alpha: 0.15),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: gold,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: _r.stopSaving,
          child: Text(l10n.stopSaving),
        ),
      ],
    );
  }
}
