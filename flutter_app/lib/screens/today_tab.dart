import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/dua_card.dart';
import '../models/quran.dart';
import '../models/umrah_step.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../widgets/live_clock.dart';
import '../widgets/lost_card_button.dart';
import '../widgets/pilgrim_sheet.dart';
import '../widgets/pilgrim_tools_bar.dart';
import '../widgets/prayer_day_arc.dart';
import '../widgets/prayer_marks.dart';
import '../widgets/rafik_nav_icons.dart';
import '../widgets/umrah_step_illustration.dart';
import 'doors_sheet.dart';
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

/// The next prayer and the day's arc, inside the sanctuary header.
class TodayHeader extends StatelessWidget {
  final AppController controller;
  final VoidCallback onOpenPrayer;

  const TodayHeader({
    super.key,
    required this.controller,
    required this.onOpenPrayer,
  });

  /// The prayer names and times at the bottom, which stand on plain ground.
  static double groundHeight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(35) + 18;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return LiveClock(
      builder: (context) {
        final schedule = controller.todayPrayerSchedule;
        final now = controller.selectedCityNow;
        final next = schedule.nextPrayerStatus(now);
        return InkWell(
          onTap: onOpenPrayer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        next.nextPrayer.label(l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 36,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: tokens.onHeader,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          PrayerCalculator.formatTime12h(
                            next.nextTime,
                            context.appLang,
                          ),
                          style: TextStyle(
                            fontSize: 20,
                            height: 1.3,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: tokens.onHeader,
                          ),
                        ),
                        Text(
                          remainingLabel(l10n, next.remaining),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.onHeader,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                PrayerDayArc(schedule: schedule, now: now),
              ],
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

  const TodayTab({
    super.key,
    required this.controller,
    required this.onOpenAdhkar,
    required this.onOpenGuide,
    required this.onOpenPrayer,
  });

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  late final Future<Quran> _quran = Quran.load();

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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [
        // Lost or in trouble, nobody should have to scroll or search.
        const LostCardButton(),
        const SizedBox(height: 8),
        const PilgrimToolsBar(),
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
        TodayPrayersCard(controller: _c),
        gap,
        _quranCard(),
        gap,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _tasbihTile()),
              const SizedBox(width: 12),
              Expanded(child: _qiblaTile()),
            ],
          ),
        ),
        gap,
        HijriTodayCard(
          controller: _c,
          skipRamadan: RamadanTodayCard.isDue(_c),
        ),
        gap,
        _holyMosqueTiles(context),
        if (!onJourney) ...[gap, guide],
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
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _IconPlate(
              child: Icon(
                Icons.location_on_outlined,
                size: 24,
                color: tokens.emerald,
              ),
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

  Widget _adhkarCard(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final mode = _c.autoAdhkarMode;
    return _TodayCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _IconPlate(
                  child: Icon(
                    switch (mode) {
                      AdhkarTimeMode.morning => Icons.wb_twilight_rounded,
                      AdhkarTimeMode.afterPrayer => Icons.mosque_outlined,
                      AdhkarTimeMode.evening => Icons.nights_stay_outlined,
                    },
                    size: 24,
                    color: tokens.emerald,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.forRightNow, style: _caption(tokens)),
                      Text(
                        _c.strings.sectionLabel(
                          DuaSection.adhkar,
                          adhkarMode: mode,
                        ),
                        style: _title(tokens, 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: widget.onOpenAdhkar,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'NotoSansArabic',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: Text(
                '${l10n.startAdhkar} · ${l10n.adhkarCount(_c.adhkarCount(mode))}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quranCard() {
    return FutureBuilder<Quran>(
      future: _quran,
      builder: (context, snapshot) => ListenableBuilder(
        listenable: _c.quranProgress,
        builder: (context, _) => _quranContent(context, snapshot.data),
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

    return _TodayCard(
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
                _IconPlate(
                  child: RafikNavIcon(
                    kind: RafikNavIconKind.quran,
                    selected: true,
                    color: tokens.emerald,
                    accentColor: tokens.gold,
                    size: 26,
                  ),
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

  /// For the pilgrim standing in Makkah or Madinah.
  Widget _holyMosqueTiles(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Tile(
              icon: Icon(
                Icons.door_front_door_outlined,
                size: 24,
                color: tokens.emerald,
              ),
              title: l10n.findDoor,
              detail: l10n.todayDoorDetail,
              onTap: () => showPilgrimSheet(context, const DoorsSheet()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Tile(
              icon: Icon(Icons.place_outlined, size: 24, color: tokens.emerald),
              title: l10n.placesToVisit,
              detail: l10n.todayPlacesDetail,
              onTap: () => showPilgrimSheet(context, const PlacesSheet()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tasbihTile() {
    return ListenableBuilder(
      listenable: _c.tasbih,
      builder: (context, _) {
        final tokens = Theme.of(context).extension<AppThemeTokens>()!;
        return _Tile(
          icon: RafikNavIcon(
            kind: RafikNavIconKind.counter,
            selected: true,
            color: tokens.emerald,
            accentColor: tokens.gold,
            size: 26,
          ),
          title: context.l10n.tasbihTitle,
          detail: context.l10n.tasbihToday(_c.tasbih.todayTotal),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TasbihScreen(counter: _c.tasbih),
            ),
          ),
        );
      },
    );
  }

  Widget _qiblaTile() {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final schedule = _c.todayPrayerSchedule;
    return _Tile(
      icon: RafikNavIcon(
        kind: RafikNavIconKind.qibla,
        selected: true,
        color: tokens.emerald,
        accentColor: tokens.gold,
        size: 26,
      ),
      title: l10n.qibla,
      // Same limit as the compass: a bearing means little beside the Kaaba.
      detail: !_c.hasPrayerLocation
          ? l10n.setLocation
          : schedule.distanceToKaabaKm < 15
          ? l10n.nearTheKaaba
          : l10n.qiblaBearingShort(
              schedule.qiblaBearing.round(),
              PrayerCalculator.cardinalLabel(
                schedule.qiblaBearing,
                context.appLang,
              ),
            ),
      onTap: widget.onOpenPrayer,
    );
  }
}

TextStyle _title(AppThemeTokens tokens, double size) => TextStyle(
  fontSize: size,
  height: 1.35,
  fontWeight: FontWeight.w800,
  color: tokens.textPrimary,
);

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

class _IconPlate extends StatelessWidget {
  final Widget child;

  const _IconPlate({required this.child});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tokens.emeraldSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

class _Chevron extends StatelessWidget {
  final Color color;

  const _Chevron({required this.color});

  @override
  Widget build(BuildContext context) => Icon(
    context.appLang.isRtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded,
    color: color,
  );
}

class _Tile extends StatelessWidget {
  final Widget icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return _TodayCard(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IconPlate(child: icon),
            const SizedBox(height: 10),
            Text(title, style: _title(tokens, 15.5)),
            Text(detail, style: _caption(tokens)),
          ],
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
