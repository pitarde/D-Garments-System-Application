import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_theme.dart';
import 'popups.dart';

/// White top bar of the redesign: logo mark and "Dina's Garments" on the
/// left, one round button on the right, a thin line under it.
class BrandBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandBar({super.key, this.action, this.back = false});
  final Widget? action;

  /// A round back arrow before the logo (Reports).
  final bool back;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 64,
    titleSpacing: 20,
    automaticallyImplyLeading: false,
    scrolledUnderElevation: 0,
    shape: const Border(bottom: BorderSide(color: Brand.line)),
    title: Row(
      children: [
        if (back) ...[
          IconButton(
            tooltip: AppLocalizations.of(context).back,
            style: roundIconStyle,
            icon: const Icon(Icons.arrow_back, size: 20),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 9),
        ],
        ExcludeSemantics(
          child: Image.asset('assets/images/logo_mark.png', height: 34),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            AppLocalizations.of(context).appTitle,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Brand.navy,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -.3,
            ),
          ),
        ),
      ],
    ),
    actions: [?action, const SizedBox(width: 18)],
  );
}

/// Top bar of a full page opened over the tabs (Notifications, Dina's
/// Profile): only the round X, no logo and no name (Ken, 2026-12-23).
class CloseBar extends StatelessWidget implements PreferredSizeWidget {
  const CloseBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 64,
    titleSpacing: 18,
    automaticallyImplyLeading: false,
    scrolledUnderElevation: 0,
    shape: const Border(bottom: BorderSide(color: Brand.line)),
    title: IconButton(
      tooltip: AppLocalizations.of(context).closeLabel,
      style: roundIconStyle,
      icon: const Icon(Icons.close, size: 20),
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  );
}

/// Top bar of a detail page: a round back arrow and where it goes back to.
class BackBar extends StatelessWidget implements PreferredSizeWidget {
  const BackBar(this.title, {super.key});
  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 64,
    titleSpacing: 18,
    automaticallyImplyLeading: false,
    scrolledUnderElevation: 0,
    shape: const Border(bottom: BorderSide(color: Brand.line)),
    title: Row(
      children: [
        IconButton(
          tooltip: AppLocalizations.of(context).back,
          style: roundIconStyle,
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Brand.navy,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -.3,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Opens [page] over the tabs; it slides in from the right to the left, no
/// fade (Ken, 2026-12-23). Close with its X or arrow, or the phone's Back.
Future<T?> openFullPage<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push(
      PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ),
          ),
          child: child,
        ),
      ),
    );
