import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/i18n/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/toast_host.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/screens/welcome_screen.dart';
import 'features/auth/screens/change_password_screen.dart';
import 'features/home/home_shell.dart';
import 'features/splash/startup_splash.dart';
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
      builder: (context, child) => ToastHost(
        showOffline: ref.watch(authControllerProvider) is SignedIn,
        child: child ?? const SizedBox.shrink(),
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
        const ChangePasswordScreen(forced: true),
      SignedIn(:final profile) => HomeShell(
        key: ValueKey(profile.id),
        profile: profile,
      ),
      // A new key per sign-out result, so its pop-up shows every time (also
      // when Google returns before the loading screen was drawn).
      SignedOut(:final notice) => WelcomeScreen(
        key: ObjectKey(state),
        notice: notice,
      ),
    };
  }
}
