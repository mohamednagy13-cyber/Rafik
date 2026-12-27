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
import 'duas_home.dart';
import 'hijri_calendar_screen.dart';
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

  /// The Duas tab shows either its home or the cards opened from there.
  bool _readingDuas = false;

  @override
  void initState() {
    super.initState();
    widget.controller.onNavigateToDuasTab = () {
      _readingDuas = true;
      _openFromOutside(HomeTab.duas);
    };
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
        _readingDuas = true;
        _openFromOutside(HomeTab.duas);
      case 'adhkar_evening':
        c.openAdhkarForNow(AdhkarTimeMode.evening);
        _readingDuas = true;
        _openFromOutside(HomeTab.duas);
      case 'today':
        _openFromOutside(HomeTab.today);
      case 'duas':
        _closeReader();
        _openFromOutside(HomeTab.duas);
      case 'fasting':
        c.switchSection(DuaSection.fasting);
        _readingDuas = true;
        _openFromOutside(HomeTab.duas);
      case 'quran':
        _openFromOutside(HomeTab.quran);
      case 'guide':
        _openFromOutside(HomeTab.guide);
      case 'qibla':
        _openFromOutside(HomeTab.prayer);
      case 'azan':
        _openFromOutside(HomeTab.prayer);
        _playAzan();
      case 'hijri':
        _openFromOutside(HomeTab.today);
        Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => HijriCalendarScreen(controller: c),
        ));
    }
  }

  /// The full azan, after a tap on its alert on iPhone, with a way to stop it.
  Future<void> _playAzan() async {
    final c = widget.controller;
    final messenger = ScaffoldMessenger.of(context);
    if (c.previewingMuadhin != null) return;
    final bar = messenger.showSnackBar(
      SnackBar(
        content: Text(c.muadhin.label(context.l10n)),
        duration: const Duration(minutes: 5),
        action: SnackBarAction(
          label: context.l10n.stopAzan,
          onPressed: () => c.stopAllPlayback(silentStatus: true),
        ),
      ),
    );
    await c.toggleAzanPreview(c.muadhin);
    bar.close();
  }

  /// Shows [tab] itself, closing a screen or sheet that would cover it.
  void _openFromOutside(HomeTab tab) {
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _activeTab = tab);
  }

  void _openReader() => setState(() {
    _readingDuas = true;
    _activeTab = HomeTab.duas;
  });

  /// Back to the Duas home. The reading stops, since its controls go away.
  void _closeReader() {
    if (!_readingDuas) return;
    final c = widget.controller;
    c.stopAllPlayback(silentStatus: true);
    if (c.isFavoritesMode) c.toggleFavoritesMode();
    setState(() => _readingDuas = false);
  }

  @override
  void dispose() {
    widget.controller.onNavigateToDuasTab = null;
    widget.controller.onNavigateToTab = null;
    super.dispose();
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

  /// The open section's name and a way back to the Duas home.
  Widget _readerTitle(AppThemeTokens tokens, String title) {
    return Row(
      children: [
        Tooltip(
          message: context.l10n.duaAllSections,
          child: _TopCircleBtn(
            tokens: tokens,
            onTap: _closeReader,
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: tokens.onHeader,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(child: _title(tokens, title)),
      ],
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
    final searching = c.searchQuery.trim().isNotEmpty;
    final sectionTitle = searching
        ? context.l10n.searchResults
        : c.isFavoritesMode
        ? (context.l10n.favorites)
        : t.sectionLabel(activeSec, adhkarMode: c.effectiveAdhkarMode);
    final isDark = tokens.brightness == Brightness.dark;

    final reading = _activeTab == HomeTab.duas && _readingDuas;

    return PopScope(
      canPop: !reading,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _closeReader();
      },
      child: CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () {
          if (!reading) return;
          c.nextCard(autoPlay: true);
        },
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (!reading) return;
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
                                      HomeTab.duas =>
                                        _readingDuas
                                            ? _readerTitle(tokens, sectionTitle)
                                            : _title(
                                                tokens,
                                                context.l10n.duas,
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
                          // Active Tab Single-Viewport Content
                          if (_activeTab == HomeTab.today) ...[
                            Expanded(
                              child: TodayTab(
                                controller: c,
                                onOpenAdhkar: () {
                                  c.openAdhkarForNow();
                                  _openReader();
                                },
                                onOpenGuide: _openGuide,
                                onOpenPrayer: _openPrayer,
                              ),
                            ),
                          ] else if (_activeTab == HomeTab.duas &&
                              !_readingDuas) ...[
                            Expanded(
                              child: DuasHome(
                                controller: c,
                                onOpenReader: _openReader,
                                onOpenWasiyya: _openWasiyyaSheet,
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
                                  _openReader();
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
                final tab = HomeTab.values[idx];
                // Touching Duas again leads back to its home.
                if (tab == HomeTab.duas && _activeTab == tab) _closeReader();
                if (tab != HomeTab.duas) c.releaseAdhkarMode();
                setState(() {
                  _activeTab = tab;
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
