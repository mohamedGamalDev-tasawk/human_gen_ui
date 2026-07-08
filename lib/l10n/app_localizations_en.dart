// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Nabda';

  @override
  String get welcomeTitle => 'Your daily pulse';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get signUpWithEmail => 'Sign up with email';

  @override
  String get logIn => 'Log in';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get createAccount => 'Create account';

  @override
  String get resetPasswordSuccess => 'Check your email for a reset link.';

  @override
  String get onboardingHint => 'Type a message...';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingConfirm => 'Confirm';

  @override
  String get onboardingError => 'Something went wrong. Please try again.';

  @override
  String get onboardingTyping => 'Coach is typing...';

  @override
  String get habitPlanTitle => 'Your Habit Plan';

  @override
  String get habitPlanGenerating => 'Generating your custom plan...';

  @override
  String get habitPlanAdded => 'Added to your plan!';

  @override
  String get habitPlanAccept => 'Accept';

  @override
  String get habitPlanAdjust => 'Adjust';

  @override
  String get habitPlanSkip => 'Skip';

  @override
  String get habitPlanNoneSoundGood => 'None of these sound good?';

  @override
  String get habitPlanGenerateNew => 'Generate New Ideas';

  @override
  String get habitPlanContinueWithout => 'Continue Without Habits';

  @override
  String get habitPlanContinue => 'Continue to your plan';

  @override
  String get habitPlanFreqDaily => 'Every day';

  @override
  String get habitPlanFreqWeekdays => 'Weekdays';

  @override
  String get habitPlanFreqWeekly => 'Once a week';

  @override
  String get habitPlanFreqCustom => 'Custom';

  @override
  String get habitPlanDiffEasy => 'Easy';

  @override
  String get habitPlanDiffMedium => 'Medium';

  @override
  String get habitPlanDiffHard => 'Hard';

  @override
  String get habitPlanEditTitle => 'Adjust Habit';

  @override
  String get habitPlanEditTabSettings => 'Settings';

  @override
  String get habitPlanEditTabAi => 'Ask AI';

  @override
  String get habitPlanEditFreqLabel => 'Frequency';

  @override
  String get habitPlanEditDiffLabel => 'Difficulty';

  @override
  String get habitPlanEditTimeLabel => 'Target Time (Optional)';

  @override
  String get habitPlanEditTimeHint => 'e.g. 07:00 AM';

  @override
  String get habitPlanEditSave => 'Save Changes';

  @override
  String get habitPlanEditAiDesc =>
      'Describe how you want to change this habit, and the AI will adjust it for you.';

  @override
  String get habitPlanEditAiHint =>
      'e.g. Make it twice a week instead of daily, and easier.';

  @override
  String get habitPlanEditAiUpdate => 'Update with AI';
}
