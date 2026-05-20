import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../services/location_service.dart';
import '../premium/paywall_screen.dart';

class RideshareTrip {
  final String driver;
  final String plate;
  final String destination;
  final DateTime startedAt;
  final List<LocationFix> pings;
  const RideshareTrip({
    required this.driver,
    required this.plate,
    required this.destination,
    required this.startedAt,
    required this.pings,
  });
}

class RideshareNotifier extends Notifier<RideshareTrip?> {
  Timer? _ticker;
  Timer? _pinger;

  @override
  RideshareTrip? build() {
    ref.onDispose(() {
      _ticker?.cancel();
      _pinger?.cancel();
    });
    return null;
  }

  Future<void> start({
    required String driver,
    required String plate,
    required String destination,
  }) async {
    state = RideshareTrip(
      driver: driver,
      plate: plate,
      destination: destination,
      startedAt: DateTime.now(),
      pings: [],
    );
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      // trigger rebuilds for elapsed
      final cur = state;
      if (cur == null) return;
      state = RideshareTrip(
        driver: cur.driver,
        plate: cur.plate,
        destination: cur.destination,
        startedAt: cur.startedAt,
        pings: cur.pings,
      );
    });
    final loc = ref.read(locationServiceProvider);
    _pinger = Timer.periodic(const Duration(seconds: 10), (_) async {
      final fix = await loc.getCurrent();
      final cur = state;
      if (cur == null || fix == null) return;
      state = RideshareTrip(
        driver: cur.driver,
        plate: cur.plate,
        destination: cur.destination,
        startedAt: cur.startedAt,
        pings: [...cur.pings, fix],
      );
    });
  }

  void stop() {
    _ticker?.cancel();
    _pinger?.cancel();
    state = null;
  }
}

final rideshareProvider =
    NotifierProvider<RideshareNotifier, RideshareTrip?>(RideshareNotifier.new);

class RideshareScreen extends ConsumerWidget {
  const RideshareScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PremiumGate(
      featureName: S.of(context).get('feature_rideshare'),
      icon: Icons.local_taxi,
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
  final _driverC = TextEditingController();
  final _plateC = TextEditingController();
  final _destC = TextEditingController();

  @override
  void dispose() {
    _driverC.dispose();
    _plateC.dispose();
    _destC.dispose();
    super.dispose();
  }

  Future<void> _shareTrip(RideshareTrip t) async {
    final pos = t.pings.isNotEmpty ? t.pings.last : null;
    final link = pos != null ? pos.mapsUrl : '(no location yet)';
    await Share.share(
      'Rideshare trip details:\n'
      'Driver: ${t.driver}\n'
      'Plate: ${t.plate}\n'
      'Destination: ${t.destination}\n'
      'Started: ${t.startedAt}\n'
      'Latest location: $link',
      subject: 'My rideshare trip',
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final trip = ref.watch(rideshareProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.get('feature_rideshare'))),
      body: SafeArea(
        child: trip == null ? _setup(s) : _active(s, trip),
      ),
    );
  }

  Widget _setup(S s) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Icon(Icons.local_taxi, size: 56, color: AppColors.danger),
        const SizedBox(height: 16),
        Text(s.get('rideshare_setup'),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        TextField(
          controller: _driverC,
          decoration: InputDecoration(labelText: s.get('rideshare_driver')),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _plateC,
          decoration: InputDecoration(labelText: s.get('rideshare_plate')),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _destC,
          decoration: InputDecoration(labelText: s.get('rideshare_destination')),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => ref.read(rideshareProvider.notifier).start(
                driver: _driverC.text.trim(),
                plate: _plateC.text.trim(),
                destination: _destC.text.trim(),
              ),
          child: Text(s.get('rideshare_start')),
        ),
      ],
    );
  }

  Widget _active(S s, RideshareTrip t) {
    final elapsed = DateTime.now().difference(t.startedAt);
    final mm = elapsed.inMinutes.toString().padLeft(2, '0');
    final ss = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_taxi,
                          color: AppColors.danger),
                      const SizedBox(width: 8),
                      Text(s.get('rideshare_active'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      const Spacer(),
                      Text('$mm:$ss',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                    ],
                  ),
                  const Divider(color: AppColors.bg),
                  _kv(s.get('rideshare_driver'), t.driver),
                  _kv(s.get('rideshare_plate'), t.plate),
                  _kv(s.get('rideshare_destination'), t.destination),
                  _kv('Pings', '${t.pings.length}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _shareTrip(t),
            icon: const Icon(Icons.share),
            label: const Text('Share trip'),
          ),
          const Spacer(),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.card),
            onPressed: () => ref.read(rideshareProvider.notifier).stop(),
            child: const Text('End trip'),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(k,
                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          ),
          Expanded(
            child: Text(
              v.isEmpty ? '—' : v,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
