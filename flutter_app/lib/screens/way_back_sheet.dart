import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../services/compass_service.dart';
import '../services/live_location.dart';
import '../services/pilgrim_store.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/live_direction.dart';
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

class _WayBackSheetState extends State<WayBackSheet> with LiveDirection {
  static const _places = ['hotel', 'tent'];

  final Map<String, SavedPlace?> _saved = {};

  @override
  Stream<LocationFix> Function() get locationSource => widget.location;
  @override
  CompassBackend Function() get compassSource => widget.compass;

  @override
  void initState() {
    super.initState();
    for (final id in _places) {
      PilgrimStore.loadPlace(id).then((place) {
        if (mounted) setState(() => _saved[id] = place);
      });
    }
  }

  Future<void> _save(String id) async {
    final fix = this.fix;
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

  /// Turn-by-turn through the streets, left to the phone's maps app.
  Future<void> _directions(SavedPlace place) {
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1'
        '&destination=${place.lat.toStringAsFixed(6)},'
        '${place.lng.toStringAsFixed(6)}&travelmode=walking');
    return openOrCopy(
      context,
      uri,
      copy: uri.toString(),
      copiedMessage: context.l10n.placeCopied,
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
                  id == 'hotel' ? RafikIcons.hotel : RafikIcons.festival,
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
                    icon: const Icon(RafikIcons.copy, size: 20),
                    onPressed: () => _copy(place),
                  ),
                  IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(RafikIcons.deleteOutline, size: 20),
                    onPressed: () => _delete(id),
                  ),
                ],
              ],
            ),
            if (place != null && fix != null) ...[
              const SizedBox(height: 8),
              DirectionArrow(
                fix: fix!,
                heading: heading,
                lat: place.lat,
                lng: place.lng,
              ),
            ],
            if (place != null) ...[
              const SizedBox(height: 10),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: tokens.primary,
                    foregroundColor: tokens.onPrimary),
                onPressed: () => _directions(place),
                icon: const Icon(RafikIcons.directionsWalk),
                label: Text(l10n.walkingDirections),
              ),
            ],
            const SizedBox(height: 10),
            place == null
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: tokens.primary,
                        foregroundColor: tokens.onPrimary),
                    onPressed: fix == null ? null : () => _save(id),
                    icon: const Icon(RafikIcons.addLocation),
                    label: Text(l10n.saveThisPlace),
                  )
                : OutlinedButton.icon(
                    onPressed: fix == null ? null : () => _save(id),
                    icon: const Icon(RafikIcons.editLocation),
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
      icon: RafikIcons.nearMe,
      children: [
        Text(
          l10n.wayBackHint,
          style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
        ),
        const SizedBox(height: 10),
        gpsStatus(),
        const SizedBox(height: 10),
        for (final id in _places) _placeCard(tokens, id),
      ],
    );
  }
}
