import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show Bidi;

import '../l10n/app_lang.dart';
import '../services/pilgrim_store.dart';
import '../theme/rafik_icons.dart';
import '../widgets/my_contacts.dart';
import '../widgets/pilgrim_sheet.dart';
import 'lost_card_editor.dart';

// The card is read by a stranger, often in full sun, so it keeps these colors
// in every theme.
const _cloth = Color(0xFF17130D);
const _ink = Color(0xFF17130D);
const _quiet = Color(0xFF564D3F);
const _seam = Color(0xFFD3C7B0);

/// The pilgrim hands this over to someone who can help. Always in Arabic,
/// whatever the app's language; only the pilgrim's own controls are translated.
class LostCardScreen extends StatefulWidget {
  const LostCardScreen({super.key});

  @override
  State<LostCardScreen> createState() => _LostCardScreenState();
}

class _LostCardScreenState extends State<LostCardScreen> {
  LostCard _card = const LostCard();
  List<PersonalContact> _contacts = [];
  SavedPlace? _hotelPlace;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final card = await PilgrimStore.loadLostCard();
    final contacts = await PilgrimStore.loadContacts();
    final place = await PilgrimStore.loadPlace('hotel');
    if (!mounted) return;
    setState(() {
      _card = card;
      _contacts = contacts;
      _hotelPlace = place;
      _loaded = true;
    });
  }

  Future<void> _edit() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LostCardEditor()),
    );
    await _load();
  }

  Future<void> _openMap(SavedPlace place) {
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1'
        '&destination=${place.lat.toStringAsFixed(6)},'
        '${place.lng.toStringAsFixed(6)}');
    return openOrCopy(
      context,
      uri,
      copy: uri.toString(),
      copiedMessage: context.l10n.placeCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hotelKnown = _card.hotel.isNotEmpty ||
        _card.address.isNotEmpty ||
        _card.hotelPhone.isNotEmpty ||
        _hotelPlace != null;
    final language = switch (context.appLang) {
      AppLang.ar => null,
      AppLang.en => 'الإنجليزية',
      AppLang.ur => 'الأردية',
      AppLang.id => 'الإندونيسية',
      AppLang.tr => 'التركية',
      AppLang.fr => 'الفرنسية',
      AppLang.bn => 'البنغالية',
      AppLang.hi => 'الهندية',
      AppLang.ms => 'الملايوية',
    };
    final ar = AppLang.ar.l10n;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            _header(context),
            Expanded(
              child: !_loaded
                  ? const SizedBox()
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                          20, 4, 20, 24 + MediaQuery.paddingOf(context).bottom),
                      children: [
                        if (!hotelKnown || _contacts.isEmpty) _fillIn(context),
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (hotelKnown)
                                _section('أسكن في هذا الفندق', [
                                  _typed(_card.hotel, 30, FontWeight.w800),
                                  _typed(_card.address, 20, FontWeight.w600),
                                  if (_card.hotelPhone.isNotEmpty)
                                    _call('هاتف الفندق', _card.hotelPhone),
                                  if (_hotelPlace case final place?)
                                    _action(
                                      RafikIcons.map,
                                      'الطريق إلى الفندق على الخريطة',
                                      () => _openMap(place),
                                    ),
                                ]),
                              if (_contacts.isNotEmpty)
                                _section('أرجو الاتصال بأحد هؤلاء', [
                                  for (final c in _contacts)
                                    _call(c.name, c.phone),
                                ]),
                              if (_card.name.isNotEmpty)
                                _section('اسمي', [
                                  _typed(_card.name, 24, FontWeight.w800),
                                ]),
                              if (_card.group.isNotEmpty)
                                _section('حملتي أو مجموعتي', [
                                  _typed(_card.group, 24, FontWeight.w800),
                                ]),
                              if (language != null)
                                _section('لغتي', [
                                  _typed(language, 24, FontWeight.w800),
                                ]),
                              _section('أرقام رسمية للمساعدة', [
                                _call(ar.numberUnified, '911'),
                                _call(ar.numberPilgrimCare, '1966'),
                              ], last: true),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _cloth,
        border: Border(bottom: BorderSide(color: Color(0xFFCFA45A), width: 5)),
      ),
      padding: EdgeInsets.fromLTRB(
          8, MediaQuery.paddingOf(context).top + 4, 8, 14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: l10n.close,
                color: Colors.white,
                icon: const Icon(RafikIcons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const Spacer(),
              IconButton(
                tooltip: l10n.lostCardEdit,
                color: Colors.white,
                icon: const Icon(RafikIcons.edit),
                onPressed: _edit,
              ),
            ],
          ),
          const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'ضللت الطريق',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 54,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const Text(
            'أرجو مساعدتي',
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              height: 1.4,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
            child: Text(
              l10n.lostCardMeaning,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Color(0xFFEFDDB4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// For the pilgrim, so in their own language.
  Widget _fillIn(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F0E5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.lostCardEmpty,
            style: const TextStyle(fontSize: 14, height: 1.5, color: _ink),
          ),
          const SizedBox(height: 10),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _cloth,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _edit,
            child: Text(l10n.lostCardFill),
          ),
        ],
      ),
    );
  }

  Widget _section(String heading, List<Widget> children, {bool last = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: last
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: _seam)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            heading,
            style: const TextStyle(
              fontSize: 17,
              height: 1.5,
              fontWeight: FontWeight.w700,
              color: _quiet,
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  /// What the pilgrim typed, in either script, on the card's right edge.
  Widget _typed(String text, double size, FontWeight weight) {
    if (text.isEmpty) return const SizedBox();
    return Text(
      text,
      textDirection: Bidi.detectRtlDirectionality(text)
          ? TextDirection.rtl
          : TextDirection.ltr,
      textAlign: TextAlign.right,
      style: TextStyle(
        fontSize: size,
        height: 1.4,
        fontWeight: weight,
        color: _ink,
      ),
    );
  }

  Widget _call(String name, String number) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        color: _cloth,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => callNumber(context, number),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.4,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          number,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 24,
                            height: 1.3,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(RafikIcons.call, size: 30, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: _cloth,
          side: const BorderSide(color: _cloth, width: 1.6),
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(
            fontFamily: 'NotoSansArabic',
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
