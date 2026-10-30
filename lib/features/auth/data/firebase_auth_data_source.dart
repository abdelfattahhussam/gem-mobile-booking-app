import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Thin wrapper around Firebase Authentication and Google Sign-In.
///
/// All Firebase/Google calls live here so the repository stays free of
/// SDK details.
class FirebaseAuthDataSource {
  FirebaseAuthDataSource({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> createUser({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user to update.');
    }
    await user.updateDisplayName(name);
    await user.reload();
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user to delete.');
    }
    await user.delete();
  }

  Future<void> signOut() => _auth.signOut();

  /// Whether the signed-in user has a local email/password credential
  /// (only such accounts can change their password in the app).
  bool hasPasswordCredential() {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;
      return user.providerData.any(
        (info) => info.providerId == 'password',
      );
    } catch (_) {
      return false;
    }
  }

  /// Re-authenticates with the current password and rotates to the new one.
  ///
  /// Only used by the Settings "Change password" screen for email/password
  /// accounts.
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw StateError('No authenticated email user to update.');
    }
    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
    await user.getIdToken(true);
  }

  Future<String?> currentIdToken({bool forceRefresh = false}) {
    final user = _auth.currentUser;
    if (user == null) {
      return Future<String?>.value();
    }
    return user.getIdToken(forceRefresh);
  }

  /// Presents Google's account chooser and signs in to Firebase.
  ///
  /// Throws [AuthCancelledException-like] `GoogleSignInException` with
  /// `GoogleSignInExceptionCode.canceled` when the user cancels.
  Future<UserCredential> signInWithGoogle() async {
    final googleUser = await _googleSignIn.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null) {
      throw StateError('Google did not return an ID token.');
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return _auth.signInWithCredential(credential);
  }
}
