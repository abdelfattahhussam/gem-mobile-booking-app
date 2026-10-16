import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gem_mobile_booking_app/core/utils/auth_error_mapper.dart';

void main() {
  group('AuthErrorMapper.fromFirebaseCode', () {
    test('maps unknown credentials errors to the generic message', () {
      for (final code in [
        'invalid-credential',
        'wrong-password',
        'user-not-found',
      ]) {
        expect(
          AuthErrorMapper.fromFirebaseCode(code),
          AuthErrorMapper.invalidCredentialsKey,
        );
      }
    });

    test('maps account and profile related codes', () {
      expect(
        AuthErrorMapper.fromFirebaseCode('email-already-in-use'),
        AuthErrorMapper.emailAlreadyInUseKey,
      );
      expect(
        AuthErrorMapper.fromFirebaseCode('weak-password'),
        AuthErrorMapper.weakPasswordKey,
      );
      expect(
        AuthErrorMapper.fromFirebaseCode('invalid-email'),
        AuthErrorMapper.invalidEmailKey,
      );
      expect(
        AuthErrorMapper.fromFirebaseCode('user-disabled'),
        AuthErrorMapper.userDisabledKey,
      );
      expect(
        AuthErrorMapper.fromFirebaseCode('too-many-requests'),
        AuthErrorMapper.tooManyRequestsKey,
      );
      expect(
        AuthErrorMapper.fromFirebaseCode('operation-not-allowed'),
        AuthErrorMapper.operationNotAllowedKey,
      );
      expect(
        AuthErrorMapper.fromFirebaseCode('account-exists-with-different-credential'),
        AuthErrorMapper.accountExistsWithDifferentCredentialKey,
      );
      expect(
        AuthErrorMapper.fromFirebaseCode('network-request-failed'),
        AuthErrorMapper.networkKey,
      );
    });

    test('maps unknown codes to the unknown key', () {
      expect(
        AuthErrorMapper.fromFirebaseCode('something-else'),
        AuthErrorMapper.unknownKey,
      );
    });
  });

  group('AuthErrorMapper.fromException', () {
    test('maps FirebaseAuthException', () {
      final error = FirebaseAuthException(code: 'wrong-password');
      expect(
        AuthErrorMapper.fromException(error),
        AuthErrorMapper.invalidCredentialsKey,
      );
    });

    test('maps Dio connection errors to network key', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/auth'),
        type: DioExceptionType.connectionError,
      );
      expect(AuthErrorMapper.fromException(error), AuthErrorMapper.networkKey);
    });

    test('maps nested backend error body', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/users/profile'),
        response: Response(
          requestOptions: RequestOptions(path: '/users/profile'),
          statusCode: 409,
          data: {
            'error': {'code': 'phone_taken', 'message': 'taken'},
          },
        ),
      );
      expect(AuthErrorMapper.fromException(error), AuthErrorMapper.phoneTakenKey);
    });

    test('maps legacy string error body', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/api'),
        response: Response(
          requestOptions: RequestOptions(path: '/api'),
          statusCode: 502,
          data: {'error': 'firestore_unavailable'},
        ),
      );
      expect(AuthErrorMapper.fromException(error), AuthErrorMapper.unknownKey);
    });

    test('maps unknown errors to unknown key', () {
      expect(
        AuthErrorMapper.fromException(StateError('boom')),
        AuthErrorMapper.unknownKey,
      );
    });
  });

  group('AuthErrorMapper.extractBackendErrorCode', () {
    test('extracts nested code', () {
      expect(
        AuthErrorMapper.extractBackendErrorCode({
          'error': {'code': 'phone_taken'},
        }),
        'phone_taken',
      );
    });

    test('extracts flat string error', () {
      expect(
        AuthErrorMapper.extractBackendErrorCode({'error': 'phone_taken'}),
        'phone_taken',
      );
    });

    test('returns null when absent', () {
      expect(AuthErrorMapper.extractBackendErrorCode({'ok': true}), isNull);
      expect(AuthErrorMapper.extractBackendErrorCode(null), isNull);
    });
  });
}
