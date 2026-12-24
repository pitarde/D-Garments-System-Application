import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_art.dart';
import '../../core/widgets/popups.dart';
import '../../l10n/generated/app_localizations.dart';

enum SessionStep { loggingIn, loggingOut }

/// What the loading screen of Log in and Log out shows; null = not there.
final sessionCurtainProvider =
    NotifierProvider<SessionCurtainNotifier, SessionStep?>(
      SessionCurtainNotifier.new,
    );

class SessionCurtainNotifier extends Notifier<SessionStep?> {
  /// The screen is fully there after this; only then the page behind changes.
  static const fadeIn = Duration(milliseconds: 220);

  /// Shown at least this long, so a fast answer does not flash.
  static const atLeast = Duration(milliseconds: 1000);

  @override
  SessionStep? build() => null;

  /// Does [work] behind the loading screen. When it fails the screen goes
  /// away at once, so the message can be read.
  Future<void> cover(SessionStep step, Future<void> Function() work) async {
    state = step;
    final minimum = Future<void>.delayed(atLeast);
    try {
      await Future<void>.delayed(fadeIn);
      await work();
      await minimum;
    } finally {
      state = null;
    }
  }
}

/// Loading screen between the login screen and the app (Ken, 2026-12-24):
/// logo, name and bar like the opening screen. It lies over every page and
/// pop-up, so nobody sees the screens change behind it.
class SessionCurtain extends ConsumerWidget {
  const SessionCurtain({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(sessionCurtainProvider);
    final still = noMotion(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        IgnorePointer(
          ignoring: step == null,
          child: AnimatedSwitcher(
            duration: still ? Duration.zero : SessionCurtainNotifier.fadeIn,
            reverseDuration: still
                ? Duration.zero
                : const Duration(milliseconds: 350),
            layoutBuilder: (current, previous) =>
                Stack(fit: StackFit.expand, children: [...previous, ?current]),
            child: step == null
                ? const SizedBox.shrink()
                : _LoadingView(key: ValueKey(step), step: step, still: still),
          ),
        ),
      ],
    );
  }
}

class _LoadingView extends StatefulWidget {
  const _LoadingView({super.key, required this.step, required this.still});
  final SessionStep step;
  final bool still;

  @override
  State<_LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<_LoadingView> {
  /// Kept: logging in may switch the app to the person's language meanwhile.
  String? _text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = _text ??= switch (widget.step) {
      SessionStep.loggingIn => l10n.loggingIn,
      SessionStep.loggingOut => l10n.loggingOut,
    };
    return BlockSemantics(
      child: DarkStatusIcons(
        child: Material(
          key: const ValueKey('session-loading'),
          color: Colors.white,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLockup(markHeight: 110, nameWidth: 210, gap: 16),
                const SizedBox(height: 32),
                ExcludeSemantics(
                  child: SizedBox(
                    width: 190,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: widget.still ? .6 : null,
                        minHeight: 8,
                        color: Brand.navy,
                        backgroundColor: const Color(0xFFE4E9F0),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: Brand.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
