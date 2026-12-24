import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/locale_provider.dart';
import '../../core/startup/backend_ready.dart';
import 'data/device_store.dart';
import 'data/models.dart';
import 'data/repositories.dart';
import 'session_curtain.dart';

sealed class AuthState {
  const AuthState();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Not signed in. [notice] explains why, when the app signed the user out.
class SignedOut extends AuthState {
  const SignedOut([this.notice]);
  final AppError? notice;
}

class SignedIn extends AuthState {
  const SignedIn(this.profile);
  final Profile profile;
}

/// Lets tests control "now" for the 15-day rule.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// The signed-in person's id (null when signed out).
///
/// SECURITY RULE (Ken, M4-09, 2026-12-21 – "save this always"): every
/// provider that holds a person's data (output, payments, notices, Dina's
/// requests and employees, counts) must WATCH this, so another account on
/// the same phone never sees that data. The person's own data comes back
/// when they sign in again (kept on the phone under their own id).
final signedInUserIdProvider = Provider<String?>((ref) {
  final s = ref.watch(authControllerProvider);
  return s is SignedIn ? s.profile.id : null;
});

/// What a signed-out person sees (Ken, 2026-12-23): Get started first, every
/// time the app needs a login – a new phone, after Log out, or opening the
/// app while logged out – and the login screen after tapping it.
enum StartStep {
  /// Get started, coming out of the loading screen.
  opening,

  /// Get started, right after someone logged out.
  loggedOut,

  /// Tapped: the login screen (it stays there after a failed login).
  login,
}

final startStepProvider = NotifierProvider<StartStepNotifier, StartStep>(
  StartStepNotifier.new,
);

class StartStepNotifier extends Notifier<StartStep> {
  @override
  StartStep build() => StartStep.opening;

  void toLogin() => state = StartStep.login;

  /// Someone is signed in: the next log out starts at Get started again.
  void signedIn() => state = StartStep.loggedOut;
}

/// Ken's login rules (Sprint 1): the registered Gmail with its password, or
/// Google sign-in (the quick way); Forgot password emails a code;
/// stay signed in until Log out; automatic log-out after 15 days unused;
/// deactivated or unregistered accounts are signed out with a clear reason.
class AuthController extends Notifier<AuthState> {
  AuthRepository get _auth => ref.read(authRepositoryProvider);
  DeviceStore get _store => ref.read(deviceStoreProvider);

  @override
  AuthState build() {
    Future.microtask(_restore);
    return const AuthLoading();
  }

  /// App opening: keep the saved session unless it is older than 15 days.
  Future<void> _restore() async {
    try {
      // Supabase starts in the background while the loading screen shows.
      await ref.read(backendReadyProvider.future);
    } catch (_) {
      state = const SignedOut(AppError.generic);
      return;
    }
    final userId = _auth.currentUserId();
    if (userId == null) {
      state = const SignedOut();
      return;
    }
    if (_store.isExpired(userId, ref.read(clockProvider)())) {
      await _end(const SignedOut(AppError.autoLoggedOut));
      return;
    }
    await _resolve(userId, fromSavedSession: true);
  }

  /// The login screen stays behind Google's account picker (Ken,
  /// 2026-12-17: no white loading screen); the Google button shows a spinner.
  Future<void> signInWithGoogle() async {
    try {
      await _auth.signInWithGoogle();
    } on AppException catch (e) {
      state = SignedOut(e.error);
      return;
    }
    final userId = _auth.currentUserId();
    if (userId == null) {
      state = const SignedOut(AppError.generic);
      return;
    }
    await _enter(userId);
  }

  /// Email + password. Wrong password, no internet etc. are thrown back to
  /// the form (so the typed Gmail stays); account problems (not registered,
  /// deactivated) end in [SignedOut] with a notice like Google sign-in.
  Future<void> signInWithPassword(String email, String password) async {
    await _auth.signInWithPassword(email, password);
    final userId = _auth.currentUserId();
    if (userId == null) throw const AppException(AppError.generic);
    await _enter(userId);
  }

  Future<void> sendResetCode(String email) => _auth.sendResetCode(email);

  /// Forgot password (also used to set a first password): checks the emailed
  /// code, saves the new password and signs in.
  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    if (!PasswordRules.ok(newPassword)) {
      throw const AppException(AppError.weakPassword);
    }
    await _auth.verifyResetCode(email, code);
    try {
      await _auth.updatePassword(newPassword);
    } catch (_) {
      await _auth.signOut(); // never leave a half-finished sign-in behind
      rethrow;
    }
    await _auth.passwordChanged(); // their own password now
    final userId = _auth.currentUserId();
    if (userId == null) throw const AppException(AppError.generic);
    await _enter(userId);
  }

  /// The first sign-in (Ken, 2026-12-24): the person came in with Google and
  /// has no password they know, so only the new one is asked. Works only while
  /// the account is marked for it; later changes use [changePassword].
  Future<void> makeOwnPassword(String newPassword) async {
    if (!PasswordRules.ok(newPassword)) {
      throw const AppException(AppError.weakPassword);
    }
    final s = state;
    if (s is! SignedIn || !s.profile.mustChangePassword) {
      throw const AppException(AppError.generic);
    }
    try {
      await _auth.updatePassword(newPassword);
      _ownPasswordSaved = s.profile.id;
    } on AppException catch (e) {
      // Saved a moment ago, but the internet dropped before the mark was
      // cleared: trying again must not get stuck on "same password".
      if (e.error != AppError.samePassword ||
          _ownPasswordSaved != s.profile.id) {
        rethrow;
      }
    }
    await _ownPasswordDone();
  }

  /// Whose own password was saved in this run of the app.
  String? _ownPasswordSaved;

  /// Clears the "must make a password" mark and shows the fresh profile.
  Future<void> _ownPasswordDone() async {
    await _auth.passwordChanged();
    final profile = await _auth.loadProfile();
    await _store.cacheProfile(profile);
    state = SignedIn(profile);
  }

  /// Signed in: set a new password (Profile -> Change password). The old
  /// password must be typed and is checked first (Ken, 2026-12-17).
  Future<void> changePassword(String oldPassword, String newPassword) async {
    if (!PasswordRules.ok(newPassword)) {
      throw const AppException(AppError.weakPassword);
    }
    if (newPassword == oldPassword) {
      throw const AppException(AppError.samePassword);
    }
    final s = state;
    if (s is! SignedIn) throw const AppException(AppError.generic);
    await _auth.verifyPassword(s.profile.email, oldPassword);
    await _auth.updatePassword(newPassword);
    await _ownPasswordDone();
  }

  /// Accepted: opens the account behind the "Logging in" screen (Ken,
  /// 2026-12-24). A wrong password never gets here, it stays on the form.
  Future<void> _enter(String userId) => ref
      .read(sessionCurtainProvider.notifier)
      .cover(
        SessionStep.loggingIn,
        () => _resolve(userId, fromSavedSession: false),
      );

  Future<void> _resolve(String userId, {required bool fromSavedSession}) async {
    try {
      final accountState = await _auth.accountState();
      if (accountState != AccountState.active) {
        await _end(
          SignedOut(
            accountState == AccountState.inactive
                ? AppError.inactive
                : AppError.notRegistered,
          ),
        );
        return;
      }
      final profile = await _auth.loadProfile();
      await _signedIn(profile);
    } on AppException catch (e) {
      // Offline-first: a saved session opens with the cached profile.
      final cached = _store.cachedProfile(userId);
      if (fromSavedSession &&
          e.error == AppError.noInternet &&
          cached != null) {
        await _store.markUsed(userId, ref.read(clockProvider)());
        _applyLanguage(cached.language);
        state = SignedIn(cached);
        ref.read(startStepProvider.notifier).signedIn();
        return;
      }
      await _end(SignedOut(e.error));
    }
  }

  Future<void> _signedIn(Profile profile) async {
    await _store.cacheProfile(profile);
    await _store.markUsed(profile.id, ref.read(clockProvider)());
    await _store.rememberAccount(
      RecentAccount(email: profile.email, name: profile.fullName),
    );
    _applyLanguage(profile.language);
    state = SignedIn(profile);
    ref.read(startStepProvider.notifier).signedIn();
    await _auth.touchLastSeen();
  }

  void _applyLanguage(String code) => ref
      .read(localeProvider.notifier)
      .set(Locale(code == 'fil' ? 'fil' : 'en'));

  /// The person's own Log out needs internet (Ken, 2026-12-17 – like
  /// Facebook): offline it throws noInternet and they stay signed in, so
  /// nothing waiting to be uploaded (Sprint 3 output) is left behind.
  /// Automatic log-outs (15 days, deactivated) do not need internet.
  Future<void> logOut() => ref.read(sessionCurtainProvider.notifier).cover(
    SessionStep.loggingOut,
    () async {
      await _auth.checkOnline();
      await _end(const SignedOut());
    },
  );

  Future<void> _end(SignedOut next) async {
    await _auth.signOut();
    await _store.clearProfile();
    state = next;
  }

  /// Reads the person's profile again (Profile pull-down: e.g. after the
  /// Super Admin changed their account). Offline it keeps what is shown.
  Future<void> reloadProfile() async {
    try {
      final profile = await _auth.loadProfile();
      await _store.cacheProfile(profile);
      state = SignedIn(profile);
    } on AppException {
      // No internet: keep the profile on screen.
    }
  }

  /// Saves the fields an employee may change (Ken's rule) and refreshes.
  Future<void> saveProfile({
    required String? mobileNo,
    required String? address,
    required PaymentMethod paymentMethod,
    required String? gcashNo,
    required String language,
  }) async {
    await _auth.updateMyProfile(
      mobileNo: mobileNo,
      address: address,
      paymentMethod: paymentMethod,
      gcashNo: gcashNo,
      language: language,
    );
    final profile = await _auth.loadProfile();
    await _store.cacheProfile(profile);
    _applyLanguage(profile.language);
    state = SignedIn(profile);
  }
}
