import '../../../core/services/locale_service.dart';
import '../../auth/data/backend_api_client.dart';
import '../../auth/data/firebase_auth_data_source.dart';

/// The user-facing profile used by Profile and Personal Info screens.
///
/// Display data (name/email/photo) comes from Firebase Auth; the optional
/// Personal-Info fields (nationality, date of birth, phone) come from the
/// Worker/Firestore profile via `GET /api/users/me` and are written back
/// with the same existing upsert endpoint — there is no second store.
class UserProfileData {
  const UserProfileData({
    this.uid,
    this.name,
    this.email,
    this.photoUrl,
    this.phone,
    this.nationality,
    this.dateOfBirth,
    this.isPasswordProvider = false,
  });

  final String? uid;
  final String? name;
  final String? email;
  final String? photoUrl;
  final String? phone;
  final String? nationality;
  final String? dateOfBirth;
  final bool isPasswordProvider;

  /// Copy helper used by the Personal Info editors: only the edited field
  /// is replaced; every other value is carried over unchanged.
  UserProfileData copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    String? phone,
    String? nationality,
    String? dateOfBirth,
    bool? isPasswordProvider,
  }) {
    return UserProfileData(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      phone: phone ?? this.phone,
      nationality: nationality ?? this.nationality,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      isPasswordProvider: isPasswordProvider ?? this.isPasswordProvider,
    );
  }
}

/// Loads and saves the signed-in user's profile through the existing
/// auth/profile mechanisms (Firebase Auth + Worker profile API).
class ProfileRepository {
  ProfileRepository({
    BackendApiClient? apiClient,
    FirebaseAuthDataSource? firebaseAuth,
  }) : _apiClient = apiClient ?? BackendApiClient(),
       _firebaseAuth = firebaseAuth ?? FirebaseAuthDataSource();

  final BackendApiClient _apiClient;
  final FirebaseAuthDataSource _firebaseAuth;

  /// Builds the profile view of the currently signed-in user; returns null
  /// when nobody is signed in (guest).
  Future<UserProfileData?> load() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;

      String? nationality;
      String? dateOfBirth;
      String? phone = user.phoneNumber;
      try {
        final me = await _apiClient.getMe();
        nationality = me?.nationality;
        dateOfBirth = me?.dateOfBirth;
        final mePhone = me?.phone;
        if (mePhone != null && mePhone.isNotEmpty) phone = mePhone;      } catch (_) {
        // Backend unreachable: fall back to Firebase-only fields instead of
        // failing the screen.
      }

      return UserProfileData(
        uid: user.uid,
        name: user.displayName,
        email: user.email,
        photoUrl: user.photoURL,
        phone: phone,
        nationality: nationality,
        dateOfBirth: dateOfBirth,
        isPasswordProvider: _firebaseAuth.hasPasswordCredential(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Persists Personal-Info edits with the existing upsert endpoint.
  ///
  /// Every save re-sends the current name so the Worker's required `name`
  /// stays satisfied; [nationality]/[dateOfBirth] are emitted as null skips
  /// (the backend only updates fields that are present).
  Future<void> save({
    required UserProfileData current,
    String? name,
    String? phone,
    String? nationality,
    String? dateOfBirth,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user.');
    }

    final effectiveName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : (current.name ?? user.email ?? '');
    final effectivePhone =
        phone != null && phone.isNotEmpty ? phone : current.phone;
    final effectiveNationality = nationality ?? current.nationality;
    final effectiveDob = dateOfBirth ?? current.dateOfBirth;

    if (name != null && name.trim().isNotEmpty) {
      try {
        await _firebaseAuth.updateDisplayName(name.trim());
      } catch (_) {
        // Display-name update failure is non-fatal (profile doc is truth).
      }
    }

    await _apiClient.upsertProfile(
      name: effectiveName,
      phone: effectivePhone,
      preferredLanguage: LocaleService.instance.languageCode,
      nationality: effectiveNationality,
      dateOfBirth: effectiveDob,
    );
  }

  /// Whether the signed-in account uses email/password (and may therefore
  /// change its password). Google-only accounts cannot.
  bool hasPasswordCredential() {
    try {
      return _firebaseAuth.hasPasswordCredential();
    } catch (_) {
      return false;
    }
  }

  /// Changes the password of an email/password account via the existing
  /// Firebase auth data source (reauthentication + update) — the Worker
  /// has no password endpoints to preserve.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _firebaseAuth.updatePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }
}
