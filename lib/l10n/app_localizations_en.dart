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
}
