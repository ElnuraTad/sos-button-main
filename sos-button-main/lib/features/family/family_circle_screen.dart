import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import '../premium/paywall_screen.dart';

class FamilyMember {
  final String id;
  final String name;
  final String role;
  final bool online;
  final String? lastSeen;
  const FamilyMember({
    required this.id,
    required this.name,
    required this.role,
    required this.online,
    this.lastSeen,
  });
}

class FamilyNotifier extends Notifier<List<FamilyMember>> {
  @override
  List<FamilyMember> build() => [
        const FamilyMember(
          id: 'demo-mom',
          name: 'Mom',
          role: 'Parent',
          online: true,
          lastSeen: 'now',
        ),
        const FamilyMember(
          id: 'demo-dad',
          name: 'Dad',
          role: 'Parent',
          online: false,
          lastSeen: '15 min ago',
        ),
      ];
  void add(String name) {
    state = [
      ...state,
      FamilyMember(
        id: const Uuid().v4(),
        name: name,
        role: 'Member',
        online: false,
        lastSeen: 'Pending invite',
      ),
    ];
  }
  void remove(String id) {
    state = state.where((m) => m.id != id).toList();
  }
}

final familyProvider =
    NotifierProvider<FamilyNotifier, List<FamilyMember>>(FamilyNotifier.new);

class FamilyCircleScreen extends ConsumerWidget {
  const FamilyCircleScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PremiumGate(
      featureName: S.of(context).get('family_circle'),
      icon: Icons.diversity_3,
      child: const _Inner(),
    );
  }
}

class _Inner extends ConsumerWidget {
  const _Inner();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final members = ref.watch(familyProvider);
    return Scaffold(
      appBar: AppBar(title: Text(s.get('family_circle'))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.danger,
        onPressed: () async {
          final c = TextEditingController();
          await showDialog(
            context: context,
            builder: (_) => AlertDialog(
              backgroundColor: AppColors.card,
              title: Text(s.get('family_invite')),
              content: TextField(
                controller: c,
                autofocus: true,
                decoration: InputDecoration(labelText: s.get('name')),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(s.get('cancel')),
                ),
                FilledButton(
                  onPressed: () {
                    if (c.text.trim().isNotEmpty) {
                      ref.read(familyProvider.notifier).add(c.text.trim());
                    }
                    Navigator.pop(context);
                  },
                  child: Text(s.get('save')),
                ),
              ],
            ),
          );
        },
        icon: const Icon(Icons.person_add),
        label: Text(s.get('family_invite')),
      ),
      body: SafeArea(
        child: members.isEmpty
            ? Center(child: Text(s.get('no_members'),
                style: const TextStyle(color: AppColors.muted)))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: members.length,
                itemBuilder: (_, i) {
                  final m = members[i];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: m.online
                            ? AppColors.safe.withValues(alpha: 0.2)
                            : AppColors.card,
                        child: Text(
                          m.name.isNotEmpty ? m.name[0].toUpperCase() : '?',
                          style: TextStyle(
                            color: m.online ? AppColors.safe : AppColors.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      title: Text(m.name),
                      subtitle: Text('${m.role} • ${m.lastSeen ?? '-'}'),
                      trailing: m.online
                          ? Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.safe,
                              ),
                            )
                          : IconButton(
                              icon: const Icon(Icons.more_horiz,
                                  color: AppColors.muted),
                              onPressed: () => _confirmRemove(context, ref, m),
                            ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _confirmRemove(
      BuildContext context, WidgetRef ref, FamilyMember m) async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text('Remove ${m.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.get('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.get('delete'),
                style: const TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true) ref.read(familyProvider.notifier).remove(m.id);
  }
}
