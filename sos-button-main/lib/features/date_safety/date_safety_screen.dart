import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../premium/paywall_screen.dart';
import '../sos_trigger.dart';

class DateSafetySession {
  final String person;
  final String place;
  final String plan;
  final int intervalMinutes;
  final DateTime endAt;
  final DateTime nextCheckIn;

  const DateSafetySession({
    required this.person,
    required this.place,
    required this.plan,
    required this.intervalMinutes,
    required this.endAt,
    required this.nextCheckIn,
  });

  DateSafetySession copyWith({DateTime? nextCheckIn}) => DateSafetySession(
        person: person,
        place: place,
        plan: plan,
        intervalMinutes: intervalMinutes,
        endAt: endAt,
        nextCheckIn: nextCheckIn ?? this.nextCheckIn,
      );
}

class DateSafetyNotifier extends Notifier<DateSafetySession?> {
  Timer? _ticker;

  @override
  DateSafetySession? build() {
    ref.onDispose(() => _ticker?.cancel());
    return null;
  }

  void start({
    required String person,
    required String place,
    required String plan,
    required int intervalMinutes,
    required DateTime endAt,
  }) {
    state = DateSafetySession(
      person: person,
      place: place,
      plan: plan,
      intervalMinutes: intervalMinutes,
      endAt: endAt,
      nextCheckIn:
          DateTime.now().add(Duration(minutes: intervalMinutes)),
    );
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      // forces rebuild via state replace
      final cur = state;
      if (cur == null) {
        t.cancel();
        return;
      }
      state = cur.copyWith();
    });
  }

  /// User confirms they're safe — shifts the next check-in forward.
  void checkIn() {
    final cur = state;
    if (cur == null) return;
    if (DateTime.now().isAfter(cur.endAt)) {
      cancel();
      return;
    }
    state = cur.copyWith(
      nextCheckIn:
          DateTime.now().add(Duration(minutes: cur.intervalMinutes)),
    );
  }

  void cancel() {
    _ticker?.cancel();
    state = null;
  }
}

final dateSafetyProvider =
    NotifierProvider<DateSafetyNotifier, DateSafetySession?>(
        DateSafetyNotifier.new);

class DateSafetyScreen extends ConsumerWidget {
  const DateSafetyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PremiumGate(
      featureName: S.of(context).get('feature_date_safety'),
      icon: Icons.favorite,
      child: const _Inner(),
    );
  }
}

class _Inner extends ConsumerStatefulWidget {
  const _Inner();
  @override
  ConsumerState<_Inner> createState() => _InnerState();
}

class _InnerState extends ConsumerState<_Inner> {
  final _personC = TextEditingController();
  final _placeC = TextEditingController();
  final _planC = TextEditingController();
  int _interval = 30;
  TimeOfDay _untilTime =
      TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 4)));
  bool _firedOnMissed = false;

  @override
  void dispose() {
    _personC.dispose();
    _placeC.dispose();
    _planC.dispose();
    super.dispose();
  }

  void _start() {
    final now = DateTime.now();
    var endAt = DateTime(
      now.year,
      now.month,
      now.day,
      _untilTime.hour,
      _untilTime.minute,
    );
    if (endAt.isBefore(now)) endAt = endAt.add(const Duration(days: 1));

    ref.read(dateSafetyProvider.notifier).start(
          person: _personC.text.trim().isEmpty ? '—' : _personC.text.trim(),
          place: _placeC.text.trim(),
          plan: _planC.text.trim(),
          intervalMinutes: _interval,
          endAt: endAt,
        );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final session = ref.watch(dateSafetyProvider);

    // Auto-trigger if check-in is missed.
    ref.listen<DateSafetySession?>(dateSafetyProvider, (_, next) {
      if (next == null) {
        _firedOnMissed = false;
        return;
      }
      if (!_firedOnMissed && DateTime.now().isAfter(next.nextCheckIn)) {
        _firedOnMissed = true;
        // 30 second grace before firing.
        Future.delayed(const Duration(seconds: 30), () {
          if (!mounted) return;
          final s2 = ref.read(dateSafetyProvider);
          if (s2 != null && DateTime.now().isAfter(s2.nextCheckIn)) {
            if (mounted) {
              triggerSos(context, ref);
            }
            ref.read(dateSafetyProvider.notifier).cancel();
          }
        });
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(s.get('feature_date_safety'))),
      body: SafeArea(
        child: session == null ? _setup(s) : _active(s, session),
      ),
    );
  }

  Widget _setup(S s) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Icon(Icons.favorite, size: 56, color: AppColors.danger),
        const SizedBox(height: 16),
        Text(s.get('date_setup_title'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        TextField(
          controller: _personC,
          decoration: InputDecoration(labelText: s.get('date_person_name')),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _placeC,
          decoration: InputDecoration(labelText: s.get('date_meet_place')),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _planC,
          maxLines: 3,
          decoration: InputDecoration(labelText: s.get('date_plan')),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(s.get('date_check_in_every'),
                        style: const TextStyle(color: AppColors.muted)),
                    const Spacer(),
                    Text('$_interval min',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
                Slider(
                  min: 10,
                  max: 120,
                  divisions: 11,
                  value: _interval.toDouble(),
                  activeColor: AppColors.danger,
                  onChanged: (v) => setState(() => _interval = v.round()),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            title: Text(s.get('date_until')),
            trailing: Text(
              _untilTime.format(context),
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700),
            ),
            onTap: () async {
              final t = await showTimePicker(
                context: context,
                initialTime: _untilTime,
              );
              if (t != null) setState(() => _untilTime = t);
            },
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _start,
          child: Text(s.get('date_start')),
        ),
      ],
    );
  }

  Widget _active(S s, DateSafetySession session) {
    final r = session.nextCheckIn.difference(DateTime.now());
    final mm = (r.inMinutes.abs()).toString().padLeft(2, '0');
    final ss = (r.inSeconds.abs() % 60).toString().padLeft(2, '0');
    final overdue = r.isNegative;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.favorite, color: AppColors.danger),
                      const SizedBox(width: 8),
                      Text(session.person,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  if (session.place.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(session.place,
                        style: const TextStyle(color: AppColors.muted)),
                  ],
                  if (session.plan.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(session.plan,
                        style: const TextStyle(color: AppColors.muted)),
                  ],
                ],
              ),
            ),
          ),
          const Spacer(),
          Text(
            overdue ? '— $mm:$ss overdue' : '$mm:$ss',
            style: TextStyle(
              fontSize: 80,
              fontWeight: FontWeight.w900,
              color: overdue ? AppColors.danger : AppColors.text,
            ),
          ),
          Text(
            overdue ? '⚠️ Check in NOW or SOS fires' : 'until next check-in',
            style: TextStyle(
              color: overdue ? AppColors.danger : AppColors.muted,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.safe,
              minimumSize: const Size.fromHeight(64),
            ),
            onPressed: () =>
                ref.read(dateSafetyProvider.notifier).checkIn(),
            child: Text(
              s.get('home_safe_check_in'),
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 2),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () =>
                ref.read(dateSafetyProvider.notifier).cancel(),
            child: Text(s.get('cancel')),
          ),
        ],
      ),
    );
  }
}
