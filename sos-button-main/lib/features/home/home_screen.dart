import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../date_safety/date_safety_screen.dart';
import '../fake_call/fake_call_screen.dart';
import '../family/family_circle_screen.dart';
import '../live_track/live_track_screen.dart';
import '../rideshare/rideshare_screen.dart';
import '../safe_timer/safe_timer_screen.dart';
import '../settings/settings_screen.dart';
import '../sos_trigger.dart';
import '../voice/voice_arm_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  bool _shakeStarted = false;
  bool _safeTimerFired = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _syncShake();
      ref.read(notificationsServiceProvider).init();
      // Honor pending widget / Quick Settings tile triggers.
      final pending = await ref.read(nativeBridgeProvider).consumePendingTrigger();
      if (pending && mounted) {
        triggerSos(context, ref);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncShake();
      // Re-check pending trigger on resume (widget tap when app already open).
      Future.microtask(() async {
        final pending =
            await ref.read(nativeBridgeProvider).consumePendingTrigger();
        if (pending && mounted) {
          triggerSos(context, ref);
        }
      });
    } else if (state == AppLifecycleState.paused) {
      ref.read(shakeServiceProvider).stop();
      _shakeStarted = false;
    }
  }

  void _syncShake() {
    final on = ref.read(settingsProvider).shakeTrigger;
    final svc = ref.read(shakeServiceProvider);
    if (on && !_shakeStarted) {
      svc.start(() {
        if (!mounted) return;
        triggerSos(context, ref);
      });
      _shakeStarted = true;
    } else if (!on && _shakeStarted) {
      svc.stop();
      _shakeStarted = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ref.read(shakeServiceProvider).stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final settings = ref.watch(settingsProvider);
    final contacts = ref.watch(contactsProvider);

    // Re-sync shake whenever the toggle changes.
    ref.listen<bool>(
      settingsProvider.select((s) => s.shakeTrigger),
      (_, _) => _syncShake(),
    );

    // Auto-trigger SOS if the safe-walk timer ran out.
    ref.listen<SafeTimerState>(safeTimerProvider, (prev, next) {
      if (!_safeTimerFired &&
          (prev?.active ?? false) &&
          next.active &&
          next.remaining == Duration.zero) {
        _safeTimerFired = true;
        ref.read(safeTimerProvider.notifier).cancel();
        triggerSos(context, ref, skipCountdown: true);
      }
      // reset flag after timer no longer active
      if (!next.active) _safeTimerFired = false;
    });

    final timer = ref.watch(safeTimerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.get('app_name')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (timer.active) _SafeTimerBanner(timer: timer),
            const Spacer(),
            _SosButton(
              onTrigger: () {
                HapticFeedback.heavyImpact();
                triggerSos(context, ref);
              },
            ),
            const SizedBox(height: 24),
            Text(
              s.get('home_hold'),
              style: const TextStyle(color: AppColors.muted, fontSize: 14),
            ),
            const Spacer(),
            _ToolsRow(),
            const SizedBox(height: 12),
            _PremiumRow(isPremium: settings.premiumActive),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_rounded,
                          color: AppColors.safe, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.get('status_armed')
                              .replaceAll('{n}', '${contacts.length}')
                              .replaceAll('{m}', '${settings.enabledChannelCount}'),
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SosButton extends StatefulWidget {
  final VoidCallback onTrigger;
  const _SosButton({required this.onTrigger});
  @override
  State<_SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<_SosButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTrigger,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) {
          final t = _pulse.value;
          return SizedBox(
            width: 280,
            height: 280,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 240 + 30 * t,
                  height: 240 + 30 * t,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.danger.withValues(alpha: 0.10 * (1 - t)),
                  ),
                ),
                child!,
              ],
            ),
          );
        },
        child: Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [AppColors.danger, AppColors.dangerDark],
              radius: 0.85,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.danger.withValues(alpha: 0.45),
                blurRadius: 30,
                spreadRadius: 4,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const Text(
            'SOS',
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w800,
              letterSpacing: 4,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolsRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final settings = ref.watch(settingsProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ToolBtn(
            icon: Icons.directions_walk,
            label: s.get('walk_me_home'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SafeTimerScreen()),
            ),
          ),
          if (settings.voiceSafeword)
            _ToolBtn(
              icon: Icons.mic,
              label: s.get('voice_safeword'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const VoiceArmScreen()),
              ),
            ),
          _ToolBtn(
            icon: Icons.call_received,
            label: s.get('fake_call'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const FakeCallScreen(),
                fullscreenDialog: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ToolBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.text),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 88,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumRow extends StatelessWidget {
  final bool isPremium;
  const _PremiumRow({required this.isPremium});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPremium
                ? AppColors.danger.withValues(alpha: 0.4)
                : Colors.transparent,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _PremTool(
              icon: Icons.location_searching,
              label: s.get('feature_live_track'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LiveTrackScreen()),
              ),
              premium: !isPremium,
            ),
            _PremTool(
              icon: Icons.favorite,
              label: s.get('feature_date_safety'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DateSafetyScreen()),
              ),
              premium: !isPremium,
            ),
            _PremTool(
              icon: Icons.local_taxi,
              label: s.get('feature_rideshare'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RideshareScreen()),
              ),
              premium: !isPremium,
            ),
            _PremTool(
              icon: Icons.diversity_3,
              label: s.get('family_circle'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FamilyCircleScreen()),
              ),
              premium: !isPremium,
            ),
          ],
        ),
      ),
    );
  }
}

class _PremTool extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool premium;
  const _PremTool({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.premium,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.text, size: 22),
                ),
                if (premium)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.danger,
                      ),
                      child: const Icon(Icons.lock,
                          size: 8, color: Colors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 70,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafeTimerBanner extends ConsumerWidget {
  final SafeTimerState timer;
  const _SafeTimerBanner({required this.timer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final r = timer.remaining;
    final mm = r.inMinutes.toString().padLeft(2, '0');
    final ss = (r.inSeconds % 60).toString().padLeft(2, '0');
    return Material(
      color: AppColors.danger.withValues(alpha: 0.18),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SafeTimerScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.directions_walk,
                  color: AppColors.danger, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.get('home_safe_remaining')
                      .replaceAll('{m}', mm)
                      .replaceAll('{s}', ss),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(safeTimerProvider.notifier).cancel(),
                child: Text(s.get('home_safe_check_in')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
