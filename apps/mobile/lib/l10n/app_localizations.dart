import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Solace'**
  String get appTitle;

  /// No description provided for @smokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Solace'**
  String get smokeTitle;

  /// No description provided for @smokeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can open this app even when things feel heavy.'**
  String get smokeSubtitle;

  /// Small footer label showing the active environment.
  ///
  /// In en, this message translates to:
  /// **'dev environment'**
  String get smokeEnvLabel;

  /// No description provided for @exitLabel.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitLabel;

  /// No description provided for @crisisHeadline.
  ///
  /// In en, this message translates to:
  /// **'Here is a number you can call right now.'**
  String get crisisHeadline;

  /// No description provided for @crisisSafetyPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Your safety plan'**
  String get crisisSafetyPlanTitle;

  /// No description provided for @crisisSafetyPlanEmpty.
  ///
  /// In en, this message translates to:
  /// **'No safety plan saved yet. You can add one from Settings.'**
  String get crisisSafetyPlanEmpty;

  /// No description provided for @crisisGroundingTitle.
  ///
  /// In en, this message translates to:
  /// **'Grounding tools'**
  String get crisisGroundingTitle;

  /// No description provided for @crisisVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get crisisVerified;

  /// No description provided for @crisisNumbers.
  ///
  /// In en, this message translates to:
  /// **'Crisis numbers'**
  String get crisisNumbers;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @errorValidationFailed.
  ///
  /// In en, this message translates to:
  /// **'Please check your input.'**
  String get errorValidationFailed;

  /// No description provided for @errorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errorUnauthenticated;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do that.'**
  String get errorForbidden;

  /// No description provided for @errorConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Consent required.'**
  String get errorConsentRequired;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict.'**
  String get errorConflict;

  /// No description provided for @errorAlertStateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid alert state.'**
  String get errorAlertStateInvalid;

  /// No description provided for @errorUndoWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'Too late to undo.'**
  String get errorUndoWindowClosed;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again shortly.'**
  String get errorRateLimited;

  /// No description provided for @errorDependencyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'A service is unavailable. Try again.'**
  String get errorDependencyUnavailable;

  /// No description provided for @errorInternal.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side.'**
  String get errorInternal;

  /// No description provided for @groundingTitle.
  ///
  /// In en, this message translates to:
  /// **'Grounding'**
  String get groundingTitle;

  /// No description provided for @g54321.
  ///
  /// In en, this message translates to:
  /// **'5-4-3-2-1 senses'**
  String get g54321;

  /// No description provided for @gBox.
  ///
  /// In en, this message translates to:
  /// **'Box breathing'**
  String get gBox;

  /// No description provided for @gDiaph.
  ///
  /// In en, this message translates to:
  /// **'Diaphragmatic breathing'**
  String get gDiaph;

  /// No description provided for @gBody.
  ///
  /// In en, this message translates to:
  /// **'Body scan'**
  String get gBody;

  /// No description provided for @gPmr.
  ///
  /// In en, this message translates to:
  /// **'Progressive muscle relaxation'**
  String get gPmr;

  /// No description provided for @gSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe place'**
  String get gSafe;

  /// No description provided for @groundingDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get groundingDone;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Solace is a companion for the days between therapy appointments.'**
  String get welcomeBody;

  /// No description provided for @welcomeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get welcomeContinue;

  /// No description provided for @accountAge18.
  ///
  /// In en, this message translates to:
  /// **'You must be 18 or older to use this app.'**
  String get accountAge18;

  /// No description provided for @accountUnder18.
  ///
  /// In en, this message translates to:
  /// **'This app is not available for under-18s.'**
  String get accountUnder18;

  /// No description provided for @accountContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get accountContinue;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get consentTitle;

  /// No description provided for @consentRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get consentRequired;

  /// No description provided for @restrictionTitle.
  ///
  /// In en, this message translates to:
  /// **'Some features may be limited'**
  String get restrictionTitle;

  /// No description provided for @surveyTitle.
  ///
  /// In en, this message translates to:
  /// **'A few questions'**
  String get surveyTitle;

  /// No description provided for @surveyContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get surveyContinue;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your results'**
  String get resultsTitle;

  /// No description provided for @resultsProvisional.
  ///
  /// In en, this message translates to:
  /// **'These results are provisional.'**
  String get resultsProvisional;

  /// No description provided for @prefsTitle.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get prefsTitle;

  /// No description provided for @prefsNoneSelected.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one.'**
  String get prefsNoneSelected;

  /// No description provided for @therapistPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect a therapist?'**
  String get therapistPromptTitle;

  /// No description provided for @therapistPrompt.
  ///
  /// In en, this message translates to:
  /// **'A therapist can support you between sessions.'**
  String get therapistPrompt;

  /// No description provided for @therapistLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get therapistLater;

  /// No description provided for @homeFocus.
  ///
  /// In en, this message translates to:
  /// **'Today\'s focus'**
  String get homeFocus;

  /// No description provided for @homeCheckin.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get homeCheckin;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No task today. Try a grounding exercise.'**
  String get homeEmpty;

  /// No description provided for @taskStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get taskStart;

  /// No description provided for @taskDone.
  ///
  /// In en, this message translates to:
  /// **'I did it'**
  String get taskDone;

  /// No description provided for @taskWhy.
  ///
  /// In en, this message translates to:
  /// **'Why this task'**
  String get taskWhy;

  /// No description provided for @taskTooHard.
  ///
  /// In en, this message translates to:
  /// **'This is too hard'**
  String get taskTooHard;

  /// No description provided for @swapTitle.
  ///
  /// In en, this message translates to:
  /// **'Swap task'**
  String get swapTitle;

  /// No description provided for @swapReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get swapReason;

  /// No description provided for @swapNoAlternative.
  ///
  /// In en, this message translates to:
  /// **'No alternative available'**
  String get swapNoAlternative;

  /// No description provided for @helpYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, it helped'**
  String get helpYes;

  /// No description provided for @helpNo.
  ///
  /// In en, this message translates to:
  /// **'No, it did not'**
  String get helpNo;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock to continue'**
  String get lockTitle;

  /// No description provided for @lockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// No description provided for @lockUsePasscode.
  ///
  /// In en, this message translates to:
  /// **'Use passcode'**
  String get lockUsePasscode;

  /// No description provided for @lockFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not unlock'**
  String get lockFailed;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Solace is a companion for the days between therapy appointments. It is not therapy, not a diagnosis, and not a crisis service.'**
  String get welcomeIntro;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Your therapist works with you once a week. We work with you every day.'**
  String get welcomeNotTherapy;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Solace is a companion, not a diagnosis'**
  String get disclaimerTitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Solace supports your wellbeing between therapy sessions. It does not diagnose, treat, or prevent any condition.'**
  String get disclaimerIntro;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Check-in scores are self-reflection aids based on your answers. They are not medical assessments and cannot confirm or rule out a condition.'**
  String get disclaimerScores;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Solace is not an emergency service and does not contact emergency services. If you might act on urges to harm yourself, use the crisis numbers in the app or go to your nearest emergency department.'**
  String get disclaimerCrisis;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Discuss concerns with your therapist or doctor. Do not make medical decisions based only on app scores.'**
  String get disclaimerDoctor;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'I understand Solace is a companion tool — not a diagnosis, treatment, or emergency service.'**
  String get disclaimerUnderstand;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Please tick the box to continue.'**
  String get disclaimerAckRequired;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'These answers help you reflect and talk with your therapist. They are not a diagnosis.'**
  String get resultsDisclaimer;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Crisis numbers'**
  String get welcomeCrisisLink;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Grounding exercises'**
  String get welcomeGroundingLink;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'I need help right now'**
  String get welcomeHelpNow;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You left off here'**
  String get welcomeResumeTitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved. You can pick up where you stopped.'**
  String get welcomeResumeBody;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Resume onboarding'**
  String get welcomeResumeAction;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get accountTitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPassword;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older'**
  String get accountAgeConfirm;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You must be 18 or older to use Solace.'**
  String get accountAgeUnder18;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Please confirm you are 18 or older.'**
  String get accountAgeError;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get accountEmailError;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Use at least 12 characters.'**
  String get accountPasswordError;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountCreate;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Creating your account…'**
  String get accountBusy;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'We could not create your account. Check your connection and try again.'**
  String get accountError;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Your password is handled by the secure sign-in service. It is not stored on this device.'**
  String get accountPasswordHint;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'This app is for adults'**
  String get under18Title;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Solace is made for people aged 18 or over. We cannot create an account for you here.'**
  String get under18Body;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Help that is available to you now'**
  String get under18Resources;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'If you need help right now, a crisis line will talk with you.'**
  String get under18Crisis;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You can still open a grounding exercise without an account.'**
  String get under18Grounding;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Back to start'**
  String get under18Back;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Crisis numbers'**
  String get commonCrisisNumbers;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Grounding'**
  String get commonGrounding;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Come back later'**
  String get commonComeBackLater;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get commonNotNow;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You are offline. Your progress is saved on this device and will sync later.'**
  String get commonOfflineNotice;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Getting things ready…'**
  String get commonLoading;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You choose what is shared. Crisis safety is always on.'**
  String get consentSubtitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Mood and task data'**
  String get consentMoodTask;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Store your check-ins and daily tasks so tomorrow can build on today.'**
  String get consentMoodTaskDesc;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Journal storage'**
  String get consentJournalStorage;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Keep your journal entries encrypted on this device.'**
  String get consentJournalStorageDesc;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'AI journal analysis'**
  String get consentAiAnalysis;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Let a computer look for crisis language in journal entries. Never used for advertising.'**
  String get consentAiAnalysisDesc;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Crisis detection'**
  String get consentCrisisDetection;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Check for crisis language so you can be offered support. This stays on.'**
  String get consentCrisisDetectionDesc;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Automatic crisis alerts'**
  String get consentTier3;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Let the app send an urgent alert when a clear crisis signal is found. This stays on.'**
  String get consentTier3Desc;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Therapist data sharing'**
  String get consentTherapistSharing;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Share only the types of data you allow with a connected therapist.'**
  String get consentTherapistSharingDesc;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'This is required for your safety and cannot be turned off during setup.'**
  String get consentLockedReason;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get consentRequiredNote;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Your choice'**
  String get consentOptionalNote;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Your choices were saved.'**
  String get consentSaved;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'As Solace learns how things are going, some features may open in stages. A stage limits new entries, never the support you already have.'**
  String get restrictionBody;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Early on, some tools may be limited. Later they open up. Nothing is erased.'**
  String get restrictionLevels;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Crisis numbers and grounding exercises are never restricted. You do not need an account or a connection to use them.'**
  String get restrictionNeverRestricted;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get restrictionUnderstand;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Please confirm you understand before continuing.'**
  String get restrictionAckRequired;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'About this block:'**
  String get surveyEstimated;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get surveyMinutes;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'seconds left'**
  String get surveyTimeLeft;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Previous question'**
  String get surveyBack;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Come back later'**
  String get surveyComeBackLater;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You have saved answers'**
  String get surveyResumeTitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'We kept your place. Pick up where you left off, or start this block again.'**
  String get surveyResumeBody;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Resume here'**
  String get surveyResumeAction;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Your answer could not be saved. Please try again.'**
  String get surveySaveError;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'A short pause'**
  String get surveyTransitionTitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'The next set of questions is ready when you are.'**
  String get surveyTransitionBody;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Putting your answers in order'**
  String get surveyClosingTitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'This takes a moment. Nothing is being scored for you to see.'**
  String get surveyClosingBody;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'We are glad you told us'**
  String get surveyItem9Title;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You can keep going. If you need support now, a real person is one tap away.'**
  String get surveyItem9Body;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'I need help right now'**
  String get surveyItem9Help;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Continue with the questions'**
  String get surveyItem9Continue;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'A partial picture'**
  String get surveyPartialTitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You can finish this later. For now we will keep things simple and safe.'**
  String get surveyPartialBody;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Not difficult at all'**
  String get surveyFunctional0;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Somewhat difficult'**
  String get surveyFunctional1;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Very difficult'**
  String get surveyFunctional2;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Extremely difficult'**
  String get surveyFunctional3;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Over the last two weeks, how often have you been bothered by the following?'**
  String get surveyPhq9Stem;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Little interest or pleasure in doing things'**
  String get surveyPhq9Q1;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling down, depressed or hopeless'**
  String get surveyPhq9Q2;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trouble falling or staying asleep, or sleeping too much'**
  String get surveyPhq9Q3;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling tired or having little energy'**
  String get surveyPhq9Q4;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Poor appetite or overeating'**
  String get surveyPhq9Q5;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling bad about yourself, or like a failure or like you have let people down'**
  String get surveyPhq9Q6;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trouble concentrating, such as reading or watching TV'**
  String get surveyPhq9Q7;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Moving or speaking so slowly others notice, or being so restless you move more than usual'**
  String get surveyPhq9Q8;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Thoughts that you would be better off dead, or of hurting yourself'**
  String get surveyPhq9Q9;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'If you checked any of these, how difficult have they made it to do your work, look after things at home, or get along with other people?'**
  String get surveyFunctionalQuestion;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'One last question before we begin.'**
  String get surveyBaselineStem;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'How equipped do you feel to manage things between therapy sessions right now?'**
  String get surveyBaselineQ1;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'In the past month, how much were you bothered by the following?'**
  String get surveyPcl5Stem;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Repeated, unwanted, upsetting memories of the event'**
  String get surveyPcl5Q1;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Repeated, upsetting dreams about the event'**
  String get surveyPcl5Q2;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Acting or feeling as if the event were happening again'**
  String get surveyPcl5Q3;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling very upset when something reminds you of it'**
  String get surveyPcl5Q4;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Strong physical reactions when reminded'**
  String get surveyPcl5Q5;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Avoiding memories, thoughts or feelings about the event'**
  String get surveyPcl5Q6;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Avoiding people, places, conversations or things that remind you of it'**
  String get surveyPcl5Q7;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trouble remembering important parts of the event'**
  String get surveyPcl5Q8;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Strong negative beliefs about yourself'**
  String get surveyPcl5Q9;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Blaming yourself or others for the event'**
  String get surveyPcl5Q10;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Persistent negative feelings such as fear, guilt or shame'**
  String get surveyPcl5Q11;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Less interest in activities you used to enjoy'**
  String get surveyPcl5Q12;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling distant or cut off from other people'**
  String get surveyPcl5Q13;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trouble feeling positive feelings such as happiness or love'**
  String get surveyPcl5Q14;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Irritable behaviour, angry outbursts, or aggression'**
  String get surveyPcl5Q15;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Risky or self-destructive behaviour'**
  String get surveyPcl5Q16;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling on guard or watchful'**
  String get surveyPcl5Q17;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling jumpy or easily startled'**
  String get surveyPcl5Q18;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Difficulty concentrating'**
  String get surveyPcl5Q19;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trouble falling or staying asleep'**
  String get surveyPcl5Q20;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Over the last two weeks, how often have you been bothered by the following?'**
  String get surveyGad7Stem;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling nervous, anxious or on edge'**
  String get surveyGad7Q1;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Not being able to stop or control worrying'**
  String get surveyGad7Q2;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Worrying too much about different things'**
  String get surveyGad7Q3;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trouble relaxing'**
  String get surveyGad7Q4;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Being so restless that it is hard to sit still'**
  String get surveyGad7Q5;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Becoming easily annoyed or irritable'**
  String get surveyGad7Q6;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling afraid that something awful might happen'**
  String get surveyGad7Q7;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Thinking about the event you named, how much were you bothered by each of the following in the past seven days?'**
  String get surveyIesrStem;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Name a stressful event (optional)'**
  String get surveyIesrEvent;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You can skip this. We only use it to make the questions easier to answer.'**
  String get surveyIesrEventHint;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Skip naming an event'**
  String get surveyIesrEventSkip;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Reminders brought back feelings about it'**
  String get surveyIesrQ1;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trouble staying asleep'**
  String get surveyIesrQ2;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Other things kept making me think about it'**
  String get surveyIesrQ3;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling irritable and angry'**
  String get surveyIesrQ4;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Avoided letting myself get upset when reminded'**
  String get surveyIesrQ5;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling as if it had not happened or was not real'**
  String get surveyIesrQ6;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Staying away from reminders'**
  String get surveyIesrQ7;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trying not to think about it'**
  String get surveyIesrQ8;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Pictures about it popping into my mind'**
  String get surveyIesrQ9;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling jumpy and easily startled'**
  String get surveyIesrQ10;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Knowing I had feelings about it but not dealing with them'**
  String get surveyIesrQ11;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling numb'**
  String get surveyIesrQ12;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Acting or feeling as if I was back at that time'**
  String get surveyIesrQ13;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Waves of strong feelings about it'**
  String get surveyIesrQ14;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trouble falling asleep'**
  String get surveyIesrQ15;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Dreams about it'**
  String get surveyIesrQ16;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trying to remove it from memory'**
  String get surveyIesrQ17;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trouble concentrating'**
  String get surveyIesrQ18;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Physical reactions when reminded'**
  String get surveyIesrQ19;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Dreams about it'**
  String get surveyIesrQ20;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Feeling watchful and on guard'**
  String get surveyIesrQ21;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Trying not to talk about it'**
  String get surveyIesrQ22;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Not at all'**
  String get surveyScaleA0;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'A few days'**
  String get surveyScaleA1;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'More than half the days'**
  String get surveyScaleA2;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Nearly every day'**
  String get surveyScaleA3;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Not at all'**
  String get surveyScaleB0;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'A little bit'**
  String get surveyScaleB1;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Moderately'**
  String get surveyScaleB2;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Quite a bit'**
  String get surveyScaleB3;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Extremely'**
  String get surveyScaleB4;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Not at all equipped'**
  String get surveyScaleC0;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Slightly equipped'**
  String get surveyScaleC1;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Somewhat equipped'**
  String get surveyScaleC2;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Quite equipped'**
  String get surveyScaleC3;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Very equipped'**
  String get surveyScaleC4;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'What should we call you? (optional)'**
  String get resultsFirstName;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Here is where you are today'**
  String get resultsSummary;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You have taken the first step. We will keep the days ahead small and manageable, and you can change course at any time.'**
  String get resultsSummaryBody;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Your starting point is provisional'**
  String get resultsProvisionalStage;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Nothing is limited right now'**
  String get resultsRestrictionNone;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Some new entries may be limited. Crisis tools are always open.'**
  String get resultsRestrictionRestricted;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You did not finish every question'**
  String get resultsPartial;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'That is all right. You can finish later, and we will keep things simple until you do.'**
  String get resultsPartialNext;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Choose the kinds of tasks you would like to see. You can change these later.'**
  String get prefsSubtitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get prefsCategoryPhysical;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Creative'**
  String get prefsCategoryCreative;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get prefsCategorySocial;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Reflective'**
  String get prefsCategoryReflective;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get prefsCategoryRoutine;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get prefsReminder;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'9:00 AM'**
  String get prefsReminderDefault;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Change reminder time'**
  String get prefsReminderChange;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Reminders never contain details about how you are feeling.'**
  String get prefsReminderNote;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Later questionnaires appear in your dashboard, not as push notifications.'**
  String get prefsSurveyNotifications;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Therapist email'**
  String get therapistEmail;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'name@clinic.example'**
  String get therapistEmailHint;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Connection code'**
  String get therapistCode;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Enter the code your therapist gave you'**
  String get therapistCodeHint;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get therapistConnect;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'We will keep this ready. Your therapist can only see what you allowed, after you confirm the connection.'**
  String get therapistEmailNote;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'A connection is active only after you confirm it. No one can add you without that.'**
  String get therapistCodeNote;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You can do this later'**
  String get therapistLaterTitle;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'You can connect a therapist from Settings. Until then, your app works on its own and crisis tools stay open.'**
  String get therapistLaterBody;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Connection request saved on this device until it can be checked.'**
  String get therapistConnectedPending;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'A connected therapist receives only the data types you agreed to share.'**
  String get therapistDataNote;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'We could not check that code right now. Your choice is saved on this device.'**
  String get therapistError;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'That is all right. You can finish later, and we will keep things simple until you do.'**
  String get surveyPartialNext;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Your export was requested. It will be ready for 24 hours.'**
  String get exportRequested;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Deletion was requested. You have 24 hours to cancel by signing in.'**
  String get deleteRequested;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'Processing is paused. Crisis numbers and grounding stay available.'**
  String get pauseRequested;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'No one has opened your journal. Access would appear here with a time and a name.'**
  String get privacyNoAccess;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'No therapist connected. You can enter a code from Settings.'**
  String get connectionPending;

  /// pending_clinical_review
  ///
  /// In en, this message translates to:
  /// **'We could not complete that request. Try again.'**
  String get requestFailed;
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
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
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
