import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/dua_card.dart';
import '../models/quran.dart';
import '../models/umrah_step.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/hifz_card.dart';
import '../widgets/live_clock.dart';
import '../widgets/ornament.dart';
import '../widgets/pilgrim_sheet.dart';
import '../widgets/pilgrim_tools_bar.dart';
import '../widgets/prayer_marks.dart';
import '../widgets/prayer_photo.dart';
import '../widgets/prayer_strip.dart';
import '../widgets/umrah_step_illustration.dart';
import '../widgets/unbroken_label.dart';
import '../widgets/worship_card.dart';
import 'doors_sheet.dart';
import 'greeting_card_screen.dart';
import 'hadith_screens.dart';
import 'hijri_calendar_screen.dart';
import 'places_sheet.dart';
import 'quran_reader.dart';
import 'ramadan_screen.dart';
import 'tasbih_screen.dart';

/// "in 1 h 22 min", or "in 8 min" within the hour.
String remainingLabel(AppLocalizations l10n, Duration remaining) {
  // Rounded up, so it never says 0 minutes before the time has come.
  final minutes = (remaining.inSeconds / 60).ceil();
  return minutes >= 60
      ? l10n.inHoursMinutes(minutes ~/ 60, minutes % 60)
      : l10n.inMinutes(minutes);
}

/// The photograph of the next prayer's hour, with its name and the day's five
/// times.
class TodayHeader extends StatelessWidget {
  final AppController controller;
  final VoidCallback onOpenPrayer;

  /// The city, the date and the buttons.
  final Widget topRow;

  const TodayHeader({
    super.key,
    required this.controller,
    required this.onOpenPrayer,
    required this.topRow,
  });

  /// About half the phone, so that the page below it is seen to go on.
  static double heightFor(BuildContext context) =>
      (MediaQuery.sizeOf(context).height * 0.47).clamp(290, 430);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const shadow = [Shadow(color: Color(0x99000000), blurRadius: 14)];
    return LiveClock(
      builder: (context) {
        final schedule = controller.todayPrayerSchedule;
        final now = controller.selectedCityNow;
        final next = schedule.nextPrayerStatus(now);
        return PrayerPhoto(
          prayer: next.nextPrayer,
          tall: true,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onOpenPrayer,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: heightFor(context)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SafeArea(
                      bottom: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          topRow,
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    next.nextPrayer.label(l10n),
                                    style: AppThemes.heading(
                                      Colors.white,
                                      52,
                                      height: 1.2,
                                    ).copyWith(shadows: shadow),
                                  ),
                                ),
                                Wrap(
                                  spacing: 12,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      PrayerCalculator.formatTime12h(
                                        next.nextTime,
                                        context.appLang,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 20,
                                        height: 1.35,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                        color: Colors.white,
                                        shadows: shadow,
                                      ),
                                    ),
                                    Text(
                                      remainingLabel(l10n, next.remaining),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        height: 1.35,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                        shadows: shadow,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: PrayerStrip(schedule: schedule, now: now),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The daily home: the adhkar for this time of day, the Quran where the reader
/// stopped, the pilgrim's next step and the tasbih.
class TodayTab extends StatefulWidget {
  final AppController controller;
  final VoidCallback onOpenAdhkar;
  final void Function({required bool hajj, String? stepId}) onOpenGuide;
  final VoidCallback onOpenPrayer;

  /// The city, the date and the buttons, for the header.
  final Widget topRow;

  const TodayTab({
    super.key,
    required this.controller,
    required this.topRow,
    required this.onOpenAdhkar,
    required this.onOpenGuide,
    required this.onOpenPrayer,
  });

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  late final Future<Quran> _quran = Quran.load();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  AppController get _c => widget.controller;

  // The whole tab follows the clock: the khatma day and the tasbih count also
  // start again at midnight.
  @override
  Widget build(BuildContext context) => LiveClock(builder: _content);

  Widget _content(BuildContext context) {
    final umrahDone = _c.completedUmrahSteps.length;
    final hajjDone = _c.hajjStepsDone;
    final umrahActive = umrahDone > 0 && umrahDone < kUmrahGuideSteps.length;
    final hajjActive = hajjDone > 0 && hajjDone < _c.hajjSteps.length;
    // With both under way, show the one last opened in the guide.
    final hajj = hajjActive && (!umrahActive || _c.guideMode == 'hajj');
    final onJourney = umrahActive || hajjActive;

    final guide = _GuideCard(
      controller: _c,
      active: onJourney,
      hajj: hajj,
      onOpen: widget.onOpenGuide,
    );
    const gap = SizedBox(height: 12);

    final page = [
      // Lost or in trouble, nobody should have to scroll or search.
      const PilgrimPlates(),
      gap,
      if (!_c.hasPrayerLocation) ...[_locationCard(context), gap],
      // A pilgrim mid-rite needs the next step before anything else.
      if (onJourney) ...[guide, gap],
      if (RamadanTodayCard.isDue(_c)) ...[
        RamadanTodayCard(controller: _c),
        gap,
      ],
      _adhkarCard(context),
      gap,
      _quranCard(),
      gap,
      TodayPrayersCard(
        controller: _c,
        below: WorshipCard(controller: _c),
      ),
      gap,
      _tools(context),
      gap,
      HijriTodayCard(
        controller: _c,
        skipRamadan: RamadanTodayCard.isDue(_c),
      ),
      if (!onJourney) ...[gap, guide],
    ];

    final statusBar = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        ListView(
          controller: _scroll,
          padding: EdgeInsets.zero,
          children: [
            TodayHeader(
              controller: _c,
              onOpenPrayer: widget.onOpenPrayer,
              topRow: widget.topRow,
            ),
            const GoldBand(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: page,
              ),
            ),
          ],
        ),
        // Once the photograph has gone, the clock and the battery keep a dark
        // ground of their own.
        if (statusBar > 0)
          ListenableBuilder(
            listenable: _scroll,
            builder: (context, _) =>
                _scroll.hasClients &&
                    _scroll.offset >
                        TodayHeader.heightFor(context) - statusBar
                ? Container(
                    height: statusBar,
                    color: Theme.of(
                      context,
                    ).extension<AppThemeTokens>()!.headerBg,
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }

  /// Until a place is known the header shows Makkah's times; say so.
  Widget _locationCard(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return _TodayCard(
      onTap: widget.onOpenPrayer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(
                RafikIcons.locationOn,
                size: 24,
                color: tokens.goldStrong,
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.setLocation, style: _title(tokens, 17)),
                  Text(l10n.setLocationHint, style: _caption(tokens)),
                ],
              ),
            ),
            _Chevron(color: tokens.textSecondary),
          ],
        ),
      ),
    );
  }

  /// The one dark card on the page, by day as well: gold on black cloth.
  Widget _adhkarCard(BuildContext context) {
    final l10n = context.l10n;
    final mode = _c.autoAdhkarMode;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: Gilt.cloth,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x4DCFA45A)),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: 10,
            top: 0,
            bottom: 0,
            child: Icon(
              RafikIcons.counter,
              size: 96,
              color: Gilt.onClothGold.withValues(alpha: 0.2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.forRightNow,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: Gilt.onClothGold,
                  ),
                ),
                Text(
                  _c.strings.sectionLabel(
                    DuaSection.adhkar,
                    adhkarMode: mode,
                  ),
                  style: AppThemes.heading(Gilt.onCloth, 25),
                ),
                const SizedBox(height: 12),
                GiltButton(
                  icon: RafikIcons.playArrow,
                  label:
                      '${l10n.startAdhkar} · ${l10n.adhkarCount(_c.adhkarCount(mode))}',
                  onPressed: widget.onOpenAdhkar,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Where to go on reading and, once there is a plan, what to memorize.
  Widget _quranCard() {
    return FutureBuilder<Quran>(
      future: _quran,
      builder: (context, snapshot) => ListenableBuilder(
        listenable: Listenable.merge([_c.quranProgress, _c.hifz]),
        builder: (context, _) {
          final quran = snapshot.data;
          return _TodayCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _quranContent(context, quran),
                if (quran != null && HifzCard.isDue(_c)) ...[
                  Divider(
                    height: 1,
                    color: Theme.of(
                      context,
                    ).extension<AppThemeTokens>()!.border,
                  ),
                  HifzCard(controller: _c, quran: quran, onToday: true),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _quranContent(BuildContext context, Quran? quran) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = context.appLang;
    final progress = _c.quranProgress;
    final khatma = progress.khatma;
    final next = quran == null ? null : progress.nextToRead(quran);

    String? target;
    int? day;
    if (quran != null && khatma != null) {
      day = khatma.dayNumber(DateTime.now()).clamp(1, khatma.days);
      final count = khatma.targetCount(quran, day);
      target = progress.readCount >= count
          ? l10n.khatmaTodayDone
          : l10n.khatmaToday(
              quran.place(quran.ref(math.max(0, count - 1)), lang),
            );
    }

    return InkWell(
      onTap: quran == null || next == null
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => QuranReader(
                  controller: _c,
                  quran: quran,
                  sura: next.sura,
                  startAya: next.aya,
                ),
              ),
            ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                StarPlate(
                  child: Icon(RafikIcons.menuBook, size: 26, color: tokens.goldStrong),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        progress.bookmark == null
                            ? l10n.startReading
                            : l10n.continueReading,
                        style: _caption(tokens),
                      ),
                      Text(
                        quran == null || next == null
                            ? l10n.quran
                            : quran.place(next, lang),
                        style: _title(tokens, 17),
                      ),
                    ],
                  ),
                ),
                _Chevron(color: tokens.textSecondary),
              ],
            ),
            if (quran != null && khatma != null && day != null) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: quran.juzProgress(progress.readCount) / 30,
                  minHeight: 6,
                  backgroundColor: tokens.surfaceElevated,
                  color: tokens.gold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${l10n.khatmaDayOf(day, khatma.days)} · $target',
                style: _caption(tokens),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// What is opened now and then, together in one card: each with its icon and
  /// name, and a second line only where it says something of today.
  Widget _tools(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final schedule = _c.todayPrayerSchedule;
    void push(Widget screen) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));

    return _TodayCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListenableBuilder(
                  listenable: _c.tasbih,
                  builder: (context, _) => _Tool(
                    icon: RafikIcons.counter,
                    title: l10n.tasbihTitle,
                    detail: _c.tasbih.todayTotal == 0
                        ? null
                        : l10n.tasbihToday(_c.tasbih.todayTotal),
                    onTap: () => push(TasbihScreen(counter: _c.tasbih)),
                  ),
                ),
                _Tool(
                  icon: RafikIcons.explore,
                  title: l10n.qibla,
                  // Same limit as the compass: a bearing means little beside
                  // the Kaaba.
                  detail: !_c.hasPrayerLocation
                      ? null
                      : schedule.distanceToKaabaKm < 15
                      ? l10n.nearTheKaaba
                      : l10n.qiblaBearingShort(
                          schedule.qiblaBearing.round(),
                          PrayerCalculator.cardinalLabel(
                            schedule.qiblaBearing,
                            lang,
                          ),
                        ),
                  onTap: widget.onOpenPrayer,
                ),
                _Tool(
                  icon: RafikIcons.hadith,
                  title: l10n.hadithTitle,
                  onTap: () => push(HadithLibraryScreen(controller: _c)),
                ),
              ].map((tool) => Expanded(child: tool)).toList(),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Tool(
                  icon: RafikIcons.door,
                  title: l10n.findDoor,
                  onTap: () => showPilgrimSheet(context, const DoorsSheet()),
                ),
                _Tool(
                  icon: RafikIcons.place,
                  title: l10n.placesToVisit,
                  onTap: () => showPilgrimSheet(context, const PlacesSheet()),
                ),
                _Tool(
                  icon: RafikIcons.greetingCard,
                  title: l10n.greetingCards,
                  onTap: () => push(GreetingCardScreen.forToday(_c)),
                ),
              ].map((tool) => Expanded(child: tool)).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

TextStyle _title(AppThemeTokens tokens, double size) =>
    AppThemes.heading(tokens.textPrimary, size + 1.5, height: 1.35);

TextStyle _caption(AppThemeTokens tokens) => TextStyle(
  fontSize: 13,
  height: 1.4,
  fontWeight: FontWeight.w600,
  color: tokens.textSecondary,
);

class _TodayCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _TodayCard({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Material(
      color: tokens.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tokens.border),
      ),
      child: InkWell(onTap: onTap, child: child),
    );
  }
}

class _Chevron extends StatelessWidget {
  final Color color;

  const _Chevron({required this.color});

  @override
  Widget build(BuildContext context) => Icon(
    RafikIcons.chevronRight,
    color: color,
  );
}

class _Tool extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? detail;
  final VoidCallback onTap;

  const _Tool({
    required this.icon,
    required this.title,
    this.detail,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Column(
            children: [
              StarPlate(
                size: 54,
                child: Icon(icon, size: 26, color: tokens.goldStrong),
              ),
              const SizedBox(height: 6),
              UnbrokenLabel(
                title,
                maxLines: 2,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
              if (detail case final detail?)
                Text(
                  detail,
                  textAlign: TextAlign.center,
                  style: _caption(tokens).copyWith(fontSize: 12.5),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The next step for a pilgrim mid-rite, or the way into the guide.
class _GuideCard extends StatelessWidget {
  final AppController controller;
  final bool active;
  final bool hajj;
  final void Function({required bool hajj, String? stepId}) onOpen;

  const _GuideCard({
    required this.controller,
    required this.active,
    required this.hajj,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final lang = guideLang(context.appLang, controller.translationLang);

    String? stepId;
    var caption = l10n.guidePromoBody;
    var title = l10n.guidePromoTitle;
    var done = 0;
    var total = 0;
    if (active && hajj) {
      final step = controller.hajjSteps.firstWhere(
        (s) => !controller.completedHajjSteps.contains(s.id),
      );
      stepId = step.id;
      title = step.title(lang);
      done = controller.hajjStepsDone;
      total = controller.hajjSteps.length;
    } else if (active) {
      final step = kUmrahGuideSteps.firstWhere(
        (s) => !controller.completedUmrahSteps.contains(s.id),
      );
      stepId = step.id;
      title = step.title(lang);
      done = controller.completedUmrahSteps.length;
      total = kUmrahGuideSteps.length;
    }
    if (active) {
      caption =
          '${hajj ? l10n.hajjLabel : l10n.umrah} · '
          '${l10n.yourNextStep} · ${l10n.stepsDone(done, total)}';
    }

    return _TodayCard(
      onTap: () => onOpen(
        hajj: active ? hajj : controller.guideMode == 'hajj',
        stepId: stepId,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The Hajj steps have no photographs of their own.
          if (!hajj)
            UmrahStepIllustration(stepId: stepId ?? 'tawaf', height: 112),
          if (active)
            LinearProgressIndicator(
              value: done / total,
              minHeight: 4,
              backgroundColor: tokens.surfaceElevated,
              color: tokens.gold,
            ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: _title(tokens, 16)),
                      const SizedBox(height: 2),
                      Text(caption, style: _caption(tokens)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _Chevron(color: tokens.textSecondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
