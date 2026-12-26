import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../services/pilgrim_store.dart';
import '../theme/app_themes.dart';
import '../widgets/my_contacts.dart';

/// What the "I'm lost" card says. Saved while typing, so nothing is lost when
/// the pilgrim is interrupted.
class LostCardEditor extends StatefulWidget {
  const LostCardEditor({super.key});

  @override
  State<LostCardEditor> createState() => _LostCardEditorState();
}

class _LostCardEditorState extends State<LostCardEditor> {
  final _hotel = TextEditingController();
  final _address = TextEditingController();
  final _hotelPhone = TextEditingController();
  final _name = TextEditingController();
  final _group = TextEditingController();
  bool _loaded = false;
  bool _hotelOnMap = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final card = await PilgrimStore.loadLostCard();
    final place = await PilgrimStore.loadPlace('hotel');
    if (!mounted) return;
    _hotel.text = card.hotel;
    _address.text = card.address;
    _hotelPhone.text = card.hotelPhone;
    _name.text = card.name;
    _group.text = card.group;
    setState(() {
      _loaded = true;
      _hotelOnMap = place != null;
    });
  }

  @override
  void dispose() {
    for (final c in [_hotel, _address, _hotelPhone, _name, _group]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save(String _) => PilgrimStore.saveLostCard(
        LostCard(
          hotel: _hotel.text.trim(),
          address: _address.text.trim(),
          hotelPhone: cleanPhone(_hotelPhone.text),
          name: _name.text.trim(),
          group: _group.text.trim(),
        ),
      );

  Widget _field(
    TextEditingController controller,
    String label, {
    bool phone = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        onChanged: _save,
        minLines: 1,
        maxLines: maxLines,
        keyboardType: phone ? TextInputType.phone : null,
        textDirection: phone ? TextDirection.ltr : null,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final hint = TextStyle(
      fontSize: 13,
      height: 1.5,
      color: tokens.textSecondary,
    );
    return Scaffold(
      backgroundColor: tokens.canvas,
      appBar: AppBar(
        backgroundColor: tokens.headerBg,
        foregroundColor: tokens.onHeader,
        surfaceTintColor: Colors.transparent,
        title: Text(
          l10n.lostCardEdit,
          style: const TextStyle(fontSize: 18.5, fontWeight: FontWeight.w800),
        ),
      ),
      body: !_loaded
          ? const SizedBox()
          : SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.lostCardEditHint, style: hint),
                    const SizedBox(height: 18),
                    _field(_hotel, l10n.lostCardHotel),
                    _field(_address, l10n.lostCardAddress, maxLines: 3),
                    _field(_hotelPhone, l10n.lostCardHotelPhone, phone: true),
                    _field(_name, l10n.lostCardName),
                    _field(_group, l10n.lostCardGroup),
                    if (!_hotelOnMap) ...[
                      Text(l10n.lostCardMapHint, style: hint),
                      const SizedBox(height: 14),
                    ],
                    const MyContacts(),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.lostCardShow),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
