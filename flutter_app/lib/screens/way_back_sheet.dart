import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../services/compass_service.dart';
import '../services/live_location.dart';
import '../services/pilgrim_store.dart';
import '../services/prayer_calculator.dart';
import '../theme/app_themes.dart';
import '../widgets/pilgrim_sheet.dart';

/// Above this uncertainty the pilgrim is asked before a place is saved.
const double kPoorAccuracyMeters = 50;

/// Save the hotel and tent, then follow an arrow back. Works without internet
/// and nothing leaves the phone.
class WayBackSheet extends StatefulWidget {
  /// Replaced in tests.
  final Stream<LocationFix> Function() location;
  final CompassBackend Function() compass;

  const WayBackSheet({
    super.key,
    this.location = liveLocation,
    this.compass = createCompassBackend,
  });

  @override
  State<WayBackSheet> createState() => _WayBackSheetState();
}

class _WayBackSheetState extends State<WayBackSheet> {
  static const _places = ['hotel', 'tent'];

  final Map<String, SavedPlace?> _saved = {};
  late final CompassBackend _compass = widget.compass();
  StreamSubscription<LocationFix>? _locationSub;
  StreamSubscription<double>? _headingSub;
  LocationFix? _fix;
  LocationProblem? _problem;
  double? _heading;

  @override
  void initState() {
    super.initState();
    for (final id in _places) {
      PilgrimStore.loadPlace(id).then((place) {
        if (mounted) setState(() => _saved[id] = place);
      });
    }
    _watchLocation();
    _headingSub = _compass.headingStream.listen((heading) {
      if (mounted) setState(() => _heading = heading);
    });
    _compass.start();
  }

  void _watchLocation() {
    _locationSub?.cancel();
    setState(() => _problem = null);
    _locationSub = widget.location().listen(
      (fix) {
        if (mounted) setState(() => _fix = fix);
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _fix = null;
          _problem = error is LocationException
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

  Future<void> _save(String id) async {
    final fix = _fix;
    if (fix == null) return;
    final l10n = context.l10n;
    if (_saved[id] != null) {
      final replace = await confirmAction(
        context,
        message: l10n.placeReplaceQuestion,
        action: l10n.save,
      );
      if (!replace || !mounted) return;
    }
    if (fix.accuracyMeters > kPoorAccuracyMeters) {
      final anyway = await confirmAction(
        context,
        message: l10n.placeWeakSignalQuestion(fix.accuracyMeters.round()),
        action: l10n.save,
      );
      if (!anyway || !mounted) return;
    }
    final place = SavedPlace(
      lat: fix.lat,
      lng: fix.lng,
      accuracyMeters: fix.accuracyMeters,
    );
    HapticFeedback.mediumImpact();
    setState(() => _saved[id] = place);
    await PilgrimStore.savePlace(id, place);
  }

  Future<void> _delete(String id) async {
    final sure = await confirmAction(
      context,
      message: context.l10n.placeDeleteQuestion,
      action: context.l10n.delete,
    );
    if (!sure || !mounted) return;
    setState(() => _saved[id] = null);
    await PilgrimStore.savePlace(id, null);
  }

  Future<void> _copy(SavedPlace place) async {
    final link = 'https://maps.google.com/?q='
        '${place.lat.toStringAsFixed(6)},${place.lng.toStringAsFixed(6)}';
    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.placeCopied)));
  }

  String _distance(AppLocalizations l10n, double meters) => meters < 1000
      ? l10n.metersAway(meters.round())
      : l10n.kilometersAway((meters / 1000).toStringAsFixed(1));

  Widget _status(AppThemeTokens tokens) {
    final l10n = context.l10n;
    final text = switch (_problem) {
      LocationProblem.off => l10n.locationServiceGpsIsOff,
      LocationProblem.denied => l10n.locationPermissionDeclinedYouCan,
      LocationProblem.unavailable => l10n.couldNotReadGpsRight,
      null => _fix == null
          ? l10n.locating
          : l10n.locationAccuracy(_fix!.accuracyMeters.round()),
    };
    return Row(
      children: [
        Icon(
          _problem == null ? Icons.my_location_rounded : Icons.location_off,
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
        if (_problem != null)
          TextButton(onPressed: _watchLocation, child: Text(l10n.tryAgain)),
      ],
    );
  }

  Widget _direction(AppThemeTokens tokens, SavedPlace place) {
    final l10n = context.l10n;
    final fix = _fix;
    if (fix == null) return const SizedBox.shrink();
    final meters = 1000 *
        PrayerCalculator.distanceBetweenKm(
            fix.lat, fix.lng, place.lat, place.lng);
    // Closer than the readings can tell apart, an arrow would only mislead.
    final near = meters <= math.max(15, fix.accuracyMeters);
    final bearing = PrayerCalculator.bearingBetween(
        fix.lat, fix.lng, place.lat, place.lng);
    final heading = _heading;

    return Column(
      children: [
        const SizedBox(height: 8),
        if (near)
          Icon(Icons.place_rounded, size: 72, color: tokens.emerald)
        else
          // Without a compass the arrow shows the bearing with north upwards.
          Transform.rotate(
            angle: (bearing - (heading ?? 0)) * math.pi / 180,
            child:
                Icon(Icons.navigation_rounded, size: 72, color: tokens.emerald),
          ),
        const SizedBox(height: 6),
        Text(
          near ? l10n.placeNearby : _distance(l10n, meters),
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

  Widget _placeCard(AppThemeTokens tokens, String id) {
    final l10n = context.l10n;
    final place = _saved[id];
    final name = id == 'hotel' ? l10n.placeHotel : l10n.placeTent;

    return PilgrimCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  id == 'hotel' ? Icons.hotel_rounded : Icons.festival_rounded,
                  color: tokens.goldStrong,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                if (place != null) ...[
                  IconButton(
                    tooltip: l10n.copyText,
                    icon: const Icon(Icons.copy_rounded, size: 20),
                    onPressed: () => _copy(place),
                  ),
                  IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    onPressed: () => _delete(id),
                  ),
                ],
              ],
            ),
            if (place != null) _direction(tokens, place),
            const SizedBox(height: 10),
            place == null
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: tokens.emerald,
                        foregroundColor: Colors.white),
                    onPressed: _fix == null ? null : () => _save(id),
                    icon: const Icon(Icons.add_location_alt_rounded),
                    label: Text(l10n.saveThisPlace),
                  )
                : OutlinedButton.icon(
                    onPressed: _fix == null ? null : () => _save(id),
                    icon: const Icon(Icons.edit_location_alt_rounded),
                    label: Text(l10n.updatePlace),
                  ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return PilgrimSheet(
      title: l10n.wayBackTitle,
      icon: Icons.near_me_rounded,
      children: [
        Text(
          l10n.wayBackHint,
          style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
        ),
        const SizedBox(height: 10),
        _status(tokens),
        const SizedBox(height: 10),
        for (final id in _places) _placeCard(tokens, id),
      ],
    );
  }
}
