import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'GEM Mobile Booking App'**
  String get appTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the Grand Egyptian Museum'**
  String get welcomeMessage;

  /// No description provided for @languageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get signUpTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in\nto your account'**
  String get signInTitle;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to reset your password.'**
  String get forgotSubtitle;

  /// No description provided for @checkEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkEmailTitle;

  /// No description provided for @checkEmailBody.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, we sent a reset link.'**
  String checkEmailBody(String email);

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get nameHint;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordHelper.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordHelper;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUpButton;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @sendResetLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLinkButton;

  /// No description provided for @backToSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignInButton;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign in'**
  String get backToSignIn;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @signInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInAction;

  /// No description provided for @signUpAction.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUpAction;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as a guest'**
  String get continueAsGuest;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @useEmailInstead.
  ///
  /// In en, this message translates to:
  /// **'Use email instead'**
  String get useEmailInstead;

  /// No description provided for @usePhoneInstead.
  ///
  /// In en, this message translates to:
  /// **'Use phone number instead'**
  String get usePhoneInstead;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resend;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String resendIn(int seconds);

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get selectCountry;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get errorNameRequired;

  /// No description provided for @errorNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name is too short'**
  String get errorNameTooShort;

  /// No description provided for @errorEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get errorEmailRequired;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get errorEmailInvalid;

  /// No description provided for @errorPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get errorPhoneRequired;

  /// No description provided for @errorPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get errorPhoneInvalid;

  /// No description provided for @errorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get errorPasswordRequired;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get errorPasswordTooShort;

  /// No description provided for @errorConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get errorConfirmPasswordRequired;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errorPasswordMismatch;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone/email or password'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use'**
  String get errorEmailAlreadyInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak'**
  String get errorWeakPassword;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get errorInvalidEmail;

  /// No description provided for @errorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled'**
  String get errorUserDisabled;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later'**
  String get errorTooManyRequests;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again'**
  String get errorNetwork;

  /// No description provided for @errorOperationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not enabled'**
  String get errorOperationNotAllowed;

  /// No description provided for @errorAccountExistsWithDifferentCredential.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email. Sign in with email and password instead'**
  String get errorAccountExistsWithDifferentCredential;

  /// No description provided for @errorPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered'**
  String get errorPhoneTaken;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again'**
  String get errorUnknown;

  /// No description provided for @errorServerResponse.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Please try again'**
  String get errorServerResponse;

  /// No description provided for @errorProfileFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not set up your account. Please try again'**
  String get errorProfileFailed;

  /// No description provided for @errorSignUpCleanup.
  ///
  /// In en, this message translates to:
  /// **'We could not finish setting up your account. Please contact support'**
  String get errorSignUpCleanup;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get navScan;

  /// No description provided for @navBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get navBooking;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeWordmarkLabel.
  ///
  /// In en, this message translates to:
  /// **'GEM logo'**
  String get homeWordmarkLabel;

  /// No description provided for @homeRecentTickets.
  ///
  /// In en, this message translates to:
  /// **'Recent tickets'**
  String get homeRecentTickets;

  /// No description provided for @homeBookTour.
  ///
  /// In en, this message translates to:
  /// **'Book a tour'**
  String get homeBookTour;

  /// No description provided for @homeGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get homeGallery;

  /// No description provided for @homeAboutBooking.
  ///
  /// In en, this message translates to:
  /// **'About Booking'**
  String get homeAboutBooking;

  /// No description provided for @homeAboutBookingBody.
  ///
  /// In en, this message translates to:
  /// **'Our integrated booking service is your direct gateway to an unforgettable historical journey, enjoy a seamless and secure experience, allowing you to easily browse select from a range of tour options, and complete your booking all in one place. We offer instant confirmation and digital tickets for your convenience, ensuring your visit to the Grand Egyptian Museum begins with ease and excitement.'**
  String get homeAboutBookingBody;

  /// No description provided for @homeArticles.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get homeArticles;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeSeeMore.
  ///
  /// In en, this message translates to:
  /// **'see more..'**
  String get homeSeeMore;

  /// No description provided for @homeGuidedTourTicket.
  ///
  /// In en, this message translates to:
  /// **'Guided tour ticket'**
  String get homeGuidedTourTicket;

  /// No description provided for @homeAdmissionTicket.
  ///
  /// In en, this message translates to:
  /// **'Admission ticket'**
  String get homeAdmissionTicket;

  /// No description provided for @homeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get homeComingSoon;

  /// No description provided for @homeEmptyTickets.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any tickets yet. Book your first visit and it will appear here.'**
  String get homeEmptyTickets;

  /// No description provided for @homeTicketArtworkLabel.
  ///
  /// In en, this message translates to:
  /// **'Admission ticket artwork'**
  String get homeTicketArtworkLabel;

  /// No description provided for @homeGalleryImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Gallery image {index}'**
  String homeGalleryImageLabel(int index);

  /// No description provided for @tutankhamunImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Tutankhamun golden mask'**
  String get tutankhamunImageLabel;

  /// No description provided for @ramsesImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Ramses II statue at GEM'**
  String get ramsesImageLabel;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore GEM'**
  String get exploreTitle;

  /// No description provided for @exploreHeadline.
  ///
  /// In en, this message translates to:
  /// **'Explore the Museum'**
  String get exploreHeadline;

  /// No description provided for @exploreBody.
  ///
  /// In en, this message translates to:
  /// **'Interactive maps and artifact guides are coming soon.'**
  String get exploreBody;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanTitle;

  /// No description provided for @scanHeadline.
  ///
  /// In en, this message translates to:
  /// **'Artifact & Entry Scanner'**
  String get scanHeadline;

  /// No description provided for @scanBody.
  ///
  /// In en, this message translates to:
  /// **'Scan QR codes beside museum exhibits or on tickets.'**
  String get scanBody;

  /// No description provided for @bookingCheckoutCta.
  ///
  /// In en, this message translates to:
  /// **'Book Tickets & Checkout'**
  String get bookingCheckoutCta;

  /// No description provided for @bookingSelectTickets.
  ///
  /// In en, this message translates to:
  /// **'Select tickets'**
  String get bookingSelectTickets;

  /// No description provided for @bookingSelectDateTime.
  ///
  /// In en, this message translates to:
  /// **'Select date & time'**
  String get bookingSelectDateTime;

  /// No description provided for @bookingSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get bookingSelectDate;

  /// No description provided for @bookingSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Select time'**
  String get bookingSelectTime;

  /// No description provided for @bookingImportantInformation.
  ///
  /// In en, this message translates to:
  /// **'Important information'**
  String get bookingImportantInformation;

  /// No description provided for @bookingPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get bookingPrice;

  /// No description provided for @bookingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get bookingContinue;

  /// No description provided for @bookingRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get bookingRetry;

  /// No description provided for @bookingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load booking options.'**
  String get bookingLoadFailed;

  /// No description provided for @bookingNoSlots.
  ///
  /// In en, this message translates to:
  /// **'No upcoming slots available at this moment.'**
  String get bookingNoSlots;

  /// No description provided for @bookingRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String bookingRemaining(int count);

  /// No description provided for @bookingEligibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Eligibility'**
  String get bookingEligibilityTitle;

  /// No description provided for @bookingCategoryEgyptians.
  ///
  /// In en, this message translates to:
  /// **'Egyptians'**
  String get bookingCategoryEgyptians;

  /// No description provided for @bookingCategoryArabs.
  ///
  /// In en, this message translates to:
  /// **'Arabs or other nationalities'**
  String get bookingCategoryArabs;

  /// No description provided for @bookingCategoryExpatriates.
  ///
  /// In en, this message translates to:
  /// **'Expatriates'**
  String get bookingCategoryExpatriates;

  /// No description provided for @bookingInfoIdRequired.
  ///
  /// In en, this message translates to:
  /// **'ID is required'**
  String get bookingInfoIdRequired;

  /// No description provided for @bookingInfoIdRequiredBody.
  ///
  /// In en, this message translates to:
  /// **' for free admission or discounts.'**
  String get bookingInfoIdRequiredBody;

  /// No description provided for @bookingInfoFreeAdmission.
  ///
  /// In en, this message translates to:
  /// **'Free Admission'**
  String get bookingInfoFreeAdmission;

  /// No description provided for @bookingInfoAllWeek.
  ///
  /// In en, this message translates to:
  /// **'All week:'**
  String get bookingInfoAllWeek;

  /// No description provided for @bookingInfoAllWeekBody.
  ///
  /// In en, this message translates to:
  /// **'Children under 6, visitors with disabilities, ICOM members, tour guides with groups.'**
  String get bookingInfoAllWeekBody;

  /// No description provided for @bookingInfoExcept.
  ///
  /// In en, this message translates to:
  /// **'Except Fridays/weekends/official holidays:'**
  String get bookingInfoExcept;

  /// No description provided for @bookingInfoExceptBody.
  ///
  /// In en, this message translates to:
  /// **'Egyptian students & faculty (Antiquities sector employees) and Arab & expatriate students.'**
  String get bookingInfoExceptBody;

  /// No description provided for @bookingErrorSelectSlot.
  ///
  /// In en, this message translates to:
  /// **'Please select a visit slot.'**
  String get bookingErrorSelectSlot;

  /// No description provided for @bookingErrorSelectTicket.
  ///
  /// In en, this message translates to:
  /// **'Please select at least 1 ticket.'**
  String get bookingErrorSelectTicket;

  /// No description provided for @bookingErrorBilling.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required billing fields.'**
  String get bookingErrorBilling;

  /// No description provided for @bookingTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction summary'**
  String get bookingTransactionTitle;

  /// No description provided for @bookingHoldExpiredChip.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get bookingHoldExpiredChip;

  /// No description provided for @bookingTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left: {time}'**
  String bookingTimeLeft(String time);

  /// No description provided for @bookingHoldTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Your hold has timed out. Please create a new booking hold to proceed with payment.'**
  String get bookingHoldTimedOut;

  /// No description provided for @bookingProcessingHold.
  ///
  /// In en, this message translates to:
  /// **'Creating hold...'**
  String get bookingProcessingHold;

  /// No description provided for @bookingRecreateHold.
  ///
  /// In en, this message translates to:
  /// **'Re-create hold'**
  String get bookingRecreateHold;

  /// No description provided for @bookingReviewAndLock.
  ///
  /// In en, this message translates to:
  /// **'Review & lock hold'**
  String get bookingReviewAndLock;

  /// No description provided for @bookingBillingTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitor billing information'**
  String get bookingBillingTitle;

  /// No description provided for @bookingFirstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get bookingFirstName;

  /// No description provided for @bookingLastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get bookingLastName;

  /// No description provided for @bookingPayWithPaymob.
  ///
  /// In en, this message translates to:
  /// **'Pay with Paymob (Test)'**
  String get bookingPayWithPaymob;

  /// No description provided for @bookingConnectingPaymob.
  ///
  /// In en, this message translates to:
  /// **'Connecting to Paymob...'**
  String get bookingConnectingPaymob;

  /// No description provided for @bookingAttemptId.
  ///
  /// In en, this message translates to:
  /// **'Payment attempt ID: {id}'**
  String bookingAttemptId(String id);

  /// No description provided for @bookingReopenCheckout.
  ///
  /// In en, this message translates to:
  /// **'Re-open Paymob checkout page'**
  String get bookingReopenCheckout;

  /// No description provided for @bookingVerifyStatus.
  ///
  /// In en, this message translates to:
  /// **'Verify payment status'**
  String get bookingVerifyStatus;

  /// No description provided for @bookingPaymentPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment pending verification'**
  String get bookingPaymentPendingTitle;

  /// No description provided for @bookingPaymentPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Paymob callback verification. If you completed payment, tap \"Verify payment status\".'**
  String get bookingPaymentPendingBody;

  /// No description provided for @bookingPaymentFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get bookingPaymentFailedTitle;

  /// No description provided for @bookingPaymentFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The transaction was rejected or failed. Please try again.'**
  String get bookingPaymentFailedBody;

  /// No description provided for @bookingReservationExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Reservation expired'**
  String get bookingReservationExpiredTitle;

  /// No description provided for @bookingReservationExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'The hold timed out before payment verification was completed. No ticket was issued.'**
  String get bookingReservationExpiredBody;

  /// No description provided for @bookingConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed!'**
  String get bookingConfirmedTitle;

  /// No description provided for @bookingConfirmedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Grand Egyptian Museum - Official entrance ticket'**
  String get bookingConfirmedSubtitle;

  /// No description provided for @bookingQrHint.
  ///
  /// In en, this message translates to:
  /// **'Present this server-verified QR code at the GEM turnstiles for entry.'**
  String get bookingQrHint;

  /// No description provided for @bookingBookAnother.
  ///
  /// In en, this message translates to:
  /// **'Book another ticket'**
  String get bookingBookAnother;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileGuestName.
  ///
  /// In en, this message translates to:
  /// **'Guest Visitor'**
  String get profileGuestName;

  /// No description provided for @profileSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Logged in to GEM'**
  String get profileSignedIn;

  /// No description provided for @profileGuestPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your tickets and saved favorites.'**
  String get profileGuestPrompt;

  /// No description provided for @profileSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In / Register'**
  String get profileSignInButton;

  /// No description provided for @galleryViewerCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String galleryViewerCounter(int current, int total);

  /// No description provided for @ticketDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ticket details'**
  String get ticketDetailsTitle;

  /// No description provided for @ticketVisitDate.
  ///
  /// In en, this message translates to:
  /// **'Visit date'**
  String get ticketVisitDate;

  /// No description provided for @ticketTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Ticket type'**
  String get ticketTypeLabel;

  /// No description provided for @ticketStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get ticketStatus;

  /// No description provided for @ticketReference.
  ///
  /// In en, this message translates to:
  /// **'Booking reference'**
  String get ticketReference;

  /// No description provided for @ticketTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get ticketTotal;

  /// No description provided for @ticketDateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Date unavailable'**
  String get ticketDateUnavailable;

  /// No description provided for @ticketNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not find this ticket.'**
  String get ticketNotFound;

  /// No description provided for @ticketStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get ticketStatusPending;

  /// No description provided for @ticketStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get ticketStatusConfirmed;

  /// No description provided for @ticketStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get ticketStatusExpired;

  /// No description provided for @ticketsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get ticketsTitle;

  /// No description provided for @ticketDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get ticketDateLabel;

  /// No description provided for @ticketTimeSlotLabel.
  ///
  /// In en, this message translates to:
  /// **'Time Slot'**
  String get ticketTimeSlotLabel;

  /// No description provided for @ticketViewLocation.
  ///
  /// In en, this message translates to:
  /// **'View location'**
  String get ticketViewLocation;

  /// No description provided for @ticketViewQr.
  ///
  /// In en, this message translates to:
  /// **'View QR'**
  String get ticketViewQr;

  /// No description provided for @ticketStatusUsed.
  ///
  /// In en, this message translates to:
  /// **'Ticket used'**
  String get ticketStatusUsed;

  /// No description provided for @ticketStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get ticketStatusCancelled;

  /// No description provided for @ticketVisitEnded.
  ///
  /// In en, this message translates to:
  /// **'Visit time ended'**
  String get ticketVisitEnded;

  /// No description provided for @ticketQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get ticketQuantityLabel;

  /// No description provided for @ticketPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get ticketPriceLabel;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel Booking'**
  String get cancelBooking;

  /// No description provided for @cancelBookingConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancelBookingConfirmTitle;

  /// No description provided for @cancelBookingConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your ticket will no longer be valid for entry. This cannot be undone.'**
  String get cancelBookingConfirmBody;

  /// No description provided for @cancelBookingYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel booking'**
  String get cancelBookingYes;

  /// No description provided for @cancelBookingNo.
  ///
  /// In en, this message translates to:
  /// **'No, keep ticket'**
  String get cancelBookingNo;

  /// No description provided for @cancelBookingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get cancelBookingSuccess;

  /// No description provided for @cancelBookingFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not cancel the booking'**
  String get cancelBookingFailed;

  /// No description provided for @articleTutankhamunTitle.
  ///
  /// In en, this message translates to:
  /// **'Tutankhamun, the Boy King'**
  String get articleTutankhamunTitle;

  /// No description provided for @articleTutankhamunPreview.
  ///
  /// In en, this message translates to:
  /// **'Tutankhamun, often called the \"Boy King,\" ascended to the throne of Egypt around the age of nine and ruled. His reign was relatively minor politically, focused on restoring the traditional polytheistic religion and the power of the old gods after the radical monotheistic revolution of his predecessor, Akhenaten. Despite his short and unremarkable rule, his name became a global phenomenon centuries after his death.'**
  String get articleTutankhamunPreview;

  /// No description provided for @articleTutankhamunBody.
  ///
  /// In en, this message translates to:
  /// **'Tutankhamun became pharaoh of Egypt around 1332 BCE, when he was only nine years old. Born as Tutankhaten, he inherited a kingdom reshaped by his father Akhenaten, who had abandoned the traditional gods in favour of the sun disc Aten.\n\nEarly in his reign the young king restored the old religious order: the priesthood of Amun was re-established, the capital returned to Thebes, and the monuments of the ancient gods were repaired. These changes earned him a lasting historical significance far beyond the length of his rule.\n\nTutankhamun died young, around the age of nineteen, and was buried in a small tomb in the Valley of the Kings. Because that tomb escaped the worst of the ancient robberies, it was found almost intact in 1922 by Howard Carter, and its dazzling golden death mask and treasures made Tutankhamun the most famous pharaoh in the world.\n\nToday his treasures are among the highlights of the Grand Egyptian Museum, displayed near the entrance in a gallery that opens directly onto the view of the Great Pyramids of Giza.'**
  String get articleTutankhamunBody;

  /// No description provided for @articleRamsesTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramses II, the Great'**
  String get articleRamsesTitle;

  /// No description provided for @articleRamsesPreview.
  ///
  /// In en, this message translates to:
  /// **'Ramses II, known as Ramses the Great, was the third pharaoh of the Nineteenth Dynasty and is often regarded as the most powerful and celebrated pharaoh of the Egyptian Empire.'**
  String get articleRamsesPreview;

  /// No description provided for @articleRamsesBody.
  ///
  /// In en, this message translates to:
  /// **'Ramses II, called Ramses the Great, ruled Egypt for about sixty-six years during the Nineteenth Dynasty, one of the longest reigns in ancient Egyptian history. He led major military campaigns, most famously the Battle of Kadesh against the Hittites, and later sealed one of the earliest known peace treaties.\n\nHe was a builder on an enormous scale. Across Egypt and Nubia he raised temples, cities and colossal statues, including the rock-cut temples of Abu Simbel, and his names and monuments reach from the Nile Delta to the Sudan.\n\nThe Grand Egyptian Museum safeguards his legacy: the museum\'s grand staircase is lined with royal statues, and the colossal statue of Ramses II unearthed at the Ramesseum now greets visitors at the heart of the museum.\n\nRamses II was buried in the Valley of the Kings, and his mummy, discovered in the royal cache at Deir el-Bahari, remains one of the best preserved of all the pharaohs.'**
  String get articleRamsesBody;

  /// No description provided for @articleNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not find this article.'**
  String get articleNotFound;

  /// No description provided for @profileNationalityLabel.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get profileNationalityLabel;

  /// No description provided for @profileDateOfBirthLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get profileDateOfBirthLabel;

  /// No description provided for @profileChooseNationality.
  ///
  /// In en, this message translates to:
  /// **'Choose your nationality'**
  String get profileChooseNationality;

  /// No description provided for @errorNationalityRequired.
  ///
  /// In en, this message translates to:
  /// **'Nationality is required'**
  String get errorNationalityRequired;

  /// No description provided for @errorDateOfBirthRequired.
  ///
  /// In en, this message translates to:
  /// **'Date of birth is required'**
  String get errorDateOfBirthRequired;

  /// No description provided for @profilePersonalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal info'**
  String get profilePersonalInfo;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileFaqs.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get profileFaqs;

  /// No description provided for @logoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logoutLabel;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, log out'**
  String get logoutConfirmYes;

  /// No description provided for @languageSwitchedAr.
  ///
  /// In en, this message translates to:
  /// **'تم تغيير اللغة إلى العربية'**
  String get languageSwitchedAr;

  /// No description provided for @languageSwitchedEn.
  ///
  /// In en, this message translates to:
  /// **'Language changed to English'**
  String get languageSwitchedEn;

  /// No description provided for @personalInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal info'**
  String get personalInfoTitle;

  /// No description provided for @personalInfoMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get personalInfoMobile;

  /// No description provided for @editNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editNameTitle;

  /// No description provided for @editMobileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit mobile number'**
  String get editMobileTitle;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @errorUpdateProfile.
  ///
  /// In en, this message translates to:
  /// **'We could not update your profile. Please try again'**
  String get errorUpdateProfile;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsChangePassword;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get settingsTermsOfService;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About GEM'**
  String get settingsAbout;

  /// No description provided for @settingsContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get settingsContactSupport;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changePasswordCurrentLabel;

  /// No description provided for @changePasswordCurrentRequired.
  ///
  /// In en, this message translates to:
  /// **'Current password is required'**
  String get changePasswordCurrentRequired;

  /// No description provided for @changePasswordNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get changePasswordNewLabel;

  /// No description provided for @changePasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get changePasswordConfirmLabel;

  /// No description provided for @changePasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get changePasswordSubmit;

  /// No description provided for @changePasswordNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This account signs in with Google, so it has no GEM password to change.'**
  String get changePasswordNotAvailable;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully'**
  String get passwordChanged;

  /// No description provided for @errorInvalidCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'The current password is incorrect'**
  String get errorInvalidCurrentPassword;

  /// No description provided for @errorPasswordUpdate.
  ///
  /// In en, this message translates to:
  /// **'We could not update the password. Please try again'**
  String get errorPasswordUpdate;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'Your privacy matters to us. This demo policy explains what is stored when you use the GEM app: your account name and email come from your sign-in provider, the optional profile details you choose to add (mobile number, nationality, date of birth) are stored with your booking profile, and your booking and payment activity is used only to deliver your tickets. We never sell your data, and you can contact support at any time to request corrections.'**
  String get privacyPolicyBody;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get termsTitle;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'These demo terms cover your use of the GEM app: tickets are personal to the booking they belong to, a cancelled booking no longer grants entry, and the QR code on a ticket is valid from the visit start time until the end of the booked session on the booked date. Museum entry rules apply on site, and the app does not process refunds for already-completed visits.'**
  String get termsBody;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About GEM'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'The GEM app is the companion for planning and enjoying your visit to the Grand Egyptian Museum: explore the galleries, book admission tickets, and use your digital ticket QR code at the gates.'**
  String get aboutBody;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get aboutVersionLabel;

  /// No description provided for @contactSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get contactSupportTitle;

  /// No description provided for @contactSupportIntro.
  ///
  /// In en, this message translates to:
  /// **'Need a hand with your visit or a booking? Our support team is one message away.'**
  String get contactSupportIntro;

  /// No description provided for @contactSupportOpenMail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactSupportOpenMail;

  /// No description provided for @contactSupportCopyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy email address'**
  String get contactSupportCopyButton;

  /// No description provided for @contactSupportCopied.
  ///
  /// In en, this message translates to:
  /// **'Email address copied'**
  String get contactSupportCopied;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get faqTitle;

  /// No description provided for @faqQ1.
  ///
  /// In en, this message translates to:
  /// **'How do I book a ticket?'**
  String get faqQ1;

  /// No description provided for @faqA1.
  ///
  /// In en, this message translates to:
  /// **'From the Home screen, choose a visit date, session time and ticket type in Book Ticket, review the summary in checkout, then pay to confirm. Your ticket appears immediately under Tickets and on Home.'**
  String get faqA1;

  /// No description provided for @faqQ2.
  ///
  /// In en, this message translates to:
  /// **'Can I cancel a booking?'**
  String get faqQ2;

  /// No description provided for @faqA2.
  ///
  /// In en, this message translates to:
  /// **'Yes. Open the booking and use Cancel booking before your visit starts. The ticket disappears from the Tickets list once cancelled, and entry is no longer allowed.'**
  String get faqA2;

  /// No description provided for @faqQ3.
  ///
  /// In en, this message translates to:
  /// **'When can I scan my QR code?'**
  String get faqQ3;

  /// No description provided for @faqA3.
  ///
  /// In en, this message translates to:
  /// **'The QR code activates at the booked session\'s start time on the booked date. Before, after the session end, after cancellation, or after use, the code is marked invalid and the gates will reject it.'**
  String get faqA3;

  /// No description provided for @faqQ4.
  ///
  /// In en, this message translates to:
  /// **'What happens after my ticket is used?'**
  String get faqQ4;

  /// No description provided for @faqA4.
  ///
  /// In en, this message translates to:
  /// **'A used ticket is marked as used and can no longer be scanned. It stays in your history so you can review the visit, but wall the badge its status is shown as invalid for entry.'**
  String get faqA4;

  /// No description provided for @faqQ5.
  ///
  /// In en, this message translates to:
  /// **'What do I need to sign up?'**
  String get faqQ5;

  /// No description provided for @faqA5.
  ///
  /// In en, this message translates to:
  /// **'Register with your name, email, mobile number, nationality and date of birth; then choose a password. You can also continue with Google, though Google accounts can add their details later in Personal info.'**
  String get faqA5;

  /// No description provided for @faqQ6.
  ///
  /// In en, this message translates to:
  /// **'Can I edit my personal info later?'**
  String get faqQ6;

  /// No description provided for @faqA6.
  ///
  /// In en, this message translates to:
  /// **'Yes. Open Profile, then Personal info, to edit your name, mobile number, nationality and date of birth. The email of your account is fixed after sign-up.'**
  String get faqA6;

  /// No description provided for @faqQ7.
  ///
  /// In en, this message translates to:
  /// **'Which tablet/phone settings should I keep in mind?'**
  String get faqQ7;

  /// No description provided for @faqA7.
  ///
  /// In en, this message translates to:
  /// **'Keep automatic date and time enabled so the ticket validity checks match real visit times, and make sure you are signed in with the same account you booked with.'**
  String get faqA7;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
