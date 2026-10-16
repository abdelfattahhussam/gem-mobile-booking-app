// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'GEM Mobile Booking App';

  @override
  String get welcomeMessage => 'Welcome to the Grand Egyptian Museum';

  @override
  String get languageName => 'English';

  @override
  String get signUpTitle => 'Create your account';

  @override
  String get signInTitle => 'Sign in\nto your account';

  @override
  String get forgotTitle => 'Forgot your password?';

  @override
  String get forgotSubtitle =>
      'Enter your email and we\'ll send you a link to reset your password.';

  @override
  String get checkEmailTitle => 'Check your email';

  @override
  String checkEmailBody(String email) {
    return 'If an account exists for $email, we sent a reset link.';
  }

  @override
  String get nameLabel => 'Name';

  @override
  String get nameHint => 'Full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get passwordHelper => 'Use at least 8 characters';

  @override
  String get signUpButton => 'Sign up';

  @override
  String get signInButton => 'Sign in';

  @override
  String get sendResetLinkButton => 'Send reset link';

  @override
  String get backToSignInButton => 'Back to sign in';

  @override
  String get backToSignIn => 'Back to Sign in';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get signInAction => 'Sign in';

  @override
  String get signUpAction => 'Sign up';

  @override
  String get continueAsGuest => 'Continue as a guest';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get orDivider => 'or';

  @override
  String get useEmailInstead => 'Use email instead';

  @override
  String get usePhoneInstead => 'Use phone number instead';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get resend => 'Resend';

  @override
  String resendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get selectCountry => 'Select country';

  @override
  String get errorNameRequired => 'Name is required';

  @override
  String get errorNameTooShort => 'Name is too short';

  @override
  String get errorEmailRequired => 'Email is required';

  @override
  String get errorEmailInvalid => 'Enter a valid email address';

  @override
  String get errorPhoneRequired => 'Phone number is required';

  @override
  String get errorPhoneInvalid => 'Enter a valid phone number';

  @override
  String get errorPasswordRequired => 'Password is required';

  @override
  String get errorPasswordTooShort => 'Use at least 8 characters';

  @override
  String get errorConfirmPasswordRequired => 'Please confirm your password';

  @override
  String get errorPasswordMismatch => 'Passwords do not match';

  @override
  String get errorInvalidCredentials => 'Invalid phone/email or password';

  @override
  String get errorEmailAlreadyInUse => 'This email is already in use';

  @override
  String get errorWeakPassword => 'Password is too weak';

  @override
  String get errorInvalidEmail => 'Enter a valid email address';

  @override
  String get errorUserDisabled => 'This account has been disabled';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Please try again later';

  @override
  String get errorNetwork => 'Check your connection and try again';

  @override
  String get errorOperationNotAllowed => 'This sign-in method is not enabled';

  @override
  String get errorAccountExistsWithDifferentCredential =>
      'An account already exists with this email. Sign in with email and password instead';

  @override
  String get errorPhoneTaken => 'This phone number is already registered';

  @override
  String get errorUnknown => 'Something went wrong. Please try again';

  @override
  String get errorServerResponse =>
      'Could not reach the server. Please try again';

  @override
  String get errorProfileFailed =>
      'We could not set up your account. Please try again';

  @override
  String get errorSignUpCleanup =>
      'We could not finish setting up your account. Please contact support';
}
