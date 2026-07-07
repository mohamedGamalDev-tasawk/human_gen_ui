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
}
