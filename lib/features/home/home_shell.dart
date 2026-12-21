import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../admin/screens/admin_home_screen.dart';
import '../admin/screens/employees_screen.dart';
import '../admin/screens/requests_screen.dart';
import '../auth/data/models.dart';
import '../output/screens/history_screen.dart';
import '../output/screens/record_input_screen.dart';
import '../output/screens/your_output_screen.dart';
import '../profile/profile_screen.dart';

/// Signed-in area. Employees: Record Input, Your Output (with the round
/// Request payment button), History (paid only) and Profile (Module 2,
/// Ken 2026-12-19). The Admin (Dina): Home, Requests, Employees and
/// Profile (Module 2 Admin draft, sample data until the backend).
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.profile});
  final Profile profile;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Toasts and "You're offline" float at the top (ToastHost, app.dart).
    final isAdmin = widget.profile.role == UserRole.admin;
    final profileTab = NavigationDestination(
      icon: const Icon(Icons.person_outline),
      selectedIcon: const Icon(Icons.person),
      label: l10n.navProfile,
    );
    final bar = NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: isAdmin
          ? [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.request_page_outlined),
                selectedIcon: const Icon(Icons.request_page),
                label: l10n.navRequests,
              ),
              NavigationDestination(
                icon: const Icon(Icons.groups_outlined),
                selectedIcon: const Icon(Icons.groups),
                label: l10n.navEmployees,
              ),
              profileTab,
            ]
          : [
              NavigationDestination(
                icon: const Icon(Icons.add_task_outlined),
                selectedIcon: const Icon(Icons.add_task),
                label: l10n.navRecordInput,
              ),
              NavigationDestination(
                icon: const Icon(Icons.receipt_long_outlined),
                selectedIcon: const Icon(Icons.receipt_long),
                label: l10n.navYourOutput,
              ),
              NavigationDestination(
                icon: const Icon(Icons.history),
                selectedIcon: const Icon(Icons.history),
                label: l10n.navHistory,
              ),
              profileTab,
            ],
    );
    final nav = bar;
    final profile = ProfileScreen(profile: widget.profile, navigationBar: nav);
    if (isAdmin) {
      // Dina (Module 2 Admin draft): Home · Requests · Employees · Profile.
      return switch (_tab) {
        0 => AdminHomeScreen(
          profile: widget.profile,
          navigationBar: nav,
          onOpenRequests: () => setState(() => _tab = 1),
        ),
        1 => RequestsScreen(profile: widget.profile, navigationBar: nav),
        2 => EmployeesScreen(profile: widget.profile, navigationBar: nav),
        _ => profile,
      };
    }
    return switch (_tab) {
      0 => RecordInputScreen(profile: widget.profile, navigationBar: nav),
      1 => YourOutputScreen(profile: widget.profile, navigationBar: nav),
      2 => HistoryScreen(navigationBar: nav),
      _ => profile,
    };
  }
}
