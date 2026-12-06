import 'package:flutter/foundation.dart';

import '../l10n/app_lang.dart';

typedef Label = String Function(AppLocalizations l10n);

class ChecklistItem {
  /// Stored when ticked, so it must never change.
  final String id;
  final Label label;
  final bool opensNusuk;

  const ChecklistItem(this.id, this.label, {this.opensNusuk = false});
}

class ChecklistGroup {
  final Label title;
  final List<ChecklistItem> items;

  const ChecklistGroup(this.title, this.items);
}

/// Practical preparation only: no religious rulings belong in this list.
final List<ChecklistGroup> kChecklist = [
  ChecklistGroup((l) => l.checklistDocuments, [
    ChecklistItem('passport', (l) => l.itemPassport),
    ChecklistItem('visa', (l) => l.itemVisa),
    ChecklistItem('copies', (l) => l.itemCopies),
    ChecklistItem('vaccines', (l) => l.itemVaccines),
    ChecklistItem('booking', (l) => l.itemBooking),
  ]),
  ChecklistGroup((l) => l.checklistClothing, [
    ChecklistItem('ihram', (l) => l.itemIhram),
    ChecklistItem('clothes', (l) => l.itemClothes),
    ChecklistItem('footwear', (l) => l.itemFootwear),
    ChecklistItem('beltbag', (l) => l.itemBeltBag),
    ChecklistItem('unscented', (l) => l.itemUnscented),
  ]),
  ChecklistGroup((l) => l.checklistHealth, [
    ChecklistItem('medicines', (l) => l.itemMedicines),
    ChecklistItem('firstaid', (l) => l.itemFirstAid),
    ChecklistItem('bottle', (l) => l.itemBottle),
    ChecklistItem('sun', (l) => l.itemSun),
  ]),
  ChecklistGroup((l) => l.checklistPhoneMoney, [
    ChecklistItem('sim', (l) => l.itemSim),
    ChecklistItem('charger', (l) => l.itemCharger),
    ChecklistItem('money', (l) => l.itemMoney),
    ChecklistItem('offline', (l) => l.itemOfflineAudio),
  ]),
  ChecklistGroup((l) => l.checklistBeforeTravel, [
    ChecklistItem('rawdah', (l) => l.itemRawdah, opensNusuk: true),
    ChecklistItem('learn', (l) => l.itemLearnSteps),
    ChecklistItem('contacts', (l) => l.itemContacts),
    ChecklistItem('family', (l) => l.itemFamily),
  ]),
];

/// The official Nusuk app, in the store that suits the device.
Uri nusukUri() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return Uri.parse(
        'https://play.google.com/store/apps/details?id=com.moh.nusukapp');
  }
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    return Uri.parse('https://apps.apple.com/app/id6469515422');
  }
  return Uri.parse('https://www.nusuk.sa');
}

class EmergencyNumber {
  final String number;
  final Label label;

  const EmergencyNumber(this.number, this.label);
}

/// Saudi numbers, checked 5 December 2026 against:
/// 911 spa.gov.sa (Makkah, Madinah, Riyadh and Eastern regions);
/// 997 Saudi Red Crescent Authority; 998 and 999 my.gov.sa; 937 moh.gov.sa;
/// 1966 and 920002814 spa.gov.sa/en/N2330668.
/// Check them again before each Hajj season.
final List<EmergencyNumber> kEmergencyNumbers = [
  EmergencyNumber('911', (l) => l.numberUnified),
  EmergencyNumber('997', (l) => l.numberAmbulance),
  EmergencyNumber('998', (l) => l.numberCivilDefense),
  EmergencyNumber('999', (l) => l.numberPolice),
  EmergencyNumber('937', (l) => l.numberHealth),
  EmergencyNumber('1966', (l) => l.numberPilgrimCare),
  EmergencyNumber('+966920002814', (l) => l.numberPilgrimCareAbroad),
];
