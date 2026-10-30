import 'phone_utils.dart';

/// Reusable validation helpers.
///
/// Validators return localization keys (never hard-coded user-facing text).
/// Resolve keys with `localizeAuthError` in the auth presentation layer.
abstract final class Validators {
  static const String nameRequiredKey = 'errorNameRequired';
  static const String nameTooShortKey = 'errorNameTooShort';
  static const String emailRequiredKey = 'errorEmailRequired';
  static const String emailInvalidKey = 'errorEmailInvalid';
  static const String phoneRequiredKey = 'errorPhoneRequired';
  static const String phoneInvalidKey = 'errorPhoneInvalid';
  static const String passwordRequiredKey = 'errorPasswordRequired';
  static const String passwordTooShortKey = 'errorPasswordTooShort';
  static const String confirmPasswordRequiredKey =
      'errorConfirmPasswordRequired';
  static const String passwordMismatchKey = 'errorPasswordMismatch';
  static const String nationalityRequiredKey = 'errorNationalityRequired';
  static const String dateOfBirthRequiredKey = 'errorDateOfBirthRequired';

// Convenience aliases used by the sign-up cubit submit flow.
  static const String errorNationalityRequired = nationalityRequiredKey;
  static const String errorDateOfBirthRequired = dateOfBirthRequiredKey;

  static const int minPasswordLength = 8;
  static const int minNameLength = 2;

  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@"
    r'[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?'
    r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$',
  );

  static String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return nameRequiredKey;
    }
    if (trimmed.length < minNameLength) {
      return nameTooShortKey;
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return emailRequiredKey;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return emailInvalidKey;
    }
    return null;
  }

  static String? phone({
    required String national,
    required String isoCode,
    required String dialCode,
  }) {
    if (national.trim().isEmpty) {
      return phoneRequiredKey;
    }
    final valid = PhoneUtils.isValid(
      isoCode: isoCode,
      dialCode: dialCode,
      national: national,
    );
    return valid ? null : phoneInvalidKey;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return passwordRequiredKey;
    }
    if (text.length < minPasswordLength) {
      return passwordTooShortKey;
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final text = value ?? '';
    if (text.isEmpty) {
      return confirmPasswordRequiredKey;
    }
    if (text != password) {
      return passwordMismatchKey;
    }
    return null;
  }
}
