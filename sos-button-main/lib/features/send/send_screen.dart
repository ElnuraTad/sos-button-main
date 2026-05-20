import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../data/models/contact.dart';
import '../../services/sos_service.dart';

const _kgEmergencyNumber = '112';

class SendScreen extends ConsumerStatefulWidget {
  const SendScreen({super.key});
  @override
  ConsumerState<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends ConsumerState<SendScreen> {
  SosPayload? _payload;
  bool _loading = true;
  String? _err;
  String? _recordingPath;
  bool _sirenOn = false;
  final Set<String> _completed = {};

  @override
  void initState() {
    super.initState();
    _build();
  }

  Future<void> _build() async {
    final settings = ref.read(settingsProvider);
    final contacts = ref.read(contactsProvider);

    // Side-effects: audio recording, siren, strobe.
    if (settings.autoRecordAudio) {
      _recordingPath = await ref.read(audioRecorderProvider).start();
      if (_recordingPath != null) {
        ref.read(notificationsServiceProvider).showRecordingStatus(
              'Recording audio for evidence',
            );
      }
    }
    if (settings.siren || settings.flashlightStrobe) {
      _sirenOn = true;
      ref.read(sirenServiceProvider).start(
            sound: settings.siren,
            strobe: settings.flashlightStrobe,
          );
    }

    try {
      final p = await ref.read(sosServiceProvider).buildPayload(
            settings: settings,
            contacts: contacts,
          );
      if (!mounted) return;
      setState(() {
        _payload = p;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _err = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    // Stop side-effects when leaving.
    Future.microtask(() async {
      try {
        if (_recordingPath != null) {
          await ref.read(audioRecorderProvider).stop();
          ref.read(notificationsServiceProvider).cancelStatus();
        }
      } catch (_) {}
      try {
        if (_sirenOn) {
          await ref.read(sirenServiceProvider).stop();
        }
      } catch (_) {}
    });
    super.dispose();
  }

  void _markDone(String key) {
    setState(() => _completed.add(key));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final contacts = ref.watch(contactsProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.get('send_screen_title')),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (_recordingPath != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.danger,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(s.get('rec_indicator'),
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _err != null
              ? Center(child: Text(_err!))
              : _buildContent(s, contacts, settings),
    );
  }

  Widget _buildContent(S s, List<EmergencyContact> contacts, settings) {
    final p = _payload!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        _CallEmergencyButton(
          label: s.get('call_emergency'),
          onPressed: () =>
              ref.read(messagingServiceProvider).call(_kgEmergencyNumber),
        ),
        const SizedBox(height: 16),
        if (p.location == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              s.get('no_location'),
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      s.get('send_message_label'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        letterSpacing: 1,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: p.message));
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            duration: Duration(seconds: 1),
                            content: Text('Copied'),
                          ),
                        );
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.copy, size: 18, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(p.message, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        if (settings.channelWhatsApp)
          ...contacts.map(
            (c) => _ChannelTile(
              icon: Icons.chat_bubble,
              iconColor: const Color(0xFF25D366),
              title: '${s.get('open_whatsapp')} — ${c.name}',
              subtitle: c.phone,
              done: _completed.contains('whatsapp:${c.id}'),
              onTap: () async {
                final ok = await ref
                    .read(messagingServiceProvider)
                    .openWhatsApp(contact: c, message: p.message);
                if (ok) _markDone('whatsapp:${c.id}');
              },
            ),
          ),

        if (settings.channelTelegram)
          ...contacts.map(
            (c) => _ChannelTile(
              icon: Icons.send,
              iconColor: const Color(0xFF229ED9),
              title: '${s.get('open_telegram')} — ${c.name}',
              subtitle: c.telegramUsername != null && c.telegramUsername!.isNotEmpty
                  ? '@${c.telegramUsername}'
                  : c.phone,
              done: _completed.contains('telegram:${c.id}'),
              onTap: () async {
                final ok = await ref
                    .read(messagingServiceProvider)
                    .openTelegram(contact: c, message: p.message);
                if (ok) _markDone('telegram:${c.id}');
              },
            ),
          ),

        if (settings.channelSms)
          _ChannelTile(
            icon: Icons.sms,
            iconColor: const Color(0xFF34C759),
            title: s.get('open_sms'),
            subtitle: contacts.map((c) => c.name).join(', '),
            done: _completed.contains('sms'),
            onTap: () async {
              final ok = await ref.read(messagingServiceProvider).openSms(
                    contacts: contacts,
                    message: p.message,
                  );
              if (ok) _markDone('sms');
            },
          ),

        if (settings.channelEmail &&
            contacts.any((c) => (c.email ?? '').isNotEmpty))
          _ChannelTile(
            icon: Icons.email,
            iconColor: const Color(0xFFFF9500),
            title: s.get('open_email'),
            subtitle: contacts
                .map((c) => c.email)
                .whereType<String>()
                .where((e) => e.isNotEmpty)
                .join(', '),
            done: _completed.contains('email'),
            onTap: () async {
              final ok = await ref.read(messagingServiceProvider).openEmail(
                    contacts: contacts,
                    message: p.message,
                  );
              if (ok) _markDone('email');
            },
          ),

        if (settings.channelShare)
          _ChannelTile(
            icon: Icons.share,
            iconColor: AppColors.muted,
            title: s.get('open_share'),
            subtitle: '',
            done: _completed.contains('share'),
            onTap: () async {
              final ok = await ref
                  .read(messagingServiceProvider)
                  .shareToOthers(p.message);
              if (ok) _markDone('share');
            },
          ),
      ],
    );
  }
}

class _CallEmergencyButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _CallEmergencyButton({required this.label, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.danger,
        minimumSize: const Size.fromHeight(60),
      ),
      icon: const Icon(Icons.call, size: 22),
      label: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ChannelTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool done;
  final VoidCallback onTap;

  const _ChannelTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              if (done)
                const Icon(Icons.check_circle, color: AppColors.safe)
              else
                const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
