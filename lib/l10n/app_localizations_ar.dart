// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تطبيق حجز المتحف المصري الكبير';

  @override
  String get welcomeMessage => 'أهلاً بيك في المتحف المصري الكبير';

  @override
  String get languageName => 'العربية';

  @override
  String get signUpTitle => 'أنشئ حسابك';

  @override
  String get signInTitle => 'تسجيل الدخول\nإلى حسابك';

  @override
  String get forgotTitle => 'نسيت كلمة المرور؟';

  @override
  String get forgotSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة تعيين كلمة المرور.';

  @override
  String get checkEmailTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String checkEmailBody(String email) {
    return 'إذا كان يوجد حساب لهذا البريد $email، فقد أرسلنا رابط إعادة التعيين.';
  }

  @override
  String get nameLabel => 'الاسم';

  @override
  String get nameHint => 'الاسم الكامل';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get phoneLabel => 'رقم الهاتف';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get passwordHelper => 'استخدم 8 أحرف على الأقل';

  @override
  String get signUpButton => 'إنشاء حساب';

  @override
  String get signInButton => 'تسجيل الدخول';

  @override
  String get sendResetLinkButton => 'إرسال رابط إعادة التعيين';

  @override
  String get backToSignInButton => 'العودة إلى تسجيل الدخول';

  @override
  String get backToSignIn => 'العودة إلى تسجيل الدخول';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get signInAction => 'تسجيل الدخول';

  @override
  String get signUpAction => 'إنشاء حساب';

  @override
  String get continueAsGuest => 'المتابعة كزائر';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get orDivider => 'أو';

  @override
  String get useEmailInstead => 'استخدم البريد الإلكتروني';

  @override
  String get usePhoneInstead => 'استخدم رقم الهاتف';

  @override
  String get forgotPasswordLink => 'نسيت كلمة المرور؟';

  @override
  String get resend => 'إعادة الإرسال';

  @override
  String resendIn(int seconds) {
    return 'إعادة الإرسال خلال $seconds ث';
  }

  @override
  String get selectCountry => 'اختر الدولة';

  @override
  String get errorNameRequired => 'الاسم مطلوب';

  @override
  String get errorNameTooShort => 'الاسم قصير جدًا';

  @override
  String get errorEmailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get errorEmailInvalid => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get errorPhoneRequired => 'رقم الهاتف مطلوب';

  @override
  String get errorPhoneInvalid => 'أدخل رقم هاتف صالحًا';

  @override
  String get errorPasswordRequired => 'كلمة المرور مطلوبة';

  @override
  String get errorPasswordTooShort => 'استخدم 8 أحرف على الأقل';

  @override
  String get errorConfirmPasswordRequired => 'يرجى تأكيد كلمة المرور';

  @override
  String get errorPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get errorInvalidCredentials =>
      'الهاتف أو البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get errorEmailAlreadyInUse => 'هذا البريد الإلكتروني مستخدم بالفعل';

  @override
  String get errorWeakPassword => 'كلمة المرور ضعيفة جدًا';

  @override
  String get errorInvalidEmail => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get errorUserDisabled => 'تم تعطيل هذا الحساب';

  @override
  String get errorTooManyRequests => 'محاولات كثيرة. حاول لاحقًا';

  @override
  String get errorNetwork => 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى';

  @override
  String get errorOperationNotAllowed => 'طريقة تسجيل الدخول هذه غير مفعّلة';

  @override
  String get errorAccountExistsWithDifferentCredential =>
      'يوجد حساب بهذا البريد الإلكتروني. سجّل الدخول باستخدام البريد وكلمة المرور';

  @override
  String get errorPhoneTaken => 'رقم الهاتف مسجل بالفعل';

  @override
  String get errorUnknown => 'حدث خطأ ما. حاول مرة أخرى';

  @override
  String get errorServerResponse => 'تعذر الوصول إلى الخادم. حاول مرة أخرى';

  @override
  String get errorProfileFailed => 'تعذر إعداد حسابك. حاول مرة أخرى';

  @override
  String get errorSignUpCleanup => 'تعذر إكمال إعداد الحساب. تواصل مع الدعم';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navExplore => 'استكشف';

  @override
  String get navScan => 'مسح QR';

  @override
  String get navBooking => 'الحجوزات';

  @override
  String get navProfile => 'حسابي';

  @override
  String get homeWordmarkLabel => 'شعار المتحف المصري الكبير';

  @override
  String get homeRecentTickets => 'التذاكر الأخيرة';

  @override
  String get homeBookTour => 'احجز جولة';

  @override
  String get homeGallery => 'المعرض';

  @override
  String get homeAboutBooking => 'عن الحجز';

  @override
  String get homeAboutBookingBody =>
      'خدمة الحجز المتكاملة هي بوابتك المباشرة إلى رحلة تاريخية لا تُنسى. استمتع بتجربة سلسة وآمنة تتيح لك تصفح الخيارات والاختيار من مجموعة من خيارات الجولات، وإتمام حجزك في مكان واحد. نقدم لك تأكيداً فورياً وتذاكر رقمية لراحتك، لضمان أن تبدأ زيارتك للمتحف المصري الكبير بسهولة وحماس.';

  @override
  String get homeArticles => 'المقالات';

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get homeSeeMore => 'اقرأ المزيد..';

  @override
  String get homeGuidedTourTicket => 'جولة بمرشد';

  @override
  String get homeAdmissionTicket => 'تذكرة دخول';

  @override
  String get homeComingSoon => 'قريباً';

  @override
  String get homeEmptyTickets =>
      'ليس لديك أي تذاكر بعد. احجز زيارتك الأولى وستظهر هنا.';

  @override
  String get homeTicketArtworkLabel => 'صورة تذكرة الدخول';

  @override
  String homeGalleryImageLabel(int index) {
    return 'صورة المعرض $index';
  }

  @override
  String get tutankhamunImageLabel => 'قناع توت عنخ آمون الذهبي';

  @override
  String get ramsesImageLabel => 'تمثال رمسيس الثاني في المتحف المصري الكبير';

  @override
  String get exploreTitle => 'استكشف المتحف';

  @override
  String get exploreHeadline => 'استكشف المتحف';

  @override
  String get exploreBody =>
      'الخرائط التفاعلية وأدلة القطع الأثرية قادمة قريباً.';

  @override
  String get scanTitle => 'مسح رمز QR';

  @override
  String get scanHeadline => 'ماسح المعروضات والأدخِلة';

  @override
  String get scanBody => 'امسح رموز QR بجانب المعروضات أو على التذاكر.';

  @override
  String get bookingCheckoutCta => 'احجز التذاكر وأكمل الدفع';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileGuestName => 'زائر';

  @override
  String get profileSignedIn => 'تم تسجيل الدخول إلى المتحف';

  @override
  String get profileGuestPrompt => 'سجّل الدخول للوصول إلى تذاكرك ومحفوظاتك.';

  @override
  String get profileSignInButton => 'تسجيل الدخول / إنشاء حساب';

  @override
  String galleryViewerCounter(int current, int total) {
    return '$current من $total';
  }

  @override
  String get ticketDetailsTitle => 'تفاصيل التذكرة';

  @override
  String get ticketVisitDate => 'تاريخ الزيارة';

  @override
  String get ticketTypeLabel => 'نوع التذكرة';

  @override
  String get ticketStatus => 'الحالة';

  @override
  String get ticketReference => 'رقم الحجز';

  @override
  String get ticketTotal => 'الإجمالي';

  @override
  String get ticketDateUnavailable => 'التاريخ غير متاح';

  @override
  String get ticketNotFound => 'تعذر العثور على هذه التذكرة.';

  @override
  String get ticketStatusPending => 'قيد الانتظار';

  @override
  String get ticketStatusConfirmed => 'مؤكد';

  @override
  String get ticketStatusExpired => 'منتهي';

  @override
  String get articleTutankhamunTitle => 'توت عنخ آمون، ملك الطفولة';

  @override
  String get articleTutankhamunPreview =>
      'ارتبط اسم توت عنخ آمون، الملقب بـ«ملك الطفولة»، بصعوده عرش مصر في سن التاسعة تقريباً. كان حكمه سياسياً غير ملموس، وركّز على استعادة الديانة التقليدية متعددة الآلهة وقوة الآلهة القديمة بعد ثورة التوحيد التي أطلقها سلفه أخناتون. ورغم حكمه القصير وغير المثير للانتباه، أصبح اسمه ظاهرة عالمية بعد قرون من وفاته.';

  @override
  String get articleTutankhamunBody =>
      'تولى توت عنخ آمون عرش مصر حوالي 1332 قبل الميلاد وهو في التاسعة من عمره فقط. وُلد باسم توت عنخ آتون، وورث مملكة شكّلها والده أخناتون الذي تخلى عن الآلهة التقليدية واتّجه لعبادة قرص الشمس آتون.\n\nفي مطلع حكمه استعاد الملك الشاب الديانة القديمة: أُعيد تنصيب كهنوت آمون، وعادت العاصمة إلى طيبة، ورممت المعابد المكرّسة للآلهة القديمة. حملت هذه التغييرات دلالة تاريخية تفوق بكثير طول حكمه.\n\nتوفي توت عنخ آمون شاباً في حدود التاسعة عشرة، ودُفن في مقبرة صغيرة في وادي الملوك. ولأن مقبرته نجت من نهب اللصوص، اكتُشفت عام 1922 بواسطة هوارد كارتر، وظهرت فيها قناعه الذهبي الساحر وكنوزه التي جعلته أشهر فراعنة العالم.\n\nواليوم تُعدّ كنوزه من أبرز معروضات المتحف المصري الكبير، وتُعرض قرب المدخل في قاعة تطلّ مباشرة على أهرامات الجيزة.';

  @override
  String get articleRamsesTitle => 'رمسيس الثاني، الأعظم';

  @override
  String get articleRamsesPreview =>
      'رمسيس الثاني، المعروف برمسيس العظيم، كان الفرعون الثالث للعصر التاسع عشر، ويُعدّ أقوى الفراعنة وأكثرهم شهرة في الإمبراطورية المصرية.';

  @override
  String get articleRamsesBody =>
      'رمسيس الثاني، الملقب برمسيس العظيم، حكم مصر نحو ستة وستين عاماً خلال العصر التاسع عشر، وهو من أطول الفراعنة حكماً في تاريخ مصر القديمة. قاد حملات عسكرية كبرى، أشهرها معركة قادش ضد الحثيث، ثم وقّع أحد أقدم معاهدات السلام المعروفة.\n\nوكان بنّائاً بهائلاً: أقام في مصر ونوب معابد ومدن وتماثيل ضخمة، من أبرزها معابد أبو سمبل، وتظهر أسماء وآثاره من دلتا النيل إلى السودان.\n\nويحفظ المتحف المصري الكبير إرثه: تزين الدرج الكبير للمتحف تماثيل ملكية، بينما يقف الآن تمثال رمسيس الثاني الضخم الذي اكتُشف في طيبة في قلب المتحف ليرحّب بالزوار.\n\nدُفن رمسيس الثاني في وادي الملوك، وتظل مومياؤه، المكتشفة في الكنوز الملكية بدير البحري، من أفضل المومياوات حفظاً بين جميع الفراعنة.';

  @override
  String get articleNotFound => 'تعذر العثور على هذا المقال.';
}
