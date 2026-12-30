import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../l10n/card_labels.dart';
import '../models/dua_card.dart';
import '../services/dua_moment.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/live_clock.dart';
import '../widgets/ornament.dart';
import '../widgets/prayer_photo.dart';
import 'hadith_screens.dart';
import 'names_screen.dart';
import 'search_screen.dart';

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
                prefixIcon: Icon(RafikIcons.search, color: tokens.goldStrong),
                suffixIcon: _c.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.close,
                        icon: const Icon(RafikIcons.close, size: 20),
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
                  borderSide: BorderSide(color: tokens.goldStrong, width: 1.6),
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
                      Icon(RafikIcons.star, size: 21, color: tokens.goldStrong),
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
    final everywhere = SearchEverywhereRow(
      controller: _c,
      query: _c.searchQuery.trim(),
    );
    if (cards.first.isEmptyPlaceholder) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 48, 16, 20),
        children: [
          Text(
            '${l10n.noMatchingDuasFound}\n${l10n.tryAnotherArabicKeywordSuch}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.7,
              color: tokens.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          everywhere,
        ],
      );
    }
    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      itemCount: cards.length + 1,
      separatorBuilder: (_, _) => Divider(height: 1, color: tokens.border),
      itemBuilder: (context, i) {
        if (i == cards.length) return everywhere;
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
              icon: RafikIcons.history,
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
        ..._learn(context, tokens),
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
            icon: RafikIcons.volunteerActivism,
            title: l10n.wasiyya,
            subtitle: l10n.duaWasiyyaHint,
            onTap: widget.onOpenWasiyya,
          ),
        ]),
      ],
    );
  }

  /// What is read to learn, not recited.
  List<Widget> _learn(BuildContext context, AppThemeTokens tokens) {
    final l10n = context.l10n;
    void show(Widget screen) {
      FocusManager.instance.primaryFocus?.unfocus();
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => screen),
      );
    }

    final rows = [
      _row(
        tokens,
        icon: RafikIcons.autoStories,
        title: l10n.hadithTitle,
        subtitle: l10n.hadithHint,
        onTap: () => show(HadithLibraryScreen(controller: _c)),
      ),
      if (_c.divineNames.visible(context.appLang).isNotEmpty)
        _row(
          tokens,
          icon: RafikIcons.autoAwesome,
          title: l10n.namesTitle,
          subtitle: l10n.namesHint,
          onTap: () => show(NamesScreen(controller: _c)),
        ),
    ];
    return [_heading(tokens, l10n.learnTitle), _plain(tokens, rows)];
  }

  /// The one large card: the mosque at this hour, and what to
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
    const shadow = [Shadow(color: Color(0xB3000000), blurRadius: 12)];
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(22)),
    );
    return Material(
      color: tokens.headerBg,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(() => _c.openDuaMoment(moment)),
        child: PrayerPhoto(
          prayer: sky,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.forRightNow,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    shadows: shadow,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: AppThemes.heading(
                      Colors.white,
                      31,
                    ).copyWith(shadows: shadow),
                  ),
                ),
                const SizedBox(height: 56),
                GiltButton(
                  icon: RafikIcons.playArrow,
                  label: '${l10n.startAdhkar} · $count',
                  onPressed: () => _open(() => _c.openDuaMoment(moment)),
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
                Icon(icon, size: 23, color: tokens.goldStrong),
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
            RafikIcons.wbTwilight,
            l10n.sectionMorningAdhkar,
          ),
          const SizedBox(width: 8),
          time(
            AdhkarTimeMode.afterPrayer,
            RafikIcons.mosque,
            l10n.sectionAfterPrayerAdhkar,
          ),
          const SizedBox(width: 8),
          time(
            AdhkarTimeMode.evening,
            RafikIcons.nightsStay,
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
          Container(
            height: 96,
            alignment: Alignment.center,
            decoration: const BoxDecoration(gradient: Gilt.cloth),
            child: StarPlate(
              size: 74,
              outlined: true,
              child: Icon(section.icon, size: 36, color: Gilt.onClothGold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _c.strings.sectionLabel(section),
                  style: AppThemes.heading(tokens.textPrimary, 17),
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
        style: AppThemes.heading(tokens.textPrimary, 19),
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
            Icon(icon, size: 24, color: tokens.goldStrong),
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
          Icon(RafikIcons.chevronRight, color: tokens.textSecondary),
        ],
      ),
    ),
  );
}
