import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/card_backdrop.dart';
import '../services/android_widget_reminder_service.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/card_canvas.dart';
import '../widgets/ornament.dart';
import '../widgets/pilgrim_sheet.dart';
import '../widgets/share_image.dart';

/// Makes a picture of [content]: its shape, its ground and its text size, then
/// shares it or puts it on the lock screen.
class CardStudio extends StatefulWidget {
  final String title;

  /// Of the saved picture, without ".png".
  final String filename;
  final CardContent content;
  final List<CardShape> shapes;

  /// The ground until another is chosen.
  final CardBackdrop backdrop;

  /// Controls of the page that uses this, above the others.
  final List<Widget> controls;

  const CardStudio({
    super.key,
    required this.title,
    required this.filename,
    required this.content,
    this.shapes = CardShape.values,
    required this.backdrop,
    this.controls = const [],
  });

  @override
  State<CardStudio> createState() => _CardStudioState();
}

class _CardStudioState extends State<CardStudio> {
  final _boundary = GlobalKey();
  CardShape _shape = CardShape.square;
  CardBackdrop? _chosen;
  double _wanted = 1;
  bool _busy = false;

  CardBackdrop get _backdrop => _chosen ?? widget.backdrop;

  /// iPhone does not let an app change the wallpaper, nor does a browser.
  bool get _canSetLock =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// This phone's screen held upright, in its own pixels.
  Size get _screen {
    final size = View.of(context).display.size;
    return Size(size.shortestSide, size.longestSide);
  }

  CardLayout? _fit(CardShape shape, double wanted) => CardLayout.fit(
    widget.content,
    shape,
    lockAspect: _screen.height / _screen.width,
    wanted: wanted,
  );

  void _say(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  /// Runs [action] once at a time, with the photograph read and drawn.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (_backdrop.asset case final asset?) {
        await precacheImage(AssetImage(asset), context, onError: (_, _) {});
        await WidgetsBinding.instance.endOfFrame;
      }
      if (mounted) await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() => _run(() async {
    final name = '${widget.filename}.png';
    var result = ShareImageResult.failed;
    try {
      result = await shareBoundaryImage(_boundary, name);
    } catch (e) {
      debugPrint('Card image: $e');
    }
    if (!mounted || result == ShareImageResult.shared) return;
    _say(
      result == ShareImageResult.saved
          ? context.l10n.ayahImageSaved(name)
          : context.l10n.couldNotSaveImage,
    );
  });

  Future<void> _setLock() async {
    final l10n = context.l10n;
    final yes = await confirmAction(
      context,
      message: l10n.lockAsk,
      action: l10n.lockSet,
    );
    if (!yes || !mounted) return;
    await _run(() async {
      var done = false;
      try {
        final png = await boundaryPng(
          _boundary,
          pixelRatio: _screen.width / CardLayout.width,
        );
        done =
            png != null &&
            await AndroidWidgetReminderService.setLockScreen(png);
      } catch (e) {
        debugPrint('Lock screen: $e');
      }
      if (mounted) _say(done ? l10n.lockDone : l10n.lockFailed);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lockFits =
        widget.shapes.contains(CardShape.lockScreen) &&
        _fit(CardShape.lockScreen, CardLayout.smallest) != null;
    final shape = _shape == CardShape.lockScreen && !lockFits
        ? CardShape.square
        : _shape;
    // The largest text that fits is where the slider ends.
    final most = _fit(shape, CardLayout.largest)!;
    final layout = _wanted < most.scale ? _fit(shape, _wanted)! : most;
    final lock = shape == CardShape.lockScreen;
    // The keyboard leaves room for the card and the field, and no more.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: tokens.headerBg,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        title: Text(
          widget.title,
          style: AppThemes.heading(tokens.onHeader, 20),
        ),
      ),
      body: Column(
        children: [
          Expanded(flex: 11, child: _preview(shape, layout)),
          if (!typing)
            GiltSwitch<CardShape>(
              value: shape,
              onChanged: (value) => setState(() => _shape = value),
              options: [
                for (final option in widget.shapes)
                  (
                    value: option,
                    label: switch (option) {
                      CardShape.square => l10n.cardSquare,
                      CardShape.story => l10n.cardStory,
                      CardShape.lockScreen => l10n.cardLock,
                    },
                    icon: null,
                    enabled: option != CardShape.lockScreen || lockFits,
                  ),
              ],
            ),
          Expanded(
            flex: 10,
            child: Material(
              color: tokens.canvas,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      key: const ValueKey('card-controls'),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.shapes.contains(CardShape.lockScreen) &&
                              !lockFits)
                            _hint(tokens, l10n.cardTooLong),
                          if (lock &&
                              widget.content.body != null &&
                              !layout.body)
                            _hint(tokens, l10n.cardMeaningNoRoom),
                          if (lock && !_canSetLock)
                            _hint(tokens, l10n.lockByHand),
                          ...widget.controls,
                          _heading(
                            tokens,
                            l10n.cardBackground,
                            _backdrop.label(l10n),
                          ),
                          _grounds(tokens),
                          const SizedBox(height: 10),
                          _heading(tokens, l10n.cardTextSize),
                          _size(tokens, layout, most),
                        ],
                      ),
                    ),
                  ),
                  if (!typing) _actions(tokens, lock: lock),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview(CardShape shape, CardLayout layout) {
    final card = Semantics(
      container: true,
      child: RepaintBoundary(
        key: _boundary,
        child: CardCanvas(
          content: widget.content,
          layout: layout,
          shape: shape,
          backdrop: _backdrop,
        ),
      ),
    );
    // A long ayah would be too small to read whole, so it scrolls.
    final tall =
        shape != CardShape.lockScreen && layout.height > CardLayout.width * 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: tall
          ? SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: CardLayout.width,
                  child: FittedBox(child: card),
                ),
              ),
            )
          : Center(child: FittedBox(child: card)),
    );
  }

  Widget _hint(AppThemeTokens tokens, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(RafikIcons.infoOutline, size: 18, color: tokens.goldStrong),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: tokens.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _heading(AppThemeTokens tokens, String text, [String? value]) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text.rich(
          TextSpan(
            text: text,
            children: [
              if (value != null)
                TextSpan(
                  text: '  $value',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: tokens.textSecondary,
                  ),
                ),
            ],
          ),
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
          ),
        ),
      );

  Widget _grounds(AppThemeTokens tokens) => SizedBox(
    height: 76,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: CardBackdrop.values.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, i) {
        final ground = CardBackdrop.values[i];
        final chosen = ground == _backdrop;
        return Semantics(
          button: true,
          selected: chosen,
          label: ground.label(context.l10n),
          child: GestureDetector(
            key: ValueKey('ground-${ground.name}'),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _chosen = ground);
            },
            child: Container(
              width: 56,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  width: 2,
                  color: chosen ? tokens.goldStrong : Colors.transparent,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.5),
                child: CardGround(backdrop: ground, cacheWidth: 180),
              ),
            ),
          ),
        );
      },
    ),
  );

  Widget _size(AppThemeTokens tokens, CardLayout layout, CardLayout most) {
    final room = most.scale > CardLayout.smallest;
    return Row(
      children: [
        Icon(RafikIcons.textFields, size: 16, color: tokens.textSecondary),
        Expanded(
          child: Slider(
            min: CardLayout.smallest,
            max: room ? most.scale : CardLayout.largest,
            value: layout.scale.clamp(CardLayout.smallest, most.scale),
            activeColor: tokens.goldStrong,
            inactiveColor: tokens.border,
            label: context.l10n.cardTextSize,
            onChanged: room ? (v) => setState(() => _wanted = v) : null,
          ),
        ),
        Icon(RafikIcons.textFields, size: 24, color: tokens.textSecondary),
      ],
    );
  }

  Widget _actions(AppThemeTokens tokens, {required bool lock}) {
    final l10n = context.l10n;
    final share = kIsWeb ? l10n.saveImagePng : l10n.shareAsImage;
    final setsLock = lock && _canSetLock;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(top: BorderSide(color: tokens.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                onPressed: _busy ? null : (setsLock ? _setLock : _share),
                icon: Icon(setsLock ? RafikIcons.image : RafikIcons.iosShare),
                label: Text(setsLock ? l10n.lockSet : share),
              ),
            ),
            if (setsLock) ...[
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: share,
                constraints: const BoxConstraints.tightFor(
                  width: 50,
                  height: 50,
                ),
                color: tokens.goldStrong,
                onPressed: _busy ? null : _share,
                icon: const Icon(RafikIcons.iosShare),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
