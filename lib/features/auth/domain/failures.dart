/// Domain-level authentication failures.
///
/// [messageKey] is a localization key; resolve it with `localizeAuthError`.
class AuthFailure implements Exception {
  const AuthFailure(this.messageKey, {this.rollbackFailed = false});

  final String messageKey;

  /// True when a sign-up account was created but neither the profile could be
  /// saved nor the account rolled back.
  final bool rollbackFailed;

  @override
  String toString() => 'AuthFailure($messageKey, rollbackFailed: $rollbackFailed)';
}

/// Thrown when the user cancels Google Sign-In. Not surfaced as an error.
class AuthCancelledException implements Exception {
  const AuthCancelledException();
}
