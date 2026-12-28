import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/dua_card.dart';
import '../services/compass_service.dart';
import '../services/location_service.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/prayer_photo.dart';
import '../widgets/prayer_strip.dart';
import '../widgets/pilgrim_sheet.dart';
import 'hijri_calendar_screen.dart';
import 'prayer_tracker_screen.dart';
import 'ramadan_screen.dart';

class PrayerQiblaTab extends StatefulWidget {
  final AppController controller;
  final void Function(AdhkarTimeMode mode) onOpenAdhkar;

  const PrayerQiblaTab({
    super.key,
    required this.controller,
    required this.onOpenAdhkar,
  });

  @override
  State<PrayerQiblaTab> createState() => _PrayerQiblaTabState();
}

class _PrayerQiblaTabState extends State<PrayerQiblaTab> {
  final CompassBackend _compass = createCompassBackend();
  StreamSubscription<double>? _headingSub;
  Timer? _ticker;

  double? _liveHeading;
  double _manualNorthDeg = 0.0;
  bool _wasAligned = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _initCompass();
    // Automatically detect GPS location & local timezone on first open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.autoDetectLocationIfNeeded();
      }
    });
  }

  Future<void> _initCompass() async {
    _headingSub = _compass.headingStream.listen((heading) {
      if (!mounted) return;
      final qibla = widget.controller.todayPrayerSchedule.qiblaBearing;
      final delta = PrayerCalculator.signedAngularDelta(heading, qibla).abs();
      final aligned = widget.controller.hasPrayerLocation && delta <= 5.0;
      if (aligned && !_wasAligned) {
        HapticFeedback.mediumImpact();
      }
      _wasAligned = aligned;
      setState(() => _liveHeading = heading);
    });
    await _compass.start();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _headingSub?.cancel();
    _compass.stop();
    super.dispose();
  }

  Future<void> _requestGps() async {
    final status = await widget.controller.useGpsLocation();
    if (!mounted) return;

    String msg;
    switch (status) {
      case LocationResultStatus.success:
        msg = context.l10n.prayerTimesQiblaUpdatedOffline;
      case LocationResultStatus.serviceDisabled:
        msg = context.l10n.locationServiceGpsIsOff;
      case LocationResultStatus.permissionDenied:
        msg = context.l10n.locationPermissionDeclinedYouCan;
      case LocationResultStatus.permissionDeniedForever:
        msg = context.l10n.locationPermissionIsBlockedIn;
      case LocationResultStatus.timeout:
        msg = context.l10n.gpsTimedOutIndoorsTry;
      case LocationResultStatus.failed:
        msg = context.l10n.couldNotReadGpsRight;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 3)),
    );
  }

  void _openCityAndMethodSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CityMethodSheet(controller: widget.controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final schedule = c.todayPrayerSchedule;
    final cityNow = c.selectedCityNow;
    final nextInfo = schedule.nextPrayerStatus(cityNow);
    // Until there is a location the times are Makkah's, but the phone may be
    // anywhere, so there is no qibla to show.
    final hasLocation = c.hasPrayerLocation;
    final isNearKaaba = hasLocation && schedule.distanceToKaabaKm < 15.0;

    final effectiveHeading = _liveHeading ?? _manualNorthDeg;
    final deltaToQibla = PrayerCalculator.signedAngularDelta(
      effectiveHeading,
      schedule.qiblaBearing,
    );
    final isAligned =
        hasLocation && _liveHeading != null && deltaToQibla.abs() <= 5.0;

    // Suggest Morning Adhkar between Fajr and Dhuhr, Evening Adhkar after Asr
    final suggestMorning =
        cityNow.isAfter(schedule.fajr) && cityNow.isBefore(schedule.dhuhr);

    const shadow = [Shadow(color: Color(0xB3000000), blurRadius: 12)];
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // 1. Next Prayer Hero Countdown Card
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: PrayerPhoto(
            prayer: nextInfo.nextPrayer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.l10n.nextPrayer,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      shadows: shadow,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            nextInfo.nextPrayer.label(context.l10n),
                            style: AppThemes.heading(
                              Colors.white,
                              38,
                            ).copyWith(shadows: shadow),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        PrayerCalculator.formatTime12h(
                          nextInfo.nextTime,
                          context.appLang,
                        ),
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          shadows: shadow,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 56),
                  Text(
                    '${context.l10n.inLabel} ${PrayerCalculator.formatCountdown(nextInfo.remaining)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                      color: Colors.white,
                      shadows: shadow,
                    ),
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: nextInfo.progress,
                      minHeight: 5,
                      backgroundColor: const Color(0x59FFFFFF),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFF0D498),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // 2. Today's Prayer Times Table
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The method drops to its own line on a narrow phone.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.l10n.todaySPrayerTimes,
                    style: AppThemes.heading(tokens.textPrimary, 19),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _openCityAndMethodSheet,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 14,
                      ),
                      child: Text(
                        '${c.prayerMethod.shortLabel(context.l10n)} · ${c.asrMadhab.shortLabel(context.l10n)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.goldStrong,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _TimesAction(
                      icon: RafikIcons.locationOn,
                      label: c.prayerWidgetCity,
                      onTap: _openCityAndMethodSheet,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TimesAction(
                      icon: RafikIcons.moreTime,
                      label: context.l10n.adjustTimes,
                      onTap: () => showPilgrimSheet(
                        context,
                        _AdjustTimesSheet(controller: c),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...schedule.entries.entries.map((entry) {
                final isNext = entry.key == nextInfo.nextPrayer;
                final adjusted = _adjustmentOf(c, entry.key);
                final ink = isNext ? tokens.onPrimary : tokens.textPrimary;
                return Container(
                  constraints: const BoxConstraints(minHeight: 50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: isNext
                      ? BoxDecoration(
                          color: tokens.primary,
                          borderRadius: BorderRadius.circular(15),
                        )
                      : null,
                  child: Row(
                    children: [
                      Icon(
                        prayerIcon(entry.key),
                        size: 23,
                        color: isNext ? tokens.onPrimary : tokens.goldStrong,
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          entry.key.label(context.l10n),
                          style: AppThemes.heading(ink, 17.5),
                        ),
                      ),
                      if (adjusted != 0) ...[
                        Text(
                          _signedMinutes(context, adjusted),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isNext
                                ? tokens.onPrimary
                                : tokens.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        PrayerCalculator.formatTime12h(
                          entry.value,
                          context.appLang,
                        ),
                        semanticsLabel: isNext
                            ? '${PrayerCalculator.formatTime12h(entry.value, context.appLang)}, ${context.l10n.next}'
                            : null,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _SunnahTimeChip(
                      label: context.l10n.midnight,
                      time: PrayerCalculator.formatTime12h(
                        schedule.middleOfNight,
                        context.appLang,
                      ),
                      tokens: tokens,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SunnahTimeChip(
                      label: context.l10n.last3rdTahajjud,
                      time: PrayerCalculator.formatTime12h(
                        schedule.lastThirdOfNight,
                        context.appLang,
                      ),
                      tokens: tokens,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),
        _TimesAction(
          icon: RafikIcons.calendarMonth,
          label: context.l10n.ramadanTimetable,
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => RamadanScreen(controller: c),
          )),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _TimesAction(
                icon: RafikIcons.taskAlt,
                label: context.l10n.trackerTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PrayerTrackerScreen(controller: c),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TimesAction(
                icon: RafikIcons.nightlight,
                label: context.l10n.hijriCalendar,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HijriCalendarScreen(controller: c),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // 3. Interactive Qibla Compass Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isAligned ? tokens.success : tokens.border,
              width: isAligned ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          RafikIcons.explore,
                          color: isAligned ? tokens.success : tokens.goldStrong,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            context.l10n.qiblaCompass,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppThemes.heading(tokens.textPrimary, 19),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (hasLocation)
                    Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isAligned
                            ? tokens.primarySurface
                            : tokens.surfaceElevated,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: isAligned ? tokens.success : tokens.border,
                        ),
                      ),
                      child: Text(
                        isNearKaaba
                            ? (context.l10n.nearTheKaaba)
                            : '${schedule.qiblaBearing.toStringAsFixed(1)}° ${PrayerCalculator.cardinalLabel(schedule.qiblaBearing, context.appLang)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: isAligned
                              ? tokens.onPrimarySurface
                              : tokens.goldStrong,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Compass Rose Dial
              SizedBox(
                width: 252,
                height: 252,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(252, 252),
                      painter: _QiblaCompassPainter(
                        headingDeg: effectiveHeading,
                        qiblaDeg: hasLocation ? schedule.qiblaBearing : null,
                        isAligned: isAligned,
                        lang: context.appLang,
                        tokens: tokens,
                      ),
                    ),
                    // Center Kaaba emblem
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isAligned
                            ? tokens.success
                            : tokens.surfaceElevated,
                        border: Border.all(
                          color: isAligned ? tokens.success : tokens.gold,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isAligned ? tokens.success : tokens.gold)
                                .withValues(alpha: 0.25),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Icon(
                        RafikIcons.kaaba,
                        size: 28,
                        color: isAligned ? tokens.surface : tokens.goldStrong,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Live Alignment Status or Distance
              if (!hasLocation || isNearKaaba)
                Text(
                  hasLocation
                      ? context.l10n.youAreInMakkahMay
                      : context.l10n.setLocation,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.goldStrong,
                  ),
                )
              else if (_liveHeading != null) ...[
                Text(
                  isAligned
                      ? (context.l10n.alignedWithTheQibla)
                      : (deltaToQibla > 0
                          ? (context.l10n.turnRight(deltaToQibla.abs().round()))
                          : (context.l10n.turnLeft(deltaToQibla.abs().round()))),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isAligned ? tokens.success : tokens.goldStrong,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.distanceToKaabaKmMove(schedule.distanceToKaabaKm.round()),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: tokens.textSecondary),
                ),
              ] else ...[
                Text(
                  context.l10n.qiblaBearingDistance(
                    schedule.qiblaBearing.toStringAsFixed(1),
                    PrayerCalculator.cardinalLabel(
                        schedule.qiblaBearing, context.appLang),
                    schedule.distanceToKaabaKm.round(),
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      context.l10n.orientNorth,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: tokens.textSecondary,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: _manualNorthDeg,
                        min: 0,
                        max: 359,
                        activeColor: tokens.gold,
                        inactiveColor: tokens.surfaceElevated,
                        onChanged: (v) => setState(() => _manualNorthDeg = v),
                      ),
                    ),
                    Text(
                      '${_manualNorthDeg.round()}°',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.goldStrong,
                      ),
                    ),
                  ],
                ),
                Text(
                  context.l10n.liveCompassRotatesAutomaticallyOn,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10.5, color: tokens.textSecondary),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 4. Header & Privacy-First Location Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tokens.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: tokens.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: tokens.gold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(
                      c.isUsingGpsLocation
                          ? RafikIcons.myLocation
                          : RafikIcons.locationCity,
                      color: tokens.goldStrong,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.prayerLocationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: tokens.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${c.hijriToday.format(context.appLang)} · ${c.effectiveTimezoneLabel}',
                          style: TextStyle(
                            fontSize: 12,
                            color: tokens.goldStrong,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.primarySurface,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: tokens.goldStrong.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          RafikIcons.shield,
                          size: 13,
                          color: tokens.goldStrong,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          context.l10n.n100Offline,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.onPrimarySurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: c.isLocating ? null : _requestGps,
                      style: FilledButton.styleFrom(
                        backgroundColor: tokens.primary,
                        foregroundColor: tokens.onPrimary,
                        // Stay readable while locating instead of greying out.
                        disabledBackgroundColor: tokens.primary,
                        disabledForegroundColor: tokens.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: c.isLocating
                          ? SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: tokens.onPrimary,
                              ),
                            )
                          : const Icon(RafikIcons.gpsFixed, size: 19),
                      label: Text(
                        c.isLocating
                            ? (context.l10n.locating)
                            : (context.l10n.useMyGps),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openCityAndMethodSheet,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: tokens.textPrimary,
                        side: BorderSide(color: tokens.borderStrong),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(
                        RafikIcons.tune,
                        size: 17,
                        color: tokens.goldStrong,
                      ),
                      label: Text(
                        context.l10n.cityMethod,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.privacyFirstCoordinatesStayStrictly,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  color: tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // 5. Contextual Adhkar Shortcut
        Material(
          color: tokens.primarySurface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => widget.onOpenAdhkar(
              suggestMorning ? AdhkarTimeMode.morning : AdhkarTimeMode.evening,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: tokens.goldStrong.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    suggestMorning
                        ? RafikIcons.wbSunny
                        : RafikIcons.nightsStay,
                    color: tokens.goldStrong,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          suggestMorning
                              ? (context.l10n.openMorningAdhkar)
                              : (context.l10n.openEveningAdhkar),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: tokens.onPrimarySurface,
                          ),
                        ),
                        Text(
                          context.l10n.authenticPropheticRemembranceForThis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color:
                                tokens.onPrimarySurface.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    RafikIcons.chevronRight,
                    color: tokens.goldStrong,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The minutes added to [prayer]; sunrise is never moved.
int _adjustmentOf(AppController c, PrayerName prayer) {
  final i = _adjustable.indexOf(prayer);
  return i < 0 ? 0 : c.prayerAdjustments[i];
}

const _adjustable = [
  PrayerName.fajr,
  PrayerName.dhuhr,
  PrayerName.asr,
  PrayerName.maghrib,
  PrayerName.isha,
];

/// "+3 min". The marks keep the sign before the number in Arabic and Urdu.
String _signedMinutes(BuildContext context, int minutes) =>
    context.l10n.minutesSigned(
      '\u2066${minutes > 0 ? '+' : ''}$minutes\u2069',
    );

class _TimesAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _TimesAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: tokens.textPrimary,
        side: BorderSide(color: tokens.border),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: tokens.goldStrong),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Moves each of the five prayers by whole minutes to match a local mosque.
class _AdjustTimesSheet extends StatelessWidget {
  final AppController controller;

  const _AdjustTimesSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final times = controller.todayPrayerSchedule.entries;
        final minutes = controller.prayerAdjustments;
        return PilgrimSheet(
          title: l10n.adjustTimes,
          icon: RafikIcons.moreTime,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
              child: Text(
                l10n.adjustTimesHint,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: tokens.textSecondary,
                ),
              ),
            ),
            for (final (i, prayer) in _adjustable.indexed)
              PilgrimCard(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 6, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prayer.label(l10n),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: tokens.textPrimary,
                              ),
                            ),
                            Text(
                              PrayerCalculator.formatTime12h(
                                times[prayer]!,
                                context.appLang,
                              ),
                              style: TextStyle(
                                fontSize: 13,
                                color: tokens.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: '${prayer.label(l10n)}: ${l10n.minutesEarlier}',
                        color: tokens.goldStrong,
                        onPressed: minutes[i] <= -PrayerCalculator.maxAdjustment
                            ? null
                            : () => controller.setPrayerAdjustment(
                                  i,
                                  minutes[i] - 1,
                                ),
                        icon: const Icon(RafikIcons.removeCircleOutline),
                      ),
                      SizedBox(
                        width: 64,
                        child: Text(
                          _signedMinutes(context, minutes[i]),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: minutes[i] == 0
                                ? tokens.textSecondary
                                : tokens.goldStrong,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: '${prayer.label(l10n)}: ${l10n.minutesLater}',
                        color: tokens.goldStrong,
                        onPressed: minutes[i] >= PrayerCalculator.maxAdjustment
                            ? null
                            : () => controller.setPrayerAdjustment(
                                  i,
                                  minutes[i] + 1,
                                ),
                        icon: const Icon(RafikIcons.addCircleOutline),
                      ),
                    ],
                  ),
                ),
              ),
            if (minutes.any((m) => m != 0))
              TextButton(
                onPressed: controller.resetPrayerAdjustments,
                child: Text(l10n.adjustReset),
              ),
          ],
        );
      },
    );
  }
}

class _SunnahTimeChip extends StatelessWidget {
  final String label;
  final String time;
  final AppThemeTokens tokens;

  const _SunnahTimeChip({
    required this.label,
    required this.time,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: tokens.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            time,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: tokens.goldStrong,
            ),
          ),
        ],
      ),
    );
  }
}

class _QiblaCompassPainter extends CustomPainter {
  final double headingDeg;

  /// Null while the location is unknown, which leaves the pointer out.
  final double? qiblaDeg;
  final bool isAligned;
  final AppLang lang;
  final AppThemeTokens tokens;

  const _QiblaCompassPainter({
    required this.headingDeg,
    required this.qiblaDeg,
    required this.isAligned,
    required this.lang,
    required this.tokens,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;

    // Outer subtle ring
    final ringPaint = Paint()
      ..color = isAligned
          ? tokens.success
          : tokens.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(center, radius, ringPaint);

    final innerFill = Paint()
      ..color = tokens.surfaceSubtle
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 2, innerFill);
    canvas.drawCircle(
      center,
      radius * 0.7,
      Paint()
        ..color = tokens.border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Fixed top phone-heading notch
    final topNotch = Path()
      ..moveTo(center.dx, 0)
      ..lineTo(center.dx - 6, 10)
      ..lineTo(center.dx + 6, 10)
      ..close();
    canvas.drawPath(
      topNotch,
      Paint()..color = isAligned ? tokens.success : tokens.gold,
    );

    // Rotate compass rose counter-clockwise by device heading
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-headingDeg * math.pi / 180.0);

    // 72 degree ticks (every 5°)
    for (var deg = 0; deg < 360; deg += 5) {
      final isMajor = deg % 90 == 0;
      final isMid = deg % 30 == 0;
      final tickLen = isMajor ? 12.0 : (isMid ? 8.0 : 4.0);
      final rad = (deg - 90) * math.pi / 180.0;
      final p1 = Offset(
        math.cos(rad) * (radius - 4),
        math.sin(rad) * (radius - 4),
      );
      final p2 = Offset(
        math.cos(rad) * (radius - 4 - tickLen),
        math.sin(rad) * (radius - 4 - tickLen),
      );
      final tickPaint = Paint()
        ..color = deg == 0
            ? tokens.danger
            : (isMajor
                ? tokens.goldStrong
                : tokens.textSecondary.withValues(alpha: isMid ? 0.55 : 0.25))
        ..strokeWidth = isMajor ? 2.0 : 1.0;
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Cardinal labels (N, E, S, W / ش، ق، ج، غ)
    final labels = lang.pick(
      ar: ['ش', 'ق', 'ج', 'غ'],
      en: ['N', 'E', 'S', 'W'],
      ur: ['ش', 'مش', 'ج', 'مغ'],
      id: ['U', 'T', 'S', 'B'],
    );
    for (var i = 0; i < 4; i++) {
      final rad = (i * 90 - 90) * math.pi / 180.0;
      final labelRadius = radius - 27;
      final pos = Offset(
        math.cos(rad) * labelRadius,
        math.sin(rad) * labelRadius,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: i == 0 ? tokens.danger : tokens.textSecondary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    // Qibla directional pointer arrow
    final qiblaDeg = this.qiblaDeg;
    if (qiblaDeg == null) {
      canvas.restore();
      return;
    }
    final qiblaRad = (qiblaDeg - 90) * math.pi / 180.0;
    final pointerColor = isAligned ? tokens.success : tokens.gold;

    final lineEnd = Offset(
      math.cos(qiblaRad) * (radius - 16),
      math.sin(qiblaRad) * (radius - 16),
    );
    canvas.drawLine(
      Offset.zero,
      lineEnd,
      Paint()
        ..color = pointerColor
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // Arrowhead toward Kaaba
    final tip = Offset(
      math.cos(qiblaRad) * (radius - 8),
      math.sin(qiblaRad) * (radius - 8),
    );
    final leftWing = Offset(
      math.cos(qiblaRad - 0.14) * (radius - 26),
      math.sin(qiblaRad - 0.14) * (radius - 26),
    );
    final rightWing = Offset(
      math.cos(qiblaRad + 0.14) * (radius - 26),
      math.sin(qiblaRad + 0.14) * (radius - 26),
    );
    final arrowPath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(leftWing.dx, leftWing.dy)
      ..lineTo(rightWing.dx, rightWing.dy)
      ..close();
    canvas.drawPath(arrowPath, Paint()..color = pointerColor);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _QiblaCompassPainter old) {
    return old.headingDeg != headingDeg ||
        old.qiblaDeg != qiblaDeg ||
        old.isAligned != isAligned ||
        old.lang != lang ||
        old.tokens != tokens;
  }
}

class _CityMethodSheet extends StatefulWidget {
  final AppController controller;

  const _CityMethodSheet({required this.controller});

  @override
  State<_CityMethodSheet> createState() => _CityMethodSheetState();
}

class _CityMethodSheetState extends State<_CityMethodSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;

    final filtered = kCityPresets.where((city) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return city.nameAr.contains(q) ||
          city.nameUr.contains(q) ||
          city.nameId.toLowerCase().contains(q) ||
          city.nameEn.toLowerCase().contains(q) ||
          city.countryAr.contains(q) ||
          city.countryEn.toLowerCase().contains(q);
    }).toList();

    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: tokens.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: tokens.borderStrong)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.borderStrong,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.cityPrayerCalculation,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: tokens.goldStrong,
                      ),
                    ),
                    IconButton(
                      icon: Icon(RafikIcons.close, color: tokens.textSecondary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              // Calculation Method & Asr Madhab
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.calculationMethod,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tokens.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: PrayerMethod.values.map((m) {
                        final selected = c.prayerMethod == m;
                        return ChoiceChip(
                          label: Text(
                            m.shortLabel(context.l10n),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? tokens.onPrimary
                                  : tokens.textPrimary,
                            ),
                          ),
                          selected: selected,
                          selectedColor: tokens.primary,
                          backgroundColor: tokens.surfaceElevated,
                          side: BorderSide(
                            color: selected ? tokens.primary : tokens.border,
                          ),
                          onSelected: (_) => c.setPrayerMethod(m),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          context.l10n.asrJuristic,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: tokens.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ...AsrMadhab.values.map((madhab) {
                          final selected = c.asrMadhab == madhab;
                          return Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: ChoiceChip(
                              label: Text(
                                madhab.shortLabel(context.l10n),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? tokens.onPrimary
                                      : tokens.textPrimary,
                                ),
                              ),
                              selected: selected,
                              selectedColor: tokens.primary,
                              backgroundColor: tokens.surfaceElevated,
                              side: BorderSide(
                                color: selected ? tokens.primary : tokens.border,
                              ),
                              onSelected: (_) => c.setAsrMadhab(madhab),
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: context.l10n.searchCityMakkahCairoJakarta,
                        prefixIcon: Icon(
                          RafikIcons.search,
                          color: tokens.gold,
                        ),
                        filled: true,
                        fillColor: tokens.surfaceElevated,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: tokens.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: tokens.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),

              Flexible(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, idx) {
                    final city = filtered[idx];
                    final selected = c.prayerCityId == city.id;
                    return Material(
                      color: selected
                          ? tokens.gold.withValues(alpha: 0.16)
                          : tokens.surfaceSubtle,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: selected ? tokens.primary : tokens.border,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          c.selectCityPreset(city);
                          Navigator.of(context).pop();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  city.label(context.appLang),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: selected
                                        ? tokens.goldStrong
                                        : tokens.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                '${PrayerCalculator.calculateQiblaBearing(city.lat, city.lng).round()}°',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: tokens.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (selected) ...[
                                const SizedBox(width: 8),
                                Icon(
                                  RafikIcons.checkCircle,
                                  size: 18,
                                  color: tokens.goldStrong,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
