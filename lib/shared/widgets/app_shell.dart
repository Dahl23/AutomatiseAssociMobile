import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_controller.dart';
import '../../features/contributions/presentation/screens/contribution_form_screen.dart';
import '../../features/contributions/presentation/screens/contributions_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/fines/presentation/screens/fines_screen.dart';
import '../../features/loans/presentation/screens/loan_form_screen.dart';
import '../../features/loans/presentation/screens/loans_screen.dart';
import '../../features/meetings/presentation/screens/meeting_form_screen.dart';
import '../../features/meetings/presentation/screens/meetings_screen.dart';
import '../../features/members/presentation/screens/member_form_screen.dart';
import '../../features/members/presentation/screens/members_screen.dart';
import '../../features/pdf_export/presentation/screens/pdf_export_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _currentIndex = 0;

  static const _items = [
    _ShellItem('Dashboard', Icons.space_dashboard_rounded, DashboardScreen()),
    _ShellItem('Membres', Icons.groups_rounded, MembersScreen()),
    _ShellItem('Cotisations', Icons.savings_rounded, ContributionsScreen()),
    _ShellItem('Credits', Icons.credit_card_rounded, LoansScreen()),
    _ShellItem('Reunions', Icons.event_note_rounded, MeetingsScreen()),
    _ShellItem('Amendes', Icons.warning_amber_rounded, FinesScreen()),
    _ShellItem('Export PDF', Icons.picture_as_pdf_rounded, PdfExportScreen()),
    _ShellItem('Parametres', Icons.settings_rounded, _SettingsScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_items[_currentIndex].title)),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      child: const Icon(Icons.savings_rounded),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Poillissime',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            'Gestion offline',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    for (var index = 0; index < _items.length; index++)
                      _NavigationDrawerDestinationTile(
                        item: _items[index],
                        selected: index == _currentIndex,
                        onTap: () {
                          setState(() => _currentIndex = index);
                          Navigator.of(context).pop();
                        },
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Deconnexion'),
                onTap: () {
                  Navigator.of(context).pop();
                  ref.read(authControllerProvider).logout();
                },
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _items.map((item) => item.screen).toList(),
      ),
      floatingActionButton: _buildFab(context),
    );
  }

  Widget? _buildFab(BuildContext context) {
    return switch (_currentIndex) {
      1 => FloatingActionButton.extended(
        heroTag: 'memberFab',
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const MemberFormScreen())),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Membre'),
      ),
      2 => FloatingActionButton.extended(
        heroTag: 'contributionFab',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ContributionFormScreen()),
        ),
        icon: const Icon(Icons.add_card_rounded),
        label: const Text('Cotisation'),
      ),
      3 => FloatingActionButton.extended(
        heroTag: 'loanFab',
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const LoanFormScreen())),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Credit'),
      ),
      4 => FloatingActionButton.extended(
        heroTag: 'meetingFab',
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const MeetingFormScreen())),
        icon: const Icon(Icons.event_available_rounded),
        label: const Text('Reunion'),
      ),
      _ => null,
    };
  }
}

class _NavigationDrawerDestinationTile extends StatelessWidget {
  const _NavigationDrawerDestinationTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _ShellItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        selected: selected,
        selectedTileColor: colorScheme.primaryContainer,
        selectedColor: colorScheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        leading: Icon(item.icon),
        title: Text(item.title),
        onTap: onTap,
      ),
    );
  }
}

class _ShellItem {
  const _ShellItem(this.title, this.icon, this.screen);

  final String title;
  final IconData icon;
  final Widget screen;
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: ListTile(
            leading: Icon(Icons.offline_bolt_rounded),
            title: Text('Mode offline'),
            subtitle: Text('Toutes les donnees restent sur cet appareil.'),
          ),
        ),
      ],
    );
  }
}
