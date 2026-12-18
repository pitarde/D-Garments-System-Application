import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/common.dart';
import '../../core/widgets/screen_frame.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../auth/data/models.dart';
import '../profile/profile_screen.dart';

/// Signed-in area for Employees and the Admin: Home and Profile tabs.
/// (Output and review tabs arrive in later sprints.)
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.profile});
  final Profile profile;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nav = NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home),
          label: l10n.navHome,
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_outline),
          selectedIcon: const Icon(Icons.person),
          label: l10n.navProfile,
        ),
      ],
    );
    return _tab == 0
        ? HomeScreen(profile: widget.profile, navigationBar: nav)
        : ProfileScreen(profile: widget.profile, navigationBar: nav);
  }
}

/// Placeholder home for Sprint 1 (Employee home or Admin home).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    required this.profile,
    required this.navigationBar,
  });
  final Profile profile;
  final Widget navigationBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isAdmin = profile.role == UserRole.admin;
    final details = [
      isAdmin ? l10n.roleAdmin : l10n.roleEmployee,
      if (profile.workerType != null)
        profile.workerType == WorkerType.inside
            ? l10n.workerInside
            : l10n.workerOutside,
      ?profile.jobRoleName,
    ].join(' · ');

    return ScreenFrame(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        leading: const Padding(
          padding: EdgeInsets.all(8),
          child: AppLogo(height: 32),
        ),
      ),
      bottomNavigationBar: navigationBar,
      title: l10n.homeHello(profile.fullName),
      subtitle: details,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusBadge(
                    isAdmin ? l10n.roleAdmin : l10n.roleEmployee,
                    kind: BadgeKind.ok,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isAdmin ? l10n.adminHomeBody : l10n.employeeHomeBody,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.signedInAs(profile.email),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      secondary: [
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: Text(l10n.logout),
          onPressed: () => confirmAndLogOut(
            context,
            ref.read(authControllerProvider.notifier).logOut,
          ),
        ),
      ],
    );
  }
}
