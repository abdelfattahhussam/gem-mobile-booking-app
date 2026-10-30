/// Data-transfer objects for authentication backend responses.
library;

/// Response of `POST /auth/check-phone`.
class CheckPhoneResponse {
  const CheckPhoneResponse({required this.available});

  final bool available;

  factory CheckPhoneResponse.fromJson(Map<String, dynamic> json) {
    return CheckPhoneResponse(available: json['available'] == true);
  }
}

/// Response of `POST /auth/resolve-phone`.
class ResolvePhoneResponse {
  const ResolvePhoneResponse({required this.email});

  final String email;

  factory ResolvePhoneResponse.fromJson(Map<String, dynamic> json) {
    final email = json['email'];
    if (email is! String || email.isEmpty) {
      throw const FormatException('resolve-phone response missing email');
    }
    return ResolvePhoneResponse(email: email);
  }
}

/// User profile returned by `GET /users/me`.
class UserProfileDto {
  const UserProfileDto({
    this.uid,
    this.name,
    this.email,
    this.phone,
    this.nationality,
    this.dateOfBirth,
    this.preferredLanguage,
    this.role,
  });

  final String? uid;
  final String? name;
  final String? email;
  final String? phone;

  /// Nationality display name (English) chosen in Personal Info.
  final String? nationality;

  /// Date of birth as stored by the Worker (`YYYY-MM-DD`).
  final String? dateOfBirth;
  final String? preferredLanguage;
  final String? role;

  factory UserProfileDto.fromJson(Map<String, dynamic> json) {
    return UserProfileDto(
      uid: json['uid'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      nationality: json['nationality'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      preferredLanguage: json['preferredLanguage'] as String?,
      role: json['role'] as String?,
    );
  }
}
