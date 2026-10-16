import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Single mapping layer for Firebase and backend authentication errors.
///
/// Returns localization keys only. Resolve keys with `localizeAuthError`.
abstract final class AuthErrorMapper {
  /// Same message for unknown phones and incorrect passwords.
  static const String invalidCredentialsKey = 'errorInvalidCredentials';
  static const String emailAlreadyInUseKey = 'errorEmailAlreadyInUse';
  static const String weakPasswordKey = 'errorWeakPassword';
  static const String invalidEmailKey = 'errorInvalidEmail';
  static const String userDisabledKey = 'errorUserDisabled';
  static const String tooManyRequestsKey = 'errorTooManyRequests';
  static const String networkKey = 'errorNetwork';
  static const String operationNotAllowedKey = 'errorOperationNotAllowed';
  static const String accountExistsWithDifferentCredentialKey =
      'errorAccountExistsWithDifferentCredential';
  static const String phoneTakenKey = 'errorPhoneTaken';
  static const String unknownKey = 'errorUnknown';
  static const String serverResponseKey = 'errorServerResponse';
  static const String profileFailedKey = 'errorProfileFailed';

  /// Sign-up account could not be rolled back after a profile failure.
  static const String signUpCleanupFailedKey = 'errorSignUpCleanup';

  /// Cancellation is not surfaced as an error.
  static const String canceledKey = 'canceled';

  /// Maps a `FirebaseAuthException` error code to a localization key.
  static String fromFirebaseCode(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-phone-number':
        return invalidCredentialsKey;
      case 'email-already-in-use':
        return emailAlreadyInUseKey;
      case 'weak-password':
        return weakPasswordKey;
      case 'invalid-email':
        return invalidEmailKey;
      case 'user-disabled':
        return userDisabledKey;
      case 'too-many-requests':
        return tooManyRequestsKey;
      case 'operation-not-allowed':
        return operationNotAllowedKey;
      case 'account-exists-with-different-credential':
        return accountExistsWithDifferentCredentialKey;
      case 'network-request-failed':
        return networkKey;
      default:
        return unknownKey;
    }
  }

  /// Maps any thrown object to a localization key.
  ///
  /// Handles [FirebaseException], [DioException], backend error bodies of the
  /// form `{"error": {"code": "phone_taken", "message": "..."}}` and legacy
  /// `{"error": "string"}` bodies, plus unknown failures.
  static String fromException(Object error) {
    if (error is FirebaseAuthException) {
      return fromFirebaseCode(error.code);
    }
    if (error is DioException) {
      return _fromDio(error);
    }
    if (error is BackendAuthFailure) {
      return error.messageKey;
    }
    return unknownKey;
  }

  static String _fromDio(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return networkKey;
    }

    final response = error.response;
    if (response == null) {
      return networkKey;
    }

    final data = response.data;
    final backendCode = extractBackendErrorCode(data);
    if (backendCode != null) {
      return fromBackendCode(backendCode);
    }
    return unknownKey;
  }

  /// Maps a backend error code string to a localization key.
  static String fromBackendCode(String code) {
    switch (code) {
      case 'phone_taken':
        return phoneTakenKey;
      case 'invalid_or_expired_firebase_id_token':
      case 'missing_or_invalid_bearer_token':
        return invalidCredentialsKey;
      default:
        return unknownKey;
    }
  }

  /// Extracts the backend error code from a parsed JSON error body.
  static String? extractBackendErrorCode(Object? data) {
    if (data is Map) {
      final error = data['error'];
      if (error is Map) {
        final code = error['code'];
        if (code is String && code.isNotEmpty) {
          return code;
        }
      }
      if (error is String && error.isNotEmpty) {
        return error;
      }
    }
    return null;
  }
}

/// Typed failure raised by the backend API client.
class BackendAuthFailure implements Exception {
  const BackendAuthFailure({
    required this.statusCode,
    required this.messageKey,
    this.code,
  });

  final int? statusCode;
  final String? code;
  final String messageKey;

  @override
  String toString() =>
      'BackendAuthFailure(statusCode: $statusCode, code: $code)';
}
