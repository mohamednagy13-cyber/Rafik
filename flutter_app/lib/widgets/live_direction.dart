import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../services/compass_service.dart';
import '../services/live_location.dart';
import '../services/prayer_calculator.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';

/// Where the pilgrim is and which way the phone points, while on screen.
mixin LiveDirection<T extends StatefulWidget> on State<T> {
  Stream<LocationFix> Function() get locationSource;
  CompassBackend Function() get compassSource;

  late final CompassBackend _compass = compassSource();
  StreamSubscription<LocationFix>? _locationSub;
  StreamSubscription<double>? _headingSub;
  LocationFix? fix;
  LocationProblem? problem;
  double? heading;

  @override
  void initState() {
    super.initState();
    watchLocation();
    _headingSub = _compass.headingStream.listen((value) {
      if (mounted) setState(() => heading = value);
    });
    _compass.start();
  }

  void watchLocation() {
    _locationSub?.cancel();
    setState(() => problem = null);
    _locationSub = locationSource().listen(
      (value) {
        if (mounted) setState(() => fix = value);
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          fix = null;
          problem = error is LocationException
              ? error.problem
              : LocationProblem.unavailable;
        });
      },
    );
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    _headingSub?.cancel();
    _compass.stop();
    super.dispose();
  }

  /// One line saying how good the position is, or why there is none.
  Widget gpsStatus() {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final text = switch (problem) {
      LocationProblem.off => l10n.locationServiceGpsIsOff,
      LocationProblem.denied => l10n.locationPermissionDeclinedYouCan,
      LocationProblem.unavailable => l10n.couldNotReadGpsRight,
      null => fix == null
          ? l10n.locating
          : l10n.locationAccuracy(fix!.accuracyMeters.round()),
    };
    return Row(
      children: [
        Icon(
          problem == null ? RafikIcons.myLocation : RafikIcons.locationOff,
          size: 18,
          color: tokens.textSecondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
          ),
        ),
        if (problem != null)
          TextButton(onPressed: watchLocation, child: Text(l10n.tryAgain)),
      ],
    );
  }
}

String distanceLabel(AppLocalizations l10n, double meters) => meters < 1000
    ? l10n.metersAway(meters.round())
    : l10n.kilometersAway((meters / 1000).toStringAsFixed(1));

/// An arrow to a point, with how far it is.
class DirectionArrow extends StatelessWidget {
  final LocationFix fix;
  final double? heading;
  final double lat, lng;
  final double size;

  const DirectionArrow({
    super.key,
    required this.fix,
    required this.heading,
    required this.lat,
    required this.lng,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final meters = 1000 *
        PrayerCalculator.distanceBetweenKm(fix.lat, fix.lng, lat, lng);
    // Closer than the readings can tell apart, an arrow would only mislead.
    final near = meters <= math.max(15, fix.accuracyMeters);
    final bearing =
        PrayerCalculator.bearingBetween(fix.lat, fix.lng, lat, lng);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (near)
          Icon(RafikIcons.place, size: size, color: tokens.goldStrong)
        else
          // Without a compass the arrow shows the bearing with north upwards.
          Transform.rotate(
            angle: (bearing - (heading ?? 0)) * math.pi / 180,
            child: Icon(RafikIcons.navigation,
                size: size, color: tokens.goldStrong),
          ),
        const SizedBox(height: 6),
        Text(
          near ? l10n.placeNearby : distanceLabel(l10n, meters),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: tokens.textPrimary,
          ),
        ),
        if (!near && heading == null)
          Text(
            l10n.noCompassDirection(
                PrayerCalculator.cardinalLabel(bearing, context.appLang)),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
          ),
      ],
    );
  }
}
