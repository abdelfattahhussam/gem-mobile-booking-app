import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/utils/auth_error_mapper.dart';
import '../data/backend_api_client.dart';
import '../data/firebase_auth_data_source.dart';
import 'auth_repository.dart';
import 'failures.dart';

/// Default [AuthRepository] implementation.
///
/// The repository is the only place that coordinates authentication and
/// backend profile behavior.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.firebaseAuth, required this.apiClient});

  final FirebaseAuthDataSource firebaseAuth;
  final BackendApiClient apiClient;

  @override
  Stream<User?> get authStateChanges => firebaseAuth.authStateChanges;

  @override
  User? get currentUser => firebaseAuth.currentUser;

  @override
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String phoneE164,
    required String password,
    required String preferredLanguage,
    required String nationality,
    required String dateOfBirth,
  }) async {
    try {
      final available = await apiClient.checkPhone(phoneE164);
      if (!available) {
        throw const AuthFailure(AuthErrorMapper.phoneTakenKey);
      }
    } on AuthFailure {
      rethrow;
    } on BackendAuthFailure catch (error) {
      throw AuthFailure(error.messageKey);
    } on DioException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromException(error));
    }

    late final UserCredential credential;
    try {
      credential = await firebaseAuth.createUser(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromFirebaseCode(error.code));
    }

    try {
      await firebaseAuth.updateDisplayName(name);
    } on FirebaseAuthException {
      // A failed display-name update is not fatal; the profile still
      // carries the name.
    }

    var profileSaved = false;
    for (var attempt = 0; attempt < 2 && !profileSaved; attempt++) {
      try {
        await apiClient.upsertProfile(
          name: name,
          phone: phoneE164,
          preferredLanguage: preferredLanguage,
          nationality: nationality,
          dateOfBirth: dateOfBirth,
        );
        profileSaved = true;
      } catch (_) {
        // Retried once below.
      }
    }

    if (profileSaved) {
      return;
    }

    // Never leave an account without a valid profile.
    var rolledBack = false;
    try {
      if (credential.user != null) {
        await firebaseAuth.deleteCurrentUser();
        rolledBack = true;
      }
    } catch (_) {
      rolledBack = false;
    }

    throw AuthFailure(
      AuthErrorMapper.profileFailedKey,
      rollbackFailed: !rolledBack,
    );
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
    required String preferredLanguage,
  }) async {
    try {
      await firebaseAuth.signInWithEmail(email: email, password: password);
    } on FirebaseAuthException catch (error) {
      if (error.code == 'network-request-failed') {
        throw const AuthFailure(AuthErrorMapper.networkKey);
      }
      // Unknown emails and wrong passwords share one generic message.
      throw const AuthFailure(AuthErrorMapper.invalidCredentialsKey);
    }
    await _ensureProfileAfterSignIn(preferredLanguage: preferredLanguage);
  }

  @override
  Future<void> signInWithPhone({
    required String phoneE164,
    required String password,
    required String preferredLanguage,
  }) async {
    String? email;
    try {
      email = await apiClient.resolvePhone(phoneE164);
    } on BackendAuthFailure catch (error) {
      throw AuthFailure(error.messageKey);
    } on DioException catch (error) {
      final key = AuthErrorMapper.fromException(error);
      if (key == AuthErrorMapper.networkKey) {
        throw AuthFailure(key);
      }
      // Generic 404-style or unknown lookup failures behave like unknown
      // credentials so the phone is not leaked.
      throw const AuthFailure(AuthErrorMapper.invalidCredentialsKey);
    }

    if (email == null || email.isEmpty) {
      throw const AuthFailure(AuthErrorMapper.invalidCredentialsKey);
    }

    try {
      await firebaseAuth.signInWithEmail(email: email, password: password);
    } on FirebaseAuthException catch (error) {
      if (error.code == 'network-request-failed') {
        throw const AuthFailure(AuthErrorMapper.networkKey);
      }
      throw const AuthFailure(AuthErrorMapper.invalidCredentialsKey);
    }
    await _ensureProfileAfterSignIn(preferredLanguage: preferredLanguage);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email);
    } on FirebaseAuthException catch (error) {
      if (error.code == 'network-request-failed') {
        throw const AuthFailure(AuthErrorMapper.networkKey);
      }
      if (error.code == 'user-not-found') {
        // The success state is shown regardless of account existence.
        return;
      }
      throw AuthFailure(AuthErrorMapper.fromFirebaseCode(error.code));
    }
  }

  @override
  Future<void> signInWithGoogle({required String preferredLanguage}) async {
    UserCredential credential;
    try {
      credential = await firebaseAuth.signInWithGoogle();
    } on GoogleSignInException catch (error) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          throw const AuthCancelledException();
        default:
          throw const AuthFailure(AuthErrorMapper.unknownKey);
      }
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromFirebaseCode(error.code));
    }

    final user = credential.user;
    final name = (user?.displayName ?? '').trim();

    // Google gives us name/email/photo only; nationality, date of birth
    // and phone stay optional so the user can complete them later from
    // Personal Info (never blocks booking). photoURL is kept on the
    // Firebase account itself — Profile/Personal Info read it directly.
    try {
      await apiClient.upsertProfile(
        name: name,
        // Google-created users may have no phone number yet.
        // TODO(phone-completion): add a later phone/profile completion step.
        phone: null,
        preferredLanguage: preferredLanguage,
      );
    } on BackendAuthFailure catch (error) {
      throw AuthFailure(error.messageKey);
    } on DioException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromException(error));
    }
  }

  @override
  Future<void> signOut() => firebaseAuth.signOut();

  /// Fetches the profile after sign-in and self-heals it when missing.
  Future<void> _ensureProfileAfterSignIn({
    required String preferredLanguage,
  }) async {
    try {
      final profile = await apiClient.getMe();
      if (profile != null) {
        return;
      }
      final user = firebaseAuth.currentUser;
      final name = (user?.displayName ?? '').trim();
      await apiClient.upsertProfile(
        name: name.isEmpty ? (user?.email ?? '') : name,
        phone: null,
        preferredLanguage: preferredLanguage,
      );
    } on BackendAuthFailure catch (error) {
      throw AuthFailure(error.messageKey);
    } on DioException catch (error) {
      throw AuthFailure(AuthErrorMapper.fromException(error));
    }
  }
}
