import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import 'models.dart';

/// Turns network and database errors into errors the screens can explain.
AppException mapError(Object e) {
  if (e is AppException) return e;
  if (e is AuthRetryableFetchException) {
    return const AppException(AppError.noInternet);
  }
  // Unregistered Google account refused by Supabase (sign-ups off) – also
  // matched by its wording in case the code is not passed on.
  if (e is AuthException &&
      (e.code == 'signup_disabled' ||
          e.message.contains('Signups not allowed'))) {
    return const AppException(AppError.notRegistered);
  }
  if (e is AuthException) {
    switch (e.code) {
      case 'invalid_credentials':
      case 'email_not_confirmed':
      case 'user_not_found':
        return const AppException(AppError.wrongLogin);
      case 'over_email_send_rate_limit':
      case 'over_request_rate_limit':
        return const AppException(AppError.tooManyTries);
      case 'otp_expired':
      case 'otp_disabled':
        return const AppException(AppError.codeInvalid);
      // Supabase "Allow new users to sign up" is OFF (Ken, 2026-12-17): an
      // unregistered Google account is refused before any account is made.
      case 'signup_disabled':
        return const AppException(AppError.notRegistered);
      case 'weak_password':
        return const AppException(AppError.weakPassword);
      case 'same_password':
        return const AppException(AppError.samePassword);
    }
  }
  final text = e.toString();
  if (e is SocketException ||
      e is TimeoutException ||
      text.contains('SocketException') ||
      text.contains('Failed host lookup') ||
      text.contains('ClientException')) {
    return const AppException(AppError.noInternet);
  }
  if (text.contains('TOO_MANY_REQUESTS')) {
    return const AppException(AppError.tooManySignups);
  }
  if (text.contains('ALREADY_REGISTERED')) {
    return const AppException(AppError.alreadyRegistered);
  }
  if (text.contains('REQUEST_PENDING')) {
    return const AppException(AppError.requestPending);
  }
  if (text.contains('REQUEST_DECLINED')) {
    return const AppException(AppError.requestDeclined);
  }
  if (text.contains('GCASH_NUMBER_REQUIRED')) {
    return const AppException(AppError.gcashRequired);
  }
  // Module 2 server rules (migration 20261219000002).
  const codes = {
    'ALREADY_TIMED_OUT': AppError.alreadyTimedOut,
    'DAY_CLOSED': AppError.dayClosed,
    'ZERO_REASON_REQUIRED': AppError.zeroReasonRequired,
    'REQUEST_OPEN': AppError.requestOpen,
    'NOTHING_TO_REQUEST': AppError.nothingToRequest,
    'OPERATION_NOT_ALLOWED': AppError.operationNotAllowed,
    'PIECES_INVALID': AppError.piecesInvalid,
    'NOT_YOUR_REQUEST': AppError.notYourRequest,
    'RATE_PENDING': AppError.ratePending,
    'ALREADY_PAID': AppError.alreadyPaid,
    'NO_RATE_FOR_PAID': AppError.noRateForPaid,
    'TIME_IN_TOO_EARLY': AppError.timeInTooEarly,
    'NOT_EMPLOYEE': AppError.notEmployee,
  };
  for (final MapEntry(key: code, value: error) in codes.entries) {
    if (text.contains(code)) return AppException(error);
  }
  // Any other rule of the database (P0001) or data it can't accept (22, 23):
  // it answered, so this is not an internet problem.
  if (e is PostgrestException &&
      RegExp(r'^(P0001|22|23)').hasMatch(e.code ?? '')) {
    return const AppException(AppError.notAccepted);
  }
  return const AppException(AppError.generic);
}

// ============================ Sign-up requests ===================================

abstract class SignupRepository {
  Future<List<JobRole>> jobRoles();
  Future<SignupRequestRef> submit(SignupForm form);
  Future<RegistrationStatus> status(SignupRequestRef ref);
}

final signupRepositoryProvider = Provider<SignupRepository>(
  (ref) => SupabaseSignupRepository(Supabase.instance.client),
);

class SupabaseSignupRepository implements SignupRepository {
  SupabaseSignupRepository(this._db);
  final SupabaseClient _db;

  @override
  Future<List<JobRole>> jobRoles() async {
    try {
      final rows = await _db.rpc('signup_job_roles') as List;
      return rows
          .map((r) => JobRole(id: r['id'] as String, name: r['name'] as String))
          .toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<SignupRequestRef> submit(SignupForm f) async {
    try {
      final rows = await _db.rpc(
        'submit_registration_request',
        params: {
          'p_full_name': f.fullName,
          'p_email': f.email,
          'p_mobile_no': f.mobileNo,
          'p_address': f.address,
          'p_worker_type': f.workerType.name,
          'p_job_role_id': f.jobRoleId,
        },
      ) as List;
      final row = rows.first as Map<String, dynamic>;
      // Refused (already registered, too many requests ...).
      if (row['problem'] case final String problem) throw Exception(problem);
      return SignupRequestRef(
        id: row['request_id'] as String,
        token: row['status_token'] as String,
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<RegistrationStatus> status(SignupRequestRef ref) async {
    try {
      final rows = await _db.rpc(
        'get_registration_status',
        params: {'p_request_id': ref.id, 'p_status_token': ref.token},
      ) as List;
      if (rows.isEmpty) {
        return const RegistrationStatus(status: RequestStatus.deleted);
      }
      final r = rows.first as Map<String, dynamic>;
      return RegistrationStatus(
        status: switch (r['status']) {
          'approved' => RequestStatus.approved,
          'declined' => RequestStatus.declined,
          _ => RequestStatus.pending,
        },
        fullName: r['full_name'] as String?,
        email: r['email'] as String?,
        declineReason: r['decline_reason'] as String?,
        createdAt: DateTime.tryParse(r['created_at']?.toString() ?? '')
            ?.toLocal(),
      );
    } catch (e) {
      throw mapError(e);
    }
  }
}

// ============================ Sign-in and profile ==================================

enum AccountState { active, inactive, notRegistered }

abstract class AuthRepository {
  /// The signed-in user id kept by Supabase on this phone, or null.
  String? currentUserId();
  Future<void> signInWithGoogle();

  /// Email (registered Gmail) + password.
  Future<void> signInWithPassword(String email, String password);

  /// Emails a reset code. Says nothing about whether the Gmail has an account.
  Future<void> sendResetCode(String email);

  /// Checks the emailed code; on success the user is signed in.
  Future<void> verifyResetCode(String email, String code);
  Future<void> updatePassword(String password);

  /// Clears the "temporary password" mark after the person set their own.
  Future<void> passwordChanged();

  /// Throws noInternet unless the server can be reached (Log out needs it).
  Future<void> checkOnline();

  /// Checks the signed-in person's current password (Change password asks
  /// for the old one first). Throws wrongOldPassword if it does not match.
  Future<void> verifyPassword(String email, String password);
  Future<void> signOut();
  Future<AccountState> accountState();
  Future<Profile> loadProfile();
  Future<void> touchLastSeen();
  Future<void> updateMyProfile({
    required String? mobileNo,
    required String? address,
    required PaymentMethod paymentMethod,
    required String? gcashNo,
    required String language,
  });
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(Supabase.instance.client),
);

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._db);
  final SupabaseClient _db;
  bool _googleReady = false;

  @override
  String? currentUserId() => _db.auth.currentSession?.user.id;

  Future<void> _initGoogle() async {
    if (_googleReady) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: Env.googleWebClientId,
    );
    _googleReady = true;
  }

  @override
  Future<void> signInWithGoogle() async {
    if (!Env.isGoogleConfigured) {
      throw const AppException(AppError.googleNotConfigured);
    }
    try {
      await _initGoogle();
      // Always show the account chooser, so another registered Gmail can be picked.
      await GoogleSignIn.instance.signOut();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const AppException(AppError.generic);
      await _db.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AppException(AppError.canceled);
      }
      throw mapError(e);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> signInWithPassword(String email, String password) async {
    try {
      await _db.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> sendResetCode(String email) async {
    try {
      await _db.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> verifyResetCode(String email, String code) async {
    try {
      await _db.auth.verifyOTP(
        email: email,
        token: code,
        type: OtpType.recovery,
      );
    } on AuthException catch (e) {
      final mapped = mapError(e);
      // Any other refusal of the code also means "wrong or expired code".
      throw mapped.error == AppError.generic ||
              mapped.error == AppError.wrongLogin
          ? const AppException(AppError.codeInvalid)
          : mapped;
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> updatePassword(String password) async {
    try {
      await _db.auth.updateUser(UserAttributes(password: password));
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> verifyPassword(String email, String password) async {
    try {
      // Supabase has no "check password" call: signing in again as the same
      // person with the old password proves it (the session stays theirs).
      await _db.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      final mapped = mapError(e);
      throw mapped.error == AppError.wrongLogin
          ? const AppException(AppError.wrongOldPassword)
          : mapped;
    }
  }

  @override
  Future<void> checkOnline() async {
    try {
      // Any answer from the server (even a refusal) means we are online.
      await _db.rpc('my_account_state').timeout(const Duration(seconds: 8));
    } catch (e) {
      if (e is TimeoutException || mapError(e).error == AppError.noInternet) {
        throw const AppException(AppError.noInternet);
      }
    }
  }

  @override
  Future<void> passwordChanged() async {
    try {
      await _db.rpc('password_changed');
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _db.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
    try {
      if (_googleReady) await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  @override
  Future<AccountState> accountState() async {
    try {
      final rows = await _db.rpc('my_account_state') as List;
      return switch ((rows.first as Map<String, dynamic>)['state']) {
        'active' => AccountState.active,
        'inactive' => AccountState.inactive,
        _ => AccountState.notRegistered,
      };
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<Profile> loadProfile() async {
    try {
      final row = await _db
          .from('profiles')
          .select(
            'id, full_name, email, role, worker_type, mobile_no, address, '
            'payment_pref, gcash_no, language, must_change_password, job_roles(name)',
          )
          .eq('id', currentUserId()!)
          .single();
      return Profile.fromJson(row);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> touchLastSeen() async {
    try {
      await _db.rpc('touch_last_seen');
    } catch (_) {
      // Not important enough to bother the user (e.g. offline).
    }
  }

  @override
  Future<void> updateMyProfile({
    required String? mobileNo,
    required String? address,
    required PaymentMethod paymentMethod,
    required String? gcashNo,
    required String language,
  }) async {
    try {
      await _db.rpc(
        'update_my_profile',
        params: {
          'p_mobile_no': mobileNo,
          'p_address': address,
          'p_payment_pref': paymentMethod.name,
          'p_gcash_no': gcashNo,
          'p_language': language,
        },
      );
    } catch (e) {
      throw mapError(e);
    }
  }
}
