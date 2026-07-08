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

  @override
  String get habitPlanTitle => 'خطة عاداتك';

  @override
  String get habitPlanGenerating => 'جاري إنشاء خطتك المخصصة...';

  @override
  String get habitPlanAdded => 'تمت الإضافة إلى خطتك!';

  @override
  String get habitPlanAccept => 'قبول';

  @override
  String get habitPlanAdjust => 'تعديل';

  @override
  String get habitPlanSkip => 'تخطي';

  @override
  String get habitPlanNoneSoundGood => 'لا شيء من هذا يبدو جيداً؟';

  @override
  String get habitPlanGenerateNew => 'توليد أفكار جديدة';

  @override
  String get habitPlanContinueWithout => 'المتابعة بدون عادات';

  @override
  String get habitPlanContinue => 'المتابعة إلى خطتك';

  @override
  String get habitPlanFreqDaily => 'كل يوم';

  @override
  String get habitPlanFreqWeekdays => 'أيام الأسبوع';

  @override
  String get habitPlanFreqWeekly => 'مرة في الأسبوع';

  @override
  String get habitPlanFreqCustom => 'مخصص';

  @override
  String get habitPlanDiffEasy => 'سهل';

  @override
  String get habitPlanDiffMedium => 'متوسط';

  @override
  String get habitPlanDiffHard => 'صعب';

  @override
  String get habitPlanEditTitle => 'تعديل العادة';

  @override
  String get habitPlanEditTabSettings => 'الإعدادات';

  @override
  String get habitPlanEditTabAi => 'اسأل الذكاء الاصطناعي';

  @override
  String get habitPlanEditFreqLabel => 'التكرار';

  @override
  String get habitPlanEditDiffLabel => 'الصعوبة';

  @override
  String get habitPlanEditTimeLabel => 'الوقت المستهدف (اختياري)';

  @override
  String get habitPlanEditTimeHint => 'مثال: 07:00 ص';

  @override
  String get habitPlanEditSave => 'حفظ التغييرات';

  @override
  String get habitPlanEditAiDesc =>
      'صف كيف تريد تغيير هذه العادة، وسيقوم الذكاء الاصطناعي بتعديلها لك.';

  @override
  String get habitPlanEditAiHint =>
      'مثال: اجعلها مرتين في الأسبوع بدلاً من يومياً، وأسهل.';

  @override
  String get habitPlanEditAiUpdate => 'تحديث بالذكاء الاصطناعي';
}
