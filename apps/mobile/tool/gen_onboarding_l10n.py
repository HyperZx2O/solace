import json, re
from pathlib import Path

root = Path(
    "/home/hyperzx20/HyperZx2.0/IUT/Events/2026-Daffodil-AI-Builders-Congress/04-code/solace/apps/mobile/lib/l10n"
)

new = {}


def add(key, en, bn=None):
    new[key] = (en, bn if bn is not None else en)


add(
    "welcomeIntro",
    "Solace is a companion for the days between therapy appointments. It is not therapy, not a diagnosis, and not a crisis service.",
)
add(
    "welcomeNotTherapy",
    "Your therapist works with you once a week. We work with you every day.",
)
add("welcomeCrisisLink", "Crisis numbers")
add("welcomeGroundingLink", "Grounding exercises")
add("welcomeHelpNow", "I need help right now")
add("welcomeResumeTitle", "You left off here")
add("welcomeResumeBody", "Your answers are saved. You can pick up where you stopped.")
add("welcomeResumeAction", "Resume onboarding")

add("accountTitle", "Create your account")
add("accountEmail", "Email")
add("accountPassword", "Password")
add("accountAgeConfirm", "I am 18 or older")
add("accountAgeUnder18", "You must be 18 or older to use Solace.")
add("accountAgeError", "Please confirm you are 18 or older.")
add("accountEmailError", "Enter a valid email address.")
add("accountPasswordError", "Use at least 12 characters, with a letter and a number.")
add("accountCreate", "Create account")
add("accountBusy", "Creating your account…")
add(
    "accountError",
    "We could not create your account. Check your connection and try again.",
)
add(
    "accountPasswordHint",
    "Your password is handled by the secure sign-in service. It is not stored on this device.",
)

add("under18Title", "This app is for adults")
add(
    "under18Body",
    "Solace is made for people aged 18 or over. We cannot create an account for you here.",
)
add("under18Resources", "Help that is available to you now")
add("under18Crisis", "If you need help right now, a crisis line will talk with you.")
add("under18Grounding", "You can still open a grounding exercise without an account.")
add("under18Back", "Back to start")

add("commonCrisisNumbers", "Crisis numbers")
add("commonGrounding", "Grounding")
add("commonBack", "Back")
add("commonContinue", "Continue")
add("commonComeBackLater", "Come back later")
add("commonNotNow", "Not now")
add(
    "commonOfflineNotice",
    "You are offline. Your progress is saved on this device and will sync later.",
)
add("commonLoading", "Getting things ready…")
add("commonRequired", "Required")
add("commonOptional", "Optional")

add("consentSubtitle", "You choose what is shared. Crisis safety is always on.")
add("consentMoodTask", "Mood and task data")
add(
    "consentMoodTaskDesc",
    "Store your check-ins and daily tasks so tomorrow can build on today.",
)
add("consentJournalStorage", "Journal storage")
add("consentJournalStorageDesc", "Keep your journal entries encrypted on this device.")
add("consentAiAnalysis", "AI journal analysis")
add(
    "consentAiAnalysisDesc",
    "Let a computer look for crisis language in journal entries. Never used for advertising.",
)
add("consentCrisisDetection", "Crisis detection")
add(
    "consentCrisisDetectionDesc",
    "Check for crisis language so you can be offered support. This stays on.",
)
add("consentTier3", "Automatic crisis alerts")
add(
    "consentTier3Desc",
    "Let the app send an urgent alert when a clear crisis signal is found. This stays on.",
)
add("consentTherapistSharing", "Therapist data sharing")
add(
    "consentTherapistSharingDesc",
    "Share only the types of data you allow with a connected therapist.",
)
add(
    "consentLockedReason",
    "This is required for your safety and cannot be turned off during setup.",
)
add("consentRequiredNote", "Required")
add("consentOptionalNote", "Your choice")
add("consentSaved", "Your choices were saved.")

add(
    "restrictionBody",
    "As Solace learns how things are going, some features may open in stages. A stage limits new entries, never the support you already have.",
)
add(
    "restrictionLevels",
    "Early on, some tools may be limited. Later they open up. Nothing is erased.",
)
add(
    "restrictionNeverRestricted",
    "Crisis numbers and grounding exercises are never restricted. You do not need an account or a connection to use them.",
)
add("restrictionUnderstand", "I understand")
add("restrictionAckRequired", "Please confirm you understand before continuing.")

add("surveyEstimated", "About this block:")
add("surveyMinutes", "minutes")
add("surveyTimeLeft", "seconds left")
add("surveyBack", "Previous question")
add("surveyComeBackLater", "Come back later")
add("surveyResumeTitle", "You have saved answers")
add(
    "surveyResumeBody",
    "We kept your place. Pick up where you left off, or start this block again.",
)
add("surveyResumeAction", "Resume here")
add("surveySaveError", "Your answer could not be saved. Please try again.")
add("surveyTransitionTitle", "A short pause")
add("surveyTransitionBody", "The next set of questions is ready when you are.")
add("surveyClosingTitle", "Putting your answers in order")
add("surveyClosingBody", "This takes a moment. Nothing is being scored for you to see.")
add("surveyItem9Title", "We are glad you told us")
add(
    "surveyItem9Body",
    "You can keep going. If you need support now, a real person is one tap away.",
)
add("surveyItem9Help", "I need help right now")
add("surveyItem9Continue", "Continue with the questions")
add("surveyPartialTitle", "A partial picture")
add(
    "surveyPartialNext",
    "That is all right. You can finish later, and we will keep things simple until you do.",
)
add(
    "surveyPartialBody",
    "You can finish this later. For now we will keep things simple and safe.",
)
add("surveyFunctional0", "Not difficult at all")
add("surveyFunctional1", "Somewhat difficult")
add("surveyFunctional2", "Very difficult")
add("surveyFunctional3", "Extremely difficult")
add(
    "surveyPhq9Stem",
    "Over the last two weeks, how often have you been bothered by the following?",
)
add("surveyPhq9Q1", "Little interest or pleasure in doing things")
add("surveyPhq9Q2", "Feeling down, depressed or hopeless")
add("surveyPhq9Q3", "Trouble falling or staying asleep, or sleeping too much")
add("surveyPhq9Q4", "Feeling tired or having little energy")
add("surveyPhq9Q5", "Poor appetite or overeating")
add(
    "surveyPhq9Q6",
    "Feeling bad about yourself, or like a failure or like you have let people down",
)
add("surveyPhq9Q7", "Trouble concentrating, such as reading or watching TV")
add(
    "surveyPhq9Q8",
    "Moving or speaking so slowly others notice, or being so restless you move more than usual",
)
add(
    "surveyPhq9Q9", "Thoughts that you would be better off dead, or of hurting yourself"
)
add(
    "surveyFunctionalQuestion",
    "If you checked any of these, how difficult have they made it to do your work, look after things at home, or get along with other people?",
)
add("surveyBaselineStem", "One last question before we begin.")
add(
    "surveyBaselineQ1",
    "How equipped do you feel to manage things between therapy sessions right now?",
)
add("surveyPcl5Stem", "In the past month, how much were you bothered by the following?")
pcl = [
    "Repeated, unwanted, upsetting memories of the event",
    "Repeated, upsetting dreams about the event",
    "Acting or feeling as if the event were happening again",
    "Feeling very upset when something reminds you of it",
    "Strong physical reactions when reminded",
    "Avoiding memories, thoughts or feelings about the event",
    "Avoiding people, places, conversations or things that remind you of it",
    "Trouble remembering important parts of the event",
    "Strong negative beliefs about yourself",
    "Blaming yourself or others for the event",
    "Persistent negative feelings such as fear, guilt or shame",
    "Less interest in activities you used to enjoy",
    "Feeling distant or cut off from other people",
    "Trouble feeling positive feelings such as happiness or love",
    "Irritable behaviour, angry outbursts, or aggression",
    "Risky or self-destructive behaviour",
    "Feeling on guard or watchful",
    "Feeling jumpy or easily startled",
    "Difficulty concentrating",
    "Trouble falling or staying asleep",
]
for i, text in enumerate(pcl, 1):
    add(f"surveyPcl5Q{i}", text)
add(
    "surveyGad7Stem",
    "Over the last two weeks, how often have you been bothered by the following?",
)
gad = [
    "Feeling nervous, anxious or on edge",
    "Not being able to stop or control worrying",
    "Worrying too much about different things",
    " Trouble relaxing",
    "Being so restless that it is hard to sit still",
    "Becoming easily annoyed or irritable",
    "Feeling afraid that something awful might happen",
]
for i, text in enumerate(gad, 1):
    add(f"surveyGad7Q{i}", text.strip())
add(
    "surveyIesrStem",
    "Thinking about the event you named, how much were you bothered by each of the following in the past seven days?",
)
add("surveyIesrEvent", "Name a stressful event (optional)")
add(
    "surveyIesrEventHint",
    "You can skip this. We only use it to make the questions easier to answer.",
)
add("surveyIesrEventSkip", "Skip naming an event")
iesr = [
    "Reminders brought back feelings about it",
    "Trouble staying asleep",
    "Other things kept making me think about it",
    "Feeling irritable and angry",
    "Avoided letting myself get upset when reminded",
    "Feeling as if it had not happened or was not real",
    "Staying away from reminders",
    "Trying not to think about it",
    "Pictures about it popping into my mind",
    "Feeling jumpy and easily startled",
    "Knowing I had feelings about it but not dealing with them",
    "Feeling numb",
    "Acting or feeling as if I was back at that time",
    "Waves of strong feelings about it",
    "Trouble falling asleep",
    "Dreams about it",
    "Trying to remove it from memory",
    "Trouble concentrating",
    "Physical reactions when reminded",
    "Dreams about it",
    "Feeling watchful and on guard",
    "Trying not to talk about it",
]
for i, text in enumerate(iesr, 1):
    add(f"surveyIesrQ{i}", text)
add("surveyScaleA0", "Not at all")
add("surveyScaleA1", "A few days")
add("surveyScaleA2", "More than half the days")
add("surveyScaleA3", "Nearly every day")
add("surveyScaleB0", "Not at all")
add("surveyScaleB1", "A little bit")
add("surveyScaleB2", "Moderately")
add("surveyScaleB3", "Quite a bit")
add("surveyScaleB4", "Extremely")
add("surveyScaleC0", "Not at all equipped")
add("surveyScaleC1", "Slightly equipped")
add("surveyScaleC2", "Somewhat equipped")
add("surveyScaleC3", "Quite equipped")
add("surveyScaleC4", "Very equipped")

add("resultsFirstName", "What should we call you? (optional)")
add("resultsSummary", "Here is where you are today")
add(
    "resultsSummaryBody",
    "You have taken the first step. We will keep the days ahead small and manageable, and you can change course at any time.",
)
add("resultsProvisionalStage", "Your starting point is provisional")
add("resultsRestrictionNone", "Nothing is limited right now")
add(
    "resultsRestrictionRestricted",
    "Some new entries may be limited. Crisis tools are always open.",
)
add("resultsPartial", "You did not finish every question")
add(
    "resultsPartialNext",
    "That is all right. You can finish later, and we will keep things simple until you do.",
)

add(
    "prefsSubtitle",
    "Choose the kinds of tasks you would like to see. You can change these later.",
)
add("prefsCategoryPhysical", "Physical")
add("prefsCategoryCreative", "Creative")
add("prefsCategorySocial", "Social")
add("prefsCategoryReflective", "Reflective")
add("prefsCategoryRoutine", "Routine")
add("prefsReminder", "Daily reminder")
add("prefsReminderDefault", "9:00 AM")
add("prefsReminderChange", "Change reminder time")
add("prefsReminderNote", "Reminders never contain details about how you are feeling.")
add(
    "prefsSurveyNotifications",
    "Later questionnaires appear in your dashboard, not as push notifications.",
)

add("therapistEmail", "Therapist email")
add("therapistEmailHint", "name@clinic.example")
add("therapistCode", "Connection code")
add("therapistCodeHint", "Enter the code your therapist gave you")
add("therapistConnect", "Connect")
add(
    "therapistEmailNote",
    "We will keep this ready. Your therapist can only see what you allowed, after you confirm the connection.",
)
add(
    "therapistCodeNote",
    "A connection is active only after you confirm it. No one can add you without that.",
)
add("therapistLaterTitle", "You can do this later")
add(
    "therapistLaterBody",
    "You can connect a therapist from Settings. Until then, your app works on its own and crisis tools stay open.",
)
add(
    "therapistConnectedPending",
    "Connection request saved on this device until it can be checked.",
)
add(
    "therapistDataNote",
    "A connected therapist receives only the data types you agreed to share.",
)
add(
    "therapistError",
    "We could not check that code right now. Your choice is saved on this device.",
)


add("exportRequested", "Your export was requested. It will be ready for 24 hours.")
add("deleteRequested", "Deletion was requested. You have 24 hours to cancel by signing in.")
add("pauseRequested", "Processing is paused. Crisis numbers and grounding stay available.")
add("privacyNoAccess", "No one has opened your journal. Access would appear here with a time and a name.")
add("connectionPending", "No therapist connected. You can enter a code from Settings.")
add("requestFailed", "We could not complete that request. Try again.")

def dart_string(value):
    return value.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$")


def read_arb(path):
    return json.loads(path.read_text(encoding="utf-8"))


def write_arb(path, data):
    path.write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )


def update_arb(locale):
    path = root / f"app_{locale}.arb"
    data = read_arb(path)
    for key, (en, bn) in new.items():
        if key in data:
            continue
        data[key] = en if locale == "en" else bn
        status = (
            "pending_clinical_review"
            if locale == "en"
            else "pending_validation; pending_clinical_review"
        )
        data[f"@{key}"] = {"description": status, "status": status}
    if locale == "bn":
        en_data = read_arb(root / "app_en.arb")
        for key, value in en_data.items():
            if key.startswith("@") or key == "@@locale" or key in data:
                continue
            data[key] = value
            data[f"@{key}"] = {
                "description": "pending_validation",
                "status": "pending_validation",
            }
    write_arb(path, data)
    return data


en = update_arb("en")
bn = update_arb("bn")

header = """// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

"""


def gen_locale_file(locale, data, class_name):
    lines = [
        header,
        f"/// The translations for {locale} (`{locale}`).\n",
        f"class {class_name} extends AppLocalizations {{\n",
        f"  {class_name}([String locale = '{locale}']) : super(locale);\n\n",
    ]
    for key, value in data.items():
        if key.startswith("@") or key == "@@locale":
            continue
        escaped = dart_string(value)
        if len(escaped) < 60:
            lines.append(f"  @override\n  String get {key} => '{escaped}';\n\n")
        else:
            lines.append(f"  @override\n  String get {key} =>\n      '{escaped}';\n\n")
    lines.append("}\n")
    (root / f"app_localizations_{locale}.dart").write_text(
        "".join(lines), encoding="utf-8"
    )


gen_locale_file("en", en, "AppLocalizationsEn")
gen_locale_file("bn", bn, "AppLocalizationsBn")

abstract_lines = [
    """import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

"""
]
for key, value in en.items():
    if key.startswith("@") or key == "@@locale":
        continue
    meta = en.get(f"@{key}", {})
    desc = meta.get("description", "No description provided")
    abstract_lines.append(
        f"  /// {desc}\n  ///\n  /// In en, this message translates to:\n  /// **'{dart_string(value)}'**\n  String get {key};\n\n"
    )
abstract_lines.append("""}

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
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale".',
  );
}
""")
(root / "app_localizations.dart").write_text("".join(abstract_lines), encoding="utf-8")
print(
    f"generated {len(new)} new keys; en={len([k for k in en if not k.startswith('@') and k != '@@locale'])} keys"
)

# Generated resolver: survey content keys -> AppLocalizations getters.
out = Path(
    "/home/hyperzx20/HyperZx2.0/IUT/Events/2026-Daffodil-AI-Builders-Congress/04-code/solace/apps/mobile/lib/features/onboarding/survey/survey_strings.g.dart"
)
cases = []
for key in sorted(k for k in new if k.startswith("survey")):
    cases.append(f"  '{key}' => l10n.{key},\n")
out.write_text(
    """// GENERATED CODE — regenerate with tool/gen_onboarding_l10n.py.
// Survey strings live in lib/l10n/app_*.arb with pending review status.

import '../../../l10n/app_localizations.dart';

/// Resolves a survey content key against the active locale.
String surveyText(AppLocalizations l10n, String key) => switch (key) {
"""
    + "".join(cases)
    + """  _ => throw ArgumentError('Unknown survey string: $key'),
};
""",
    encoding="utf-8",
)
print("generated survey_strings.g.dart")
