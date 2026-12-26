import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A spot the pilgrim wants to find again. Stored on this device only.
class SavedPlace {
  final double lat;
  final double lng;
  final double accuracyMeters;

  const SavedPlace({
    required this.lat,
    required this.lng,
    required this.accuracyMeters,
  });

  Map<String, dynamic> toJson() =>
      {'lat': lat, 'lng': lng, 'accuracy': accuracyMeters};

  static SavedPlace? fromJson(Object? json) {
    if (json is! Map) return null;
    final lat = json['lat'], lng = json['lng'], accuracy = json['accuracy'];
    if (lat is! num || lng is! num) return null;
    return SavedPlace(
      lat: lat.toDouble(),
      lng: lng.toDouble(),
      accuracyMeters: accuracy is num ? accuracy.toDouble() : 0,
    );
  }
}

/// The pilgrim's own group leader, relative, embassy and so on.
class PersonalContact {
  final String name;
  final String phone;

  const PersonalContact({required this.name, required this.phone});

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};
}

/// A phone number as the dialler takes it. Arabic and Urdu keyboards type their
/// own digits, which it does not know.
String cleanPhone(String typed) => typed
    .replaceAllMapped(
      RegExp('[\u0660-\u0669\u06F0-\u06F9]'),
      (m) => '${m[0]!.codeUnitAt(0) & 0xF}',
    )
    .replaceAll(RegExp('[^0-9+]'), '');

/// What the "I'm lost" card says about the pilgrim, as they typed it.
class LostCard {
  final String name;
  final String group;
  final String hotel;
  final String address;
  final String hotelPhone;

  const LostCard({
    this.name = '',
    this.group = '',
    this.hotel = '',
    this.address = '',
    this.hotelPhone = '',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'group': group,
        'hotel': hotel,
        'address': address,
        'hotelPhone': hotelPhone,
      };

  factory LostCard.fromJson(Object? json) {
    String text(String key) {
      final value = json is Map ? json[key] : null;
      return value is String ? value : '';
    }

    return LostCard(
      name: text('name'),
      group: text('group'),
      hotel: text('hotel'),
      address: text('address'),
      hotelPhone: text('hotelPhone'),
    );
  }
}

/// Local storage for the checklist, saved places, contacts and the lost card.
class PilgrimStore {
  static const _checklistKey = 'pilgrim_checklist_v1';
  static const _contactsKey = 'pilgrim_contacts_v1';
  static const _lostCardKey = 'pilgrim_lost_card_v1';
  static String _placeKey(String id) => 'pilgrim_place_${id}_v1';

  static Future<Set<String>> loadChecklist() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_checklistKey) ?? []).toSet();
  }

  static Future<void> saveChecklist(Set<String> done) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_checklistKey, done.toList());
  }

  static Object? _decode(String? raw) {
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return null;
    }
  }

  static Future<SavedPlace?> loadPlace(String id) async {
    final prefs = await SharedPreferences.getInstance();
    return SavedPlace.fromJson(_decode(prefs.getString(_placeKey(id))));
  }

  static Future<void> savePlace(String id, SavedPlace? place) async {
    final prefs = await SharedPreferences.getInstance();
    if (place == null) {
      await prefs.remove(_placeKey(id));
    } else {
      await prefs.setString(_placeKey(id), jsonEncode(place.toJson()));
    }
  }

  static Future<LostCard> loadLostCard() async {
    final prefs = await SharedPreferences.getInstance();
    return LostCard.fromJson(_decode(prefs.getString(_lostCardKey)));
  }

  static Future<void> saveLostCard(LostCard card) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lostCardKey, jsonEncode(card.toJson()));
  }

  static Future<List<PersonalContact>> loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final json = _decode(prefs.getString(_contactsKey));
    if (json is! List) return [];
    return [
      for (final item in json)
        if (item is Map && item['phone'] is String)
          PersonalContact(
            name: '${item['name'] ?? ''}',
            phone: item['phone'] as String,
          ),
    ];
  }

  static Future<void> saveContacts(List<PersonalContact> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _contactsKey,
      jsonEncode([for (final c in contacts) c.toJson()]),
    );
  }
}
