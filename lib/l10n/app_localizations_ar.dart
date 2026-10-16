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
}
