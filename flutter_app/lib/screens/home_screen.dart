import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/dua_card.dart';
import '../models/quran.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../widgets/dua_reading_card.dart';
import '../widgets/playback_dock.dart';
import '../widgets/rafik_nav_icons.dart';
import '../widgets/settings_sheet.dart';
import 'haram_mode_tab.dart';
import 'prayer_qibla_tab.dart';
import 'quran_tab.dart';
import 'umrah_guide_tab.dart';
import 'wasiyya_tab.dart';

/// Calm, clutter-free 5-tab mobile experience.
/// Tabs: Duas · Quran · Umrah & Hajj guide · Counter · Prayer & Qibla
class HomeScreen extends StatefulWidget {
  final AppController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Tabs: 0 Duas, then these (Qibla is the last, 4).
  static const _quranTab = 1;
  static const _guideTab = 2;
  static const _counterTab = 3;
  int _activeTab = 0;
  String? _guideStepId; // set when the counter opens the guide at a step
  bool _isSearchOpen = false;
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.onNavigateToDuasTab = () {
      if (mounted && _activeTab != 0) {
        setState(() => _activeTab = 0);
      }
    };
    widget.controller.onNavigateToTab = (tab) {
      if (!mounted) return;
      final idx = switch (tab) {
        'duas' => 0,
        'quran' => _quranTab,
        'guide' => _guideTab,
        'counter' => _counterTab,
        'qibla' => 4,
        _ => null,
      };
      if (idx != null && _activeTab != idx) {
        setState(() => _activeTab = idx);
      }
    };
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
            _activeTab = 0;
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

  /// Compact live prayer + Khatma context strip inside the Sanctuary Header.
  Widget _buildSanctuaryContextStrip(
    BuildContext context,
    AppController c,
    AppThemeTokens tokens,
  ) {
    final schedule = c.todayPrayerSchedule;
    final nextInfo = schedule.nextPrayerStatus(c.selectedCityNow);
    final nextLabel = nextInfo.nextPrayer.label(context.l10n);
    final nextTime = PrayerCalculator.formatTime12h(
      nextInfo.nextTime,
      context.appLang,
    );
    final remaining = PrayerCalculator.formatCountdown(nextInfo.remaining);
    final khatma = c.quranProgress.khatma;
    final khatmaFraction = khatma != null
        ? (c.quranProgress.readCount / Quran.ayahTotal).clamp(0.0, 1.0)
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _activeTab = 4);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    size: 14,
                    color: tokens.gold,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '$nextLabel · $nextTime (${context.l10n.inLabel} $remaining)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tokens.onHeaderMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 112),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.gold,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        c.muadhin.label(context.l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: tokens.onGold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (khatmaFraction != null) ...[
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: khatmaFraction,
                minHeight: 3.5,
                backgroundColor: tokens.onHeader.withValues(alpha: 0.16),
                valueColor: AlwaysStoppedAnimation<Color>(tokens.gold),
              ),
            ),
          ],
        ],
      ),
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
    final sectionCount =
        c.isFavoritesMode ? c.favoritesCount : c.sectionCount(activeSec);
    final isDark = tokens.brightness == Brightness.dark;
    final langCode = c.translationLang == TranslationLang.off
        ? (context.l10n.off)
        : c.translationLang.shortCode;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () {
          if (_activeTab != 0) return;
          c.nextCard(autoPlay: true);
        },
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (_activeTab != 0) return;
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
                  Container(
                    color: tokens.headerBg,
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
                                    child: _activeTab != 0
                                        ? Padding(
                                            padding:
                                                const EdgeInsetsDirectional.only(
                                              start: 2,
                                            ),
                                            child: Text(
                                              [
                                                context.l10n.duas,
                                                context.l10n.quran,
                                                context.l10n.umrah,
                                                context.l10n.counter,
                                                context.l10n.qibla,
                                              ][_activeTab],
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 18.5,
                                                fontWeight: FontWeight.w800,
                                                letterSpacing: -0.2,
                                                color: tokens.onHeader,
                                              ),
                                            ),
                                          )
                                        : _sectionPicker(
                                            tokens,
                                            sectionTitle,
                                            sectionCount,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // 1-Tap Translation Language Cycle Pill
                                Tooltip(
                                  message: context.l10n.translation,
                                  child: _TopCircleBtn(
                                    tokens: tokens,
                                    onTap: c.cycleTranslationLang,
                                    child: Text(
                                      langCode,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: c.translationLang ==
                                                TranslationLang.off
                                            ? tokens.onHeader
                                            : tokens.gold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 7),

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
                          _buildSanctuaryContextStrip(context, c, tokens),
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
                          if (_activeTab == 0 && _isSearchOpen)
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
                                    hintText: t.searchHint,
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
                          if (_activeTab == 0) ...[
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
                                        selected: c.effectiveAdhkarMode ==
                                            AdhkarTimeMode.morning,
                                        tokens: tokens,
                                        onTap: () => c.setAdhkarTimeMode(
                                          AdhkarTimeMode.morning,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _AdhkarChip(
                                        label: t.afterPrayerPill,
                                        selected: c.effectiveAdhkarMode ==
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
                                        selected: c.effectiveAdhkarMode ==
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
                          ] else if (_activeTab == _quranTab) ...[
                            Expanded(child: QuranTab(controller: c)),
                          ] else if (_activeTab == _guideTab) ...[
                            Expanded(
                              child: UmrahGuideTab(
                                controller: c,
                                initialStepId: _guideStepId,
                                onOpenHaramCounter: (
                                  mode, {
                                  String? jamaratPillar,
                                }) {
                                  c.setLapMode(mode);
                                  if (jamaratPillar != null) {
                                    c.setJamaratPillar(jamaratPillar);
                                  }
                                  setState(() => _activeTab = _counterTab);
                                },
                                onOpenWasiyya: _openWasiyyaSheet,
                              ),
                            ),
                          ] else if (_activeTab == _counterTab) ...[
                            Expanded(
                              child: HaramModeTab(
                                controller: c,
                                onOpenGuideStep: (stepId) {
                                  c.setGuideMode('umrah');
                                  setState(() {
                                    _guideStepId = stepId;
                                    _activeTab = _guideTab;
                                  });
                                },
                              ),
                            ),
                          ] else ...[
                            Expanded(
                              child: PrayerQiblaTab(
                                controller: c,
                                onOpenAdhkar: (mode) {
                                  c.setAdhkarTimeMode(mode);
                                  c.switchSection(DuaSection.adhkar);
                                  setState(() => _activeTab = 0);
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
              selectedIndex: _activeTab,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              labelTextStyle: MediaQuery.sizeOf(context).width < 360
                  ? WidgetStateProperty.resolveWith(
                      (states) => Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(
                            fontSize: 10.5,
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
                setState(() {
                  _activeTab = idx;
                  _guideStepId = null;
                });
              },
              destinations: [
                NavigationDestination(
                  icon: RafikNavIcon(
                    kind: RafikNavIconKind.duas,
                    selected: false,
                    color: tokens.textSecondary,
                    accentColor: tokens.gold,
                  ),
                  selectedIcon: RafikNavIcon(
                    kind: RafikNavIconKind.duas,
                    selected: true,
                    color: tokens.emerald,
                    accentColor: tokens.gold,
                  ),
                  label: context.l10n.duas,
                ),
                NavigationDestination(
                  icon: RafikNavIcon(
                    kind: RafikNavIconKind.quran,
                    selected: false,
                    color: tokens.textSecondary,
                    accentColor: tokens.gold,
                  ),
                  selectedIcon: RafikNavIcon(
                    kind: RafikNavIconKind.quran,
                    selected: true,
                    color: tokens.emerald,
                    accentColor: tokens.gold,
                  ),
                  label: context.l10n.quran,
                ),
                NavigationDestination(
                  icon: RafikNavIcon(
                    kind: RafikNavIconKind.holyMosque,
                    selected: false,
                    color: tokens.textSecondary,
                    accentColor: tokens.gold,
                  ),
                  selectedIcon: RafikNavIcon(
                    kind: RafikNavIconKind.holyMosque,
                    selected: true,
                    color: tokens.emerald,
                    accentColor: tokens.gold,
                  ),
                  label: context.l10n.umrah,
                ),
                NavigationDestination(
                  icon: RafikNavIcon(
                    kind: RafikNavIconKind.counter,
                    selected: false,
                    color: tokens.textSecondary,
                    accentColor: tokens.gold,
                  ),
                  selectedIcon: RafikNavIcon(
                    kind: RafikNavIconKind.counter,
                    selected: true,
                    color: tokens.emerald,
                    accentColor: tokens.gold,
                  ),
                  label: context.l10n.counter,
                ),
                NavigationDestination(
                  icon: RafikNavIcon(
                    kind: RafikNavIconKind.qibla,
                    selected: false,
                    color: tokens.textSecondary,
                    accentColor: tokens.gold,
                  ),
                  selectedIcon: RafikNavIcon(
                    kind: RafikNavIconKind.qibla,
                    selected: true,
                    color: tokens.emerald,
                    accentColor: tokens.gold,
                  ),
                  label: context.l10n.qibla,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopCircleBtn extends StatelessWidget {
  final AppThemeTokens tokens;
  final VoidCallback onTap;
  final Widget child;

  const _TopCircleBtn({
    required this.tokens,
    required this.onTap,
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
              context.l10n.chooseDuaSection201,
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
                final selected = !controller.isFavoritesMode &&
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
