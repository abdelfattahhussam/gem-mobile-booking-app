import 'package:firebase_auth/firebase_auth.dart';

/// Coordinates Firebase Authentication with GEM backend profile behavior.
abstract class AuthRepository {
  Stream<User?> get authStateChanges;

  User? get currentUser;

  /// Creates the Firebase account, sets the display name and upserts the
  /// backend profile (with nationality and date of birth chosen during
  /// registration). Rolls the account back if the profile cannot be saved.
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String phoneE164,
    required String password,
    required String preferredLanguage,
    required String nationality,
    required String dateOfBirth,
  });

  Future<void> signInWithEmail({
    required String email,
    required String password,
    required String preferredLanguage,
  });

  /// Resolves the phone to an email through the backend, then signs in with
  /// Firebase email/password. Unknown phones and wrong passwords produce the
  /// same generic error.
  Future<void> signInWithPhone({
    required String phoneE164,
    required String password,
    required String preferredLanguage,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signInWithGoogle({required String preferredLanguage});

  Future<void> signOut();
}
