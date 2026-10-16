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
