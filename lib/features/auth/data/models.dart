/// Data shapes used by the Accounts and Login module (Sprint 1).
library;

enum UserRole { employee, admin, superAdmin }

UserRole roleFromDb(String value) => switch (value) {
  'admin' => UserRole.admin,
  'super_admin' => UserRole.superAdmin,
  _ => UserRole.employee,
};

enum WorkerType { inside, outside }

enum PaymentMethod { cash, gcash }

class JobRole {
  const JobRole({required this.id, required this.name});
  final String id;
  final String name;
}

/// The signed-in person's profile (read from Supabase, cached on the phone
/// so the app opens without internet).
class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.workerType,
    this.jobRoleName,
    this.mobileNo,
    this.address,
    this.paymentMethod = PaymentMethod.cash,
    this.gcashNo,
    this.language = 'en',
    this.mustChangePassword = false,
  });

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final WorkerType? workerType;
  final String? jobRoleName;
  final String? mobileNo;
  final String? address;
  final PaymentMethod paymentMethod;
  final String? gcashNo;
  final String language;

  /// Signed in with a temporary password from the Super Admin: the app makes
  /// them set their own password first (Ken, 2026-12-17).
  final bool mustChangePassword;

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
    id: j['id'] as String,
    fullName: j['full_name'] as String,
    email: j['email'] as String,
    role: roleFromDb(j['role'] as String),
    workerType: switch (j['worker_type']) {
      'inside' => WorkerType.inside,
      'outside' => WorkerType.outside,
      _ => null,
    },
    jobRoleName:
        (j['job_roles'] as Map<String, dynamic>?)?['name'] as String? ??
        j['job_role_name'] as String?,
    mobileNo: j['mobile_no'] as String?,
    address: j['address'] as String?,
    paymentMethod: j['payment_pref'] == 'gcash'
        ? PaymentMethod.gcash
        : PaymentMethod.cash,
    gcashNo: j['gcash_no'] as String?,
    language: (j['language'] as String?) ?? 'en',
    mustChangePassword: j['must_change_password'] == true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'email': email,
    'role': switch (role) {
      UserRole.admin => 'admin',
      UserRole.superAdmin => 'super_admin',
      UserRole.employee => 'employee',
    },
    'worker_type': workerType?.name,
    'job_role_name': jobRoleName,
    'mobile_no': mobileNo,
    'address': address,
    'payment_pref': paymentMethod.name,
    'gcash_no': gcashNo,
    'language': language,
    'must_change_password': mustChangePassword,
  };
}

/// A person who signed in on this phone before (shown on the login screen).
class RecentAccount {
  const RecentAccount({required this.email, required this.name});
  final String email;
  final String name;

  Map<String, String> toJson() => {'email': email, 'name': name};
  factory RecentAccount.fromJson(Map<String, dynamic> j) =>
      RecentAccount(email: j['email'] as String, name: j['name'] as String);
}

/// The Sign-up request sent from this phone (id + secret token).
class SignupRequestRef {
  const SignupRequestRef({required this.id, required this.token});
  final String id;
  final String token;
}

enum RequestStatus { pending, approved, declined, deleted }

class RegistrationStatus {
  const RegistrationStatus({
    required this.status,
    this.fullName,
    this.email,
    this.declineReason,
    this.createdAt,
  });
  final RequestStatus status;
  final String? fullName;
  final String? email;
  final String? declineReason;
  final DateTime? createdAt;
}

class SignupForm {
  const SignupForm({
    required this.fullName,
    required this.email,
    required this.mobileNo,
    required this.address,
    required this.workerType,
    required this.jobRoleId,
  });
  final String fullName;
  final String email;
  final String mobileNo;
  final String address;
  final WorkerType workerType;
  final String jobRoleId;
}

/// Errors the screens know how to explain (in English and Filipino).
enum AppError {
  noInternet,
  generic,
  alreadyRegistered,
  requestPending,
  requestDeclined,
  notRegistered,
  inactive,
  canceled,
  autoLoggedOut,
  googleNotConfigured,
  gcashRequired,
  wrongLogin,
  tooManyTries,
  codeInvalid,
  weakPassword,
  wrongOldPassword,
  samePassword,
  // Module 2 (server codes from migration 10).
  alreadyTimedOut,
  dayClosed,
  zeroReasonRequired,
  requestOpen,
  nothingToRequest,
  operationNotAllowed,
  piecesInvalid,
  notYourRequest,
  ratePending,
  alreadyPaid,
  noRateForPaid,
  // Ken's time rule (2026-12-21).
  timeInTooEarly,
  // Audit fixes (2026-12-24).
  /// The server refused it for good: sending it again never helps.
  notAccepted,

  /// The account can't record any more (deactivated or not an employee).
  notEmployee,
  tooManySignups,
}

/// Password rule for app accounts: the same as the Super Admin's (confirmed by
/// Ken, 2026-12-17)
/// and Supabase's project-wide minimum length of 12.
abstract final class PasswordRules {
  static bool longEnough(String p) => p.length >= 12;
  static bool hasUpper(String p) => p.contains(RegExp(r'[A-Z]'));
  static bool hasSpecial(String p) => p.contains(RegExp(r'[^A-Za-z0-9]'));
  static bool ok(String p) => longEnough(p) && hasUpper(p) && hasSpecial(p);
}

class AppException implements Exception {
  const AppException(this.error);
  final AppError error;
  @override
  String toString() => 'AppException($error)';
}
