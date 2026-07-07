// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'نبضة';

  @override
  String get welcomeTitle => 'نبضتك اليومية';

  @override
  String get continueWithGoogle => 'المتابعة مع جوجل';

  @override
  String get continueWithApple => 'المتابعة مع أبل';

  @override
  String get signUpWithEmail => 'التسجيل بالبريد الإلكتروني';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get resetPasswordSuccess =>
      'تحقق من بريدك الإلكتروني لرابط إعادة التعيين.';

  @override
  String get onboardingHint => 'اكتب رسالة...';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingConfirm => 'تأكيد';

  @override
  String get onboardingError => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get onboardingTyping => 'المدرب يكتب...';
}
