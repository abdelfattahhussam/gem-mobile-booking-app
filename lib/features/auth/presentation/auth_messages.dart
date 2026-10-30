import 'package:flutter/widgets.dart';

import '../../../core/utils/auth_error_mapper.dart';
import '../../../core/utils/validators.dart';
import '../../../l10n/app_localizations.dart';

/// Resolves authentication validation and error keys to localized text.
///
/// This is the single place that maps keys from [Validators] and
/// [AuthErrorMapper] to user-facing strings.
String localizeAuthError(BuildContext context, String key) {
  final l10n = AppLocalizations.of(context)!;
  return localizeAuthErrorWith(l10n, key);
}

/// Same as [localizeAuthError] but takes an [AppLocalizations] directly.
String localizeAuthErrorWith(AppLocalizations l10n, String key) {
  switch (key) {
    // Validators.
    case Validators.nameRequiredKey:
      return l10n.errorNameRequired;
    case Validators.nameTooShortKey:
      return l10n.errorNameTooShort;
    case Validators.emailRequiredKey:
      return l10n.errorEmailRequired;
    case Validators.emailInvalidKey:
      return l10n.errorEmailInvalid;
    case Validators.phoneRequiredKey:
      return l10n.errorPhoneRequired;
    case Validators.phoneInvalidKey:
      return l10n.errorPhoneInvalid;
    case Validators.passwordRequiredKey:
      return l10n.errorPasswordRequired;
    case Validators.passwordTooShortKey:
      return l10n.errorPasswordTooShort;
    case Validators.confirmPasswordRequiredKey:
      return l10n.errorConfirmPasswordRequired;
    case Validators.passwordMismatchKey:
      return l10n.errorPasswordMismatch;
    case Validators.nationalityRequiredKey:
      return l10n.errorNationalityRequired;
    case Validators.dateOfBirthRequiredKey:
      return l10n.errorDateOfBirthRequired;

    // Auth / backend errors.
    case AuthErrorMapper.invalidCredentialsKey:
      return l10n.errorInvalidCredentials;
    case AuthErrorMapper.emailAlreadyInUseKey:
      return l10n.errorEmailAlreadyInUse;
    case AuthErrorMapper.weakPasswordKey:
      return l10n.errorWeakPassword;
    case AuthErrorMapper.invalidEmailKey:
      return l10n.errorInvalidEmail;
    case AuthErrorMapper.userDisabledKey:
      return l10n.errorUserDisabled;
    case AuthErrorMapper.tooManyRequestsKey:
      return l10n.errorTooManyRequests;
    case AuthErrorMapper.networkKey:
      return l10n.errorNetwork;
    case AuthErrorMapper.operationNotAllowedKey:
      return l10n.errorOperationNotAllowed;
    case AuthErrorMapper.accountExistsWithDifferentCredentialKey:
      return l10n.errorAccountExistsWithDifferentCredential;
    case AuthErrorMapper.phoneTakenKey:
      return l10n.errorPhoneTaken;
    case AuthErrorMapper.profileFailedKey:
      return l10n.errorProfileFailed;
    case AuthErrorMapper.signUpCleanupFailedKey:
      return l10n.errorSignUpCleanup;
    case AuthErrorMapper.serverResponseKey:
      return l10n.errorServerResponse;
    case AuthErrorMapper.unknownKey:
    default:
      return l10n.errorUnknown;
  }
}
