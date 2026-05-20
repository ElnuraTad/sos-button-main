import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../services/location_service.dart';
import '../premium/paywall_screen.dart';

/// Live location tracking. UI is fully built; the actual streaming backend
/// is mocked locally — when Firebase lands in Phase 4 we'll swap [_pings] for
/// Firestore writes and the [_buildLink] for a hosted web tracking URL.
class LiveTrackScreen extends ConsumerWidget {
  const LiveTrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PremiumGate(
      featureName: S.of(context).get('feature_live_track'),
      icon: Icons.location_searching,
      child: const _LiveTrackInner(),
    );
  }
}

class _LiveTrackInner extends ConsumerStatefulWidget {
  const _LiveTrackInner();
  @override
  ConsumerState<_LiveTrackInner> createState() => _LiveTrackInnerState();
}

class _LiveTrackInnerState extends ConsumerState<_LiveTrackInner> {
  String? _trackId;
  Timer? _pingTimer;
  final List<LocationFix> _pings = [];
  Duration _elapsed = Duration.zero;

  String _newId() {
    final r = Random();
    String block() => List.generate(3, (_) {
          const c = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
          return c[r.nextInt(c.length)];
        }).join();
    return '${block()}-${block()}-${block()}';
  }

  String _buildLink(String id) => 'https://sosbutton.app/track/$id';

  Future<void> _start() async {
    final id = _newId();
    setState(() {
      _trackId = id;
      _elapsed = Duration.zero;
      _pings.clear();
    });
    final loc = ref.read(locationServiceProvider);
    final fix = await loc.getCurrent();
    if (fix != null) setState(() => _pings.add(fix));

    _pingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!mounted) return;
      final fix = await loc.getCurrent();
      if (fix != null && mounted) setState(() => _pings.add(fix));
    });
    Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _trackId == null) {
        t.cancel();
        return;
      }
      setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  void _stop() {
    _pingTimer?.cancel();
    setState(() => _trackId = null);
  }

  Future<void> _share() async {
    if (_trackId == null) return;
    final s = S.of(context);
    final link = _buildLink(_trackId!);
    await Share.share(
      '${s.get('eta_share_link')}\n$link',
      subject: 'My live location',
    );
  }

  Future<void> _copy() async {
    if (_trackId == null) return;
    await Clipboard.setData(ClipboardData(text: _buildLink(_trackId!)));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copied'), duration: Duration(seconds: 1)),
      );
    }
  }

  @override
  void dispose() {
    _pingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final active = _trackId != null;
    return Scaffold(
      appBar: AppBar(title: Text(s.get('feature_live_track'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              if (!active)
                Expanded(
                  child: Column(
                    children: [
                      const Spacer(),
                      const Icon(Icons.location_searching,
                          size: 80, color: AppColors.muted),
                      const SizedBox(height: 24),
                      Text(
                        s.get('tracking_inactive'),
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.get('feature_live_track_desc'),
                        style: const TextStyle(color: AppColors.muted),
                        textAlign: TextAlign.center,
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _start,
                        icon: const Icon(Icons.play_arrow),
                        label: Text(s.get('tracking_active')),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StatusCard(
                        elapsed: _elapsed,
                        pingCount: _pings.length,
                        last: _pings.isNotEmpty ? _pings.last : null,
                      ),
                      const SizedBox(height: 12),
                      _LinkCard(
                        link: _buildLink(_trackId!),
                        onShare: _share,
                        onCopy: _copy,
                      ),
                      const SizedBox(height: 12),
                      Expanded(child: _PingList(pings: _pings)),
                      const SizedBox(height: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.card,
                          foregroundColor: AppColors.text,
                        ),
                        onPressed: _stop,
                        child: const Text('Stop tracking'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final Duration elapsed;
  final int pingCount;
  final LocationFix? last;
  const _StatusCard({
    required this.elapsed,
    required this.pingCount,
    required this.last,
  });
  @override
  Widget build(BuildContext context) {
    final mm = elapsed.inMinutes.toString().padLeft(2, '0');
    final ss = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    final s = S.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.safe,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.get('tracking_active'),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    '$mm:$ss   •   $pingCount pings',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (last != null)
              const Icon(Icons.location_on, color: AppColors.safe),
          ],
        ),
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  final String link;
  final VoidCallback onShare;
  final VoidCallback onCopy;
  const _LinkCard({
    required this.link,
    required this.onShare,
    required this.onCopy,
  });
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.get('tracking_link'),
                style: const TextStyle(
                    color: AppColors.muted, fontSize: 11, letterSpacing: 1)),
            const SizedBox(height: 6),
            SelectableText(
              link,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.danger),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onShare,
                    icon: const Icon(Icons.share, size: 16),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PingList extends StatelessWidget {
  final List<LocationFix> pings;
  const _PingList({required this.pings});
  @override
  Widget build(BuildContext context) {
    if (pings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return Card(
      child: ListView.builder(
        itemCount: pings.length,
        reverse: true,
        itemBuilder: (_, i) {
          final p = pings[pings.length - 1 - i];
          final t =
              '${p.timestamp.hour.toString().padLeft(2, '0')}:${p.timestamp.minute.toString().padLeft(2, '0')}:${p.timestamp.second.toString().padLeft(2, '0')}';
          return ListTile(
            dense: true,
            leading: const Icon(Icons.fiber_manual_record,
                size: 10, color: AppColors.safe),
            title: Text(p.coordsText, style: const TextStyle(fontSize: 13)),
            trailing: Text(t,
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          );
        },
      ),
    );
  }
}
