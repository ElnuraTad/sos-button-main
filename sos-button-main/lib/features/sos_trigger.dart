import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

import '../core/providers.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'send/send_screen.dart';

/// Shared trigger flow used by the home button, shake, voice safe-word, and the
/// safe-timer expiry. Shows the cancel countdown, then navigates to SendScreen.
Future<void> triggerSos(BuildContext context, WidgetRef ref,
    {bool skipCountdown = false}) async {
  final contacts = ref.read(contactsProvider);
  final settings = ref.read(settingsProvider);
  final s = S.of(context);

  if (contacts.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.get('no_contacts'))),
    );
    return;
  }

  HapticFeedback.heavyImpact();

  bool go = true;
  if (!skipCountdown) {
    go = await _showCountdown(context, seconds: settings.countdownSeconds);
  }
  if (go && context.mounted) {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SendScreen()),
    );
  }
}

Future<bool> _showCountdown(BuildContext context, {required int seconds}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: AppColors.dangerDark.withValues(alpha: 0.9),
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (_, _, _) => _CountdownDialog(seconds: seconds),
  );
  return result ?? false;
}

class _CountdownDialog extends StatefulWidget {
  final int seconds;
  const _CountdownDialog({required this.seconds});
  @override
  State<_CountdownDialog> createState() => _CountdownDialogState();
}

class _CountdownDialogState extends State<_CountdownDialog> {
  late int _remaining;
  Timer? _timer;
  int _lastVibrated = -1;

  @override
  void initState() {
    super.initState();
    _remaining = widget.seconds;
    _maybeVibrate();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _remaining--);
      _maybeVibrate();
      if (_remaining <= 0) {
        t.cancel();
        Navigator.of(context).pop(true);
      }
    });
  }

  Future<void> _maybeVibrate() async {
    if (_remaining == _lastVibrated) return;
    _lastVibrated = _remaining;
    HapticFeedback.heavyImpact();
    final has = await Vibration.hasVibrator();
    if (has == true) {
      Vibration.vibrate(duration: 200);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                s.get('home_sending').replaceAll('{n}', '$_remaining'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  '$_remaining',
                  style: const TextStyle(
                    fontSize: 160,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.dangerDark,
                  minimumSize: const Size.fromHeight(64),
                ),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  s.get('cancel').toUpperCase(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
