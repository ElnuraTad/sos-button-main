import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';

class SafeTimerScreen extends ConsumerStatefulWidget {
  const SafeTimerScreen({super.key});
  @override
  ConsumerState<SafeTimerScreen> createState() => _SafeTimerScreenState();
}

class _SafeTimerScreenState extends ConsumerState<SafeTimerScreen> {
  int _minutes = 30;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final timer = ref.watch(safeTimerProvider);

    if (timer.active) return _ActiveView(s: s);

    return Scaffold(
      appBar: AppBar(title: Text(s.get('home_safe_title'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.directions_walk, size: 56, color: AppColors.danger),
              const SizedBox(height: 20),
              Text(
                s.get('home_safe_title'),
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                s.get('home_safe_body'),
                style: const TextStyle(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(s.get('home_safe_minutes'),
                          style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                      const SizedBox(height: 6),
                      Text(
                        '$_minutes',
                        style: const TextStyle(
                            fontSize: 56, fontWeight: FontWeight.w900),
                      ),
                      Slider(
                        min: 5,
                        max: 120,
                        divisions: 23,
                        value: _minutes.toDouble(),
                        activeColor: AppColors.danger,
                        onChanged: (v) => setState(() => _minutes = v.round()),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () {
                  ref
                      .read(safeTimerProvider.notifier)
                      .start(Duration(minutes: _minutes));
                },
                icon: const Icon(Icons.play_arrow),
                label: Text(s.get('home_safe_set')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveView extends ConsumerWidget {
  final S s;
  const _ActiveView({required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(safeTimerProvider);
    final r = timer.remaining;
    final mm = r.inMinutes.toString().padLeft(2, '0');
    final ss = (r.inSeconds % 60).toString().padLeft(2, '0');
    final progress = timer.originalDuration.inMilliseconds == 0
        ? 0.0
        : 1 - r.inMilliseconds / timer.originalDuration.inMilliseconds;

    return Scaffold(
      appBar: AppBar(title: Text(s.get('home_safe_active'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            children: [
              const Spacer(),
              SizedBox(
                width: 240,
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 240,
                      height: 240,
                      child: CircularProgressIndicator(
                        value: progress.clamp(0, 1).toDouble(),
                        strokeWidth: 10,
                        color: AppColors.danger,
                        backgroundColor: AppColors.card,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$mm:$ss',
                          style: const TextStyle(
                              fontSize: 56, fontWeight: FontWeight.w900),
                        ),
                        Text(
                          s.get('home_safe_active'),
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.safe,
                  minimumSize: const Size.fromHeight(70),
                ),
                onPressed: () => ref.read(safeTimerProvider.notifier).cancel(),
                child: Text(
                  s.get('home_safe_check_in'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => ref
                    .read(safeTimerProvider.notifier)
                    .extend(const Duration(minutes: 5)),
                icon: const Icon(Icons.add),
                label: Text('${s.get('home_safe_extend')} +5 min'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
