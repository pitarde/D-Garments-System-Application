import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../admin/screens/admin_home_screen.dart';
import '../admin/screens/employees_screen.dart';
import '../admin/admin_controller.dart';
import '../admin/screens/requests_screen.dart';
import '../auth/auth_controller.dart';
import '../auth/data/models.dart';
import '../insights/screens/analytics_screen.dart';
import '../output/output_controller.dart';
import '../output/screens/history_screen.dart';
import '../output/screens/record_input_screen.dart';
import '../output/screens/your_output_screen.dart';
import '../profile/profile_screen.dart';
import 'badges.dart';

/// Signed-in area. Employees: Record Input, Your Output (with the round
/// Request payment button), History (paid only) and Profile (Module 2,
/// Ken 2026-12-19). The Admin (Dina): Home, Requests, Employees, Analytics
/// (Module 5, with the Reports of Module 6) and Profile.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.profile});
  final Profile profile;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _tab = 0;

  bool get _isAdmin => widget.profile.role == UserRole.admin;

  /// The count name of each tab (Ken's M4-10 red counts); null = a tab
  /// without counts (Analytics: nothing on it waits to be seen).
  List<String?> get _pages => _isAdmin
      ? const ['home', 'requests', 'employees', null, 'profile']
      : const ['record', 'output', 'history', 'profile'];

  @override
  void initState() {
    super.initState();
    // The first tab is on screen: it is seen.
    Future.microtask(() {
      if (mounted) _seen(_tab);
    });
  }

  void _seen(int i) {
    final page = _pages[i];
    final badges = ref.read(badgesProvider.notifier);
    page == null ? badges.leave() : badges.open(page);
  }

  void _select(int i) {
    setState(() => _tab = i);
    _seen(i);
  }

  /// The tab icon with a red count (a circle with the number) when there
  /// is something new on that tab.
  Widget _icon(IconData icon, String page) {
    final n = ref.watch(badgesProvider)[page] ?? 0;
    return Badge(
      isLabelVisible: n > 0,
      label: Text(n > 99 ? '99+' : '$n'),
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Toasts and "You're offline" float at the top (ToastHost, app.dart).
    final isAdmin = _isAdmin;
    // New data arrived (real time, a reload, a profile change): read the
    // counts again.
    void again(Object? _, Object? _) =>
        ref.read(badgesProvider.notifier).refresh();
    ref.listen(authControllerProvider, again);
    if (isAdmin) {
      ref.listen(
        adminControllerProvider.select((s) => (s.requests, s.employees)),
        again,
      );
    } else {
      ref.listen(
        outputControllerProvider.select(
          (s) => (s.requests, s.notices, s.catalog, s.history),
        ),
        again,
      );
    }
    final profileTab = NavigationDestination(
      icon: _icon(Icons.person_outline, 'profile'),
      selectedIcon: _icon(Icons.person, 'profile'),
      label: l10n.navProfile,
    );
    final bar = NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: _select,
      destinations: isAdmin
          ? [
              NavigationDestination(
                icon: _icon(Icons.home_outlined, 'home'),
                selectedIcon: _icon(Icons.home, 'home'),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: _icon(Icons.request_page_outlined, 'requests'),
                selectedIcon: _icon(Icons.request_page, 'requests'),
                label: l10n.navRequests,
              ),
              NavigationDestination(
                icon: _icon(Icons.groups_outlined, 'employees'),
                selectedIcon: _icon(Icons.groups, 'employees'),
                label: l10n.navEmployees,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bar_chart_outlined),
                selectedIcon: const Icon(Icons.bar_chart),
                label: l10n.navAnalytics,
              ),
              profileTab,
            ]
          : [
              NavigationDestination(
                icon: _icon(Icons.add_task_outlined, 'record'),
                selectedIcon: _icon(Icons.add_task, 'record'),
                label: l10n.navRecordInput,
              ),
              NavigationDestination(
                icon: _icon(Icons.receipt_long_outlined, 'output'),
                selectedIcon: _icon(Icons.receipt_long, 'output'),
                label: l10n.navYourOutput,
              ),
              NavigationDestination(
                icon: _icon(Icons.history, 'history'),
                selectedIcon: _icon(Icons.history, 'history'),
                label: l10n.navHistory,
              ),
              profileTab,
            ],
    );
    final nav = bar;
    final profile = ProfileScreen(profile: widget.profile, navigationBar: nav);
    if (isAdmin) {
      // Dina: Home · Requests · Employees · Analytics · Profile.
      return switch (_tab) {
        0 => AdminHomeScreen(
          profile: widget.profile,
          navigationBar: nav,
          onOpenRequests: () => _select(1),
        ),
        1 => RequestsScreen(profile: widget.profile, navigationBar: nav),
        2 => EmployeesScreen(profile: widget.profile, navigationBar: nav),
        3 => AnalyticsScreen(
          navigationBar: nav,
          onOpenRequests: () => _select(1),
        ),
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
