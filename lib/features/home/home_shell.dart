import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_bar.dart';
import '../../core/widgets/popups.dart';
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
import '../update/update_controller.dart';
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
  final _profile = GlobalKey<ProfileScreenState>();

  /// The person switched tabs: the next screen pops in.
  bool _switched = false;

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
      if (!mounted) return;
      _seen(_tab);
      // An update that was downloaded but not installed yet.
      ref.read(updateControllerProvider.notifier).restore();
    });
  }

  void _seen(int i) {
    final page = _pages[i];
    final badges = ref.read(badgesProvider.notifier);
    page == null ? badges.leave() : badges.open(page);
  }

  Future<void> _select(int i) async {
    // Unsaved Profile changes: ask before they are lost (Ken, 2026-12-24).
    final profile = _profile.currentState;
    if (i != _tab && profile != null) {
      if (!await profile.confirmLeave() || !mounted) return;
    }
    setState(() {
      _switched = _switched || i != _tab;
      _tab = i;
    });
    _seen(i);
  }

  /// Dina's Profile is not a tab: the round button at the top right opens it
  /// as a full page, like the employees' Notifications (Ken, 2026-12-23).
  Future<void> _openProfile() async {
    ref.read(badgesProvider.notifier).open('profile');
    await openFullPage(context, AdminProfilePage(profile: widget.profile));
    if (mounted) _seen(_tab);
  }

  /// The tab icon with a red count (a circle with the number) when there
  /// is something new on that tab.
  Widget _icon(IconData icon, String page, {bool tilted = false}) {
    final n = ref.watch(badgesProvider)[page] ?? 0;
    return Badge(
      isLabelVisible: n > 0,
      label: Text(n > 99 ? '99+' : '$n'),
      child: tilted
          ? Transform.rotate(angle: -8 * math.pi / 180, child: Icon(icon))
          : Icon(icon),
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
            ]
          : [
              NavigationDestination(
                icon: _icon(
                  Icons.assignment_turned_in_outlined,
                  'record',
                  tilted: true,
                ),
                selectedIcon: _icon(
                  Icons.assignment_turned_in,
                  'record',
                  tilted: true,
                ),
                label: l10n.navInputTab,
              ),
              NavigationDestination(
                icon: _icon(Icons.receipt_long_outlined, 'output'),
                selectedIcon: _icon(Icons.receipt_long, 'output'),
                label: l10n.navOutputTab,
              ),
              NavigationDestination(
                icon: _icon(Icons.schedule, 'history'),
                selectedIcon: _icon(Icons.watch_later, 'history'),
                label: l10n.navHistory,
              ),
              NavigationDestination(
                icon: _icon(Icons.person_outline, 'profile'),
                label: l10n.navProfile,
              ),
            ],
    );
    final nav = _TabBarStyle(child: bar);
    final profileButton = IconButton(
      tooltip: l10n.navProfile,
      style: roundIconStyle,
      icon: _icon(Icons.person_outline, 'profile'),
      onPressed: _openProfile,
    );
    final Widget screen;
    if (isAdmin) {
      // Dina: Home · Requests · Employees · Analytics.
      screen = switch (_tab) {
        0 => AdminHomeScreen(
          profile: widget.profile,
          navigationBar: nav,
          profileButton: profileButton,
          onOpenRequests: () => _select(1),
        ),
        1 => RequestsScreen(
          profile: widget.profile,
          navigationBar: nav,
          profileButton: profileButton,
        ),
        2 => EmployeesScreen(
          profile: widget.profile,
          navigationBar: nav,
          profileButton: profileButton,
        ),
        _ => AnalyticsScreen(
          navigationBar: nav,
          onOpenRequests: () => _select(1),
        ),
      };
    } else {
      screen = switch (_tab) {
        0 => RecordInputScreen(profile: widget.profile, navigationBar: nav),
        1 => YourOutputScreen(profile: widget.profile, navigationBar: nav),
        2 => HistoryScreen(navigationBar: nav),
        _ => ProfileScreen(
          key: _profile,
          profile: widget.profile,
          navigationBar: nav,
        ),
      };
    }
    return TabSwitchScope(animate: _switched, child: screen);
  }
}

/// The redesigned bottom bar: no shape behind the selected tab, only the
/// colour changes. Navy with a white icon and light teal label for Dina and
/// the employees (Ken, 2026-12-23).
class _TabBarStyle extends StatelessWidget {
  const _TabBarStyle({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    bool on(Set<WidgetState> s) => s.contains(WidgetState.selected);
    const normal = Color(0xFFEDF3FA);
    const icon = Colors.white;
    const label = Color(0xFFB4E5DB);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Brand.navy)),
      ),
      child: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 72,
          elevation: 0,
          backgroundColor: Brand.navy,
          surfaceTintColor: Colors.transparent,
          indicatorColor: Colors.transparent,
          // Nothing shows on tap or hover; keyboard focus stays visible.
          overlayColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.focused)
                ? label.withValues(alpha: .3)
                : Colors.transparent,
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (s) => IconThemeData(color: on(s) ? icon : normal, size: 24),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (s) => TextStyle(
              color: on(s) ? label : normal,
              fontSize: 12,
              fontWeight: on(s) ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}
