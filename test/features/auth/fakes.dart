import 'package:firebase_auth/firebase_auth.dart';
import 'package:gem_mobile_booking_app/features/auth/domain/auth_repository.dart';
import 'package:gem_mobile_booking_app/features/auth/domain/failures.dart';

/// Programmable fake repository for cubit and widget tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository();

  Object? signUpError;
  Object? signInEmailError;
  Object? signInPhoneError;
  Object? googleError;
  Object? resetError;

  int signUpCalls = 0;
  int signInEmailCalls = 0;
  int signInPhoneCalls = 0;
  int googleCalls = 0;
  int resetCalls = 0;
  int signOutCalls = 0;

  String? lastSignUpEmail;
  String? lastSignUpPhone;
  String? lastSignUpName;
  String? lastSignUpNationality;
  String? lastSignUpDateOfBirth;
  String? lastSignInEmail;
  String? lastSignInPhone;

  @override
  Stream<User?> get authStateChanges => const Stream.empty();

  @override
  User? get currentUser => null;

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
    signUpCalls += 1;
    lastSignUpName = name;
    lastSignUpEmail = email;
    lastSignUpPhone = phoneE164;
    lastSignUpNationality = nationality;
    lastSignUpDateOfBirth = dateOfBirth;
    final error = signUpError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
    required String preferredLanguage,
  }) async {
    signInEmailCalls += 1;
    lastSignInEmail = email;
    final error = signInEmailError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> signInWithPhone({
    required String phoneE164,
    required String password,
    required String preferredLanguage,
  }) async {
    signInPhoneCalls += 1;
    lastSignInPhone = phoneE164;
    final error = signInPhoneError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetCalls += 1;
    final error = resetError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> signInWithGoogle({required String preferredLanguage}) async {
    googleCalls += 1;
    final error = googleError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
  }
}

/// Convenience constructor for an AuthFailure with a given key.
AuthFailure authFailure(String key) => AuthFailure(key);
