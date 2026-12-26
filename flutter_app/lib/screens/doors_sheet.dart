import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/holy_places.dart';
import '../models/pilgrim_tools_data.dart';
import '../services/compass_service.dart';
import '../services/live_location.dart';
import '../theme/app_themes.dart';
import '../widgets/city_switch.dart';
import '../widgets/live_direction.dart';
import '../widgets/pilgrim_sheet.dart';

/// Farther than this from the mosque, naming a door would mean nothing.
const double _kAtMosqueMeters = 2000;

/// Indoors and between tall buildings the position drifts past a door or two.
const double _kWeakGpsMeters = 30;

/// The nearest door of the two mosques, and the way to Al-Rawdah.
class DoorsSheet extends StatefulWidget {
  /// Replaced in tests.
  final Stream<LocationFix> Function() location;
  final CompassBackend Function() compass;
  final List<Door> haramDoors;

  const DoorsSheet({
    super.key,
    this.location = liveLocation,
    this.compass = createCompassBackend,
    this.haramDoors = kHaramDoors,
  });

  @override
  State<DoorsSheet> createState() => _DoorsSheetState();
}

class _DoorsSheetState extends State<DoorsSheet> with LiveDirection {
  HolyCity? _chosen;
  bool _womenOnly = false;

  @override
  Stream<LocationFix> Function() get locationSource => widget.location;
  @override
  CompassBackend Function() get compassSource => widget.compass;

  /// The pilgrim's choice, else the city they are nearer to.
  HolyCity get _city =>
      _chosen ??
      (fix == null ? HolyCity.makkah : nearestCity(fix!.lat, fix!.lng));

  String _doorName(Door door) => door.number != null
      ? context.l10n.gateNumber(door.number!)
      : context.l10n.womenEntrance;

  /// The door's name, else what kind of entrance its number stands for.
  String? _doorDetail(Door door) {
    final l10n = context.l10n;
    final name = door.name?.of(context.appLang);
    if (name != null) {
      return door.women ? '$name · ${l10n.womenEntrance}' : name;
    }
    final number = int.tryParse(door.number?.split(',').first ?? '');
    final courtyard =
        _city == HolyCity.madinah && number != null && number >= 300;
    return courtyard ? l10n.courtyardGate : null;
  }

  Widget _note(String text) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 13, height: 1.5, color: tokens.textSecondary),
    );
  }

  /// Shaped like the arched number signs over the doors.
  Widget _doorPlate(AppThemeTokens tokens, Door door) => Container(
        constraints: const BoxConstraints(minWidth: 148),
        padding: const EdgeInsets.fromLTRB(28, 16, 28, 10),
        decoration: BoxDecoration(
          color: tokens.emerald,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(40),
            bottom: Radius.circular(10),
          ),
          border: Border.all(color: tokens.gold, width: 2),
        ),
        child: Text(
          _doorName(door),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            height: 1.35,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
            color: Colors.white,
          ),
        ),
      );

  Widget _nearestCard(AppThemeTokens tokens, DoorDistance nearest) {
    return PilgrimCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _doorPlate(tokens, nearest.door),
            if (_doorDetail(nearest.door) case final detail?) ...[
              const SizedBox(height: 8),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
              ),
            ],
            const SizedBox(height: 14),
            DirectionArrow(
              fix: fix!,
              heading: heading,
              lat: nearest.lat,
              lng: nearest.lng,
              size: 84,
            ),
            if (fix!.accuracyMeters > _kWeakGpsMeters) ...[
              const SizedBox(height: 8),
              _note(context.l10n.weakGpsHint),
            ],
          ],
        ),
      ),
    );
  }

  Widget _rawdahCard(AppThemeTokens tokens) {
    final l10n = context.l10n;
    return PilgrimCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.rawdahTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            DirectionArrow(
              fix: fix!,
              heading: heading,
              lat: kRawdah.$1,
              lng: kRawdah.$2,
              size: 56,
            ),
            const SizedBox(height: 10),
            _note(l10n.rawdahHint),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => openOrCopy(
                context,
                nusukUri(),
                copy: nusukUri().toString(),
                copiedMessage: l10n.linkCopied,
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(l10n.openNusuk),
            ),
          ],
        ),
      ),
    );
  }

  Widget _doorRow(AppThemeTokens tokens, DoorDistance d) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.door_front_door_outlined,
                size: 20, color: tokens.goldStrong),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _doorName(d.door),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
                  ),
                  if (_doorDetail(d.door) case final detail?)
                    Text(
                      detail,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: tokens.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              distanceLabel(context.l10n, d.meters),
              style: TextStyle(fontSize: 13, color: tokens.textSecondary),
            ),
          ],
        ),
      );

  List<Widget> _results(AppThemeTokens tokens) {
    final l10n = context.l10n;
    final city = _city;
    final mosque = city == HolyCity.makkah ? kMataf : kNabawi;
    final here = fix;
    if (here == null) return const [];

    if (metersBetween(here.lat, here.lng, mosque.$1, mosque.$2) >
        _kAtMosqueMeters) {
      return [
        PilgrimCard(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                _note(l10n.farFromMosque),
                const SizedBox(height: 12),
                DirectionArrow(
                  fix: here,
                  heading: heading,
                  lat: mosque.$1,
                  lng: mosque.$2,
                ),
              ],
            ),
          ),
        ),
      ];
    }

    final doors =
        city == HolyCity.makkah ? widget.haramDoors : kNabawiDoors;
    final hasWomen = doors.any((d) => d.women);
    final womenOnly = _womenOnly && hasWomen;
    final ranked = rankDoors(
      [
        for (final d in doors)
          if (!womenOnly || d.women) d,
      ],
      here.lat,
      here.lng,
    );

    return [
      if (hasWomen)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilterChip(
              label: Text(l10n.womenEntrance),
              selected: womenOnly,
              onSelected: (value) => setState(() => _womenOnly = value),
            ),
          ),
        ),
      if (ranked.isEmpty)
        PilgrimCard(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: _note(l10n.noDoorData),
          ),
        )
      else
        _nearestCard(tokens, ranked.first),
      if (city == HolyCity.madinah) _rawdahCard(tokens),
      if (ranked.length > 1) ...[
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 4, 8),
          child: Text(
            l10n.otherDoorsNearby,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: tokens.textPrimary,
            ),
          ),
        ),
        PilgrimCard(
          child: Column(
            children: [
              for (final d in ranked.skip(1).take(3)) _doorRow(tokens, d),
            ],
          ),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final l10n = context.l10n;
    return PilgrimSheet(
      title: l10n.findDoor,
      icon: Icons.door_front_door_outlined,
      children: [
        CitySwitch(
          city: _city,
          onChanged: (city) => setState(() => _chosen = city),
        ),
        const SizedBox(height: 10),
        _note(_city == HolyCity.makkah ? l10n.haramName : l10n.nabawiName),
        const SizedBox(height: 8),
        gpsStatus(),
        const SizedBox(height: 10),
        ..._results(tokens),
        const SizedBox(height: 6),
        _note(l10n.doorsHint),
        const SizedBox(height: 6),
        _note(l10n.mapDataCredit),
      ],
    );
  }
}
