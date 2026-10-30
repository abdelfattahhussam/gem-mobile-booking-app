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
  String get bookingSelectTickets => 'اختر التذاكر';

  @override
  String get bookingSelectDateTime => 'اختر التاريخ والوقت';

  @override
  String get bookingSelectDate => 'اختر التاريخ';

  @override
  String get bookingSelectTime => 'اختر الوقت';

  @override
  String get bookingImportantInformation => 'معلومات مهمة';

  @override
  String get bookingPrice => 'السعر';

  @override
  String get bookingContinue => 'متابعة';

  @override
  String get bookingRetry => 'إعادة المحاولة';

  @override
  String get bookingLoadFailed => 'تعذر تحميل خيارات الحجز.';

  @override
  String get bookingNoSlots => 'لا توجد مواعيد متاحة في الوقت الحالي.';

  @override
  String bookingRemaining(int count) {
    return 'متبقٍ $count';
  }

  @override
  String get bookingEligibilityTitle => 'شروط الأهلية';

  @override
  String get bookingCategoryEgyptians => 'مصريون';

  @override
  String get bookingCategoryArabs => 'عرب أو جنسيات أخرى';

  @override
  String get bookingCategoryExpatriates => 'وافدون';

  @override
  String get bookingInfoIdRequired => 'مطلوب إثبات هوية';

  @override
  String get bookingInfoIdRequiredBody => ' للدخول المجاني أو الخصومات.';

  @override
  String get bookingInfoFreeAdmission => 'دخول مجاني';

  @override
  String get bookingInfoAllWeek => 'طوال الأسبوع:';

  @override
  String get bookingInfoAllWeekBody =>
      'الأطفال دون 6 سنوات، ذوو الاحتياجات الخاصة، أعضاء ICOM، مرشدو الرحلات المرات بجماعات.';

  @override
  String get bookingInfoExcept =>
      'فيما عدا الجمعة/عطلات نهاية الأسبوع/الأعياد الرسمية:';

  @override
  String get bookingInfoExceptBody =>
      'طلاب وأعضاء هيئة التدريس المصريين (العاملون بقطاع الآثار) وطلاب العرب والوافدين.';

  @override
  String get bookingErrorSelectSlot => 'يرجى اختيار موعد الزيارة.';

  @override
  String get bookingErrorSelectTicket => 'يرجى اختيار تذكرة واحدة على الأقل.';

  @override
  String get bookingErrorBilling => 'يرجى إكمال بيانات الفاتورة.';

  @override
  String get bookingTransactionTitle => 'ملخص الحجز';

  @override
  String get bookingHoldExpiredChip => 'منتهي';

  @override
  String bookingTimeLeft(String time) {
    return 'الوقت المتاح: $time';
  }

  @override
  String get bookingHoldTimedOut =>
      'انتهت مدة الحجز المؤقت. يرجى إنشاء حجز مؤقت جديد لإتمام الدفع.';

  @override
  String get bookingProcessingHold => 'جارٍ إنشاء الحجز المؤقت...';

  @override
  String get bookingRecreateHold => 'إعادة إنشاء الحجز المؤقت';

  @override
  String get bookingReviewAndLock => 'تأكيد الحجز المؤقت';

  @override
  String get bookingBillingTitle => 'بيانات الزائر';

  @override
  String get bookingFirstName => 'الاسم الأول';

  @override
  String get bookingLastName => 'اسم العائلة';

  @override
  String get bookingPayWithPaymob => 'الدفع عبر Paymob (تجريبي)';

  @override
  String get bookingConnectingPaymob => 'جارٍ الاتصال بـ Paymob...';

  @override
  String bookingAttemptId(String id) {
    return 'معرّف محاولة الدفع: $id';
  }

  @override
  String get bookingReopenCheckout => 'إعادة فتح صفحة الدفع';

  @override
  String get bookingVerifyStatus => 'التحقق من حالة الدفع';

  @override
  String get bookingPaymentPendingTitle => 'الدفع بانتظار التحقق';

  @override
  String get bookingPaymentPendingBody =>
      'بانتظار تأكيد Paymob. إذا أكملت الدفع، اضغط \"التحقق من حالة الدفع\".';

  @override
  String get bookingPaymentFailedTitle => 'فشل الدفع';

  @override
  String get bookingPaymentFailedBody =>
      'تم رفض المعاملة أو فشلت. يرجى المحاولة مرة أخرى.';

  @override
  String get bookingReservationExpiredTitle => 'انتهت مدة الحجز';

  @override
  String get bookingReservationExpiredBody =>
      'انتهت مدة الحجز المؤقت قبل إتمام التحقق من الدفع. لم يتم إصدار تذكرة.';

  @override
  String get bookingConfirmedTitle => 'تم تأكيد الحجز!';

  @override
  String get bookingConfirmedSubtitle =>
      'المتحف المصري الكبير - تذكرة دخول رسمية';

  @override
  String get bookingQrHint =>
      'اعرض رمز QR هذا عند بوابات الدخول للمتحف المصري الكبير.';

  @override
  String get bookingBookAnother => 'احجز تذكرة أخرى';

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
  String get ticketsTitle => 'التذاكر';

  @override
  String get ticketDateLabel => 'التاريخ';

  @override
  String get ticketTimeSlotLabel => 'موعد الزيارة';

  @override
  String get ticketViewLocation => 'عرض الموقع';

  @override
  String get ticketViewQr => 'عرض QR';

  @override
  String get ticketStatusUsed => 'تم استخدام التذكرة';

  @override
  String get ticketStatusCancelled => 'الحجز ملغي';

  @override
  String get ticketVisitEnded => 'انتهى موعد الزيارة';

  @override
  String get ticketQuantityLabel => 'الكمية';

  @override
  String get ticketPriceLabel => 'السعر';

  @override
  String get cancelBooking => 'إلغاء الحجز';

  @override
  String get cancelBookingConfirmTitle => 'إلغاء هذا الحجز؟';

  @override
  String get cancelBookingConfirmBody =>
      'لن تكون تذكرتك صالحة للدخول بعد الإلغاء، ولا يمكن التراجع عن هذه الخطوة.';

  @override
  String get cancelBookingYes => 'نعم، إلغاء الحجز';

  @override
  String get cancelBookingNo => 'لا، الاحتفاظ بالتذكرة';

  @override
  String get cancelBookingSuccess => 'تم إلغاء الحجز';

  @override
  String get cancelBookingFailed => 'تعذر إلغاء الحجز';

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

  @override
  String get profileNationalityLabel => 'الجنسية';

  @override
  String get profileDateOfBirthLabel => 'تاريخ الميلاد';

  @override
  String get profileChooseNationality => 'اختر جنسيتك';

  @override
  String get errorNationalityRequired => 'الجنسية مطلوبة';

  @override
  String get errorDateOfBirthRequired => 'تاريخ الميلاد مطلوب';

  @override
  String get profilePersonalInfo => 'المعلومات الشخصية';

  @override
  String get profileSettings => 'الإعدادات';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileFaqs => 'الأسئلة الشائعة';

  @override
  String get logoutLabel => 'تسجيل الخروج';

  @override
  String get logoutConfirmTitle => 'هل أنت متأكد من تسجيل الخروج؟';

  @override
  String get logoutConfirmYes => 'نعم، تسجيل الخروج';

  @override
  String get languageSwitchedAr => 'تم تغيير اللغة إلى العربية';

  @override
  String get languageSwitchedEn => 'Language changed to English';

  @override
  String get personalInfoTitle => 'المعلومات الشخصية';

  @override
  String get personalInfoMobile => 'رقم الهاتف المحمول';

  @override
  String get editNameTitle => 'تعديل الاسم';

  @override
  String get editMobileTitle => 'تعديل رقم الهاتف';

  @override
  String get profileSaved => 'تم حفظ الملف الشخصي';

  @override
  String get errorUpdateProfile =>
      'لم نتمكن من تحديث ملفك الشخصي. حاول مرة أخرى';

  @override
  String get saveButton => 'حفظ';

  @override
  String get cancelLabel => 'إلغاء';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsChangePassword => 'تغيير كلمة المرور';

  @override
  String get settingsPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get settingsTermsOfService => 'شروط الخدمة';

  @override
  String get settingsAbout => 'عن GEM';

  @override
  String get settingsContactSupport => 'اتصل بالدعم';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get changePasswordCurrentLabel => 'كلمة المرور الحالية';

  @override
  String get changePasswordCurrentRequired => 'كلمة المرور الحالية مطلوبة';

  @override
  String get changePasswordNewLabel => 'كلمة المرور الجديدة';

  @override
  String get changePasswordConfirmLabel => 'تأكيد كلمة المرور الجديدة';

  @override
  String get changePasswordSubmit => 'حفظ كلمة المرور';

  @override
  String get changePasswordNotAvailable =>
      'هذا الحساب يسجل الدخول عبر Google، فلا توجد كلمة مرور خاصة بالتطبيق لتغييرها.';

  @override
  String get passwordChanged => 'تم تحديث كلمة المرور بنجاح';

  @override
  String get errorInvalidCurrentPassword => 'كلمة المرور الحالية غير صحيحة';

  @override
  String get errorPasswordUpdate =>
      'لم نتمكن من تحديث كلمة المرور. حاول مرة أخرى';

  @override
  String get privacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get privacyPolicyBody =>
      'خصوصيتك تهمنا. توضح هذه السياسة التجريبية ما يُخزينه تطبيق GEM عند استخدامك له: الاسم والبريد الإلكتروني يأتيان من مزود تسجيل الدخول، والتفاصيل الاختيارية التي تضيفها (رقم الهاتف، الجنسية، تاريخ الميلاد) تُحفظ مع ملف حجزك، ونشاط الحجز والدفع يُستخدم فقط لتسليم تذاكرك. نحن لا نبيع بياناتك أبدًا، ويمكنك التواصل مع الدعم في أي وقت لطلب التصحيحات.';

  @override
  String get termsTitle => 'شروط الخدمة';

  @override
  String get termsBody =>
      'تغطي هذه الشروط التجريبية استخدامك لتطبيق GEM: التذاكر خاصة بالحجز الذي صدرت له، والحجز الملغى لا يتيح الدخول، ورمز QR على التذكرة صالح من وقت بدء الجلسة المحجوزة حتى نهايتها في تاريخ الزيارة. تُطبق قواعد دخول المتحف في الموقع، والتطبيق لا يتولى استرداد الأموال للزيارات المكتملة.';

  @override
  String get aboutTitle => 'عن GEM';

  @override
  String get aboutBody =>
      'تطبيق GEM هو رفيقك للتخطيط لزيارة المتحف المصري الكبير والاستمتاع بها: استكشف القاعات، واحجز تذاكر الدخول، واستخدم رمز QR للتذكرة الرقمية عند البوابات.';

  @override
  String get aboutVersionLabel => 'إصدار التطبيق';

  @override
  String get contactSupportTitle => 'اتصل بالدعم';

  @override
  String get contactSupportIntro =>
      'تحتاج مساعدة بخصوص زيارتك أو حجزك؟ فريق الدعم على بُعد رسالة واحدة.';

  @override
  String get contactSupportOpenMail => 'بريد';

  @override
  String get contactSupportCopyButton => 'نسخ البريد الإلكتروني';

  @override
  String get contactSupportCopied => 'تم نسخ البريد الإلكتروني';

  @override
  String get faqTitle => 'الأسئلة الشائعة';

  @override
  String get faqQ1 => 'كيف أحجز تذكرة؟';

  @override
  String get faqA1 =>
      'من الشاشة الرئيسية اختر تاريخ الزيارة ووقت الجلسة ونوع التذكرة في احجز تذكرتك، راجع الملخص في صفحة الدفع، ثم ادفع للتأكيد. تظهر التذكرة فورًا في قائمة التذاكر وفي الرئيسية.';

  @override
  String get faqQ2 => 'هل يمكنني إلغاء الحجز؟';

  @override
  String get faqA2 =>
      'نعم. افتح الحجز واستخدم إلغاء الحجز قبل بدء زيارتك. تختفي التذكرة من قائمة التذاكر بعد الإلغاء ولا يُسمح بالدخول.';

  @override
  String get faqQ3 => 'متى أمسح رمز QR؟';

  @override
  String get faqA3 =>
      'يُفعّل رمز QR في وقت بدء الجلسة المحجوزة في تاريخ الزيارة المحدد. قبله أو بعد انتهاء الجلسة أو بعد الإلغاء أو بعد الاستخدام، يُعطَّل الرمز وترفضه البوابات.';

  @override
  String get faqQ4 => 'ماذا يحدث بعد استخدام التذكرة؟';

  @override
  String get faqA4 =>
      'تُعلَّم التذكرة المستخدمة كمستخدمة ولا يمكن مسحها مرة أخرى. تبقى في السجل لمراجعتها، لكن حالتها تظهر كغير صالحة للدخول.';

  @override
  String get faqQ5 => 'ماذا أحتاج للتسجيل؟';

  @override
  String get faqA5 =>
      'سجل باسمك وبريدك ورقم هاتفك وجنسيتك وتاريخ ميلادك ثم اختر كلمة مرور. يمكنك أيضًا المتابعة عبر Google، مع إمكانية إكمال التفاصيل لاحقًا في المعلومات الشخصية.';

  @override
  String get faqQ6 => 'هل يمكنني تعديل معلوماتي الشخصية لاحقًا؟';

  @override
  String get faqA6 =>
      'نعم. افتح الملف الشخصي ثم المعلومات الشخصية لتعديل الاسم ورقم الهاتف والجنسية وتاريخ الميلاد. بريد الحساب ثابت بعد التسجيل.';

  @override
  String get faqQ7 => 'ما إعدادات الجهاز التي يجب الانتباه لها؟';

  @override
  String get faqA7 =>
      'اترك التاريخ والوقت التلقائيين مفعّلين لتتطابق فحوص صلاحية التذكرة مع الأوقات الفعلية، وتأكد من تسجيل الدخول بالحساب نفسه الذي حجزت به.';
}
