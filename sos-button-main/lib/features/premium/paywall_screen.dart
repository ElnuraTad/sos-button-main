import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';

/// Premium paywall. Real RevenueCat integration in Phase 4 — for now the
/// "Unlock for demo" button just flips a local flag.
class PaywallScreen extends ConsumerWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final isPremium = ref.watch(settingsProvider).premiumActive;

    final features = [
      (Icons.location_searching, s.get('feature_live_track'), s.get('feature_live_track_desc')),
      (Icons.directions_walk, s.get('feature_walk_route'), s.get('feature_walk_route_desc')),
      (Icons.favorite, s.get('feature_date_safety'), s.get('feature_date_safety_desc')),
      (Icons.local_taxi, s.get('feature_rideshare'), s.get('feature_rideshare_desc')),
      (Icons.diversity_3, s.get('feature_family'), s.get('feature_family_desc')),
      (Icons.cloud_done, s.get('feature_evidence'), s.get('feature_evidence_desc')),
      (Icons.send, s.get('feature_silent_send'), s.get('feature_silent_send_desc')),
      (Icons.support_agent, s.get('feature_dispatch'), s.get('feature_dispatch_desc')),
      (Icons.hearing, s.get('feature_scream'), s.get('feature_scream_desc')),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.dangerDark, AppColors.danger],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.bolt, color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              s.get('premium').toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPremium ? s.get('premium_active') : s.get('premium_get'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPremium
                        ? s.get('premium_active_desc')
                        : s.get('premium_promo'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                children: [
                  for (final (icon, title, desc) in features)
                    _FeatureRow(icon: icon, title: title, desc: desc),
                ],
              ),
            ),
            // CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!isPremium) ...[
                    Row(
                      children: [
                        Expanded(child: _PriceCard(
                          title: s.get('premium_pricing'),
                          subtitle: '',
                          highlight: false,
                        )),
                        const SizedBox(width: 8),
                        Expanded(child: _PriceCard(
                          title: s.get('premium_yearly').split('—').first.trim(),
                          subtitle: s.get('premium_yearly').contains('—')
                              ? s.get('premium_yearly').split('—').last.trim()
                              : '',
                          highlight: true,
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: isPremium ? AppColors.safe : AppColors.danger,
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: () {
                      ref.read(settingsProvider.notifier).setPremium(!isPremium);
                      if (!isPremium) {
                        Navigator.of(context).pop();
                      }
                    },
                    child: Text(
                      isPremium
                          ? 'Premium ON  •  Tap to disable (demo)'
                          : s.get('premium_unlock_demo'),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Demo mode — no real billing yet. Tap to toggle.',
                    style: const TextStyle(
                        color: AppColors.muted, fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(icon, color: AppColors.danger, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style:
                      const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool highlight;
  const _PriceCard({
    required this.title,
    required this.subtitle,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight ? AppColors.danger.withValues(alpha: 0.15) : AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? AppColors.danger : Colors.transparent,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: highlight ? AppColors.danger : AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Helper widget — wraps a premium feature. Shows a lock + paywall CTA when
/// premium is inactive; otherwise renders [child].
class PremiumGate extends ConsumerWidget {
  final Widget child;
  final String featureName;
  final IconData icon;

  const PremiumGate({
    super.key,
    required this.child,
    required this.featureName,
    this.icon = Icons.lock,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremium = ref.watch(settingsProvider).premiumActive;
    if (isPremium) return child;

    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(featureName)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 48, color: AppColors.danger),
              ),
              const SizedBox(height: 24),
              Text(
                featureName,
                style: const TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                s.get('premium_locked_desc'),
                style: const TextStyle(color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PaywallScreen()),
                ),
                icon: const Icon(Icons.bolt),
                label: Text(s.get('premium_get')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
