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

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Nabda'**
  String get appName;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily pulse'**
  String get welcomeTitle;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @signUpWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign up with email'**
  String get signUpWithEmail;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Check your email for a reset link.'**
  String get resetPasswordSuccess;

  /// No description provided for @onboardingHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get onboardingHint;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get onboardingConfirm;

  /// No description provided for @onboardingError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get onboardingError;

  /// No description provided for @onboardingTyping.
  ///
  /// In en, this message translates to:
  /// **'Coach is typing...'**
  String get onboardingTyping;

  /// No description provided for @habitPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Habit Plan'**
  String get habitPlanTitle;

  /// No description provided for @habitPlanGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating your custom plan...'**
  String get habitPlanGenerating;

  /// No description provided for @habitPlanAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to your plan!'**
  String get habitPlanAdded;

  /// No description provided for @habitPlanAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get habitPlanAccept;

  /// No description provided for @habitPlanAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get habitPlanAdjust;

  /// No description provided for @habitPlanSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get habitPlanSkip;

  /// No description provided for @habitPlanNoneSoundGood.
  ///
  /// In en, this message translates to:
  /// **'None of these sound good?'**
  String get habitPlanNoneSoundGood;

  /// No description provided for @habitPlanGenerateNew.
  ///
  /// In en, this message translates to:
  /// **'Generate New Ideas'**
  String get habitPlanGenerateNew;

  /// No description provided for @habitPlanContinueWithout.
  ///
  /// In en, this message translates to:
  /// **'Continue Without Habits'**
  String get habitPlanContinueWithout;

  /// No description provided for @habitPlanContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to your plan'**
  String get habitPlanContinue;

  /// No description provided for @habitPlanFreqDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get habitPlanFreqDaily;

  /// No description provided for @habitPlanFreqWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get habitPlanFreqWeekdays;

  /// No description provided for @habitPlanFreqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Once a week'**
  String get habitPlanFreqWeekly;

  /// No description provided for @habitPlanFreqCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get habitPlanFreqCustom;

  /// No description provided for @habitPlanDiffEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get habitPlanDiffEasy;

  /// No description provided for @habitPlanDiffMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get habitPlanDiffMedium;

  /// No description provided for @habitPlanDiffHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get habitPlanDiffHard;

  /// No description provided for @habitPlanEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust Habit'**
  String get habitPlanEditTitle;

  /// No description provided for @habitPlanEditTabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get habitPlanEditTabSettings;

  /// No description provided for @habitPlanEditTabAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get habitPlanEditTabAi;

  /// No description provided for @habitPlanEditFreqLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get habitPlanEditFreqLabel;

  /// No description provided for @habitPlanEditDiffLabel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get habitPlanEditDiffLabel;

  /// No description provided for @habitPlanEditTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Time (Optional)'**
  String get habitPlanEditTimeLabel;

  /// No description provided for @habitPlanEditTimeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 07:00 AM'**
  String get habitPlanEditTimeHint;

  /// No description provided for @habitPlanEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get habitPlanEditSave;

  /// No description provided for @habitPlanEditAiDesc.
  ///
  /// In en, this message translates to:
  /// **'Describe how you want to change this habit, and the AI will adjust it for you.'**
  String get habitPlanEditAiDesc;

  /// No description provided for @habitPlanEditAiHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Make it twice a week instead of daily, and easier.'**
  String get habitPlanEditAiHint;

  /// No description provided for @habitPlanEditAiUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update with AI'**
  String get habitPlanEditAiUpdate;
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
