import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/holy_places.dart';
import '../services/compass_service.dart';
import '../services/live_location.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import '../widgets/city_switch.dart';
import '../widgets/live_direction.dart';
import '../widgets/pilgrim_sheet.dart';

/// Places worth visiting in Makkah and Madinah, with the way to each.
class PlacesSheet extends StatefulWidget {
  /// Replaced in tests.
  final Stream<LocationFix> Function() location;
  final CompassBackend Function() compass;

  const PlacesSheet({
    super.key,
    this.location = liveLocation,
    this.compass = createCompassBackend,
  });

  @override
  State<PlacesSheet> createState() => _PlacesSheetState();
}

class _PlacesSheetState extends State<PlacesSheet> with LiveDirection {
  HolyCity? _chosen;
  String? _open;

  @override
  Stream<LocationFix> Function() get locationSource => widget.location;
  @override
  CompassBackend Function() get compassSource => widget.compass;

  HolyCity get _city =>
      _chosen ??
      (fix == null ? HolyCity.makkah : nearestCity(fix!.lat, fix!.lng));

  Widget _place(AppThemeTokens tokens, VisitPlace place) {
    final l10n = context.l10n;
    final lang = context.appLang;
    final open = _open == place.id;
    final here = fix;
    final map = Uri.parse('https://www.google.com/maps/search/?api=1'
        '&query=${place.lat},${place.lng}');

    return PilgrimCard(
      child: InkWell(
        onTap: () => setState(() => _open = open ? null : place.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                place.name.of(lang),
                style: TextStyle(
                  fontSize: 15.5,
                  height: 1.45,
                  fontWeight: FontWeight.w800,
                  color: tokens.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                place.about.of(lang),
                style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  color: tokens.textSecondary,
                ),
              ),
              // The arrow below says the distance once the card is open.
              if (here != null && !open) ...[
                const SizedBox(height: 8),
                Text(
                  distanceLabel(
                    l10n,
                    metersBetween(here.lat, here.lng, place.lat, place.lng),
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: tokens.goldStrong,
                  ),
                ),
              ],
              if (open) ...[
                const SizedBox(height: 10),
                if (here != null) ...[
                  DirectionArrow(
                    fix: here,
                    heading: heading,
                    lat: place.lat,
                    lng: place.lng,
                  ),
                  const SizedBox(height: 10),
                ],
                OutlinedButton.icon(
                  onPressed: () => openOrCopy(
                    context,
                    map,
                    copy: map.toString(),
                    copiedMessage: l10n.mapLinkCopied,
                  ),
                  icon: const Icon(RafikIcons.map, size: 18),
                  label: Text(l10n.openInMaps),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    final note = TextStyle(fontSize: 12.5, color: tokens.textSecondary);
    return PilgrimSheet(
      title: l10n.placesToVisit,
      icon: RafikIcons.place,
      children: [
        CitySwitch(
          city: _city,
          onChanged: (city) => setState(() => _chosen = city),
        ),
        const SizedBox(height: 10),
        Text(l10n.placesHint, style: note),
        const SizedBox(height: 8),
        gpsStatus(),
        const SizedBox(height: 10),
        for (final place in kVisitPlaces)
          if (place.city == _city) _place(tokens, place),
        const SizedBox(height: 6),
        Text(l10n.mapDataCredit, style: note, textAlign: TextAlign.center),
      ],
    );
  }
}
