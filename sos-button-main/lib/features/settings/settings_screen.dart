import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models/contact.dart';
import '../../services/sos_service.dart';
import '../contacts/contact_form.dart';
import '../premium/paywall_screen.dart';
import '../stealth/calculator_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.watch(settingsProvider);
    final contacts = ref.watch(contactsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.get('settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // Premium banner
          _PremiumBanner(isActive: settings.premiumActive),
          const SizedBox(height: 16),

          _SectionTitle(s.get('language')),
          Card(
            child: Column(
              children: AppLang.values.map((l) {
                return RadioListTile<String>(
                  value: l.code,
                  // ignore: deprecated_member_use
                  groupValue: settings.langCode,
                  title: Text(l.nativeName),
                  activeColor: AppColors.danger,
                  // ignore: deprecated_member_use
                  onChanged: (v) {
                    if (v != null) {
                      ref.read(settingsProvider.notifier).setLanguage(v);
                    }
                  },
                  controlAffinity: ListTileControlAffinity.trailing,
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          _SectionTitle(s.get('contacts')),
          Card(
            child: Column(
              children: [
                if (contacts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      s.get('no_contacts'),
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  )
                else
                  ...contacts.map((c) => _ContactRow(contact: c)),
                const Divider(height: 1, color: AppColors.bg),
                ListTile(
                  leading: const Icon(Icons.add, color: AppColors.danger),
                  title: Text(s.get('add_contact')),
                  onTap: () => ContactFormSheet.show(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionTitle(s.get('channels')),
          Card(
            child: Column(
              children: [
                _channelTile(ref, s, SosChannel.whatsapp, settings.channelWhatsApp),
                _channelTile(ref, s, SosChannel.telegram, settings.channelTelegram),
                _channelTile(ref, s, SosChannel.sms, settings.channelSms),
                _channelTile(ref, s, SosChannel.email, settings.channelEmail),
                _channelTile(ref, s, SosChannel.share, settings.channelShare),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionTitle(s.get('triggers')),
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: Text(s.get('shake_trigger')),
                  subtitle: Text(s.get('shake_trigger_desc'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                  value: settings.shakeTrigger,
                  activeThumbColor: AppColors.danger,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setShake(v),
                ),
                SwitchListTile.adaptive(
                  title: Text(s.get('voice_safeword')),
                  subtitle: Text(s.get('voice_safeword_desc'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                  value: settings.voiceSafeword,
                  activeThumbColor: AppColors.danger,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setVoiceSafeword(v),
                ),
                if (settings.voiceSafeword)
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: TextFormField(
                      initialValue: settings.safeword,
                      decoration: InputDecoration(
                        labelText: s.get('voice_set_word'),
                        hintText: s.get('voice_word_hint'),
                      ),
                      onChanged: (v) =>
                          ref.read(settingsProvider.notifier).setSafeword(v),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionTitle(s.get('safety_tools')),
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: Text(s.get('auto_record_audio')),
                  subtitle: Text(s.get('auto_record_desc'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                  value: settings.autoRecordAudio,
                  activeThumbColor: AppColors.danger,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setAutoRecord(v),
                ),
                SwitchListTile.adaptive(
                  title: Text(s.get('siren')),
                  subtitle: Text(s.get('siren_desc'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                  value: settings.siren,
                  activeThumbColor: AppColors.danger,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setSiren(v),
                ),
                SwitchListTile.adaptive(
                  title: Text(s.get('flashlight_strobe')),
                  subtitle: Text(s.get('flashlight_strobe_desc'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                  value: settings.flashlightStrobe,
                  activeThumbColor: AppColors.danger,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setFlashlight(v),
                ),
                SwitchListTile.adaptive(
                  title: Text(s.get('attach_battery')),
                  subtitle: Text(s.get('attach_battery_desc'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                  value: settings.attachBattery,
                  activeThumbColor: AppColors.danger,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setAttachBattery(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionTitle(s.get('stealth_section')),
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: Text(s.get('stealth_enable')),
                  subtitle: Text(s.get('stealth_enable_desc'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                  value: settings.stealthMode,
                  activeThumbColor: AppColors.danger,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setStealthMode(v),
                ),
                ListTile(
                  title: Text(s.get('stealth_unlock_code')),
                  subtitle: Text(s.get('stealth_unlock_desc'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                  trailing: Text(
                    settings.stealthUnlockCode,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  onTap: () => _editCode(
                    context,
                    ref,
                    label: s.get('stealth_unlock_code'),
                    value: settings.stealthUnlockCode,
                    onSet: (v) => ref
                        .read(settingsProvider.notifier)
                        .setStealthUnlockCode(v),
                  ),
                ),
                ListTile(
                  title: Text(s.get('stealth_panic_code')),
                  subtitle: Text(s.get('stealth_panic_desc'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                  trailing: Text(
                    settings.stealthPanicCode,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  onTap: () => _editCode(
                    context,
                    ref,
                    label: s.get('stealth_panic_code'),
                    value: settings.stealthPanicCode,
                    onSet: (v) => ref
                        .read(settingsProvider.notifier)
                        .setStealthPanicCode(v),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.calculate_outlined,
                      color: AppColors.muted),
                  title: Text(s.get('open_calculator_demo')),
                  trailing: const Icon(Icons.chevron_right,
                      color: AppColors.muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CalculatorScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _SectionTitle(s.get('message_template')),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: TextFormField(
                initialValue: settings.messageTemplate,
                maxLines: 3,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Use {url} for the maps link',
                ),
                onChanged: (v) =>
                    ref.read(settingsProvider.notifier).setMessageTemplate(v),
              ),
            ),
          ),
          const SizedBox(height: 24),

          _SectionTitle(s.get('about')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                s.get('about_body'),
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editCode(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required String value,
    required void Function(String) onSet,
  }) async {
    final s = S.of(context);
    final c = TextEditingController(text: value);
    final newVal = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(label),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          autofocus: true,
          maxLength: 8,
          decoration: const InputDecoration(hintText: 'digits only'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.get('cancel')),
          ),
          FilledButton(
            onPressed: () {
              final v = c.text.replaceAll(RegExp(r'[^0-9]'), '');
              if (v.isEmpty) return;
              Navigator.pop(context, v);
            },
            child: Text(s.get('save')),
          ),
        ],
      ),
    );
    if (newVal != null) onSet(newVal);
  }

  Widget _channelTile(WidgetRef ref, S s, SosChannel ch, bool on) {
    final label = switch (ch) {
      SosChannel.whatsapp => s.get('channel_whatsapp'),
      SosChannel.telegram => s.get('channel_telegram'),
      SosChannel.sms => s.get('channel_sms'),
      SosChannel.email => s.get('channel_email'),
      SosChannel.share => s.get('channel_share'),
    };
    return SwitchListTile.adaptive(
      title: Text(label),
      value: on,
      activeThumbColor: AppColors.danger,
      onChanged: (v) =>
          ref.read(settingsProvider.notifier).setChannel(ch, v),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
        ),
      );
}

class _PremiumBanner extends StatelessWidget {
  final bool isActive;
  const _PremiumBanner({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isActive
                ? const [Color(0xFF1F4D2E), AppColors.safe]
                : const [AppColors.dangerDark, AppColors.danger],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              isActive ? Icons.verified : Icons.bolt,
              color: Colors.white,
              size: 32,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isActive ? s.get('premium_active') : s.get('premium_get'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isActive
                        ? s.get('premium_active_desc')
                        : s.get('premium_promo'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends ConsumerWidget {
  final EmergencyContact contact;
  const _ContactRow({required this.contact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    return Dismissible(
      key: ValueKey(contact.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: AppColors.card,
                title: Text(s.get('confirm_delete')),
                content: Text(contact.name),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(s.get('cancel')),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(
                      s.get('delete'),
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (_) => ref.read(contactsProvider.notifier).delete(contact.id),
      background: Container(
        color: AppColors.danger,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: ListTile(
        title: Text(contact.name),
        subtitle: Text(contact.phone),
        trailing: const Icon(Icons.edit, size: 18, color: AppColors.muted),
        onTap: () => ContactFormSheet.show(context, existing: contact),
      ),
    );
  }
}
