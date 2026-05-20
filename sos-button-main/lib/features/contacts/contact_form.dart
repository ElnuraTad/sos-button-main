import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models/contact.dart';

class ContactFormSheet extends ConsumerStatefulWidget {
  final EmergencyContact? existing;
  const ContactFormSheet({super.key, this.existing});

  static Future<void> show(BuildContext context, {EmergencyContact? existing}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: ContactFormSheet(existing: existing),
      ),
    );
  }

  @override
  ConsumerState<ContactFormSheet> createState() => _ContactFormSheetState();
}

class _ContactFormSheetState extends ConsumerState<ContactFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _telegram;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _phone = TextEditingController(text: e?.phone ?? '');
    _email = TextEditingController(text: e?.email ?? '');
    _telegram = TextEditingController(text: e?.telegramUsername ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _telegram.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.existing;
    final c = existing != null
        ? existing.copyWith(
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            email: _email.text.trim(),
            telegramUsername: _telegram.text.trim(),
          )
        : EmergencyContact.create(
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            email: _email.text.trim(),
            telegramUsername: _telegram.text.trim(),
          );
    await ref.read(contactsProvider.notifier).upsert(c);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.muted.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              widget.existing == null ? s.get('add_contact') : s.get('edit'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: s.get('name')),
              validator: (v) => (v ?? '').trim().isEmpty ? '—' : null,
              autofocus: true,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: s.get('phone'),
                hintText: s.get('phone_hint'),
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return '—';
                final digits = t.replaceAll(RegExp(r'[^0-9]'), '');
                if (digits.length < 7) return '—';
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: s.get('email')),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _telegram,
              decoration: InputDecoration(
                labelText: s.get('telegram'),
                hintText: s.get('telegram_hint'),
                prefixText: '@',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: Text(s.get('save'))),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.get('cancel')),
            ),
          ],
        ),
      ),
    );
  }
}
