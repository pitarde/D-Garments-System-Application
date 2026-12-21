import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:d_garments_app/features/auth/data/repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  // Ken's report (2026-12-17): an unregistered Google account showed
  // "Something went wrong" instead of "not registered".
  test('Supabase refusing an unregistered account means "not registered"', () {
    expect(
      mapError(
        const AuthApiException(
          'Signups not allowed for this instance',
          statusCode: '422',
          code: 'signup_disabled',
        ),
      ).error,
      AppError.notRegistered,
    );
    expect(
      mapError(
        const AuthApiException(
          'Signups not allowed for this instance',
          statusCode: '422',
        ),
      ).error,
      AppError.notRegistered, // even without the code
    );
  });

  test('A wrong password is still "wrong email or password"', () {
    expect(
      mapError(
        const AuthApiException(
          'Invalid login credentials',
          statusCode: '400',
          code: 'invalid_credentials',
        ),
      ).error,
      AppError.wrongLogin,
    );
  });
}
