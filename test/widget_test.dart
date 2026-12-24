import 'dart:async';

import 'dart:math' as math;

import 'package:d_garments_app/features/home/badges.dart';
import 'package:d_garments_app/features/admin/data/admin_repository.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/app.dart';
import 'package:d_garments_app/l10n/generated/app_localizations.dart';
import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/core/widgets/brand_art.dart';
import 'package:d_garments_app/core/widgets/common.dart';
import 'package:d_garments_app/features/auth/screens/welcome_screen.dart';
import 'package:d_garments_app/features/splash/first_launch_screen.dart';
import 'package:d_garments_app/features/splash/startup_splash.dart';
import 'package:d_garments_app/features/auth/auth_controller.dart';
import 'package:d_garments_app/features/auth/data/device_store.dart';
import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:d_garments_app/features/auth/data/repositories.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ------------------------------------------------------------------ fakes
class FakeAuth implements AuthRepository {
  String? userId;
  AccountState state = AccountState.active;
  AppException? signInError;
  Profile profile = const Profile(
    id: 'u1',
    fullName: 'Maria Reyes',
    email: 'maria@gmail.com',
    role: UserRole.employee,
    workerType: WorkerType.inside,
    jobRoleName: 'Sewer',
  );
  int touches = 0;
  int signOuts = 0;
  Map<String, Object?>? savedProfile;

  @override
  String? currentUserId() => userId;

  /// Holds Google sign-in open (like the account picker being on screen).
  Completer<void>? googleGate;
  @override
  Future<void> signInWithGoogle() async {
    if (googleGate != null) await googleGate!.future;
    if (signInError != null) throw signInError!;
    userId = profile.id;
  }

  // Email + password (test values only).
  String password = 'Correct-Password1!';
  String? resetCodeFor;
  String? newPassword;
  @override
  Future<void> signInWithPassword(String email, String password) async {
    if (email != profile.email || password != this.password) {
      throw const AppException(AppError.wrongLogin);
    }
    userId = profile.id;
  }

  @override
  Future<void> sendResetCode(String email) async => resetCodeFor = email;
  @override
  Future<void> verifyResetCode(String email, String code) async {
    if (email != resetCodeFor || code != '123456') {
      throw const AppException(AppError.codeInvalid);
    }
    userId = profile.id;
  }

  @override
  Future<void> updatePassword(String password) async {
    // Like Supabase: the same password again is refused.
    if (password == newPassword) {
      throw const AppException(AppError.samePassword);
    }
    newPassword = this.password = password;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    userId = null;
  }

  @override
  Future<AccountState> accountState() async => state;

  /// Temporary password from the Super Admin (server-side mark).
  bool mustChange = false;
  int passwordChangedCalls = 0;
  bool failPasswordChanged = false;
  @override
  Future<Profile> loadProfile() async => Profile(
    id: profile.id,
    fullName: profile.fullName,
    email: profile.email,
    role: profile.role,
    workerType: profile.workerType,
    jobRoleName: profile.jobRoleName,
    mobileNo: profile.mobileNo,
    address: profile.address,
    paymentMethod: profile.paymentMethod,
    gcashNo: profile.gcashNo,
    language: profile.language,
    mustChangePassword: mustChange,
  );
  bool online = true;
  @override
  Future<void> checkOnline() async {
    if (!online) throw const AppException(AppError.noInternet);
  }

  @override
  Future<void> verifyPassword(String email, String password) async {
    if (email != profile.email || password != this.password) {
      throw const AppException(AppError.wrongOldPassword);
    }
  }

  @override
  Future<void> passwordChanged() async {
    if (failPasswordChanged) throw const AppException(AppError.noInternet);
    passwordChangedCalls++;
    mustChange = false;
  }

  @override
  Future<void> touchLastSeen() async => touches++;
  @override
  Future<void> updateMyProfile({
    required String? mobileNo,
    required String? address,
    required PaymentMethod paymentMethod,
    required String? gcashNo,
    required String language,
  }) async {
    if (failSave) throw const AppException(AppError.noInternet);
    savedProfile = {
      'mobile': mobileNo,
      'address': address,
      'payment': paymentMethod,
      'gcash': gcashNo,
      'language': language,
    };
    profile = Profile(
      id: profile.id,
      fullName: profile.fullName,
      email: profile.email,
      role: profile.role,
      workerType: profile.workerType,
      jobRoleName: profile.jobRoleName,
      mobileNo: mobileNo,
      address: address,
      paymentMethod: paymentMethod,
      gcashNo: gcashNo,
      language: language,
    );
  }

  /// The next profile saves fail (no internet).
  bool failSave = false;
}

class FakeSignup implements SignupRepository {
  SignupForm? sent;
  AppException? rolesError;
  AppException? submitError;
  RegistrationStatus current = const RegistrationStatus(
    status: RequestStatus.pending,
    fullName: 'Ana Santos',
    email: 'ana@gmail.com',
  );

  @override
  Future<List<JobRole>> jobRoles() async {
    if (rolesError != null) throw rolesError!;
    return const [
      JobRole(id: 'r1', name: 'Sewer'),
      JobRole(id: 'r2', name: 'Trimmer'),
    ];
  }

  @override
  Future<SignupRequestRef> submit(SignupForm form) async {
    if (submitError != null) throw submitError!;
    sent = form;
    return const SignupRequestRef(id: 'req1', token: 'tok1');
  }

  @override
  Future<RegistrationStatus> status(SignupRequestRef ref) async => current;
}

// ----------------------------------------------------------------- helpers
/// Scrolls the item into view first (small phones scroll the login screen).
Future<void> tapOn(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pumpAndSettle();
  await t.tap(f.first);
}

/// "Log in" is the title and the button of the login screen.
final logInButton = find.widgetWithText(MainButton, 'Log in');

Future<(FakeAuth, FakeSignup, SharedPreferences)> pumpApp(
  WidgetTester tester, {
  FakeAuth? auth,
  FakeSignup? signup,
  Map<String, Object> prefs = const {},
  Size size = const Size(360, 640),
  DateTime? now,
  bool settle = true,
  bool getStarted = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  // A test has no real screen: treat the first picture as shown at once.
  StartupSplash.screenReady = () async {};
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({...prefs});
  final sp = await SharedPreferences.getInstance();
  final a = auth ?? FakeAuth();
  final s = signup ?? FakeSignup();
  // One stand-in repository per account, like the app (Ken's M4-09 rule).
  final outputRepos = <String?, SampleOutputRepository>{};
  final adminRepos = <String?, SampleAdminRepository>{};
  final badgeRepos = <String?, SampleBadgeRepository>{};
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null, // same as the app: no silent retries
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sp),
        authRepositoryProvider.overrideWithValue(a),
        signupRepositoryProvider.overrideWithValue(s),
        if (now != null) clockProvider.overrideWithValue(() => now),
        outputRepositoryProvider.overrideWith(
          (ref) => outputRepos.putIfAbsent(
            ref.watch(signedInUserIdProvider),
            () => SampleOutputRepository(clock: ref.read(clockProvider)),
          ),
        ),
        adminRepositoryProvider.overrideWith(
          (ref) => adminRepos.putIfAbsent(
            ref.watch(signedInUserIdProvider),
            () => SampleAdminRepository(clock: ref.read(clockProvider)),
          ),
        ),
        badgeRepositoryProvider.overrideWith(
          (ref) => badgeRepos.putIfAbsent(
            ref.watch(signedInUserIdProvider),
            SampleBadgeRepository.new,
          ),
        ),
      ],
      child: const DGarmentsApp(),
    ),
  );
  if (settle) {
    // Get past the opening screen: its short pause has no motion, so step
    // over it before waiting for everything to settle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    // Most tests start on the login screen, past Get started.
    final start = find.text('Get started');
    if (!getStarted && start.evaluate().isNotEmpty) {
      await tester.tap(start);
      await tester.pumpAndSettle();
    }
  }
  return (a, s, sp);
}

/// Taps Log out in the pop-up and goes past Get started to the login screen.
Future<void> confirmLogOut(WidgetTester t) async {
  await t.tap(find.widgetWithText(FilledButton, 'Log out'));
  await t.pumpAndSettle();
  final start = find.text('Get started');
  if (start.evaluate().isEmpty) return; // offline: still signed in
  await t.tap(start);
  await t.pumpAndSettle();
}

/// Employees log out from the Profile tab (no Home tab since Module 2).
Future<void> openProfile(WidgetTester t) async {
  await t.tap(find.text('Profile'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('App stays in light mode when the phone is in dark mode', (
    t,
  ) async {
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(t);
    final ctx = t.element(
      find.text('Enter your registered Gmail and password.'),
    );
    expect(Theme.of(ctx).brightness, Brightness.light);
  });

  testWidgets(
    'Welcome shows Sign up and Sign in with Google on a small phone',
    (t) async {
      await pumpApp(t);
      expect(
        find.text('Enter your registered Gmail and password.'),
        findsOneWidget,
      );
      expect(find.text('Sign up'), findsWidgets);
      expect(find.byTooltip('Sign in with Google'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('Welcome has a landscape layout (640x360) without overflow', (
    t,
  ) async {
    await pumpApp(t, size: const Size(640, 360));
    expect(find.byTooltip('Sign in with Google'), findsOneWidget);
    // Two panes: logo on the left, form on the right.
    expect(
      t.getRect(find.byType(BrandLockup)).right,
      lessThan(t.getRect(find.byType(TextFormField).first).left),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('Sign-up form checks the Gmail address and sends the request', (
    t,
  ) async {
    final (_, signup, sp) = await pumpApp(t);
    await tapOn(t, find.widgetWithText(TextButton, 'Sign up'));
    await t.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'Ana Santos');
    await t.enterText(fields.at(1), 'ana@yahoo.com');
    await t.enterText(fields.at(2), '0917 123 4567');
    await t.enterText(fields.at(3), 'Brgy. Uno');
    await t.tap(find.text('Send request'));
    await t.pumpAndSettle();
    expect(
      find.text('Enter a Gmail address, e.g. name@gmail.com.'),
      findsOneWidget,
    );
    expect(
      find.text('Please fill this in.'),
      findsNWidgets(2),
    ); // worker type + job role

    await t.enterText(fields.at(1), 'Ana@Gmail.com');
    await tapOn(t, find.text('Where do you work?'));
    await t.pumpAndSettle();
    await t.tap(find.text('Inside').last);
    await t.pumpAndSettle();
    await tapOn(t, find.text('Job role'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sewer').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Send request'));
    await t.pumpAndSettle();

    expect(signup.sent?.email, 'ana@gmail.com');
    expect(signup.sent?.workerType, WorkerType.inside);
    expect(find.text('Request sent'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(sp.getString('signup_request'), contains('tok1'));

    // Back on the login screen the request can be checked right away – no
    // app restart needed (Ken's tests S1-03 / S1-09).
    await tapOn(t, find.text('Back to start'));
    await t.pumpAndSettle();
    expect(find.text('Check my sign-up request'), findsOneWidget);
    await tapOn(t, find.text('Check my sign-up request'));
    await t.pumpAndSettle();
    expect(find.text('Pending'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('A declined request shows the reason', (t) async {
    final signup = FakeSignup()
      ..current = const RegistrationStatus(
        status: RequestStatus.declined,
        fullName: 'Ana Santos',
        declineReason: 'Please confirm your job role with Dina.',
      );
    await pumpApp(
      t,
      signup: signup,
      prefs: {'signup_request': '{"id":"req1","token":"tok1"}'},
    );
    await tapOn(t, find.text('Check my sign-up request'));
    await t.pumpAndSettle();
    expect(find.text('Declined'), findsOneWidget);
    expect(
      find.textContaining('Please confirm your job role with Dina.'),
      findsOneWidget,
    );
  });

  testWidgets('Unregistered Google account is refused with a clear message', (
    t,
  ) async {
    final auth = FakeAuth()..state = AccountState.notRegistered;
    await pumpApp(t, auth: auth);
    await tapOn(t, find.byTooltip('Sign in with Google'));
    await t.pumpAndSettle();
    expect(
      find.textContaining('This account is not registered'),
      findsOneWidget,
    );
    expect(find.text("Can't sign in"), findsOneWidget); // pop-up over Welcome
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(
      find.text('Enter your registered Gmail and password.'),
      findsOneWidget,
    );
    expect(auth.signOuts, 1);
  });

  testWidgets(
    'Canceling Google sign-in stays on Welcome with a "canceled" pop-up',
    (t) async {
      final auth = FakeAuth()
        ..signInError = const AppException(AppError.canceled);
      await pumpApp(t, auth: auth);
      await tapOn(t, find.byTooltip('Sign in with Google'));
      await t.pump(); // loading
      await t.pump(); // back to Welcome
      await t.pump(); // pop-up appears after the first frame
      expect(find.text('Sign-in was canceled.'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing); // a floating toast now
      expect(
        find.text('Enter your registered Gmail and password.'),
        findsOneWidget,
      );
      expect(find.text('Sign up'), findsWidgets);
      await t.pumpAndSettle(const Duration(seconds: 5));
    },
  );

  testWidgets(
    'Google account picker: the login screen stays behind it (no white screen)',
    (t) async {
      final auth = FakeAuth()..googleGate = Completer<void>();
      await pumpApp(t, auth: auth);
      await tapOn(t, find.byTooltip('Sign in with Google'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(logInButton, findsOneWidget); // still the login screen
      expect(
        find.byKey(const ValueKey('google-busy')),
        findsOneWidget,
      ); // spinner on the button
      auth.googleGate!.complete();
      await t.pumpAndSettle();
      expect(find.text('Hello, Maria Reyes'), findsOneWidget);
    },
  );

  testWidgets(
    'Unregistered Google account refused by Supabase (sign-ups off): same pop-up, nothing created',
    (t) async {
      final auth = FakeAuth()
        ..signInError = const AppException(AppError.notRegistered);
      await pumpApp(t, auth: auth);
      await tapOn(t, find.byTooltip('Sign in with Google'));
      await t.pumpAndSettle();
      expect(
        find.textContaining('This account is not registered'),
        findsOneWidget,
      );
      expect(auth.userId, isNull); // never signed in
    },
  );

  testWidgets('Registered employee signs in, sees Home, and is remembered', (
    t,
  ) async {
    final (auth, _, sp) = await pumpApp(t);
    await tapOn(t, find.byTooltip('Sign in with Google'));
    await t.pumpAndSettle();
    expect(find.text('Hello, Maria Reyes'), findsOneWidget);
    // Employees land on Record Input (Module 2).
    expect(find.text('Not timed in yet'), findsOneWidget);
    expect(auth.touches, 1);
    expect(sp.getString('recent_accounts'), contains('maria@gmail.com'));
  });

  testWidgets(
    "M4-09 security: another account on the same phone never sees the first one's data",
    (t) async {
      final auth = FakeAuth()..userId = 'u1';
      await pumpApp(t, auth: auth, now: DateTime(2026, 12, 19, 8));
      expect(find.text('Hello, Maria Reyes'), findsOneWidget);
      await tapOn(t, find.text('Time in'));
      await t.pumpAndSettle();
      expect(find.text('Recording today'), findsOneWidget);

      Future<void> logOut() async {
        await openProfile(t);
        await tapOn(t, find.text('Log out'));
        await t.pumpAndSettle();
        await confirmLogOut(t);
      }

      // Maria logs out; a new account (Apple) signs in on the same phone.
      await logOut();
      final maria = auth.profile;
      auth.profile = const Profile(
        id: 'u2',
        fullName: 'Apple Cruz',
        email: 'apple@gmail.com',
        role: UserRole.employee,
        workerType: WorkerType.inside,
        jobRoleName: 'Sewer',
      );
      await tapOn(t, find.byTooltip('Sign in with Google'));
      await t.pumpAndSettle();
      expect(find.text('Hello, Apple Cruz'), findsOneWidget);
      expect(find.text('Recording today'), findsNothing);
      expect(find.text('Not timed in yet'), findsOneWidget);

      // Maria signs in again: her own day is back.
      await logOut();
      auth.profile = maria;
      await tapOn(t, find.byTooltip('Sign in with Google'));
      await t.pumpAndSettle();
      expect(find.text('Hello, Maria Reyes'), findsOneWidget);
      expect(find.text('Recording today'), findsOneWidget);
    },
  );

  testWidgets('Log out asks first, then shows recent accounts', (t) async {
    final auth = FakeAuth()..userId = 'u1';
    await pumpApp(t, auth: auth);
    await openProfile(t);
    await tapOn(t, find.text('Log out'));
    await t.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await confirmLogOut(t);
    expect(
      find.text('Enter your registered Gmail and password.'),
      findsOneWidget,
    );
    await tapOn(t, find.text('Use a saved login'));
    await t.pumpAndSettle();
    expect(find.text('Recent accounts on this phone'), findsOneWidget);
    await t.tap(find.text('maria@gmail.com'));
    await t.pumpAndSettle();
    // Picking a saved login fills in the Gmail; a password or Google is still needed.
    expect(
      find.widgetWithText(TextFormField, 'maria@gmail.com'),
      findsOneWidget,
    );
    expect(find.text('Hello, Maria Reyes'), findsNothing);
  });

  testWidgets(
    'Log out needs internet: offline it explains and stays signed in',
    (t) async {
      final auth = FakeAuth()
        ..userId = 'u1'
        ..online = false;
      await pumpApp(t, auth: auth);
      await openProfile(t);
      await tapOn(t, find.text('Log out'));
      await t.pumpAndSettle();
      await confirmLogOut(t);
      expect(
        find.text('No internet – you are still signed in'),
        findsOneWidget,
      );
      expect(auth.signOuts, 0);
      await t.tap(find.text('OK'));
      await t.pumpAndSettle();
      expect(auth.userId, 'u1'); // still signed in, still on Profile

      // Back online: Log out works.
      auth.online = true;
      await tapOn(t, find.text('Log out'));
      await t.pumpAndSettle();
      await confirmLogOut(t);
      expect(auth.signOuts, 1);
      expect(logInButton, findsOneWidget);
    },
  );

  testWidgets('Stays signed in when reopened within 15 days', (t) async {
    final now = DateTime(2026, 12, 20);
    final auth = FakeAuth()..userId = 'u1';
    await pumpApp(
      t,
      auth: auth,
      now: now,
      prefs: {
        'last_used_u1': now
            .subtract(const Duration(days: 14))
            .millisecondsSinceEpoch,
      },
    );
    expect(find.text('Hello, Maria Reyes'), findsOneWidget);
  });

  testWidgets('Logged out automatically after 15 days without use', (t) async {
    final now = DateTime(2026, 12, 20);
    final auth = FakeAuth()..userId = 'u1';
    await pumpApp(
      t,
      auth: auth,
      now: now,
      prefs: {
        'last_used_u1': now
            .subtract(const Duration(days: 16))
            .millisecondsSinceEpoch,
      },
    );
    expect(find.textContaining('not used for 15 days'), findsOneWidget);
    expect(auth.userId, isNull);
  });

  testWidgets('Deactivated account is signed out with a message', (t) async {
    final auth = FakeAuth()
      ..userId = 'u1'
      ..state = AccountState.inactive;
    await pumpApp(t, auth: auth);
    expect(find.textContaining('deactivated'), findsOneWidget);
  });

  testWidgets(
    'Profile: GCash needs a number; saving sends only allowed fields',
    (t) async {
      final auth = FakeAuth()..userId = 'u1';
      await pumpApp(t, auth: auth);
      await t.tap(find.text('Profile'));
      await t.pumpAndSettle();
      expect(find.text('Maria Reyes'), findsOneWidget); // read-only name
      await t.ensureVisible(find.text('GCash'));
      await t.pumpAndSettle();
      await t.tap(find.text('GCash'));
      await t.pumpAndSettle();
      await t.tap(find.text('Save changes'));
      await t.pumpAndSettle();
      expect(
        find.text('Enter your GCash number, or choose Cash.'),
        findsOneWidget,
      );
      await t.ensureVisible(find.byKey(const ValueKey('profile-gcash')));
      await t.enterText(
        find.byKey(const ValueKey('profile-gcash')),
        '0917 555 0000',
      );
      await t.tap(find.text('Save changes'));
      await t.pumpAndSettle();
      expect(auth.savedProfile?['payment'], PaymentMethod.gcash);
      expect(auth.savedProfile?['gcash'], '0917 555 0000');
      expect(find.text('Changes saved.'), findsOneWidget);
    },
  );

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    testWidgets(
      'Welcome back with a recent account fits ${size.width.toInt()}x${size.height.toInt()}',
      (t) async {
        final auth = FakeAuth()..userId = 'u1';
        await pumpApp(t, auth: auth, size: size);
        await openProfile(t);
        await tapOn(t, find.text('Log out'));
        await t.pumpAndSettle();
        await confirmLogOut(t);
        expect(logInButton, findsOneWidget);
        expect(find.text('Use a saved login'), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.ensureVisible(find.byTooltip('Sign in with Google'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Email + password: wrong password stays on the form, right one opens Home',
    (t) async {
      await pumpApp(t);
      await tapOn(t, logInButton);
      await t.pumpAndSettle();
      expect(find.text('Please fill this in.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
      await t.enterText(find.byType(TextFormField).at(0), 'Maria@Gmail.com ');
      await t.enterText(find.byType(TextFormField).at(1), 'wrong');
      await tapOn(t, logInButton);
      await t.pumpAndSettle();
      expect(find.textContaining('Wrong email or password'), findsOneWidget);
      expect(
        find.widgetWithText(TextFormField, 'Maria@Gmail.com '),
        findsOneWidget,
      ); // kept
      await t.enterText(find.byType(TextFormField).at(1), 'Correct-Password1!');
      await tapOn(t, logInButton);
      await t.pumpAndSettle();
      expect(find.text('Hello, Maria Reyes'), findsOneWidget);
    },
  );

  testWidgets('Forgot password: emailed code + new password (rules) signs in', (
    t,
  ) async {
    final (auth, _, _) = await pumpApp(t);
    await t.enterText(find.byType(TextFormField).at(0), 'maria@gmail.com');
    await tapOn(t, find.text('Forgot password?'));
    await t.pumpAndSettle();
    expect(find.text('Reset your password'), findsWidgets);
    await t.tap(find.text('Send code'));
    await t.pumpAndSettle();
    expect(auth.resetCodeFor, 'maria@gmail.com');
    expect(find.textContaining('a code was sent'), findsOneWidget);

    await t.enterText(find.byType(TextFormField).at(0), '999999');
    await t.enterText(find.byType(TextFormField).at(1), 'short');
    await t.enterText(find.byType(TextFormField).at(2), 'short');
    await t.tap(find.text('Save password and sign in'));
    await t.pumpAndSettle();
    expect(
      find.text('This password does not follow the rules below.'),
      findsOneWidget,
    );

    await t.enterText(find.byType(TextFormField).at(1), 'New-Password22');
    await t.enterText(find.byType(TextFormField).at(2), 'New-Password22');
    await t.tap(find.text('Save password and sign in'));
    await t.pumpAndSettle();
    expect(find.textContaining('code is wrong or has expired'), findsOneWidget);

    await t.enterText(find.byType(TextFormField).at(0), '123456');
    await t.tap(find.text('Save password and sign in'));
    await t.pumpAndSettle();
    expect(auth.newPassword, 'New-Password22');
    expect(find.text('Hello, Maria Reyes'), findsOneWidget);
  });

  testWidgets(
    'Sign-up screen: "Already have an account? Sign in" goes back to the login screen',
    (t) async {
      await pumpApp(t);
      await tapOn(t, find.widgetWithText(TextButton, 'Sign up'));
      await t.pumpAndSettle();
      expect(find.text('Already have an account?'), findsOneWidget);
      expect(t.takeException(), isNull);
      await tapOn(t, find.widgetWithText(TextButton, 'Sign in'));
      await t.pumpAndSettle();
      expect(logInButton, findsOneWidget);
    },
  );

  testWidgets(
    'Sign-up: buttons stay pinned when the keyboard opens; dropdown list is as wide as its box; Address = Full name size',
    (t) async {
      await pumpApp(t);
      await tapOn(t, find.widgetWithText(TextButton, 'Sign up'));
      await t.pumpAndSettle();
      final before = t.getRect(find.text('Send request'));

      // Address is one line, the same height and width as Full name.
      final name = t.getRect(find.widgetWithText(TextFormField, 'Full name'));
      final address = t.getRect(find.widgetWithText(TextFormField, 'Address'));
      expect(address.height, name.height);
      expect(address.width, name.width);

      // Tap the last text box; the keyboard (300 px) then opens, like on a phone.
      await tapOn(t, find.widgetWithText(TextFormField, 'Address'));
      await t.pump();
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      expect(t.getRect(find.text('Send request')), before); // did not move up
      final screenH = t.view.physicalSize.height / t.view.devicePixelRatio;
      expect(
        t.getRect(find.widgetWithText(TextFormField, 'Address')).bottom,
        lessThanOrEqualTo(screenH - 300),
      ); // still visible above the keyboard
      t.view.resetViewInsets();
      await t.pumpAndSettle();

      // The open list is exactly as wide as the "Where do you work?" box.
      await tapOn(t, find.text('Where do you work?'));
      await t.pumpAndSettle();
      final box = t.getRect(
        find.byWidgetPredicate((w) => w is AppDropdown<WorkerType>),
      );
      final menu = t.getRect(find.byKey(const ValueKey('dropdown-list')));
      expect(menu.width, closeTo(box.width, 1));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Login screen: light page, white Email and Password boxes (redesign)',
    (t) async {
      await pumpApp(t);
      // The main button still fits a small phone (360x640) without scrolling.
      expect(t.getRect(logInButton).bottom, lessThan(640));
      final page = t.widget<Scaffold>(find.byType(Scaffold).first);
      final bg =
          page.backgroundColor ??
          Theme.of(t.element(find.byType(Scaffold).first))
              .scaffoldBackgroundColor;
      expect(bg, Brand.background);
      final box = t.widget<InputDecorator>(
        find.descendant(
          of: find.byType(TextFormField).first,
          matching: find.byType(InputDecorator),
        ),
      );
      expect(box.decoration.fillColor, Colors.white);
    },
  );

  testWidgets(
    'Opening screen like the reference: mark where Android left it, then name, loading bar, then login',
    (t) async {
      await pumpApp(t, settle: false);
      await t
          .pump(); // first frame = Android's start screen picture (mark only)
      expect(find.byKey(const ValueKey('startup-splash')), findsOneWidget);
      final mark = find.image(const AssetImage('assets/images/logo_mark.png'));
      final name = find.image(const AssetImage('assets/images/logo_name.png'));
      final start = t.getRect(mark);
      expect(start.center.dy, closeTo(320, 1)); // centre of a 640 px screen
      expect(
        start.width,
        closeTo(130, 0.5),
      ); // same size as Android's start screen
      expect(
        t
            .widget<Opacity>(
              find.ancestor(of: name, matching: find.byType(Opacity)).first,
            )
            .opacity,
        0,
      );

      await t.pump(
        const Duration(milliseconds: 150),
      ); // logo alone (0.2 s hold)
      expect(t.getRect(mark).center.dy, closeTo(320, 1));
      await t.pump(const Duration(milliseconds: 100)); // move starts
      await t.pump(const Duration(milliseconds: 300)); // half-way: still moving
      final mid = t.getRect(mark).center.dy;
      expect(mid, lessThan(320));
      await t.pump(const Duration(milliseconds: 500)); // move done, name shown
      expect(t.getRect(mark).center.dy, lessThan(mid));
      expect(
        t
            .widget<Opacity>(
              find.ancestor(of: name, matching: find.byType(Opacity)).first,
            )
            .opacity,
        1,
      );
      final m = t.getRect(mark), n = t.getRect(name);
      final bar = t.getRect(find.byKey(const ValueKey('startup-loading-bar')));
      expect(m.width, closeTo(130, 0.5)); // same size
      expect(n.top, greaterThan(m.bottom)); // name under the mark
      expect(bar.top, greaterThan(n.bottom)); // loading bar under the name
      expect(n.width, closeTo(360 * 0.66, 1));

      await t.pump(const Duration(milliseconds: 700)); // bar filling
      final progress = t.widget<LinearProgressIndicator>(
        find.byKey(const ValueKey('startup-loading-bar')),
      );
      expect(progress.value, greaterThan(0.5));

      // Hand-over (0.7 s): one smooth cross-fade, on white (never black).
      await t.pump(
        const Duration(milliseconds: 250),
      ); // animation over -> hand-over starts
      await t.pump(const Duration(milliseconds: 300));
      double fadeOf(Finder f) => t
          .widgetList<FadeTransition>(
            find.ancestor(of: f, matching: find.byType(FadeTransition)),
          )
          .map((x) => x.opacity.value)
          .reduce(math.min);
      final out = fadeOf(find.byKey(const ValueKey('startup-splash')));
      final inn = fadeOf(find.byType(FirstLaunchScreen));
      expect(out, inExclusiveRange(0, 1)); // loading screen fading out
      expect(
        inn,
        inExclusiveRange(0, 1),
      ); // Get started fading in at the same time
      expect(
        out + inn,
        closeTo(1, 0.05),
      ); // together they always cover the screen
      // Fade only: the next screen does not move.
      expect(
        find.descendant(
          of: find.byType(AnimatedSwitcher).first,
          matching: find.byType(SlideTransition),
        ),
        findsNothing,
      );
      // A white background sits behind both screens.
      expect(
        t
            .widgetList<ColoredBox>(
              find.ancestor(
                of: find.byKey(const ValueKey('startup-splash')),
                matching: find.byType(ColoredBox),
              ),
            )
            .any((b) => b.color == Colors.white),
        isTrue,
      );

      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('startup-splash')), findsNothing);
      expect(find.byType(FirstLaunchScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Opening screen has no motion when the phone asks for no animations',
    (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pumpApp(t, settle: false);
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      final m = t.getRect(
        find.image(const AssetImage('assets/images/logo_mark.png')),
      );
      final n = t.getRect(
        find.image(const AssetImage('assets/images/logo_name.png')),
      );
      expect(n.top, greaterThan(m.bottom)); // already the finished picture
      await t.pump(
        const Duration(milliseconds: 900),
      ); // the still picture stays 0.8 s
      await t.pumpAndSettle();
      expect(find.byType(FirstLaunchScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Approved request: Sign in with Google, then make your own password',
    (t) async {
      final signup = FakeSignup()
        ..current = const RegistrationStatus(
          status: RequestStatus.approved,
          fullName: 'Ana Santos',
          email: 'ana@gmail.com',
        );
      final (_, _, sp) = await pumpApp(
        t,
        auth: FakeAuth()..mustChange = true,
        signup: signup,
        prefs: {'signup_request': '{"id":"req1","token":"tok1"}'},
      );
      await tapOn(t, find.text('Check my sign-up request'));
      await t.pumpAndSettle();
      expect(find.text('Approved'), findsOneWidget);
      await tapOn(t, find.widgetWithText(FilledButton, 'Sign in with Google'));
      await t.pumpAndSettle();
      expect(find.text('Make your own password'), findsOneWidget);
      expect(sp.getString('signup_request'), isNull); // request cleared
    },
  );

  testWidgets(
    'Job roles that fail to load show an error and Try again (never endless loading)',
    (t) async {
      final signup = FakeSignup()
        ..rolesError = const AppException(AppError.noInternet);
      await pumpApp(t, signup: signup);
      await tapOn(t, find.widgetWithText(TextButton, 'Sign up'));
      await t.pumpAndSettle();
      expect(
        find.textContaining('Could not load the job roles'),
        findsOneWidget,
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      signup.rolesError = null;
      await tapOn(t, find.text('Try again'));
      await t.pumpAndSettle();
      expect(find.textContaining('Could not load the job roles'), findsNothing);
      expect(find.text('Job role'), findsOneWidget);
    },
  );

  testWidgets(
    'Dropdown list unfolds down smoothly, then folds back up after a choice',
    (t) async {
      await pumpApp(t);
      await tapOn(t, find.widgetWithText(TextButton, 'Sign up'));
      await t.pumpAndSettle();
      final field = find.byWidgetPredicate((w) => w is AppDropdown<WorkerType>);
      await t.ensureVisible(field);
      await t.pumpAndSettle();
      final box = t.getRect(field);
      await t.tap(find.text('Where do you work?'));
      await t.pump(); // starts opening
      await t.pump(const Duration(milliseconds: 100)); // half-way
      final list = find.byKey(const ValueKey('dropdown-list'));
      final halfH = t.getSize(list).height;
      await t.pumpAndSettle(); // fully open
      final fullH = t.getSize(list).height;
      expect(halfH, inExclusiveRange(0, fullH)); // it grows, not pops
      // The white card with the shadow is the rounded one and wraps the
      // unfolding part, so no grey square corners show under it.
      final card = t.widget<Material>(list);
      expect(card.elevation, greaterThan(0));
      expect(card.borderRadius, BorderRadius.circular(12));
      expect(
        find.descendant(of: list, matching: find.byType(SizeTransition)),
        findsOneWidget,
      );
      expect(
        t.getRect(list).top,
        greaterThanOrEqualTo(box.bottom),
      ); // opens below the box
      expect(t.getRect(list).width, closeTo(box.width, 1));

      await t.tap(find.text('Outside').last);
      await t.pump(const Duration(milliseconds: 80)); // folding back
      expect(list, findsOneWidget);
      await t.pumpAndSettle();
      expect(list, findsNothing); // closed
      expect(
        find.text('Outside'),
        findsOneWidget,
      ); // chosen value shown in the box
    },
  );

  testWidgets('First sign-in with Google: make your own password, then Home', (
    t,
  ) async {
    final auth = FakeAuth()..mustChange = true;
    await pumpApp(t, auth: auth);
    await tapOn(t, find.byTooltip('Sign in with Google'));
    await t.pumpAndSettle();
    expect(find.text('Make your own password'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2)); // no old password
    expect(find.text('Hello, Maria Reyes'), findsNothing); // no way around it
    await t.enterText(find.byType(TextFormField).at(0), 'short');
    await t.enterText(find.byType(TextFormField).at(1), 'short');
    await tapOn(t, find.text('Save my password'));
    await t.pumpAndSettle();
    expect(
      find.text('This password does not follow the rules below.'),
      findsOneWidget,
    );
    expect(auth.newPassword, isNull);

    await t.enterText(find.byType(TextFormField).at(0), 'My-Own-Pass123');
    await t.enterText(find.byType(TextFormField).at(1), 'My-Own-Pass123');
    // The internet drops after the password was saved: trying again works.
    auth.failPasswordChanged = true;
    await tapOn(t, find.text('Save my password'));
    await t.pumpAndSettle();
    expect(find.text('Make your own password'), findsOneWidget);
    auth.failPasswordChanged = false;
    await tapOn(t, find.text('Save my password'));
    await t.pumpAndSettle();
    expect(auth.newPassword, 'My-Own-Pass123');
    expect(auth.passwordChangedCalls, 1);
    expect(find.text('Hello, Maria Reyes'), findsOneWidget); // now Home
  });

  testWidgets('Make your own password still allows Log out', (t) async {
    final auth = FakeAuth()
      ..userId = 'u1'
      ..mustChange = true;
    await pumpApp(t, auth: auth);
    await tapOn(t, find.widgetWithText(TextButton, 'Log out'));
    await t.pumpAndSettle();
    await confirmLogOut(t);
    expect(logInButton, findsOneWidget);
  });

  testWidgets('Profile: Change password any time', (t) async {
    final auth = FakeAuth()..userId = 'u1';
    await pumpApp(t, auth: auth);
    await t.tap(find.text('Profile'));
    await t.pumpAndSettle();
    await tapOn(t, find.text('Change password'));
    await t.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Current password'), findsOneWidget);
    expect(find.text('Forgot your current password?'), findsOneWidget);
    // Old password missing.
    await t.enterText(
      find.byKey(const ValueKey('new-password')),
      'Another-Pass99',
    );
    await t.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'Another-Pass9',
    );
    await tapOn(t, find.text('Save password'));
    await t.pumpAndSettle();
    expect(find.text('Type your current password.'), findsOneWidget);
    expect(find.text('The passwords do not match.'), findsOneWidget);
    // Wrong old password: nothing changes.
    await t.enterText(
      find.byKey(const ValueKey('old-password')),
      'Wrong-Old-Pass1!',
    );
    await t.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'Another-Pass99',
    );
    await tapOn(t, find.text('Save password'));
    await t.pumpAndSettle();
    expect(
      find.textContaining('The current password is wrong'),
      findsOneWidget,
    );
    expect(auth.newPassword, isNull);
    // Same as the old one: refused.
    await t.enterText(
      find.byKey(const ValueKey('old-password')),
      'Correct-Password1!',
    );
    await t.enterText(
      find.byKey(const ValueKey('new-password')),
      'Correct-Password1!',
    );
    await t.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'Correct-Password1!',
    );
    await tapOn(t, find.text('Save password'));
    await t.pumpAndSettle();
    expect(find.textContaining('different from the old one'), findsOneWidget);
    // Right old password + new one.
    await t.enterText(
      find.byKey(const ValueKey('new-password')),
      'Another-Pass99',
    );
    await t.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'Another-Pass99',
    );
    await tapOn(t, find.text('Save password'));
    await t.pumpAndSettle();
    expect(auth.newPassword, 'Another-Pass99');
    expect(find.text('Your password was changed.'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('My profile'), findsWidgets); // back on Profile
  });

  testWidgets(
    'Text boxes stop at their limit; the counter shows only near it',
    (t) async {
      await pumpApp(t);
      await tapOn(t, find.widgetWithText(TextButton, 'Sign up'));
      await t.pumpAndSettle();
      final name = find.widgetWithText(TextFormField, 'Full name');
      await t.enterText(name, 'A' * 10);
      await t.pump();
      expect(
        find.text('10/60'),
        findsNothing,
      ); // far from the limit: no counter
      await t.enterText(name, 'A' * 100); // someone types 100 letters
      await t.pump();
      final field = t.widget<EditableText>(
        find.descendant(of: name, matching: find.byType(EditableText)),
      );
      expect(field.controller.text.length, 60); // only 60 are kept
      expect(find.text('60/60'), findsOneWidget); // counter at the limit
      // Mobile number keeps 11 digits, spaced.
      final mobile = find.widgetWithText(TextFormField, 'Mobile number');
      await t.enterText(mobile, '09171234567890');
      await t.pump();
      expect(
        t
            .widget<EditableText>(
              find.descendant(of: mobile, matching: find.byType(EditableText)),
            )
            .controller
            .text
            .length,
        13, // 11 digits and 2 spaces
      );
    },
  );

  testWidgets('Sign-up dropdowns are white like the text boxes', (t) async {
    await pumpApp(t);
    await tapOn(t, find.widgetWithText(TextButton, 'Sign up'));
    await t.pumpAndSettle();
    final name = t.widget<InputDecorator>(
      find.descendant(
        of: find.widgetWithText(TextFormField, 'Full name'),
        matching: find.byType(InputDecorator),
      ),
    );
    final work = t.widget<InputDecorator>(
      find.descendant(
        of: find.byWidgetPredicate((w) => w is AppDropdown<WorkerType>),
        matching: find.byType(InputDecorator),
      ),
    );
    expect(work.decoration.filled, isTrue);
    expect(work.decoration.fillColor, name.decoration.fillColor);
  });

  testWidgets('"or continue with" is centred between the two lines', (t) async {
    await pumpApp(t);
    final x = t.getCenter(find.text('or continue with')).dx;
    final mid = t.getCenter(logInButton).dx;
    expect((x - mid).abs(), lessThan(1));
  });

  testWidgets('Globe switches English and Filipino on each tap, no menu', (
    t,
  ) async {
    final (_, _, sp) = await pumpApp(t);
    await t.tap(find.byIcon(Icons.language));
    await t.pumpAndSettle();
    expect(
      find.text('Ilagay ang iyong rehistradong Gmail at password.'),
      findsOneWidget,
    );
    expect(find.byTooltip('Mag-sign in gamit ang Google'), findsOneWidget);
    expect(sp.getString('language'), 'fil'); // remembered on this phone
    await t.tap(find.byIcon(Icons.language));
    await t.pumpAndSettle();
    expect(
      find.text('Enter your registered Gmail and password.'),
      findsOneWidget,
    );
    expect(sp.getString('language'), 'en');
  });

  testWidgets('Admin sees the Admin home', (t) async {
    final auth = FakeAuth()
      ..userId = 'u2'
      ..profile = const Profile(
        id: 'u2',
        fullName: 'Dina',
        email: 'dina@gmail.com',
        role: UserRole.admin,
      );
    await pumpApp(t, auth: auth);
    expect(find.text('Hello, Dina'), findsOneWidget);
    expect(find.text('Payment requests waiting'), findsOneWidget);
  });

  // ------------------------------------------------ redesign 2026-12-22
  testWidgets('Get started shows whenever nobody is logged in', (t) async {
    final start = find.byType(FirstLaunchScreen);
    // Also on a phone that already used the app.
    await pumpApp(
      t,
      getStarted: true,
      prefs: {
        'recent_accounts': '[{"email":"maria@gmail.com","name":"Maria"}]',
      },
    );
    expect(start, findsOneWidget);
    expect(logInButton, findsNothing);

    await t.tap(find.text('Get started'));
    await t.tap(find.text('Get started')); // a second tap changes nothing
    // The login screen rises into place while Get started fades away.
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    final rising = t.getTopLeft(find.byType(WelcomeScreen)).dy;
    await t.pumpAndSettle();
    expect(rising, greaterThan(20));
    expect(t.getTopLeft(find.byType(WelcomeScreen)).dy, 0);
    expect(start, findsNothing);
    expect(logInButton, findsOneWidget);
    // Replaced, not covered: Back can't return to it.
    expect(Navigator.of(t.element(logInButton)).canPop(), isFalse);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'Get started comes back after Log out, not after a failed login',
    (t) async {
      final auth = FakeAuth()..userId = 'u1';
      await pumpApp(t, auth: auth);
      expect(find.text('Hello, Maria Reyes'), findsOneWidget);
      await openProfile(t);
      await tapOn(t, find.text('Log out'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(FilledButton, 'Log out'));
      await t.pumpAndSettle();
      expect(find.byType(FirstLaunchScreen), findsOneWidget);
      await t.tap(find.text('Get started'));
      await t.pumpAndSettle();

      auth.state = AccountState.inactive;
      await tapOn(t, find.byTooltip('Sign in with Google'));
      await t.pumpAndSettle();
      expect(find.byType(FirstLaunchScreen), findsNothing);
      expect(find.textContaining('deactivated'), findsOneWidget);
    },
  );

  testWidgets('Welcome screen: parts enter in order; still without motion', (
    t,
  ) async {
    double shown(Finder f) => t
        .widget<Opacity>(
          find.ancestor(of: f, matching: find.byType(Opacity)).first,
        )
        .opacity;
    Future<void> show({required bool still}) async {
      await t.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            key: ValueKey(still),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: still),
              child: FirstLaunchScreen(onStart: () {}),
            ),
          ),
        ),
      );
      await t.pump();
    }

    await show(still: false);
    expect(shown(find.byType(BrandLockup)), 0);
    await t.pump(FirstLaunchScreen.handOver);
    await t.pump(const Duration(milliseconds: 400));
    expect(shown(find.byType(BrandLockup)), greaterThan(0));
    expect(shown(find.text('Get started')), 0); // last
    await t.pump(const Duration(milliseconds: 490));
    expect(shown(find.text('Get started')), 1); // settled by 890 ms

    await show(still: true);
    expect(shown(find.byType(BrandLockup)), 1);
    expect(shown(find.text('Get started')), 1);
  });

  for (final size in const [Size(320, 568), Size(360, 640), Size(640, 360)]) {
    testWidgets(
      'Redesigned screens fit ${size.width.toInt()}x${size.height.toInt()}, also with large text',
      (t) async {
        t.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpApp(t, size: size, getStarted: true);
        final screen = Offset.zero & size;
        final start = t.getRect(find.byType(FilledButton));
        expect(screen.expandToInclude(start), screen);
        expect(start.height, greaterThanOrEqualTo(48));
        expect(
          t.getRect(find.byType(BrandLockup)).bottom,
          lessThanOrEqualTo(start.top),
        );
        await t.tap(find.text('Get started'));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);

        await tapOn(t, find.text('Forgot password?'));
        await t.pumpAndSettle();
        expect(
          t.getRect(find.text('Send code')).bottom,
          lessThanOrEqualTo(size.height),
        );
        expect(t.takeException(), isNull);
        await tapOn(t, find.text('Back to log in'));
        await t.pumpAndSettle();
        expect(logInButton, findsOneWidget);

        await tapOn(t, find.widgetWithText(TextButton, 'Sign up'));
        await t.pumpAndSettle();
        expect(
          t.getRect(find.text('Send request')).bottom,
          lessThanOrEqualTo(size.height),
        );
        expect(t.takeException(), isNull);
        await tapOn(t, find.byTooltip('Back'));
        await t.pumpAndSettle();
        expect(logInButton, findsOneWidget);
      },
    );
  }

  testWidgets(
    'Tall phone: actions sit right under the form; keyboard does not move them',
    (t) async {
      await pumpApp(t, size: const Size(392, 818));
      await tapOn(t, find.text('Forgot password?'));
      await t.pumpAndSettle();
      final field = t.getRect(find.byType(TextFormField));
      final before = t.getRect(find.byType(MainButton));
      expect(before.top - field.bottom, inInclusiveRange(8, 32));
      t.view.viewInsets = const FakeViewPadding(bottom: 450);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      expect(t.getRect(find.byType(MainButton)), before);
    },
  );
}
