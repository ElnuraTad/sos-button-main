import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../send/send_screen.dart';

class VoiceArmScreen extends ConsumerStatefulWidget {
  const VoiceArmScreen({super.key});
  @override
  ConsumerState<VoiceArmScreen> createState() => _VoiceArmScreenState();
}

class _VoiceArmScreenState extends ConsumerState<VoiceArmScreen> {
  final _speech = stt.SpeechToText();
  bool _initialized = false;
  bool _listening = false;
  String _heard = '';
  bool _triggered = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final ok = await _speech.initialize(
      onStatus: (status) {
        if (mounted) {
          setState(() => _listening = status == 'listening');
        }
        // speech_to_text auto-stops after silence — keep restarting while armed
        if (mounted && !_triggered && _initialized && status == 'notListening') {
          Future.delayed(const Duration(milliseconds: 200), _start);
        }
      },
      onError: (_) {
        if (mounted && !_triggered && _initialized) {
          Future.delayed(const Duration(milliseconds: 400), _start);
        }
      },
    );
    if (!mounted) return;
    setState(() => _initialized = ok);
    if (ok) _start();
  }

  Future<void> _start() async {
    if (_triggered) return;
    final word = ref.read(settingsProvider).safeword.toLowerCase();
    await _speech.listen(
      onResult: (r) {
        final text = r.recognizedWords.toLowerCase();
        if (mounted) setState(() => _heard = r.recognizedWords);
        if (text.contains(word) && !_triggered) {
          _triggered = true;
          _speech.stop();
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const SendScreen()),
            );
          }
        }
      },
      listenFor: const Duration(seconds: 30),
      partialResults: true,
    );
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final word = ref.watch(settingsProvider).safeword;
    return Scaffold(
      appBar: AppBar(title: Text(s.get('voice_safeword'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            children: [
              const Spacer(),
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _listening
                      ? AppColors.danger.withValues(alpha: 0.2)
                      : AppColors.card,
                ),
                alignment: Alignment.center,
                child: Icon(
                  _listening ? Icons.mic : Icons.mic_off,
                  color: _listening ? AppColors.danger : AppColors.muted,
                  size: 72,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _listening ? s.get('voice_listening') : s.get('voice_listen_now'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(s.get('voice_set_word'),
                          style: const TextStyle(
                              color: AppColors.muted, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(
                        word,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_heard.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _heard,
                    style: const TextStyle(color: AppColors.muted),
                    textAlign: TextAlign.center,
                  ),
                ),
              const Spacer(),
              if (!_initialized)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    s.get('permissions_required'),
                    style: const TextStyle(color: AppColors.muted),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
