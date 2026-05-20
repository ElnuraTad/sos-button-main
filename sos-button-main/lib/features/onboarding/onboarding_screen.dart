import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../contacts/contact_form.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;

  void _next() {
    if (_page < 2) {
      _pc.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      _finish();
    }
  }

  void _back() {
    if (_page > 0) {
      _pc.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).setOnboardingDone();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final contacts = ref.watch(contactsProvider);
    return Scaffold(
      body: SafeArea(
        child: PopScope(
          canPop: _page == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _page > 0) _back();
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: _page > 0
                          ? IconButton(
                              icon: const Icon(Icons.arrow_back),
                              onPressed: _back,
                            )
                          : null,
                    ),
                    const SizedBox(width: 4),
                    ...List.generate(3, (i) {
                      final active = i <= _page;
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                          decoration: BoxDecoration(
                            color: active ? AppColors.danger : AppColors.card,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pc,
                  onPageChanged: (i) => setState(() => _page = i),
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                  _LangPage(),
                  _PermissionsPage(),
                  _ContactsPage(),
                ],
              ),
            ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: FilledButton(
                  onPressed: _page == 2 && contacts.isEmpty ? null : _next,
                  child: Text(
                    _page < 2 ? s.get('continue_') : s.get('finish_setup'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangPage extends ConsumerWidget {
  const _LangPage();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final current = ref.watch(settingsProvider).langCode;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_rounded, size: 56, color: AppColors.danger),
          const SizedBox(height: 24),
          Text(
            s.get('welcome_title'),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            s.get('welcome_body'),
            style: const TextStyle(color: AppColors.muted, fontSize: 15),
          ),
          const SizedBox(height: 28),
          Text(
            s.get('choose_language'),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 12),
          ...AppLang.values.map((l) {
            final selected = current == l.code;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => ref.read(settingsProvider.notifier).setLanguage(l.code),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.nativeName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (selected)
                        const Icon(Icons.check_circle, color: AppColors.danger),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PermissionsPage extends ConsumerStatefulWidget {
  const _PermissionsPage();
  @override
  ConsumerState<_PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends ConsumerState<_PermissionsPage> {
  bool? _locationGranted;

  Future<void> _grantLocation() async {
    final ok = await ref.read(locationServiceProvider).ensurePermission();
    setState(() => _locationGranted = ok);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_rounded, size: 56, color: AppColors.danger),
          const SizedBox(height: 24),
          Text(
            s.get('permissions_title'),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            s.get('permissions_body'),
            style: const TextStyle(color: AppColors.muted, fontSize: 15),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.danger),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.get('perm_location'),
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(
                          s.get('perm_location_desc'),
                          style: const TextStyle(color: AppColors.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  if (_locationGranted == true)
                    const Icon(Icons.check_circle, color: AppColors.safe)
                  else
                    TextButton(
                      onPressed: _grantLocation,
                      child: Text(s.get('permission_grant')),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactsPage extends ConsumerWidget {
  const _ContactsPage();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final contacts = ref.watch(contactsProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.people_alt_rounded, size: 56, color: AppColors.danger),
          const SizedBox(height: 24),
          Text(
            s.get('add_contacts_title'),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            s.get('add_contacts_body'),
            style: const TextStyle(color: AppColors.muted, fontSize: 15),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: contacts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(s.get('no_contacts'),
                            style: const TextStyle(color: AppColors.muted)),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => ContactFormSheet.show(context),
                          icon: const Icon(Icons.add),
                          label: Text(s.get('add_contact')),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: contacts.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      if (i == contacts.length) {
                        return OutlinedButton.icon(
                          onPressed: () => ContactFormSheet.show(context),
                          icon: const Icon(Icons.add),
                          label: Text(s.get('add_contact')),
                        );
                      }
                      final c = contacts[i];
                      return Card(
                        child: ListTile(
                          title: Text(c.name),
                          subtitle: Text(c.phone),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () =>
                                ContactFormSheet.show(context, existing: c),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
