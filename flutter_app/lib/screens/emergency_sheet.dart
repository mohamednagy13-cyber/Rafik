import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../models/pilgrim_tools_data.dart';
import '../services/pilgrim_store.dart';
import '../theme/app_themes.dart';
import '../widgets/pilgrim_sheet.dart';

/// Official numbers (built in, so they work offline) and the pilgrim's own.
class EmergencySheet extends StatefulWidget {
  const EmergencySheet({super.key});

  @override
  State<EmergencySheet> createState() => _EmergencySheetState();
}

class _EmergencySheetState extends State<EmergencySheet> {
  List<PersonalContact> _contacts = [];

  @override
  void initState() {
    super.initState();
    PilgrimStore.loadContacts().then((contacts) {
      if (mounted) setState(() => _contacts = contacts);
    });
  }

  Future<void> _call(String number) {
    HapticFeedback.mediumImpact();
    return openOrCopy(
      context,
      Uri(scheme: 'tel', path: number),
      copy: number,
      copiedMessage: context.l10n.numberCopied(number),
    );
  }

  Future<void> _addContact() async {
    final added = await showDialog<PersonalContact>(
      context: context,
      builder: (_) => const _ContactDialog(),
    );
    if (added == null || !mounted) return;
    setState(() => _contacts = [..._contacts, added]);
    await PilgrimStore.saveContacts(_contacts);
  }

  Future<void> _removeContact(PersonalContact contact) async {
    final sure = await confirmAction(
      context,
      message: context.l10n.contactDeleteQuestion(contact.name),
      action: context.l10n.delete,
    );
    if (!sure || !mounted) return;
    setState(() => _contacts = [..._contacts]..remove(contact));
    await PilgrimStore.saveContacts(_contacts);
  }

  Widget _numberTile(
    AppThemeTokens tokens, {
    required String title,
    required String number,
    VoidCallback? onDelete,
  }) {
    return PilgrimCard(
      child: ListTile(
        onTap: () => _call(number),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
          ),
        ),
        subtitle: Text(
          number,
          textDirection: TextDirection.ltr,
          textAlign: Directionality.of(context) == TextDirection.rtl
              ? TextAlign.right
              : TextAlign.left,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: tokens.emerald,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onDelete != null)
              IconButton(
                tooltip: context.l10n.delete,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: onDelete,
              ),
            IconButton.filled(
              tooltip: context.l10n.call,
              style: IconButton.styleFrom(backgroundColor: tokens.emerald),
              icon: const Icon(Icons.call_rounded, color: Colors.white),
              onPressed: () => _call(number),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    final heading = TextStyle(
      fontWeight: FontWeight.w800,
      color: tokens.goldStrong,
    );

    return PilgrimSheet(
      title: l10n.emergencyTitle,
      icon: Icons.emergency_rounded,
      children: [
        Text(
          l10n.emergencyInsideSaudi,
          style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
        ),
        const SizedBox(height: 10),
        for (final entry in kEmergencyNumbers)
          _numberTile(tokens, title: entry.label(l10n), number: entry.number),
        const SizedBox(height: 8),
        Text(l10n.myContacts, style: heading),
        const SizedBox(height: 4),
        Text(
          l10n.myContactsHint,
          style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
        ),
        const SizedBox(height: 10),
        for (final contact in _contacts)
          _numberTile(
            tokens,
            title: contact.name,
            number: contact.phone,
            onDelete: () => _removeContact(contact),
          ),
        OutlinedButton.icon(
          onPressed: _addContact,
          icon: const Icon(Icons.person_add_alt_rounded),
          label: Text(l10n.addContact),
        ),
      ],
    );
  }
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog();

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final phone = _phone.text.replaceAll(RegExp(r'[^0-9+]'), '');
    if (name.isEmpty || phone.isEmpty) return;
    Navigator.pop(context, PersonalContact(name: name, phone: phone));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.addContact),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.contactName),
            ),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(labelText: l10n.contactPhone),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
