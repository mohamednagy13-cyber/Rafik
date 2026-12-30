import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'ornament.dart';

/// The header of a page opened over the tabs: black, with the gold band.
PreferredSizeWidget pageBar(
  AppThemeTokens tokens,
  String title, {
  List<Widget>? actions,
}) => AppBar(
  backgroundColor: tokens.headerBg,
  foregroundColor: tokens.onHeader,
  surfaceTintColor: Colors.transparent,
  scrolledUnderElevation: 0,
  title: FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(title, style: AppThemes.heading(tokens.onHeader, 20)),
  ),
  actions: actions,
  bottom: const PreferredSize(
    preferredSize: Size.fromHeight(GoldBand.height),
    child: GoldBand(),
  ),
);

/// Pages of a list, turned by swiping or with the arrows below them.
class PagedReader extends StatefulWidget {
  final String title;
  final int count;
  final int first;
  final IndexedWidgetBuilder pageBuilder;

  /// The buttons in the header for the page at this place.
  final List<Widget> Function(BuildContext context, int index)? actions;

  const PagedReader({
    super.key,
    required this.title,
    required this.count,
    required this.pageBuilder,
    this.first = 0,
    this.actions,
  });

  @override
  State<PagedReader> createState() => _PagedReaderState();
}

class _PagedReaderState extends State<PagedReader> {
  late final _pages = PageController(initialPage: widget.first);
  late int _index = widget.first;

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
    Widget arrow(IconData icon, String tip, int to) => IconButton(
      tooltip: tip,
      iconSize: 26,
      color: tokens.goldStrong,
      constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
      icon: Icon(icon),
      onPressed: to < 0 || to >= widget.count ? null : () => _turn(to),
    );
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: pageBar(
        tokens,
        widget.title,
        actions: widget.actions?.call(context, _index),
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: widget.count,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: widget.pageBuilder,
      ),
      bottomNavigationBar: widget.count < 2
          ? null
          : Material(
              color: tokens.surface,
              shape: Border(top: BorderSide(color: tokens.border)),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    arrow(RafikIcons.arrowBack, l10n.previous, _index - 1),
                    Text(
                      l10n.positionOfTotal(_index + 1, widget.count),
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
}
