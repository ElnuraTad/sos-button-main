import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

import '../../core/providers.dart';

/// Fake incoming call. Looks and feels like Android's stock dialer:
/// - Picks a random emergency contact (or falls back to "Mom" + masked number)
/// - Plays a looping ringtone
/// - Vibrates with Android's classic long-short-short pattern
/// - Slide-up to answer, slide-down to decline
/// - Pulsing avatar, big white-on-dark text
class FakeCallScreen extends ConsumerStatefulWidget {
  const FakeCallScreen({super.key});
  @override
  ConsumerState<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends ConsumerState<FakeCallScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  final _player = AudioPlayer();
  Timer? _vibTimer;
  bool _accepted = false;
  Duration _elapsed = Duration.zero;
  Timer? _ticker;

  late final String _displayName;
  late final String _displayNumber;
  late final String _carrier;
  late final Color _avatarTint;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Pick a random saved contact for verisimilitude.
    final contacts = ref.read(contactsProvider);
    if (contacts.isNotEmpty) {
      final c = contacts[Random().nextInt(contacts.length)];
      _displayName = c.name;
      _displayNumber = _maskNumber(c.phone);
    } else {
      _displayName = 'Mom';
      _displayNumber = '+996 555 ••• •••';
    }
    _carrier = const ['Beeline KG', 'O!', 'MegaCom'][Random().nextInt(3)];
    _avatarTint = _stableColor(_displayName);

    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);

    // Loop ringtone (volume tuned so emulator/phone speakers don't blast).
    Future.microtask(() async {
      try {
        await _player.setReleaseMode(ReleaseMode.loop);
        await _player.play(AssetSource('ringtone.wav'), volume: 0.7);
      } catch (_) {}
    });

    // Android-style ring vibration: 1.0s on, 1.0s off (the "ring-ring" cadence).
    _vibTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (await Vibration.hasVibrator() == true) {
        Vibration.vibrate(
          pattern: [0, 800, 200, 800],
          intensities: [0, 200, 0, 200],
        );
      }
    });
  }

  String _maskNumber(String n) {
    final digits = n.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.length < 6) return n;
    final visible = digits.substring(0, digits.length - 4);
    return '$visible ••••';
  }

  Color _stableColor(String name) {
    final palette = [
      const Color(0xFFE57373),
      const Color(0xFF64B5F6),
      const Color(0xFF81C784),
      const Color(0xFFBA68C8),
      const Color(0xFFFFB74D),
      const Color(0xFF4DB6AC),
    ];
    return palette[name.codeUnits.fold(0, (a, b) => a + b) % palette.length];
  }

  Future<void> _accept() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _accepted = true;
    });
    _vibTimer?.cancel();
    try {
      await _player.stop();
    } catch (_) {}
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  Future<void> _hangup() async {
    HapticFeedback.lightImpact();
    _ticker?.cancel();
    _vibTimer?.cancel();
    try {
      await _player.stop();
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _vibTimer?.cancel();
    _ticker?.cancel();
    _pulse.dispose();
    _player.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A1F), Color(0xFF000000)],
          ),
        ),
        child: SafeArea(
          child: _accepted ? _activeCallView() : _incomingView(),
        ),
      ),
    );
  }

  // ─── INCOMING ─────────────────────────────────────────────────────────────

  Widget _incomingView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 16),
        Text(
          'Incoming call · $_carrier',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 13,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 60),
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, child) {
            final t = _pulse.value;
            return SizedBox(
              width: 220,
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // outer pulse ring
                  Container(
                    width: 200 + 30 * t,
                    height: 200 + 30 * t,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _avatarTint.withValues(alpha: 0.20 * (1 - t)),
                    ),
                  ),
                  child!,
                ],
              ),
            );
          },
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _avatarTint,
                  _avatarTint.withValues(alpha: 0.55),
                ],
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              _displayName.isNotEmpty ? _displayName[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 64,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          _displayName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _displayNumber,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 16,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Mobile',
          style: TextStyle(color: Colors.white38, fontSize: 13),
        ),
        const Spacer(),
        _SlideToAnswer(onAccept: _accept, onDecline: _hangup),
        const SizedBox(height: 36),
      ],
    );
  }

  // ─── ACTIVE CALL ──────────────────────────────────────────────────────────

  Widget _activeCallView() {
    final mm = _elapsed.inMinutes.toString().padLeft(2, '0');
    final ss = (_elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return Column(
      children: [
        const SizedBox(height: 20),
        Text(
          _displayName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$mm:$ss',
          style: const TextStyle(color: Colors.white60, fontSize: 14),
        ),
        const Spacer(),
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                _avatarTint,
                _avatarTint.withValues(alpha: 0.55),
              ],
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            _displayName.isNotEmpty ? _displayName[0].toUpperCase() : '?',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 56,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),
        const SizedBox(height: 40),
        // Standard active-call action row.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _actionChip(Icons.mic_off_rounded, 'Mute'),
            _actionChip(Icons.dialpad_rounded, 'Keypad'),
            _actionChip(Icons.volume_up_rounded, 'Speaker'),
          ],
        ),
        const Spacer(),
        Center(
          child: GestureDetector(
            onTap: _hangup,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.shade700,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.shade900.withValues(alpha: 0.6),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(Icons.call_end, color: Colors.white, size: 32),
            ),
          ),
        ),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _actionChip(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.10),
          ),
          child: Icon(icon, color: Colors.white, size: 26),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

/// Vertical drag puck. Dragged upward → answer. Dragged downward → decline.
class _SlideToAnswer extends StatefulWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  const _SlideToAnswer({required this.onAccept, required this.onDecline});

  @override
  State<_SlideToAnswer> createState() => _SlideToAnswerState();
}

class _SlideToAnswerState extends State<_SlideToAnswer> {
  static const _maxDrag = 110.0;
  double _dy = 0;

  void _onDragUpdate(DragUpdateDetails d) {
    setState(() {
      _dy = (_dy + d.delta.dy).clamp(-_maxDrag, _maxDrag);
    });
  }

  void _onDragEnd(DragEndDetails _) {
    if (_dy <= -_maxDrag * 0.85) {
      widget.onAccept();
    } else if (_dy >= _maxDrag * 0.85) {
      widget.onDecline();
    }
    setState(() => _dy = 0);
  }

  @override
  Widget build(BuildContext context) {
    final accentAccept = Colors.green.shade600;
    final accentDecline = Colors.red.shade700;
    final progressUp = (-_dy / _maxDrag).clamp(0, 1).toDouble();
    final progressDown = (_dy / _maxDrag).clamp(0, 1).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Up = accept
          AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: 0.4 + 0.6 * progressUp,
            child: Column(
              children: [
                Icon(Icons.keyboard_arrow_up_rounded,
                    color: accentAccept, size: 36),
                const Text(
                  'Slide up to answer',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onVerticalDragUpdate: _onDragUpdate,
            onVerticalDragEnd: _onDragEnd,
            child: Container(
              height: 220,
              alignment: Alignment.center,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Static guide rail
                  Container(
                    width: 4,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Highlight rail showing direction
                  Positioned(
                    top: _dy < 0 ? 100 + _dy : 100,
                    height: _dy.abs(),
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: (_dy < 0 ? accentAccept : accentDecline)
                            .withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  // Draggable puck
                  Transform.translate(
                    offset: Offset(0, _dy),
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: _dy < 0
                              ? [
                                  Colors.green.shade400,
                                  Colors.green.shade700,
                                ]
                              : _dy > 0
                                  ? [
                                      Colors.red.shade400,
                                      Colors.red.shade700,
                                    ]
                                  : const [
                                      Color(0xFF2C2C32),
                                      Color(0xFF1A1A1F),
                                    ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Icon(
                        _dy < 0
                            ? Icons.call
                            : _dy > 0
                                ? Icons.call_end
                                : Icons.phone,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: 0.4 + 0.6 * progressDown,
            child: Column(
              children: [
                const Text(
                  'Slide down to decline',
                  style: TextStyle(color: Colors.white60, fontSize: 13),
                ),
                Icon(Icons.keyboard_arrow_down_rounded,
                    color: accentDecline, size: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
