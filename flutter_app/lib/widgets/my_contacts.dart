import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_lang.dart';
import '../services/pilgrim_store.dart';
import '../theme/app_themes.dart';
import '../theme/rafik_icons.dart';
import 'pilgrim_sheet.dart';

/// Opens the dialler with [number], or copies it where there is none.
Future<void> callNumber(BuildContext context, String number) {
  HapticFeedback.mediumImpact();
  return openOrCopy(
    context,
    Uri(scheme: 'tel', path: number),
    copy: number,
    copiedMessage: context.l10n.numberCopied(number),
  );
}

/// A name and a number that calls when tapped.
class NumberTile extends StatelessWidget {
  final String title;
  final String number;
  final VoidCallback? onDelete;

  const NumberTile({
    super.key,
    required this.title,
    required this.number,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return PilgrimCard(
      child: ListTile(
        onTap: () => callNumber(context, number),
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
            color: tokens.goldStrong,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onDelete != null)
              IconButton(
                tooltip: context.l10n.delete,
                icon: const Icon(RafikIcons.deleteOutline),
                onPressed: onDelete,
              ),
            IconButton.filled(
              tooltip: context.l10n.call,
              style: IconButton.styleFrom(backgroundColor: tokens.primary),
              icon: Icon(RafikIcons.call, color: tokens.onPrimary),
              onPressed: () => callNumber(context, number),
            ),
          ],
        ),
      ),
    );
  }
}

/// The pilgrim's own contacts, with adding and removing. The same list is on
/// the emergency sheet and on the "I'm lost" card.
class MyContacts extends StatefulWidget {
  const MyContacts({super.key});

  @override
  State<MyContacts> createState() => _MyContactsState();
}

class _MyContactsState extends State<MyContacts> {
  List<PersonalContact> _contacts = [];

  @override
  void initState() {
    super.initState();
    PilgrimStore.loadContacts().then((contacts) {
      if (mounted) setState(() => _contacts = contacts);
    });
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = Theme.of(context).extension<AppThemeTokens>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.myContacts,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: tokens.goldStrong,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.myContactsHint,
          style: TextStyle(fontSize: 12.5, color: tokens.textSecondary),
        ),
        const SizedBox(height: 10),
        for (final contact in _contacts)
          NumberTile(
            title: contact.name,
            number: contact.phone,
            onDelete: () => _removeContact(contact),
          ),
        OutlinedButton.icon(
          onPressed: _addContact,
          icon: const Icon(RafikIcons.personAdd),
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
    final phone = cleanPhone(_phone.text);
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
