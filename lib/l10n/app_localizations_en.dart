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

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navScan => 'Scan QR';

  @override
  String get navBooking => 'Booking';

  @override
  String get navProfile => 'Profile';

  @override
  String get homeWordmarkLabel => 'GEM logo';

  @override
  String get homeRecentTickets => 'Recent tickets';

  @override
  String get homeBookTour => 'Book a tour';

  @override
  String get homeGallery => 'Gallery';

  @override
  String get homeAboutBooking => 'About Booking';

  @override
  String get homeAboutBookingBody =>
      'Our integrated booking service is your direct gateway to an unforgettable historical journey, enjoy a seamless and secure experience, allowing you to easily browse select from a range of tour options, and complete your booking all in one place. We offer instant confirmation and digital tickets for your convenience, ensuring your visit to the Grand Egyptian Museum begins with ease and excitement.';

  @override
  String get homeArticles => 'Articles';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeSeeMore => 'see more..';

  @override
  String get homeGuidedTourTicket => 'Guided tour ticket';

  @override
  String get homeAdmissionTicket => 'Admission ticket';

  @override
  String get homeComingSoon => 'Coming soon';

  @override
  String get homeEmptyTickets =>
      'You don\'t have any tickets yet. Book your first visit and it will appear here.';

  @override
  String get homeTicketArtworkLabel => 'Admission ticket artwork';

  @override
  String homeGalleryImageLabel(int index) {
    return 'Gallery image $index';
  }

  @override
  String get tutankhamunImageLabel => 'Tutankhamun golden mask';

  @override
  String get ramsesImageLabel => 'Ramses II statue at GEM';

  @override
  String get exploreTitle => 'Explore GEM';

  @override
  String get exploreHeadline => 'Explore the Museum';

  @override
  String get exploreBody =>
      'Interactive maps and artifact guides are coming soon.';

  @override
  String get scanTitle => 'Scan QR Code';

  @override
  String get scanHeadline => 'Artifact & Entry Scanner';

  @override
  String get scanBody => 'Scan QR codes beside museum exhibits or on tickets.';

  @override
  String get bookingCheckoutCta => 'Book Tickets & Checkout';

  @override
  String get bookingSelectTickets => 'Select tickets';

  @override
  String get bookingSelectDateTime => 'Select date & time';

  @override
  String get bookingSelectDate => 'Select date';

  @override
  String get bookingSelectTime => 'Select time';

  @override
  String get bookingImportantInformation => 'Important information';

  @override
  String get bookingPrice => 'Price';

  @override
  String get bookingContinue => 'Continue';

  @override
  String get bookingRetry => 'Retry';

  @override
  String get bookingLoadFailed => 'Failed to load booking options.';

  @override
  String get bookingNoSlots => 'No upcoming slots available at this moment.';

  @override
  String bookingRemaining(int count) {
    return '$count left';
  }

  @override
  String get bookingEligibilityTitle => 'Eligibility';

  @override
  String get bookingCategoryEgyptians => 'Egyptians';

  @override
  String get bookingCategoryArabs => 'Arabs or other nationalities';

  @override
  String get bookingCategoryExpatriates => 'Expatriates';

  @override
  String get bookingInfoIdRequired => 'ID is required';

  @override
  String get bookingInfoIdRequiredBody => ' for free admission or discounts.';

  @override
  String get bookingInfoFreeAdmission => 'Free Admission';

  @override
  String get bookingInfoAllWeek => 'All week:';

  @override
  String get bookingInfoAllWeekBody =>
      'Children under 6, visitors with disabilities, ICOM members, tour guides with groups.';

  @override
  String get bookingInfoExcept => 'Except Fridays/weekends/official holidays:';

  @override
  String get bookingInfoExceptBody =>
      'Egyptian students & faculty (Antiquities sector employees) and Arab & expatriate students.';

  @override
  String get bookingErrorSelectSlot => 'Please select a visit slot.';

  @override
  String get bookingErrorSelectTicket => 'Please select at least 1 ticket.';

  @override
  String get bookingErrorBilling => 'Please fill all required billing fields.';

  @override
  String get bookingTransactionTitle => 'Transaction summary';

  @override
  String get bookingHoldExpiredChip => 'EXPIRED';

  @override
  String bookingTimeLeft(String time) {
    return 'Time left: $time';
  }

  @override
  String get bookingHoldTimedOut =>
      'Your hold has timed out. Please create a new booking hold to proceed with payment.';

  @override
  String get bookingProcessingHold => 'Creating hold...';

  @override
  String get bookingRecreateHold => 'Re-create hold';

  @override
  String get bookingReviewAndLock => 'Review & lock hold';

  @override
  String get bookingBillingTitle => 'Visitor billing information';

  @override
  String get bookingFirstName => 'First name';

  @override
  String get bookingLastName => 'Last name';

  @override
  String get bookingPayWithPaymob => 'Pay with Paymob (Test)';

  @override
  String get bookingConnectingPaymob => 'Connecting to Paymob...';

  @override
  String bookingAttemptId(String id) {
    return 'Payment attempt ID: $id';
  }

  @override
  String get bookingReopenCheckout => 'Re-open Paymob checkout page';

  @override
  String get bookingVerifyStatus => 'Verify payment status';

  @override
  String get bookingPaymentPendingTitle => 'Payment pending verification';

  @override
  String get bookingPaymentPendingBody =>
      'Waiting for Paymob callback verification. If you completed payment, tap \"Verify payment status\".';

  @override
  String get bookingPaymentFailedTitle => 'Payment failed';

  @override
  String get bookingPaymentFailedBody =>
      'The transaction was rejected or failed. Please try again.';

  @override
  String get bookingReservationExpiredTitle => 'Reservation expired';

  @override
  String get bookingReservationExpiredBody =>
      'The hold timed out before payment verification was completed. No ticket was issued.';

  @override
  String get bookingConfirmedTitle => 'Booking confirmed!';

  @override
  String get bookingConfirmedSubtitle =>
      'Grand Egyptian Museum - Official entrance ticket';

  @override
  String get bookingQrHint =>
      'Present this server-verified QR code at the GEM turnstiles for entry.';

  @override
  String get bookingBookAnother => 'Book another ticket';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileGuestName => 'Guest Visitor';

  @override
  String get profileSignedIn => 'Logged in to GEM';

  @override
  String get profileGuestPrompt =>
      'Sign in to access your tickets and saved favorites.';

  @override
  String get profileSignInButton => 'Sign In / Register';

  @override
  String galleryViewerCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String get ticketDetailsTitle => 'Ticket details';

  @override
  String get ticketVisitDate => 'Visit date';

  @override
  String get ticketTypeLabel => 'Ticket type';

  @override
  String get ticketStatus => 'Status';

  @override
  String get ticketReference => 'Booking reference';

  @override
  String get ticketTotal => 'Total';

  @override
  String get ticketDateUnavailable => 'Date unavailable';

  @override
  String get ticketNotFound => 'We could not find this ticket.';

  @override
  String get ticketStatusPending => 'Pending';

  @override
  String get ticketStatusConfirmed => 'Confirmed';

  @override
  String get ticketStatusExpired => 'Expired';

  @override
  String get ticketsTitle => 'Tickets';

  @override
  String get ticketDateLabel => 'Date';

  @override
  String get ticketTimeSlotLabel => 'Time Slot';

  @override
  String get ticketViewLocation => 'View location';

  @override
  String get ticketViewQr => 'View QR';

  @override
  String get ticketStatusUsed => 'Ticket used';

  @override
  String get ticketStatusCancelled => 'Booking cancelled';

  @override
  String get ticketVisitEnded => 'Visit time ended';

  @override
  String get ticketQuantityLabel => 'Quantity';

  @override
  String get ticketPriceLabel => 'Price';

  @override
  String get cancelBooking => 'Cancel Booking';

  @override
  String get cancelBookingConfirmTitle => 'Cancel this booking?';

  @override
  String get cancelBookingConfirmBody =>
      'Your ticket will no longer be valid for entry. This cannot be undone.';

  @override
  String get cancelBookingYes => 'Yes, cancel booking';

  @override
  String get cancelBookingNo => 'No, keep ticket';

  @override
  String get cancelBookingSuccess => 'Booking cancelled';

  @override
  String get cancelBookingFailed => 'Could not cancel the booking';

  @override
  String get articleTutankhamunTitle => 'Tutankhamun, the Boy King';

  @override
  String get articleTutankhamunPreview =>
      'Tutankhamun, often called the \"Boy King,\" ascended to the throne of Egypt around the age of nine and ruled. His reign was relatively minor politically, focused on restoring the traditional polytheistic religion and the power of the old gods after the radical monotheistic revolution of his predecessor, Akhenaten. Despite his short and unremarkable rule, his name became a global phenomenon centuries after his death.';

  @override
  String get articleTutankhamunBody =>
      'Tutankhamun became pharaoh of Egypt around 1332 BCE, when he was only nine years old. Born as Tutankhaten, he inherited a kingdom reshaped by his father Akhenaten, who had abandoned the traditional gods in favour of the sun disc Aten.\n\nEarly in his reign the young king restored the old religious order: the priesthood of Amun was re-established, the capital returned to Thebes, and the monuments of the ancient gods were repaired. These changes earned him a lasting historical significance far beyond the length of his rule.\n\nTutankhamun died young, around the age of nineteen, and was buried in a small tomb in the Valley of the Kings. Because that tomb escaped the worst of the ancient robberies, it was found almost intact in 1922 by Howard Carter, and its dazzling golden death mask and treasures made Tutankhamun the most famous pharaoh in the world.\n\nToday his treasures are among the highlights of the Grand Egyptian Museum, displayed near the entrance in a gallery that opens directly onto the view of the Great Pyramids of Giza.';

  @override
  String get articleRamsesTitle => 'Ramses II, the Great';

  @override
  String get articleRamsesPreview =>
      'Ramses II, known as Ramses the Great, was the third pharaoh of the Nineteenth Dynasty and is often regarded as the most powerful and celebrated pharaoh of the Egyptian Empire.';

  @override
  String get articleRamsesBody =>
      'Ramses II, called Ramses the Great, ruled Egypt for about sixty-six years during the Nineteenth Dynasty, one of the longest reigns in ancient Egyptian history. He led major military campaigns, most famously the Battle of Kadesh against the Hittites, and later sealed one of the earliest known peace treaties.\n\nHe was a builder on an enormous scale. Across Egypt and Nubia he raised temples, cities and colossal statues, including the rock-cut temples of Abu Simbel, and his names and monuments reach from the Nile Delta to the Sudan.\n\nThe Grand Egyptian Museum safeguards his legacy: the museum\'s grand staircase is lined with royal statues, and the colossal statue of Ramses II unearthed at the Ramesseum now greets visitors at the heart of the museum.\n\nRamses II was buried in the Valley of the Kings, and his mummy, discovered in the royal cache at Deir el-Bahari, remains one of the best preserved of all the pharaohs.';

  @override
  String get articleNotFound => 'We could not find this article.';

  @override
  String get profileNationalityLabel => 'Nationality';

  @override
  String get profileDateOfBirthLabel => 'Date of birth';

  @override
  String get profileChooseNationality => 'Choose your nationality';

  @override
  String get errorNationalityRequired => 'Nationality is required';

  @override
  String get errorDateOfBirthRequired => 'Date of birth is required';

  @override
  String get profilePersonalInfo => 'Personal info';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileFaqs => 'FAQs';

  @override
  String get logoutLabel => 'Log out';

  @override
  String get logoutConfirmTitle => 'Are you sure you want to log out?';

  @override
  String get logoutConfirmYes => 'Yes, log out';

  @override
  String get languageSwitchedAr => 'تم تغيير اللغة إلى العربية';

  @override
  String get languageSwitchedEn => 'Language changed to English';

  @override
  String get personalInfoTitle => 'Personal info';

  @override
  String get personalInfoMobile => 'Mobile number';

  @override
  String get editNameTitle => 'Edit name';

  @override
  String get editMobileTitle => 'Edit mobile number';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get errorUpdateProfile =>
      'We could not update your profile. Please try again';

  @override
  String get saveButton => 'Save';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsTermsOfService => 'Terms of service';

  @override
  String get settingsAbout => 'About GEM';

  @override
  String get settingsContactSupport => 'Contact support';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordCurrentLabel => 'Current password';

  @override
  String get changePasswordCurrentRequired => 'Current password is required';

  @override
  String get changePasswordNewLabel => 'New password';

  @override
  String get changePasswordConfirmLabel => 'Confirm new password';

  @override
  String get changePasswordSubmit => 'Save new password';

  @override
  String get changePasswordNotAvailable =>
      'This account signs in with Google, so it has no GEM password to change.';

  @override
  String get passwordChanged => 'Password updated successfully';

  @override
  String get errorInvalidCurrentPassword => 'The current password is incorrect';

  @override
  String get errorPasswordUpdate =>
      'We could not update the password. Please try again';

  @override
  String get privacyPolicyTitle => 'Privacy policy';

  @override
  String get privacyPolicyBody =>
      'Your privacy matters to us. This demo policy explains what is stored when you use the GEM app: your account name and email come from your sign-in provider, the optional profile details you choose to add (mobile number, nationality, date of birth) are stored with your booking profile, and your booking and payment activity is used only to deliver your tickets. We never sell your data, and you can contact support at any time to request corrections.';

  @override
  String get termsTitle => 'Terms of service';

  @override
  String get termsBody =>
      'These demo terms cover your use of the GEM app: tickets are personal to the booking they belong to, a cancelled booking no longer grants entry, and the QR code on a ticket is valid from the visit start time until the end of the booked session on the booked date. Museum entry rules apply on site, and the app does not process refunds for already-completed visits.';

  @override
  String get aboutTitle => 'About GEM';

  @override
  String get aboutBody =>
      'The GEM app is the companion for planning and enjoying your visit to the Grand Egyptian Museum: explore the galleries, book admission tickets, and use your digital ticket QR code at the gates.';

  @override
  String get aboutVersionLabel => 'App version';

  @override
  String get contactSupportTitle => 'Contact support';

  @override
  String get contactSupportIntro =>
      'Need a hand with your visit or a booking? Our support team is one message away.';

  @override
  String get contactSupportOpenMail => 'Email';

  @override
  String get contactSupportCopyButton => 'Copy email address';

  @override
  String get contactSupportCopied => 'Email address copied';

  @override
  String get faqTitle => 'FAQs';

  @override
  String get faqQ1 => 'How do I book a ticket?';

  @override
  String get faqA1 =>
      'From the Home screen, choose a visit date, session time and ticket type in Book Ticket, review the summary in checkout, then pay to confirm. Your ticket appears immediately under Tickets and on Home.';

  @override
  String get faqQ2 => 'Can I cancel a booking?';

  @override
  String get faqA2 =>
      'Yes. Open the booking and use Cancel booking before your visit starts. The ticket disappears from the Tickets list once cancelled, and entry is no longer allowed.';

  @override
  String get faqQ3 => 'When can I scan my QR code?';

  @override
  String get faqA3 =>
      'The QR code activates at the booked session\'s start time on the booked date. Before, after the session end, after cancellation, or after use, the code is marked invalid and the gates will reject it.';

  @override
  String get faqQ4 => 'What happens after my ticket is used?';

  @override
  String get faqA4 =>
      'A used ticket is marked as used and can no longer be scanned. It stays in your history so you can review the visit, but wall the badge its status is shown as invalid for entry.';

  @override
  String get faqQ5 => 'What do I need to sign up?';

  @override
  String get faqA5 =>
      'Register with your name, email, mobile number, nationality and date of birth; then choose a password. You can also continue with Google, though Google accounts can add their details later in Personal info.';

  @override
  String get faqQ6 => 'Can I edit my personal info later?';

  @override
  String get faqA6 =>
      'Yes. Open Profile, then Personal info, to edit your name, mobile number, nationality and date of birth. The email of your account is fixed after sign-up.';

  @override
  String get faqQ7 => 'Which tablet/phone settings should I keep in mind?';

  @override
  String get faqA7 =>
      'Keep automatic date and time enabled so the ticket validity checks match real visit times, and make sure you are signed in with the same account you booked with.';
}
