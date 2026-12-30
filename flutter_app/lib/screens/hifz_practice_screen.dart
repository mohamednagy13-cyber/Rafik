import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../l10n/app_lang.dart';
import '../models/hifz.dart';
import '../models/quran.dart';
import '../models/quran_writing.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/hifz_card.dart';
import '../widgets/ornament.dart';
import '../widgets/reader_options_sheet.dart';

enum _Show { all, firstWords, nothing }

/// Learns the ayat from [from] to [to], or reviews them when [piece] is given:
/// read and listen, then recite with the words hidden.
class HifzPracticeScreen extends StatefulWidget {
  final AppController controller;
  final Quran quran;
  final int from;
  final int to;
  final HifzPiece? piece;

  const HifzPracticeScreen({
    super.key,
    required this.controller,
    required this.quran,
    required this.from,
    required this.to,
    this.piece,
  });

  @override
  State<HifzPracticeScreen> createState() => _HifzPracticeScreenState();
}

class _HifzPracticeScreenState extends State<HifzPracticeScreen> {
  /// 0 goes on until stopped.
  static const _repeats = [1, 3, 5, 0];

  // A review begins by reciting, a new portion by reading.
  late var _show = widget.piece == null ? _Show.all : _Show.nothing;
  final _open = <int>{};
  int _repeat = 3;

  /// The recitation under way; a newer one or a stop ends the older.
  Object? _run;

  /// The sound this screen started. Another sound, such as the azan, may have
  /// taken over since; that one is left alone.
  int? _session;

  bool get _listening => _run != null && _c.playbackSession == _session;

  AppController get _c => widget.controller;
  Quran get _quran => widget.quran;
  late final AyahRef _first = _quran.ref(widget.from);
  late final int _lastAya = _quran.ref(widget.to).aya;

  @override
  void dispose() {
    if (_listening) {
      // After the frame: this tells listeners, which can't rebuild now.
      final c = _c;
      final session = _session;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) {
          if (c.playbackSession == session) {
            c.stopAllPlayback(silentStatus: true);
          }
        },
      );
    }
    super.dispose();
  }

  Future<void> _listen() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.recitationNeedsInternet;
    final run = _run = Object();
    var ok = true;
    for (var i = 0; ok && (_repeat == 0 || i < _repeat); i++) {
      final playing = _c.playQuranFrom(_first.sura, _first.aya, _lastAya);
      _session = _c.playbackSession;
      ok = await playing;
      if (!mounted || _run != run || !_listening) return;
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted || _run != run || !_listening) return;
    }
    setState(() => _run = null);
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  void _stop() {
    setState(() => _run = null);
    _c.stopAllPlayback(silentStatus: true);
  }

  Future<void> _finish({required bool well}) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final code = context.appLang.code;
    final today = _c.worshipDay;
    final piece = widget.piece;
    HapticFeedback.mediumImpact();
    final undo = _c.hifz.undoPoint();
    if (piece == null) {
      unawaited(_c.hifz.learned(_quran, widget.from, widget.to, today));
    } else {
      unawaited(_c.hifz.reviewed(_quran, piece, well, today));
    }
    final due = _c.hifz.pieces
        .where((p) => p.from == widget.from)
        .firstOrNull
        ?.due;
    Navigator.of(context).pop();
    if (due == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.hifzNext(DateFormat.MMMMEEEEd(code).format(due))),
          action: SnackBarAction(label: l10n.undo, onPressed: undo),
          persist: false,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final writing = _c.quranLibrary.writing(_quran);
    final basmala = _first.aya == 1 ? writing.basmala(_first.sura) : null;
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(
          portionLabel(_quran, widget.from, widget.to, context.appLang),
          style: AppThemes.heading(tokens.onHeader, 19),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(GoldBand.height),
          child: GoldBand(),
        ),
      ),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          children: [
            SegmentedButton<_Show>(
              segments: [
                ButtonSegment(value: _Show.all, label: Text(l10n.hifzRead)),
                ButtonSegment(
                  value: _Show.firstWords,
                  label: Text(l10n.hifzFirstWords, textAlign: TextAlign.center),
                ),
                ButtonSegment(
                    value: _Show.nothing, label: Text(l10n.hifzHidden)),
              ],
              selected: {_show},
              showSelectedIcon: false,
              style: segmentStyle(tokens),
              onSelectionChanged: (s) => setState(() {
                _show = s.first;
                _open.clear();
              }),
            ),
            const SizedBox(height: 10),
            if (_show != _Show.all)
              Text(
                l10n.hifzTouchToShow,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: tokens.textSecondary,
                ),
              ),
            if (basmala != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  basmala,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: writing
                      .style(tokens, _c.duaFontSize * 0.9)
                      .copyWith(color: tokens.goldStrong),
                ),
              ),
            for (var aya = _first.aya; aya <= _lastAya; aya++)
              _ayah(tokens, writing, aya),
          ],
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _c,
        builder: (context, _) => _bar(tokens),
      ),
    );
  }

  Widget _ayah(AppThemeTokens tokens, QuranWriting writing, int aya) {
    final covered = _show != _Show.all && !_open.contains(aya);
    final playing = _c.quranPlayingAyah == AyahRef(_first.sura, aya);
    final words = writing.text(_first.sura, aya).split(' ');
    final shown = !covered
        ? words.length
        : _show == _Show.firstWords
            // Of a very short ayah one word is hint enough.
            ? (words.length > 3 ? 2 : 1)
            : 0;
    // The hidden words are the same text in the same place, so nothing moves
    // when they are shown.
    const hidden = TextStyle(color: Colors.transparent);
    final style = writing.style(tokens, _c.duaFontSize);
    void turn() => setState(
          () => _open.contains(aya) ? _open.remove(aya) : _open.add(aya),
        );
    return Semantics(
      container: true,
      button: _show != _Show.all,
      label: covered ? context.l10n.hifzAyahHidden(aya) : null,
      onTap: _show == _Show.all ? null : turn,
      excludeSemantics: covered,
      child: Material(
        color: playing ? tokens.primarySurface : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: ValueKey('ayah-$aya'),
          borderRadius: BorderRadius.circular(14),
          onTap: _show == _Show.all ? null : turn,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: words.take(shown).join(' ')),
                  if (shown < words.length)
                    TextSpan(
                      text:
                          '${shown > 0 ? ' ' : ''}${words.skip(shown).join(' ')}',
                      style: hidden.copyWith(
                        decoration: TextDecoration.underline,
                        decorationStyle: TextDecorationStyle.dotted,
                        decorationColor: tokens.gold,
                      ),
                    ),
                  TextSpan(
                    text: writing.sign(_first.sura, aya),
                    style: TextStyle(color: tokens.goldStrong),
                  ),
                ],
              ),
              textDirection: TextDirection.rtl,
              style: style,
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(AppThemeTokens tokens) {
    final l10n = context.l10n;
    final listening = _listening;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    String times(int n) => n == 0 ? l10n.hifzRepeatOn : l10n.hifzRepeatTimes(n);
    final main = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      shape: shape,
    );
    return Material(
      color: tokens.surface,
      shape: Border(top: BorderSide(color: tokens.border)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: tokens.goldStrong,
                    ),
                    onPressed: listening ? _stop : _listen,
                    icon: Icon(
                      listening ? RafikIcons.stop : RafikIcons.headphones,
                      size: 20,
                    ),
                    label: Text(listening ? l10n.stop2 : l10n.listen),
                  ),
                  Expanded(
                    child: PopupMenuButton<int>(
                      initialValue: _repeat,
                      onSelected: (v) => setState(() => _repeat = v),
                      itemBuilder: (_) => [
                        for (final n in _repeats)
                          PopupMenuItem(value: n, child: Text(times(n))),
                      ],
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Flexible(
                              child: Text(
                                times(_repeat),
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: tokens.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              RafikIcons.expandMore,
                              size: 18,
                              color: tokens.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (widget.piece == null)
                FilledButton(
                  style: main,
                  onPressed: () => _finish(well: true),
                  child: Text(l10n.hifzLearned),
                )
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            foregroundColor: tokens.textPrimary,
                            side: BorderSide(color: tokens.borderStrong),
                            shape: shape,
                          ),
                          onPressed: () => _finish(well: false),
                          child: Text(
                            l10n.hifzAgain,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          style: main,
                          onPressed: () => _finish(well: true),
                          child: Text(
                            l10n.hifzWell,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
