import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/dua_card.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../widgets/dua_reading_card.dart';
import '../widgets/live_clock.dart';
import '../widgets/mosque_scene.dart';
import '../widgets/playback_dock.dart';
import '../widgets/rafik_nav_icons.dart';
import '../widgets/settings_sheet.dart';
import 'prayer_qibla_tab.dart';
import 'quran_tab.dart';
import 'today_tab.dart';
import 'umrah_guide_tab.dart';
import 'wasiyya_tab.dart';

/// The bottom bar, in order.
enum HomeTab { today, quran, duas, guide, prayer }

/// Calm, clutter-free 5-tab mobile experience.
/// Tabs: Today · Quran · Duas · Umrah & Hajj Guide (with integrated 7-Lap Counter) · Prayer & Qibla
class HomeScreen extends StatefulWidget {
  final AppController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeTab _activeTab = HomeTab.today;
  String? _guideStepId; // set when a flow opens the guide at a specific step
  bool _isSearchOpen = false;
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.onNavigateToDuasTab = () =>
        _openFromOutside(HomeTab.duas);
    widget.controller.onNavigateToTab = _openLink;
  }

  /// Opens what a notification or widget points to.
  void _openLink(String link) {
    final c = widget.controller;
    switch (link) {
      case 'counter':
        c.setGuideMode('counter');
        _openFromOutside(HomeTab.guide);
      case 'adhkar_morning':
        c.openAdhkarForNow(AdhkarTimeMode.morning);
        _openFromOutside(HomeTab.duas);
      case 'adhkar_evening':
        c.openAdhkarForNow(AdhkarTimeMode.evening);
        _openFromOutside(HomeTab.duas);
      case 'today':
        _openFromOutside(HomeTab.today);
      case 'duas':
        _openFromOutside(HomeTab.duas);
      case 'quran':
        _openFromOutside(HomeTab.quran);
      case 'guide':
        _openFromOutside(HomeTab.guide);
      case 'qibla':
        _openFromOutside(HomeTab.prayer);
    }
  }

  /// Shows [tab] itself, closing a screen or sheet that would cover it.
  void _openFromOutside(HomeTab tab) {
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (_activeTab != tab) setState(() => _activeTab = tab);
  }

  @override
  void dispose() {
    widget.controller.onNavigateToDuasTab = null;
    widget.controller.onNavigateToTab = null;
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openCategorySheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SakinaCategorySheet(
        controller: widget.controller,
        onOpenSearch: () {
          Navigator.of(context).pop();
          setState(() {
            _activeTab = HomeTab.duas;
            _isSearchOpen = true;
          });
          Future.microtask(() => _searchFocus.requestFocus());
        },
        onOpenWasiyya: () {
          Navigator.of(context).pop();
          _openWasiyyaSheet();
        },
      ),
    );
  }

  void _openWasiyyaSheet() {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: tokens.canvas,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: tokens.borderStrong,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Expanded(child: WasiyyaTab(controller: widget.controller)),
          ],
        ),
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SettingsSheet(controller: widget.controller),
    );
  }

  /// The Duas tab's section pill inside the Haram-teal Sanctuary Header.
  Widget _sectionPicker(AppThemeTokens tokens, String title, int count) {
    return Material(
      color: tokens.headerSurface,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: _openCategorySheet,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: tokens.onHeader.withValues(alpha: 0.16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: tokens.onHeader,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: tokens.gold,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: tokens.onGold,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: tokens.onHeaderMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPrayer() {
    HapticFeedback.selectionClick();
    setState(() => _activeTab = HomeTab.prayer);
  }

  void _openGuide({required bool hajj, String? stepId}) {
    widget.controller.setGuideMode(hajj ? 'hajj' : 'umrah');
    setState(() {
      _guideStepId = stepId;
      _activeTab = HomeTab.guide;
    });
  }

  /// One line under the title: the next prayer and the city. The prayer tab
  /// shows the next prayer itself, so there the line gives the Hijri date.
  Widget _buildSanctuaryContextStrip(AppThemeTokens tokens) {
    return LiveClock(
      builder: (context) {
        final c = widget.controller;
        final schedule = c.todayPrayerSchedule;
        final next = schedule.nextPrayerStatus(c.selectedCityNow);
        final onPrayerTab = _activeTab == HomeTab.prayer;
        final style = TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: tokens.onHeaderMuted,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        return InkWell(
          onTap: onPrayerTab ? null : _openPrayer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 42),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      onPrayerTab
                          ? c.hijriToday.format(context.appLang)
                          : '${next.nextPrayer.label(context.l10n)} '
                                '${PrayerCalculator.formatTime12h(next.nextTime, context.appLang)}'
                                ' · ${remainingLabel(context.l10n, next.remaining)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.32,
                    ),
                    child: Text(
                      c.prayerWidgetCity,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// City and Hijri date, the title of the Today tab.
  Widget _todayTitle(AppThemeTokens tokens) {
    final c = widget.controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          c.prayerWidgetCity,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 17,
            height: 1.3,
            fontWeight: FontWeight.w800,
            color: tokens.onHeader,
          ),
        ),
        Text(
          c.hijriToday.format(context.appLang),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: tokens.onHeaderMuted,
          ),
        ),
      ],
    );
  }

  Widget _title(AppThemeTokens tokens, String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: 18.5,
      fontWeight: FontWeight.w800,
      color: tokens.onHeader,
    ),
  );

  /// A bottom-bar tab with its custom architectural icon.
  NavigationDestination _destination(
    AppThemeTokens tokens,
    RafikNavIconKind kind,
    String label,
  ) {
    return NavigationDestination(
      icon: RafikNavIcon(
        kind: kind,
        selected: false,
        color: tokens.textSecondary,
        accentColor: tokens.gold,
      ),
      selectedIcon: RafikNavIcon(
        kind: kind,
        selected: true,
        color: tokens.emerald,
        accentColor: tokens.gold,
      ),
      label: label,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final t = c.strings;

    if (!c.isLoaded) {
      return Scaffold(
        backgroundColor: tokens.canvas,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  color: tokens.emerald,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                t.appTitle,
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final list = c.activeList;
    final card = c.currentCard;
    final activeSec = c.currentSection;
    final sectionTitle = c.isFavoritesMode
        ? (context.l10n.favorites)
        : t.sectionLabel(activeSec, adhkarMode: c.effectiveAdhkarMode);
    final sectionCount = c.isFavoritesMode
        ? c.favoritesCount
        : c.sectionCount(activeSec);
    final isDark = tokens.brightness == Brightness.dark;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () {
          if (_activeTab != HomeTab.duas) return;
          c.nextCard(autoPlay: true);
        },
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (_activeTab != HomeTab.duas) return;
          c.prevCard(autoPlay: false);
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: tokens.headerBg,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  // 1. Al-Mataf Sunstone Sanctuary Top Header
                  _HeaderBackdrop(
                    controller: c,
                    scene: _activeTab == HomeTab.today,
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 10, 18, 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: switch (_activeTab) {
                                      HomeTab.today => LiveClock(
                                        builder: (_) => _todayTitle(tokens),
                                      ),
                                      HomeTab.duas => _sectionPicker(
                                        tokens,
                                        sectionTitle,
                                        sectionCount,
                                      ),
                                      HomeTab.quran => _title(
                                        tokens,
                                        context.l10n.quran,
                                      ),
                                      HomeTab.guide => _title(
                                        tokens,
                                        context.l10n.umrahHajjTitle,
                                      ),
                                      HomeTab.prayer => _title(
                                        tokens,
                                        context.l10n.prayerQiblaTitle,
                                      ),
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Translation menu, where there is a
                                // translation to switch
                                if (_activeTab == HomeTab.duas ||
                                    _activeTab == HomeTab.guide) ...[
                                  PopupMenuButton<TranslationLang>(
                                    tooltip: context.l10n.translation,
                                    initialValue: c.translationLang,
                                    onSelected: c.setTranslationLang,
                                    padding: EdgeInsets.zero,
                                    position: PopupMenuPosition.under,
                                    itemBuilder: (context) => [
                                      for (final t in _translations(c))
                                        PopupMenuItem(
                                          value: t,
                                          child: Text(t.label(context.l10n)),
                                        ),
                                    ],
                                    child: _TopCircleBtn(
                                      tokens: tokens,
                                      child:
                                          c.translationLang ==
                                              TranslationLang.off
                                          ? Icon(
                                              Icons.translate_rounded,
                                              size: 18,
                                              color: tokens.onHeader,
                                            )
                                          : Text(
                                              c.translationLang.shortCode,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                                color: tokens.gold,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                ],

                                // 1-Tap Light / Basalt Night Toggle
                                Tooltip(
                                  message: context.l10n.nightMode,
                                  child: _TopCircleBtn(
                                    tokens: tokens,
                                    onTap: c.toggleSakinaNightMode,
                                    child: Icon(
                                      isDark
                                          ? Icons.wb_sunny_outlined
                                          : Icons.dark_mode_outlined,
                                      size: 18.5,
                                      color: tokens.onHeader,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 7),

                                // Settings & Tools
                                Tooltip(
                                  message: t.settingsTitle,
                                  child: _TopCircleBtn(
                                    tokens: tokens,
                                    onTap: _openSettings,
                                    child: Icon(
                                      Icons.tune_rounded,
                                      size: 18.5,
                                      color: tokens.onHeader,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_activeTab == HomeTab.today)
                            TodayHeader(
                              controller: c,
                              onOpenPrayer: _openPrayer,
                            )
                          else
                            _buildSanctuaryContextStrip(tokens),
                        ],
                      ),
                    ),
                  ),

                  // 2. Curved Cool Thassos Marble / Kaaba Basalt Main Sheet
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: tokens.canvas,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          // Optional Collapsible Search Bar
                          if (_activeTab == HomeTab.duas && _isSearchOpen)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
                              child: SizedBox(
                                height: 40,
                                child: TextField(
                                  controller: _searchCtrl,
                                  focusNode: _searchFocus,
                                  onChanged: c.setSearchQuery,
                                  style: const TextStyle(fontSize: 13.5),
                                  decoration: InputDecoration(
                                    hintText: t.searchHint(c.totalDuaCount),
                                    prefixIcon: Icon(
                                      Icons.search_rounded,
                                      size: 18,
                                      color: tokens.emerald,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        c.setSearchQuery('');
                                        setState(() => _isSearchOpen = false);
                                      },
                                    ),
                                    filled: true,
                                    fillColor: tokens.surface,
                                    contentPadding: EdgeInsets.zero,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(99),
                                      borderSide: BorderSide(
                                        color: tokens.border,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(99),
                                      borderSide: BorderSide(
                                        color: tokens.border,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          // Active Tab Single-Viewport Content
                          if (_activeTab == HomeTab.today) ...[
                            Expanded(
                              child: TodayTab(
                                controller: c,
                                onOpenAdhkar: () {
                                  c.openAdhkarForNow();
                                  setState(() => _activeTab = HomeTab.duas);
                                },
                                onOpenGuide: _openGuide,
                                onOpenPrayer: _openPrayer,
                              ),
                            ),
                          ] else if (_activeTab == HomeTab.duas) ...[
                            if (activeSec == DuaSection.adhkar &&
                                !c.isFavoritesMode &&
                                c.searchQuery.isEmpty)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  4,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _AdhkarChip(
                                        label:
                                            context.l10n.sectionMorningAdhkar,
                                        selected:
                                            c.effectiveAdhkarMode ==
                                            AdhkarTimeMode.morning,
                                        tokens: tokens,
                                        onTap: () => c.setAdhkarTimeMode(
                                          AdhkarTimeMode.morning,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _AdhkarChip(
                                        label: t.afterPrayerPill,
                                        selected:
                                            c.effectiveAdhkarMode ==
                                            AdhkarTimeMode.afterPrayer,
                                        tokens: tokens,
                                        onTap: () => c.setAdhkarTimeMode(
                                          AdhkarTimeMode.afterPrayer,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _AdhkarChip(
                                        label:
                                            context.l10n.sectionEveningAdhkar,
                                        selected:
                                            c.effectiveAdhkarMode ==
                                            AdhkarTimeMode.evening,
                                        tokens: tokens,
                                        onTap: () => c.setAdhkarTimeMode(
                                          AdhkarTimeMode.evening,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (card != null)
                              Expanded(
                                child: DuaReadingCard(
                                  controller: c,
                                  card: card,
                                  index: c.currentIndex.clamp(
                                    0,
                                    (list.length - 1).clamp(0, list.length),
                                  ),
                                  total: list.length,
                                ),
                              ),
                            PlaybackDock(controller: c),
                          ] else if (_activeTab == HomeTab.quran) ...[
                            Expanded(child: QuranTab(controller: c)),
                          ] else if (_activeTab == HomeTab.guide) ...[
                            Expanded(
                              child: UmrahGuideTab(
                                controller: c,
                                initialStepId: _guideStepId,
                                onOpenWasiyya: _openWasiyyaSheet,
                              ),
                            ),
                          ] else ...[
                            Expanded(
                              child: PrayerQiblaTab(
                                controller: c,
                                onOpenAdhkar: (mode) {
                                  c.setAdhkarTimeMode(mode);
                                  c.switchSection(DuaSection.adhkar);
                                  setState(() => _activeTab = HomeTab.duas);
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Bottom navigation (5 tabs with custom architectural vector icons)
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: tokens.surface,
              border: Border(top: BorderSide(color: tokens.border)),
            ),
            child: NavigationBar(
              height: 64,
              backgroundColor: tokens.surface,
              indicatorColor: tokens.emeraldSurface,
              selectedIndex: _activeTab.index,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              labelTextStyle: MediaQuery.sizeOf(context).width < 360
                  ? WidgetStateProperty.resolveWith(
                      (states) =>
                          Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: 11,
                            fontWeight: states.contains(WidgetState.selected)
                                ? FontWeight.w800
                                : FontWeight.w600,
                            letterSpacing: 0,
                            color: states.contains(WidgetState.selected)
                                ? tokens.emerald
                                : tokens.textSecondary,
                          ),
                    )
                  : null,
              onDestinationSelected: (idx) {
                HapticFeedback.selectionClick();
                if (HomeTab.values[idx] != HomeTab.duas) c.releaseAdhkarMode();
                setState(() {
                  _activeTab = HomeTab.values[idx];
                  _guideStepId = null;
                });
              },
              destinations: [
                _destination(
                  tokens,
                  RafikNavIconKind.today,
                  context.l10n.navToday,
                ),
                _destination(
                  tokens,
                  RafikNavIconKind.quran,
                  context.l10n.quran,
                ),
                _destination(tokens, RafikNavIconKind.duas, context.l10n.duas),
                _destination(
                  tokens,
                  RafikNavIconKind.holyMosque,
                  context.l10n.navPilgrimage,
                ),
                _destination(
                  tokens,
                  RafikNavIconKind.qibla,
                  context.l10n.navPrayer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The header's plain teal, or on Today the mosque under the next prayer's sky.
class _HeaderBackdrop extends StatelessWidget {
  final AppController controller;
  final bool scene;
  final Widget child;

  const _HeaderBackdrop({
    required this.controller,
    required this.scene,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final ground = Theme.of(context).extension<AppThemeTokens>()!.headerBg;
    if (!scene) return ColoredBox(color: ground, child: child);
    return LiveClock(
      builder: (context) => MosqueScene(
        prayer: controller.todayPrayerSchedule
            .nextPrayerStatus(controller.selectedCityNow)
            .nextPrayer,
        showSun: false,
        ground: ground,
        groundHeight: TodayHeader.groundHeight(context),
        child: child,
      ),
    );
  }
}

/// Off and the reader's own language first.
List<TranslationLang> _translations(AppController c) {
  final first = {TranslationLang.off, TranslationLang.matching(c.lang)};
  return [
    ...first,
    ...TranslationLang.values.where((t) => !first.contains(t)),
  ];
}

class _TopCircleBtn extends StatelessWidget {
  final AppThemeTokens tokens;

  /// Null leaves the tap to the widget around it.
  final VoidCallback? onTap;
  final Widget child;

  const _TopCircleBtn({
    required this.tokens,
    this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tokens.headerSurface,
      shape: CircleBorder(
        side: BorderSide(color: tokens.onHeader.withValues(alpha: 0.16)),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 38, height: 38, child: Center(child: child)),
      ),
    );
  }
}

class _AdhkarChip extends StatelessWidget {
  final String label;
  final bool selected;
  final AppThemeTokens tokens;
  final VoidCallback onTap;

  const _AdhkarChip({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? tokens.emerald : tokens.surface,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? tokens.emerald : tokens.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : tokens.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Clean 2-column Sakina Bottom Sheet for choosing any of the 8 Dua categories,
/// Favorites, Search, or Personal Wasiyya list — keeping the main screen calm!
class _SakinaCategorySheet extends StatelessWidget {
  final AppController controller;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenWasiyya;

  const _SakinaCategorySheet({
    required this.controller,
    required this.onOpenSearch,
    required this.onOpenWasiyya,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final t = controller.strings;

    return Container(
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.borderStrong,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              context.l10n.chooseDuaSection(controller.totalDuaCount),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: DuaSection.values.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 54,
              ),
              itemBuilder: (context, idx) {
                final sec = DuaSection.values[idx];
                final selected =
                    !controller.isFavoritesMode &&
                    controller.currentSection == sec;
                final label = t.sectionLabel(
                  sec,
                  adhkarMode: controller.effectiveAdhkarMode,
                );
                final count = controller.sectionCount(sec);
                return Material(
                  color: selected ? tokens.emeraldSurface : tokens.canvas,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: selected ? tokens.emerald : tokens.border,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      controller.switchSection(sec);
                      Navigator.of(context).pop();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? tokens.emerald
                                    : tokens.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '$count',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: selected
                                  ? tokens.emerald
                                  : tokens.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            // Quick Tools Row: Search · Favorites · Wasiyya List
            // Icon above the label, so a label never breaks mid-word.
            Row(
              children: [
                _SheetToolButton(
                  icon: Icons.search_rounded,
                  label: context.l10n.search,
                  color: tokens.textPrimary,
                  onTap: onOpenSearch,
                ),
                const SizedBox(width: 8),
                _SheetToolButton(
                  icon: Icons.star_rounded,
                  label: context.l10n.saved(controller.favoritesCount),
                  color: tokens.gold,
                  onTap: () {
                    controller.toggleFavoritesMode();
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(width: 8),
                _SheetToolButton(
                  icon: Icons.volunteer_activism_rounded,
                  label: context.l10n.wasiyya,
                  color: tokens.emerald,
                  onTap: onOpenWasiyya,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SheetToolButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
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
