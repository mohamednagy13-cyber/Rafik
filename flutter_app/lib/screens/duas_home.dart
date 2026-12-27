import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import '../models/dua_card.dart';
import '../services/dua_moment.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../widgets/dua_moment_art.dart';
import '../widgets/live_clock.dart';
import '../widgets/mosque_scene.dart';

/// Where the Duas tab opens: what fits this hour, four moments of the day with
/// a drawing each, then the other sections as a list. While something is
/// typed in the search field, the matching duas take its place.
class DuasHome extends StatefulWidget {
  final AppController controller;

  /// Shows the cards the controller has just opened.
  final VoidCallback onOpenReader;
  final VoidCallback onOpenWasiyya;

  const DuasHome({
    super.key,
    required this.controller,
    required this.onOpenReader,
    required this.onOpenWasiyya,
  });

  @override
  State<DuasHome> createState() => _DuasHomeState();
}

class _DuasHomeState extends State<DuasHome> {
  late final _search = TextEditingController(text: _c.searchQuery);

  AppController get _c => widget.controller;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(VoidCallback choose) {
    FocusManager.instance.primaryFocus?.unfocus();
    choose();
    widget.onOpenReader();
  }

  void _openSection(DuaSection section) =>
      _open(() => _c.switchSection(section));

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final searching = _c.searchQuery.trim().isNotEmpty;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: _searchRow(context, tokens),
        ),
        Expanded(
          child: searching
              ? _results(context, tokens)
              : LiveClock(builder: (context) => _home(context, tokens)),
        ),
      ],
    );
  }

  Widget _searchRow(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(99),
      borderSide: BorderSide(color: tokens.borderStrong),
    );
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: TextField(
              controller: _search,
              onChanged: _c.setSearchQuery,
              textInputAction: TextInputAction.search,
              style: TextStyle(fontSize: 15, color: tokens.textPrimary),
              decoration: InputDecoration(
                hintText: l10n.searchAllDuas(_c.totalDuaCount),
                hintMaxLines: 1,
                hintStyle: TextStyle(fontSize: 14, color: tokens.textSecondary),
                prefixIcon: Icon(Icons.search_rounded, color: tokens.emerald),
                suffixIcon: _c.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.close,
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () {
                          _search.clear();
                          _c.setSearchQuery('');
                        },
                      ),
                filled: true,
                fillColor: tokens.surface,
                contentPadding: EdgeInsets.zero,
                border: outline,
                enabledBorder: outline,
                focusedBorder: outline.copyWith(
                  borderSide: BorderSide(color: tokens.emerald, width: 1.6),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: l10n.saved(_c.favoritesCount),
          child: Material(
            color: tokens.surface,
            shape: StadiumBorder(
              side: BorderSide(color: tokens.borderStrong),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => _open(() {
                // The saved list is all of them, not those that match.
                _c.setSearchQuery('');
                _c.toggleFavoritesMode();
              }),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13),
                child: SizedBox(
                  height: 46,
                  child: Row(
                    children: [
                      Icon(Icons.star_rounded, size: 21, color: tokens.gold),
                      if (_c.favoritesCount > 0) ...[
                        const SizedBox(width: 4),
                        Text(
                          '${_c.favoritesCount}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: tokens.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _results(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final cards = _c.activeList;
    if (cards.first.isEmptyPlaceholder) {
      return Align(
        alignment: const Alignment(0, -0.6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            '${l10n.noMatchingDuasFound}\n${l10n.tryAnotherArabicKeywordSuch}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.7,
              color: tokens.textSecondary,
            ),
          ),
        ),
      );
    }
    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      itemCount: cards.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: tokens.border),
      itemBuilder: (context, i) {
        final card = cards[i];
        return _row(
          tokens,
          title: CardLabels.title(card.title, context.appLang),
          subtitle: _c.strings.sectionLabel(
            card.section,
            adhkarMode: _c.effectiveAdhkarMode,
          ),
          onTap: () => _open(() => _c.jumpToIndex(i)),
        );
      },
    );
  }

  Widget _home(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final daily = [
      for (final s in DuaSection.values)
        if (s.isDaily && _c.sectionCount(s) > 0) s,
    ];
    final read = _c.activeList.length;
    final stopped = _c.currentIndex > 0 && _c.currentIndex < read
        ? _c.currentSection
        : null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        _nowCard(context, tokens),
        if (stopped != null) ...[
          const SizedBox(height: 10),
          _plain(tokens, [
            _row(
              tokens,
              icon: Icons.history_rounded,
              title: l10n.duaContinue,
              subtitle: '${_c.strings.sectionLabel(
                stopped,
                adhkarMode: _c.effectiveAdhkarMode,
              )} · ${l10n.positionOfTotal(
                _c.currentIndex + 1,
                read,
              )}',
              onTap: () => _open(() {}),
            ),
          ]),
        ],
        _heading(tokens, l10n.duaDailyAdhkar),
        _adhkarTimes(context, tokens),
        if (daily.isNotEmpty) ...[
          _heading(tokens, l10n.duaTimes),
          for (var i = 0; i < daily.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _tile(context, tokens, daily[i])),
                  const SizedBox(width: 10),
                  Expanded(
                    child: i + 1 < daily.length
                        ? _tile(context, tokens, daily[i + 1])
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          ],
        ],
        _heading(tokens, l10n.duaGroupWorship),
        _plain(tokens, [
          for (final s in [
            DuaSection.umrah,
            DuaSection.quran,
            DuaSection.sunnah,
          ])
            _sectionRow(context, tokens, s),
        ]),
        _heading(tokens, l10n.duaGroupPeople),
        _plain(tokens, [
          for (final s in [
            DuaSection.family,
            DuaSection.kinship,
            DuaSection.friends,
            DuaSection.ummahDeceased,
          ])
            _sectionRow(context, tokens, s),
          _row(
            tokens,
            icon: Icons.volunteer_activism_outlined,
            title: l10n.wasiyya,
            subtitle: l10n.duaWasiyyaHint,
            onTap: widget.onOpenWasiyya,
          ),
        ]),
      ],
    );
  }

  /// The one large card: the mosque under the sky of the hour, and what to
  /// read now.
  Widget _nowCard(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    final moment = _c.duaMoment;
    final mode = _c.autoAdhkarMode;
    final title = switch (moment) {
      DuaMoment.adhkar =>
        _c.strings.sectionLabel(DuaSection.adhkar, adhkarMode: mode),
      DuaMoment.sleep => l10n.duaMomentSleep,
      DuaMoment.suhoor => l10n.duaMomentSuhoor,
      DuaMoment.iftar => l10n.duaMomentIftar,
    };
    final sky = switch (moment) {
      DuaMoment.suhoor || DuaMoment.sleep => PrayerName.isha,
      DuaMoment.iftar => PrayerName.maghrib,
      DuaMoment.adhkar => switch (mode) {
          AdhkarTimeMode.morning => PrayerName.fajr,
          AdhkarTimeMode.evening => PrayerName.isha,
          AdhkarTimeMode.afterPrayer => _lastPrayer(),
        },
    };
    final count = moment == DuaMoment.adhkar
        ? l10n.adhkarCount(_c.adhkarCount(mode))
        : l10n.duaCount(_c.sectionCount(moment.section));
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(22)),
    );
    return Material(
      color: tokens.headerBg,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(() => _c.openDuaMoment(moment)),
        child: MosqueScene(
          prayer: sky,
          ground: tokens.headerBg,
          groundHeight: MediaQuery.textScalerOf(context).scale(22) + 34,
          showSun: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.forRightNow,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 30,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 74),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.textScalerOf(context).scale(22) + 34,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.play_circle_fill_rounded,
                        color: tokens.gold,
                        size: 28,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          '${l10n.startAdhkar} · $count',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: tokens.onHeader,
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
      ),
    );
  }

  /// The prayer that has last come in, for the sky behind its adhkar.
  PrayerName _lastPrayer() {
    final now = _c.selectedCityNow;
    return _c.todayPrayerSchedule.fivePrayers
        .where((p) => !p.$2.isAfter(now))
        .map((p) => p.$1)
        .fold(PrayerName.isha, (_, name) => name);
  }

  Widget _adhkarTimes(BuildContext context, AppThemeTokens tokens) {
    Widget time(AdhkarTimeMode mode, IconData icon, String label) => Expanded(
      child: Material(
        color: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: tokens.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(() => _c.openAdhkarForNow(mode)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
            child: Column(
              children: [
                Icon(icon, size: 23, color: tokens.emerald),
                const SizedBox(height: 5),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final l10n = context.l10n;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          time(
            AdhkarTimeMode.morning,
            Icons.wb_twilight_rounded,
            l10n.sectionMorningAdhkar,
          ),
          const SizedBox(width: 8),
          time(
            AdhkarTimeMode.afterPrayer,
            Icons.mosque_outlined,
            l10n.sectionAfterPrayerAdhkar,
          ),
          const SizedBox(width: 8),
          time(
            AdhkarTimeMode.evening,
            Icons.nights_stay_outlined,
            l10n.sectionEveningAdhkar,
          ),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    AppThemeTokens tokens,
    DuaSection section,
  ) => Material(
    color: tokens.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: tokens.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => _openSection(section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 92, child: DuaMomentArt(section: section)),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _c.strings.sectionLabel(section),
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                    color: tokens.textPrimary,
                  ),
                ),
                Text(
                  context.l10n.duaCount(_c.sectionCount(section)),
                  style: TextStyle(fontSize: 13, color: tokens.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _sectionRow(
    BuildContext context,
    AppThemeTokens tokens,
    DuaSection section,
  ) => _row(
    tokens,
    icon: section.icon,
    title: _c.strings.sectionLabel(section),
    subtitle: context.l10n.duaCount(_c.sectionCount(section)),
    onTap: () => _openSection(section),
  );

  Widget _heading(AppThemeTokens tokens, String text) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 9),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: tokens.emerald,
        ),
      ),
    ),
  );

  /// Rows on one sheet of stone, parted by hairlines.
  Widget _plain(AppThemeTokens tokens, List<Widget> rows) => Material(
    color: tokens.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: tokens.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) Divider(height: 1, indent: 14, color: tokens.border),
          row,
        ],
      ],
    ),
  );

  Widget _row(
    AppThemeTokens tokens, {
    IconData? icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 24, color: tokens.emerald),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: tokens.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Mirrors itself in Arabic and Urdu.
          Icon(Icons.chevron_right_rounded, color: tokens.textSecondary),
        ],
      ),
    ),
  );
}
