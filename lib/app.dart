import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/i18n/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/keyboard_closer.dart';
import 'core/widgets/popups.dart';
import 'core/widgets/toast_host.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/data/models.dart';
import 'features/auth/session_curtain.dart';
import 'features/auth/screens/welcome_screen.dart';
import 'features/auth/screens/change_password_screen.dart';
import 'features/home/home_shell.dart';
import 'features/splash/first_launch_screen.dart';
import 'features/splash/startup_splash.dart';
import 'features/update/update_strip.dart';
import 'l10n/generated/app_localizations.dart';

class DGarmentsApp extends ConsumerWidget {
  const DGarmentsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      // Ken's decision (2026-12-17): the app is always light, even when the
      // phone is set to dark mode.
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Toasts and the offline pill float at the top, over every screen.
      builder: (context, child) => KeyboardCloser(
        child: UpdateStrip(
          child: ToastHost(
            showOffline: ref.watch(authControllerProvider) is SignedIn,
            // Loading screen of Log in and Log out, over pages and pop-ups.
            child: SessionCurtain(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
      // Animated opening screen first, then the right screen for sign-in.
      home: const StartupSplash(child: AuthGate()),
    );
  }
}

/// Shows the right first screen for the current sign-in state.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authControllerProvider);
    return switch (state) {
      AuthLoading() => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      // A temporary password from the Super Admin: make their own first.
      SignedIn(:final profile) when profile.mustChangePassword =>
        const ChangePasswordScreen(),
      SignedIn(:final profile) => HomeShell(
        key: ValueKey(profile.id),
        profile: profile,
      ),
      // A new key per sign-out result, so its pop-up shows every time (also
      // when Google returns before the loading screen was drawn).
      SignedOut(:final notice) => _SignedOutStart(
        key: ObjectKey(state),
        notice: notice,
      ),
    };
  }
}

/// Signed out: Get started, then the login screen. Tapping Get started
/// lifts the logo away while the login screen rises into place (Back does
/// not return to it).
class _SignedOutStart extends ConsumerWidget {
  const _SignedOutStart({super.key, this.notice});
  final AppError? notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(startStepProvider);
    return ColoredBox(
      color: Brand.cream,
      child: AnimatedSwitcher(
        duration: noMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 600),
        // The login screen keeps its place on top while it comes in.
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        transitionBuilder: (child, animation) => AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            // Get started leaves: animation runs 1 -> 0.
            final leaving = child is FirstLaunchScreen;
            final v = leaving
                ? Curves.easeIn.transform(1 - animation.value)
                : kPopCurve.transform(animation.value).clamp(0.0, 1.0);
            return Opacity(
              opacity: leaving
                  ? (1 - 2 * v).clamp(0.0, 1.0)
                  : (2 * v).clamp(0.0, 1.0),
              child: FractionalTranslation(
                translation: Offset(0, leaving ? -.2 * v : .35 * (1 - v)),
                child: child,
              ),
            );
          },
        ),
        child: step == StartStep.login
            ? WelcomeScreen(notice: notice)
            : FirstLaunchScreen(
                afterSplash: step == StartStep.opening,
                onStart: ref.read(startStepProvider.notifier).toLogin,
              ),
      ),
    );
  }
}
