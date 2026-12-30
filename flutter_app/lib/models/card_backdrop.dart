import '../l10n/app_lang.dart';

/// What a card stands on. The photographs ship with the app; where each comes
/// from is in assets/licenses/photos.txt.
enum CardBackdrop {
  cloth,
  marble,
  kaaba('prayer/kaaba'),
  stars('cards/stars'),
  lanterns('cards/lanterns'),
  dunes('cards/dunes'),
  mist('cards/mist'),
  sea('cards/sea'),
  fajr('prayer/fajr'),
  dhuhr('prayer/dhuhr'),
  asr('prayer/asr'),
  maghrib('prayer/maghrib'),
  isha('prayer/isha');

  const CardBackdrop([this._file]);

  final String? _file;

  /// The photograph, or null for the two that are drawn.
  String? get asset => _file == null ? null : 'assets/images/$_file.webp';

  /// Dark letters on a light ground.
  bool get light => this == marble;

  String label(AppLocalizations l10n) => switch (this) {
    cloth => l10n.bgCloth,
    marble => l10n.bgMarble,
    kaaba => l10n.bgKaaba,
    stars => l10n.bgStars,
    lanterns => l10n.bgLanterns,
    dunes => l10n.bgDunes,
    mist => l10n.bgMist,
    sea => l10n.bgSea,
    fajr => l10n.fajr,
    dhuhr => l10n.dhuhr,
    asr => l10n.asr,
    maghrib => l10n.maghrib,
    isha => l10n.isha,
  };
}
