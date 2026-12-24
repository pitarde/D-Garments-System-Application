import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../connection/connection.dart';

/// How long a toast stays on screen.
const toastDuration = Duration(milliseconds: 3500);

/// Toasts and the "You're offline" pill FLOAT at the top of the screen,
/// just under the app bar (under "Dina's Garments"), on top of everything
/// (Ken, M2-27 + M2-31, 2026-12-20). They never push the screen, the round
/// buttons or the navigation bar: nothing moves when they appear or go.
/// They let touches through to the screen underneath.
///
/// Put it once around the whole app (`MaterialApp.builder`). Show a toast
/// with `ref.read(toastProvider.notifier).show((l10n) => l10n.someText)`.
class ToastHost extends ConsumerStatefulWidget {
  const ToastHost({super.key, required this.child, this.showOffline = true});
  final Widget child;

  /// The offline pill only makes sense when signed in (it is about syncing).
  final bool showOffline;

  @override
  ConsumerState<ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends ConsumerState<ToastHost> {
  Toast? _shown;
  Timer? _hide;

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Toast?>(toastProvider, (_, toast) {
      if (toast == null) return;
      _hide?.cancel();
      setState(() => _shown = toast);
      _hide = Timer(toastDuration, () {
        if (mounted) setState(() => _shown = null);
      });
    });
    final offline = widget.showOffline && !ref.watch(onlineProvider);
    final l10n = AppLocalizations.of(context);
    final text = _shown?.text(l10n) ?? '';
    // Just under the app bar (64 dp on the redesigned screens).
    final top = MediaQuery.paddingOf(context).top + 72;

    return Stack(
      children: [
        widget.child,
        Positioned(
          top: top,
          left: 16,
          right: 16,
          child: IgnorePointer(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Pop(
                  visible: offline,
                  child: _Pill(
                    key: const ValueKey('offline-pill'),
                    icon: Icons.cloud_off,
                    text: l10n.offlineBar,
                  ),
                ),
                _Pop(
                  visible: text.isNotEmpty,
                  child: _Pill(
                    key: ValueKey('toast-${_shown?.id}'),
                    text: text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Fades and slides a pill in from above; takes no room when hidden.
class _Pop extends StatelessWidget {
  const _Pop({required this.visible, required this.child});
  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 180),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, -0.4),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: visible ? child : const SizedBox.shrink(),
    );
  }
}

/// The dark rounded pill (Ken's picture), centred, at most ~420 wide.
class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.text, this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Semantics(
          liveRegion: true,
          container: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF2B2B2B),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
