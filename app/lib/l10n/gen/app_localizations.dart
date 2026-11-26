import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
    Locale('tr'),
  ];

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get actionNotNow;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get actionLearnMore;

  /// [common] Top-bar + button semantics label
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get actionQuickLog;

  /// [common] Step header
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// [common] Shown for 16–17 accounts; never mention age
  ///
  /// In en, this message translates to:
  /// **'Not available on your account'**
  String get lockedNotAvailable;

  /// [common] Screen reader label for skeletons
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get syncWaiting;

  /// [S-900]
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Changes will sync later.'**
  String get offlineBanner;

  /// [S-900]
  ///
  /// In en, this message translates to:
  /// **'Last updated {time}'**
  String lastUpdated(String time);

  /// [shell]
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// [shell]
  ///
  /// In en, this message translates to:
  /// **'Arena'**
  String get tabArena;

  /// [shell]
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get tabTrack;

  /// [shell]
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get tabFuel;

  /// [shell]
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// [common] percent pre-formatted by NumberFormat.percentPattern. TR avoids a suffix after the number (vowel harmony)
  ///
  /// In en, this message translates to:
  /// **'{percent} of your par'**
  String percentOfPar(String percent);

  /// [common]
  ///
  /// In en, this message translates to:
  /// **'Par'**
  String get parLabel;

  /// [S-001] No app name (D-032)
  ///
  /// In en, this message translates to:
  /// **'Everyone aims for their own par.'**
  String get welcomeTitle;

  /// [S-001]
  ///
  /// In en, this message translates to:
  /// **'Any sport counts'**
  String get welcomeCard1Title;

  /// [S-001]
  ///
  /// In en, this message translates to:
  /// **'Walk, run, lift or swim. Your par comes from your own recent activity.'**
  String get welcomeCard1Body;

  /// [S-001]
  ///
  /// In en, this message translates to:
  /// **'Fair with friends'**
  String get welcomeCard2Title;

  /// [S-001]
  ///
  /// In en, this message translates to:
  /// **'Reach 100 % of your own par and you share the top spot.'**
  String get welcomeCard2Body;

  /// [S-001]
  ///
  /// In en, this message translates to:
  /// **'Food stays private'**
  String get welcomeCard3Title;

  /// [S-001]
  ///
  /// In en, this message translates to:
  /// **'Only you can see what you eat. It\'s never part of a challenge.'**
  String get welcomeCard3Body;

  /// [S-001]
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeStart;

  /// [S-001]
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeSignIn;

  /// [S-002]
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInTitle;

  /// [S-002] Follow Apple button guidelines; the system button may supply its own label
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get signInApple;

  /// [S-002] Follow Google branding guidelines
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInGoogle;

  /// [S-002] Links open the approved documents
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the Terms. Read how we use your data in the Privacy Notice.'**
  String get signInLegal;

  /// [S-002]
  ///
  /// In en, this message translates to:
  /// **'Sign-in didn\'t work. Please try again.'**
  String get signInFailed;

  /// [S-002] API 409 account_exists_link_required
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in the way you did before, then link this method in Settings.'**
  String get signInLinkRequired;

  /// [S-004]
  ///
  /// In en, this message translates to:
  /// **'Restore your account?'**
  String get restoreTitle;

  /// [S-004]
  ///
  /// In en, this message translates to:
  /// **'Your account is scheduled for deletion on {date}. Restore it to keep everything.'**
  String restoreBody(String date);

  /// [S-004]
  ///
  /// In en, this message translates to:
  /// **'Restore account'**
  String get restoreConfirm;

  /// [S-004]
  ///
  /// In en, this message translates to:
  /// **'Continue with deletion'**
  String get restoreContinueDeletion;

  /// [S-010]
  ///
  /// In en, this message translates to:
  /// **'Where do you live?'**
  String get regionTitle;

  /// [S-010]
  ///
  /// In en, this message translates to:
  /// **'This decides which privacy rules apply to your data.'**
  String get regionBody;

  /// [S-011]
  ///
  /// In en, this message translates to:
  /// **'When were you born?'**
  String get ageGateTitle;

  /// [S-011]
  ///
  /// In en, this message translates to:
  /// **'We ask so we can apply the right rules for your age. We only keep the month and year.'**
  String get ageGateBody;

  /// [S-011]
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get ageGateMonth;

  /// [S-011]
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get ageGateYear;

  /// [S-011] Disabled-button reason
  ///
  /// In en, this message translates to:
  /// **'Choose month and year'**
  String get ageGateChooseBoth;

  /// [S-012]
  ///
  /// In en, this message translates to:
  /// **'You can\'t create an account yet'**
  String get under16Title;

  /// [S-012] Neutral; no workaround hints
  ///
  /// In en, this message translates to:
  /// **'This app is for people aged 16 and over. Nothing you entered has been saved.'**
  String get under16Body;

  /// [S-013] Body = counsel-approved guardian notice, loaded verbatim (D-054)
  ///
  /// In en, this message translates to:
  /// **'A parent or guardian needs to agree first'**
  String get guardianTitle;

  /// [S-014]
  ///
  /// In en, this message translates to:
  /// **'Your privacy choices'**
  String get consentTitle;

  /// [S-014]
  ///
  /// In en, this message translates to:
  /// **'Each choice stays off until you turn it on. You can change any of them later in Settings.'**
  String get consentIntro;

  /// [S-014]
  ///
  /// In en, this message translates to:
  /// **'Read the full privacy notice'**
  String get consentReadFull;

  /// [S-014] Purpose SENSITIVE_DATA_PROCESSING. Must match the approved notice; counsel to confirm
  ///
  /// In en, this message translates to:
  /// **'Food logging (Fuel)'**
  String get consentPurposeSensitive;

  /// [S-014] Purpose HEALTH_STEPS; counsel to confirm
  ///
  /// In en, this message translates to:
  /// **'Steps from Apple Health or Health Connect'**
  String get consentPurposeHealthSteps;

  /// [S-014] Purpose HEALTH_WORKOUTS; counsel to confirm
  ///
  /// In en, this message translates to:
  /// **'Workouts and active time'**
  String get consentPurposeHealthWorkouts;

  /// [S-014] Purpose HEALTH_DISTANCE; counsel to confirm
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get consentPurposeHealthDistance;

  /// [S-014] Purpose ANALYTICS. 'Anonymous' left out until E confirms it is accurate
  ///
  /// In en, this message translates to:
  /// **'Help improve the app with usage data'**
  String get consentPurposeAnalytics;

  /// [S-014]
  ///
  /// In en, this message translates to:
  /// **'You can use the app without turning any of these on.'**
  String get consentFooter;

  /// [S-015]
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutTitle;

  /// [S-015]
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get aboutName;

  /// [S-015]
  ///
  /// In en, this message translates to:
  /// **'Your crew sees this name.'**
  String get aboutNameHelp;

  /// [S-015]
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get aboutUnits;

  /// [S-015]
  ///
  /// In en, this message translates to:
  /// **'Metric (km, kg)'**
  String get aboutUnitsMetric;

  /// [S-015]
  ///
  /// In en, this message translates to:
  /// **'Imperial (mi, lb)'**
  String get aboutUnitsImperial;

  /// [S-015]
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get aboutDigits;

  /// [S-015]
  ///
  /// In en, this message translates to:
  /// **'0 1 2 3'**
  String get aboutDigitsWestern;

  /// [S-015]
  ///
  /// In en, this message translates to:
  /// **'٠ ١ ٢ ٣'**
  String get aboutDigitsEastern;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'What do you usually do?'**
  String get activitiesTitle;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'Pick any. This only sets up your shortcuts.'**
  String get activitiesBody;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get sportWalking;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get sportRunning;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'Cycling'**
  String get sportCycling;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'Swimming'**
  String get sportSwimming;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get sportStrength;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'Pilates & yoga'**
  String get sportPilatesYoga;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'Team sports'**
  String get sportTeam;

  /// [S-016]
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sportOther;

  /// [S-018] PAR_EXPLAINER_COPY §3.1. TR 'par hedefi' gloss; E3 tests 'par' vs 'çıta'
  ///
  /// In en, this message translates to:
  /// **'Everyone aims for their own par.'**
  String get parIntroTitle;

  /// [S-018]
  ///
  /// In en, this message translates to:
  /// **'Your par comes from your own recent activity, so a walker, a lifter and a runner can share the same challenge.'**
  String get parIntroBody;

  /// [S-018]
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get parIntroHow;

  /// [S-018]
  ///
  /// In en, this message translates to:
  /// **'How par works'**
  String get parHowTitle;

  /// [S-018] 'recent weeks', not 'last 4 weeks': a longer-history floor applies (CD-043 / Challenge review)
  ///
  /// In en, this message translates to:
  /// **'We work out your par from your recent weeks of activity. New here? Pick a starter par, and we\'ll learn your level as you go.'**
  String get parHowStep1;

  /// [S-018]
  ///
  /// In en, this message translates to:
  /// **'Workouts that match the challenge\'s rules count, up to a daily limit. So one huge day can\'t decide the challenge.'**
  String get parHowStep2;

  /// [S-018]
  ///
  /// In en, this message translates to:
  /// **'Reach 100 % of your par to share the top spot. The board ranks how close everyone is to their own par, whatever the sport.'**
  String get parHowStep3;

  /// [S-018]
  ///
  /// In en, this message translates to:
  /// **'Why can\'t I just pick a low par? Your par comes from what you\'ve actually done. It\'s locked when a challenge starts and only updates between challenges.'**
  String get parHowWhyNotLow;

  /// [S-017/S-331] Lists must match the approved privacy text (D-054)
  ///
  /// In en, this message translates to:
  /// **'Count your workouts automatically'**
  String get healthPrimerTitle;

  /// [S-331]
  ///
  /// In en, this message translates to:
  /// **'What we read'**
  String get healthPrimerReads;

  /// [S-331]
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get healthPrimerReadSteps;

  /// [S-331]
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get healthPrimerReadWorkouts;

  /// [S-331]
  ///
  /// In en, this message translates to:
  /// **'Active time'**
  String get healthPrimerReadActiveTime;

  /// [S-331]
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get healthPrimerReadDistance;

  /// [S-331]
  ///
  /// In en, this message translates to:
  /// **'What we never do'**
  String get healthPrimerNever;

  /// [S-331]
  ///
  /// In en, this message translates to:
  /// **'Use it for ads'**
  String get healthPrimerNeverAds;

  /// [S-331]
  ///
  /// In en, this message translates to:
  /// **'Sell it'**
  String get healthPrimerNeverSell;

  /// [S-331]
  ///
  /// In en, this message translates to:
  /// **'Show it to your crew unless you choose'**
  String get healthPrimerNeverShare;

  /// [S-331] Read-only, D-019
  ///
  /// In en, this message translates to:
  /// **'Write anything to your Health data'**
  String get healthPrimerNeverWrite;

  /// [primers]
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get primerChangeLater;

  /// [S-332]
  ///
  /// In en, this message translates to:
  /// **'You\'re set up'**
  String get healthResultIosTitle;

  /// [S-332] No claim about what was denied
  ///
  /// In en, this message translates to:
  /// **'New activity from Apple Health will appear in Track. If nothing shows up, check Health → Sharing → Apps.'**
  String get healthResultIosBody;

  /// [S-332]
  ///
  /// In en, this message translates to:
  /// **'Here\'s what you shared'**
  String get healthResultAndroidTitle;

  /// [S-332]
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get healthResultAndroidGranted;

  /// [S-332]
  ///
  /// In en, this message translates to:
  /// **'Not shared'**
  String get healthResultAndroidNotGranted;

  /// [S-333]
  ///
  /// In en, this message translates to:
  /// **'No activity found yet'**
  String get healthNoDataTitle;

  /// [S-333]
  ///
  /// In en, this message translates to:
  /// **'It can take a few minutes. You can also log activity yourself.'**
  String get healthNoDataBody;

  /// [S-333]
  ///
  /// In en, this message translates to:
  /// **'Log manually'**
  String get healthNoDataManual;

  /// [S-335]
  ///
  /// In en, this message translates to:
  /// **'Health Connect is needed'**
  String get hcUnavailableTitle;

  /// [S-335]
  ///
  /// In en, this message translates to:
  /// **'Install or update Health Connect to import activity, or log it yourself.'**
  String get hcUnavailableBody;

  /// [S-335]
  ///
  /// In en, this message translates to:
  /// **'Open Play Store'**
  String get hcUnavailableInstall;

  /// [S-336] Body must be the approved privacy text
  ///
  /// In en, this message translates to:
  /// **'How we use your Health Connect data'**
  String get hcRationaleTitle;

  /// [S-413]
  ///
  /// In en, this message translates to:
  /// **'Scan food barcodes'**
  String get cameraPrimerTitle;

  /// [S-413]
  ///
  /// In en, this message translates to:
  /// **'We use the camera only to read barcodes. No photos are saved.'**
  String get cameraPrimerBody;

  /// [S-904]
  ///
  /// In en, this message translates to:
  /// **'Know when a challenge starts or ends'**
  String get notifPrimerTitle;

  /// [S-904]
  ///
  /// In en, this message translates to:
  /// **'You choose which notifications you get.'**
  String get notifPrimerBody;

  /// [S-904] Shown to 16–17 accounts as a plain fact
  ///
  /// In en, this message translates to:
  /// **'No challenge notifications between 21:00 and 09:00.'**
  String get notifPrimerQuietHours;

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get homeSectionChallenges;

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get homeSectionWeek;

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get homeSectionFuel;

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'Your week starts here'**
  String get homeEmptyTitle;

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'Log an activity or connect Apple Health or Health Connect.'**
  String get homeEmptyBody;

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'Log your first activity'**
  String get homeEmptyAction;

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Last day} =1{1 day left} other{{count} days left}}'**
  String challengeDaysLeft(int count);

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'Invite from {name}'**
  String inviteFrom(String name);

  /// [S-100]
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get inviteJoin;

  /// [S-100] D-037; TR alternative 'Çıta Mücadelesi' in E3
  ///
  /// In en, this message translates to:
  /// **'Par Challenge'**
  String get modeParChallenge;

  /// [S-100] D-037
  ///
  /// In en, this message translates to:
  /// **'Consistency Challenge'**
  String get modeConsistencyChallenge;

  /// [S-100] D-037
  ///
  /// In en, this message translates to:
  /// **'Crew Goal'**
  String get modeCrewGoal;

  /// [S-110]
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// [S-110]
  ///
  /// In en, this message translates to:
  /// **'Nothing new'**
  String get notificationsEmptyTitle;

  /// [S-110]
  ///
  /// In en, this message translates to:
  /// **'Invitations and challenge results will show up here.'**
  String get notificationsEmptyBody;

  /// [S-120]
  ///
  /// In en, this message translates to:
  /// **'What do you want to log?'**
  String get quickLogTitle;

  /// [S-120]
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get quickLogActivity;

  /// [S-120]
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get quickLogFood;

  /// [S-300]
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get trackTitle;

  /// [S-300]
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get trackSectionRecent;

  /// [S-300]
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get trackSectionSources;

  /// [S-300]
  ///
  /// In en, this message translates to:
  /// **'My pars'**
  String get trackSectionPars;

  /// [S-300]
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get trackEmptyTitle;

  /// [S-300]
  ///
  /// In en, this message translates to:
  /// **'Log a workout or connect a source to see your week.'**
  String get trackEmptyBody;

  /// [S-300] value pre-formatted with unit
  ///
  /// In en, this message translates to:
  /// **'Total: {value}'**
  String weekTotal(String value);

  /// [units]
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String unitSteps(int count);

  /// [units]
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}'**
  String unitSessions(int count);

  /// [units]
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String unitMinutes(int count);

  /// [units] value from NumberFormat
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String unitKm(String value);

  /// [units]
  ///
  /// In en, this message translates to:
  /// **'{value} kcal'**
  String unitKcal(String value);

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Log activity'**
  String get logTitle;

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get logFamily;

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get logDuration;

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get logDistance;

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get logSessions;

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get logDate;

  /// [S-310] backdate_hours from config (D-059: 48). Never hard-code
  ///
  /// In en, this message translates to:
  /// **'You can add activity from the last {hours} hours.'**
  String logBackdateHint(int hours);

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Save activity'**
  String get logSave;

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Activity saved'**
  String get logSaved;

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Saved. It will sync when you\'re online.'**
  String get logSavedOffline;

  /// [S-310]
  ///
  /// In en, this message translates to:
  /// **'Enter a duration'**
  String get logErrorDuration;

  /// [S-311]
  ///
  /// In en, this message translates to:
  /// **'Apple Health'**
  String get sourceAppleHealth;

  /// [S-311]
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get sourceHealthConnect;

  /// [S-311]
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get sourceManual;

  /// [S-311]
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not counted in a challenge} =1{Counted in 1 challenge} other{Counted in {count} challenges}}'**
  String activityCountedIn(int count);

  /// [S-311] RK-013
  ///
  /// In en, this message translates to:
  /// **'Merged with a matching Health workout, so it isn\'t counted twice.'**
  String get activityMerged;

  /// [S-312]
  ///
  /// In en, this message translates to:
  /// **'Delete this activity?'**
  String get deleteActivityTitle;

  /// [S-312]
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{It will be removed from your history.} =1{It will be removed from your history and from 1 challenge.} other{It will be removed from your history and from {count} challenges.}}'**
  String deleteActivityBody(int count);

  /// [S-320]
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// [S-320]
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get historyList;

  /// [S-320]
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get historyCalendar;

  /// [S-320]
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet'**
  String get historyEmptyTitle;

  /// [S-330]
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sourcesTitle;

  /// [S-330]
  ///
  /// In en, this message translates to:
  /// **'Connected · synced {time}'**
  String sourceConnected(String time);

  /// [S-330]
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get sourceNotConnected;

  /// [S-330] types = localised list
  ///
  /// In en, this message translates to:
  /// **'Partly connected: {types}'**
  String sourcePartial(String types);

  /// [S-330]
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get sourceConnect;

  /// [S-330] System fault → LvBanner.error
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync with {source}.'**
  String sourceSyncError(String source);

  /// [S-334]
  ///
  /// In en, this message translates to:
  /// **'Disconnect {source}?'**
  String disconnectTitle(String source);

  /// [S-334]
  ///
  /// In en, this message translates to:
  /// **'Keep activities already imported'**
  String get disconnectKeep;

  /// [S-334]
  ///
  /// In en, this message translates to:
  /// **'Delete activities imported from {source}'**
  String disconnectDelete(String source);

  /// [S-334]
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnectConfirm;

  /// [S-334]
  ///
  /// In en, this message translates to:
  /// **'To remove access completely, also turn it off in Health → Sharing → Apps.'**
  String get disconnectHowToRemoveIos;

  /// [S-334]
  ///
  /// In en, this message translates to:
  /// **'To remove access completely, also turn it off in Health Connect → App permissions.'**
  String get disconnectHowToRemoveAndroid;

  /// [S-340]
  ///
  /// In en, this message translates to:
  /// **'My pars'**
  String get myParsTitle;

  /// [S-340]
  ///
  /// In en, this message translates to:
  /// **'Updates after your current challenges end, on {date} at the earliest.'**
  String myParsNextUpdate(String date);

  /// [S-340]
  ///
  /// In en, this message translates to:
  /// **'No par yet'**
  String get myParsEmptyTitle;

  /// [S-340] 14-day calibration [C2]
  ///
  /// In en, this message translates to:
  /// **'Your par appears after about 2 weeks of activity, or when you pick a starter par in a challenge.'**
  String get myParsEmptyBody;

  /// [S-341]
  ///
  /// In en, this message translates to:
  /// **'How your par was set'**
  String get parBreakdownTitle;

  /// [S-341]
  ///
  /// In en, this message translates to:
  /// **'Your par is based on your last 4 weeks.'**
  String get parBreakdownBody;

  /// [S-341] Neutral wording for the floor
  ///
  /// In en, this message translates to:
  /// **'This par also uses your longer history, so one quiet month doesn\'t lower it too much.'**
  String get parFloorNote;

  /// [S-340] Chip
  ///
  /// In en, this message translates to:
  /// **'Comeback par'**
  String get parComeback;

  /// [S-340] Chip
  ///
  /// In en, this message translates to:
  /// **'Starter par'**
  String get parStarter;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get fuelTitle;

  /// [S-400] On every Fuel screen
  ///
  /// In en, this message translates to:
  /// **'Only you can see Fuel'**
  String get fuelPrivacyLine;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get fuelToday;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get fuelYesterday;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get mealSnacks;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get fuelAdd;

  /// [S-400] TR avoids a case suffix on a variable
  ///
  /// In en, this message translates to:
  /// **'Add to {meal}'**
  String fuelAddTo(String meal);

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Protein {grams} g'**
  String macroProtein(String grams);

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Carbs {grams} g'**
  String macroCarbs(String grams);

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Fat {grams} g'**
  String macroFat(String grams);

  /// [S-400] Never 'progress'
  ///
  /// In en, this message translates to:
  /// **'Today\'s split by grams'**
  String get fuelSplitNote;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Nothing logged today'**
  String get fuelEmptyTitle;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Add what you eat when it suits you. No targets, no judgement.'**
  String get fuelEmptyBody;

  /// [S-431] Adults, opt-in only. Never remaining/over
  ///
  /// In en, this message translates to:
  /// **'Your daily reference: {kcal}'**
  String fuelDailyReference(String kcal);

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get fuelDeleted;

  /// [S-410]
  ///
  /// In en, this message translates to:
  /// **'Search foods'**
  String get foodSearchHint;

  /// [S-410]
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get foodSearchRecents;

  /// [S-410]
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get foodSearchFavourites;

  /// [S-410]
  ///
  /// In en, this message translates to:
  /// **'No match for “{query}”'**
  String foodSearchNoResults(String query);

  /// [S-410]
  ///
  /// In en, this message translates to:
  /// **'Create a food'**
  String get foodSearchCreate;

  /// [S-410]
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, so only your recent foods are shown.'**
  String get foodSearchOffline;

  /// [S-410]
  ///
  /// In en, this message translates to:
  /// **'Your food'**
  String get foodSourceYours;

  /// [S-410]
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get foodSourceDatabase;

  /// [S-411]
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode'**
  String get scanTitle;

  /// [S-411]
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get scanTorch;

  /// [S-411]
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get scanEnterManually;

  /// [S-411]
  ///
  /// In en, this message translates to:
  /// **'Saved. We\'ll look it up when you\'re online.'**
  String get scanLookupQueued;

  /// [S-414]
  ///
  /// In en, this message translates to:
  /// **'We don\'t know this one yet'**
  String get barcodeNotFoundTitle;

  /// [S-414]
  ///
  /// In en, this message translates to:
  /// **'Add it once and it will be in your foods next time.'**
  String get barcodeNotFoundBody;

  /// [S-414]
  ///
  /// In en, this message translates to:
  /// **'Add this food'**
  String get barcodeNotFoundCreate;

  /// [S-412]
  ///
  /// In en, this message translates to:
  /// **'How much?'**
  String get portionTitle;

  /// [S-412]
  ///
  /// In en, this message translates to:
  /// **'Serving'**
  String get portionServing;

  /// [S-412]
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get portionGrams;

  /// [S-420]
  ///
  /// In en, this message translates to:
  /// **'My foods'**
  String get myFoodsTitle;

  /// [S-420]
  ///
  /// In en, this message translates to:
  /// **'Foods you create appear here.'**
  String get myFoodsEmpty;

  /// [S-421]
  ///
  /// In en, this message translates to:
  /// **'Create a food'**
  String get createFoodTitle;

  /// [S-421]
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get createFoodName;

  /// [S-421]
  ///
  /// In en, this message translates to:
  /// **'Serving size'**
  String get createFoodServing;

  /// [S-421]
  ///
  /// In en, this message translates to:
  /// **'Energy (kcal)'**
  String get createFoodEnergy;

  /// [S-421]
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get createFoodProtein;

  /// [S-421]
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get createFoodCarbs;

  /// [S-421]
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get createFoodFat;

  /// [S-421]
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get createFoodErrorName;

  /// [S-422]
  ///
  /// In en, this message translates to:
  /// **'Saved meals'**
  String get savedMealsTitle;

  /// [S-422]
  ///
  /// In en, this message translates to:
  /// **'Save a meal you often eat to add it in one tap.'**
  String get savedMealsEmpty;

  /// [S-401]
  ///
  /// In en, this message translates to:
  /// **'Save as meal'**
  String get mealSaveAs;

  /// [S-401]
  ///
  /// In en, this message translates to:
  /// **'Copy to another day'**
  String get mealCopyTo;

  /// [S-430]
  ///
  /// In en, this message translates to:
  /// **'Fuel history'**
  String get fuelHistoryTitle;

  /// [S-430] Neutral; no good/bad marks
  ///
  /// In en, this message translates to:
  /// **'Weekly average: {kcal} a day'**
  String fuelHistoryWeekAvg(String kcal);

  /// [S-431]
  ///
  /// In en, this message translates to:
  /// **'Daily reference'**
  String get fuelReferenceTitle;

  /// [S-431]
  ///
  /// In en, this message translates to:
  /// **'Show a daily reference'**
  String get fuelReferenceToggle;

  /// [S-431]
  ///
  /// In en, this message translates to:
  /// **'Off by default. It appears as a plain number next to your total. It never counts down or marks a day.'**
  String get fuelReferenceBody;

  /// [S-431] Minimum from E/C (RK-026); neutral helper
  ///
  /// In en, this message translates to:
  /// **'The lowest reference you can set is {kcal}.'**
  String fuelReferenceMinimum(String kcal);

  /// [S-500]
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// [S-500]
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get profileStatsActiveDays;

  /// [S-500]
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get profileStatsWorkouts;

  /// [S-500]
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get profileStatsThisMonth;

  /// [S-500]
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get profileBadges;

  /// [S-500]
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// [S-510] Activity only (D-040)
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP · {reason}'**
  String xpEntry(int xp, String reason);

  /// [S-510]
  ///
  /// In en, this message translates to:
  /// **'Your stats grow as you log activity.'**
  String get statsEmpty;

  /// [S-511]
  ///
  /// In en, this message translates to:
  /// **'How to earn'**
  String get badgeHowToEarn;

  /// [S-511]
  ///
  /// In en, this message translates to:
  /// **'Earned {date}'**
  String badgeEarnedOn(String date);

  /// [S-520]
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// [S-520]
  ///
  /// In en, this message translates to:
  /// **'Privacy & visibility'**
  String get settingsPrivacy;

  /// [S-520]
  ///
  /// In en, this message translates to:
  /// **'Your consents'**
  String get settingsConsents;

  /// [S-520]
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get settingsSafety;

  /// [S-520]
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// [S-520]
  ///
  /// In en, this message translates to:
  /// **'Language, region & units'**
  String get settingsLanguage;

  /// [S-520]
  ///
  /// In en, this message translates to:
  /// **'Help & legal'**
  String get settingsHelp;

  /// [S-520]
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// [S-521]
  ///
  /// In en, this message translates to:
  /// **'Who can see my profile'**
  String get privacyProfileVisibility;

  /// [S-521]
  ///
  /// In en, this message translates to:
  /// **'My crews only'**
  String get privacyCrewOnly;

  /// [S-522]
  ///
  /// In en, this message translates to:
  /// **'Notice {version} · {date}'**
  String consentsVersion(String version, String date);

  /// [S-522]
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get consentsOn;

  /// [S-522]
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get consentsOff;

  /// [S-522] Purpose shown as the dialog subtitle
  ///
  /// In en, this message translates to:
  /// **'Turn this off?'**
  String get revokeTitle;

  /// [S-522]
  ///
  /// In en, this message translates to:
  /// **'We\'ll stop using this data. You can also delete the data we already have.'**
  String get revokeBody;

  /// [S-522]
  ///
  /// In en, this message translates to:
  /// **'Turn off, keep my data'**
  String get revokeKeep;

  /// [S-522]
  ///
  /// In en, this message translates to:
  /// **'Turn off and delete my data'**
  String get revokeDelete;

  /// [S-523]
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked or reported anyone.'**
  String get safetyEmpty;

  /// [S-524]
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get notifSettingsQuietHours;

  /// [S-524] 16–17 accounts, stated as fact
  ///
  /// In en, this message translates to:
  /// **'21:00–09:00 on your account'**
  String get notifSettingsQuietFixed;

  /// [S-525]
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get localeLanguage;

  /// [S-525]
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get localeRegion;

  /// [S-525]
  ///
  /// In en, this message translates to:
  /// **'If you change your region, we may ask you to review your privacy choices again.'**
  String get localeRegionChange;

  /// [S-526]
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get helpPrivacyNotice;

  /// [S-526]
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get helpTerms;

  /// [S-526]
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get helpContact;

  /// [S-530]
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// [S-530]
  ///
  /// In en, this message translates to:
  /// **'Sign-in methods'**
  String get accountSignInMethods;

  /// [S-530]
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get accountExport;

  /// [S-530]
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// [S-530] Destructive text style
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// [S-535]
  ///
  /// In en, this message translates to:
  /// **'Download your data'**
  String get exportTitle;

  /// [S-535]
  ///
  /// In en, this message translates to:
  /// **'We\'ll prepare a file (JSON) with your account, activity, food logs and settings.'**
  String get exportBody;

  /// [S-535]
  ///
  /// In en, this message translates to:
  /// **'Prepare my file'**
  String get exportRequest;

  /// [S-535]
  ///
  /// In en, this message translates to:
  /// **'We\'re preparing your file. You can leave this screen.'**
  String get exportPending;

  /// [S-535] File kept 7 days
  ///
  /// In en, this message translates to:
  /// **'Your file is ready. The link works until {date}.'**
  String exportReady(String date);

  /// [S-535]
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get exportDownload;

  /// [S-535]
  ///
  /// In en, this message translates to:
  /// **'This link has expired. Prepare a new file.'**
  String get exportExpired;

  /// [S-531]
  ///
  /// In en, this message translates to:
  /// **'What happens when you delete your account'**
  String get deleteWhatTitle;

  /// [S-531]
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get deleteWhatToday;

  /// [S-531]
  ///
  /// In en, this message translates to:
  /// **'Your account is deactivated and you\'re signed out. Your crews no longer see you.'**
  String get deleteWhatTodayBody;

  /// [S-531]
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String deleteWhatWindow(String date);

  /// [S-531]
  ///
  /// In en, this message translates to:
  /// **'Sign in to restore everything.'**
  String get deleteWhatWindowBody;

  /// [S-531]
  ///
  /// In en, this message translates to:
  /// **'On {date}'**
  String deleteWhatPurge(String date);

  /// [S-531]
  ///
  /// In en, this message translates to:
  /// **'Your data is permanently deleted. Your rows in past challenges become anonymous.'**
  String get deleteWhatPurgeBody;

  /// [S-531]
  ///
  /// In en, this message translates to:
  /// **'Apple Health and Health Connect data stays on your phone. Remove our access there too.'**
  String get deleteWhatHealthNote;

  /// [S-531]
  ///
  /// In en, this message translates to:
  /// **'Download my data first'**
  String get deleteWhatExportFirst;

  /// [S-533]
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get deleteReauthTitle;

  /// [S-533]
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue.'**
  String get deleteReauthBody;

  /// [S-534]
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteConfirmTitle;

  /// [S-534]
  ///
  /// In en, this message translates to:
  /// **'You can restore it until {date}. After that, everything is deleted.'**
  String deleteConfirmBody(String date);

  /// [S-534]
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteConfirmAction;

  /// [S-536] No 'sad to see you go'
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted on {date}. Sign in before then to restore it.'**
  String deleteDone(String date);

  /// [S-536]
  ///
  /// In en, this message translates to:
  /// **'You\'re signed out'**
  String get signedOutTitle;

  /// [S-901]
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side'**
  String get errorTitle;

  /// [S-901]
  ///
  /// In en, this message translates to:
  /// **'Your data is safe. Try again in a moment.'**
  String get errorBody;

  /// [S-901]
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get errorGetHelp;

  /// [S-901]
  ///
  /// In en, this message translates to:
  /// **'Error code: {code}'**
  String errorCode(String code);

  /// [S-902]
  ///
  /// In en, this message translates to:
  /// **'Update needed'**
  String get updateRequiredTitle;

  /// [S-902]
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Update to keep going.'**
  String get updateRequiredBody;

  /// [S-902]
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateRequiredAction;

  /// [S-903]
  ///
  /// In en, this message translates to:
  /// **'Not available in your region yet'**
  String get regionUnavailableTitle;

  /// [S-903]
  ///
  /// In en, this message translates to:
  /// **'We\'re working on it. Nothing you entered has been saved.'**
  String get regionUnavailableBody;

  /// [S-330] When connected; replaces Engineering's healthReadNow
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get sourceSyncNow;

  /// [Arena] Phase 3 Arena placeholder; no timing promise
  ///
  /// In en, this message translates to:
  /// **'Challenges are coming'**
  String get arenaComingTitle;

  /// [Arena] DD-036
  ///
  /// In en, this message translates to:
  /// **'Crews and challenges arrive in a later update. The activity you log now already builds your par.'**
  String get arenaComingBody;

  /// [S-010] Region list must match counsel/E per D-025
  ///
  /// In en, this message translates to:
  /// **'Türkiye'**
  String get regionTurkey;

  /// [S-010]
  ///
  /// In en, this message translates to:
  /// **'Europe'**
  String get regionEurope;

  /// [S-010]
  ///
  /// In en, this message translates to:
  /// **'The Americas'**
  String get regionAmericas;

  /// [S-010]
  ///
  /// In en, this message translates to:
  /// **'Arab countries'**
  String get regionArab;

  /// [S-500] Activity only (D-040)
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get profileStatsXp;

  /// [S-100] v1.1 redesign. 05:00–11:59 local
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// [S-100] v1.1 redesign. 12:00–17:59 local
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoon(String name);

  /// [S-100] v1.1 redesign. 18:00–04:59 local
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEvening(String name);

  /// [S-100] D-062: personal Home par (steps_par_week). Never call it 'challenge par'
  ///
  /// In en, this message translates to:
  /// **'Your personal weekly par'**
  String get homeHeroTitle;

  /// [S-100] v1.1 redesign. Values pre-formatted with unit
  ///
  /// In en, this message translates to:
  /// **'{done} of {par}'**
  String homeHeroProgress(String done, String par);

  /// [S-100] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Last day of the week} =1{1 day left} other{{count} days left}}'**
  String homeHeroDaysLeft(int count);

  /// [S-100] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached your par this week.'**
  String get homeHeroOnPar;

  /// [S-100] v1.1 redesign. No amber line in this state
  ///
  /// In en, this message translates to:
  /// **'Your par is on its way'**
  String get homeHeroCalibratingTitle;

  /// [S-100] count = par_days_left (calendar days of history, CD-043). Worded as calendar time, so it stays true if syncing pauses
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{As your steps sync, your par will be set in about 1 day.} other{As your steps sync, your par will be set in about {count} days.}}'**
  String homeHeroCalibratingBody(int count);

  /// [S-100] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No active days yet} =1{1 active day} other{{count} active days}}'**
  String weekActiveDays(int count);

  /// [S-100] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Steps today'**
  String get todaySteps;

  /// [S-100] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Active minutes'**
  String get todayActiveMinutes;

  /// [S-100] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get todayWorkouts;

  /// [S-100] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get homeSectionMonth;

  /// [S-100] v1.1 redesign. Activity only (D-040)
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String xpThisMonth(int xp);

  /// [S-100] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active day} other{{count} active days}}'**
  String activeDaysThisMonth(int count);

  /// [S-300] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get chartThisWeek;

  /// [S-300] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chartToday;

  /// [S-300] v1.1 redesign. Past zero day; no judgement
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get chartRest;

  /// [S-300] v1.1 redesign. Amber par line (has par)
  ///
  /// In en, this message translates to:
  /// **'Par/day {value}'**
  String chartParPerDay(String value);

  /// [S-300] v1.1 redesign. Grey dashed line (no par yet); never amber
  ///
  /// In en, this message translates to:
  /// **'4-week avg {value}'**
  String chartAvgPerDay(String value);

  /// [S-400] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get mealEmpty;

  /// [S-500] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String profileMemberSince(String date);

  /// [S-500] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// [S-500] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Badges you earn will show up here.'**
  String get badgesEmpty;

  /// [S-500] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get badgesSeeAll;

  /// [S-500] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Account & privacy'**
  String get settingsSectionAccount;

  /// [S-500] v1.1 redesign.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsSectionHelp;

  /// [S-100] D-062. Info sheet from the hero's info icon
  ///
  /// In en, this message translates to:
  /// **'Based on your recent weeks and updated daily. Your longer history keeps one quiet month from lowering it too much. When you join a challenge, it sets its own par for that challenge, so the two can differ.'**
  String get homeHeroInfo;

  /// [S-100] D-062: use when the API returns steps_par_week = null without a days-needed count
  ///
  /// In en, this message translates to:
  /// **'Keep your steps syncing and we\'ll set it.'**
  String get homeHeroCalibratingBodyGeneric;

  /// [S-340] D-062. Replaces myParsNextUpdate for the personal par; myParsNextUpdate stays for challenge pars (Phase 4)
  ///
  /// In en, this message translates to:
  /// **'Your personal par updates daily from your recent weeks.'**
  String get myParsUpdatesDaily;

  /// [S-400] Consent-off gate (P0-3). Neutral action, no volt
  ///
  /// In en, this message translates to:
  /// **'Turn on food logging'**
  String get fuelConsentTitle;

  /// [S-400] Must not contradict the approved privacy text; counsel to confirm
  ///
  /// In en, this message translates to:
  /// **'Fuel needs your permission to store what you log. It stays private to you, and you can turn it off anytime in Settings.'**
  String get fuelConsentBody;

  /// [S-400] Opens a sheet with the approved purpose text and the SENSITIVE_DATA_PROCESSING toggle
  ///
  /// In en, this message translates to:
  /// **'Review and turn on'**
  String get fuelConsentAction;

  /// [S-001] Semantics label for the Welcome par illustration (R3-1). TR follows DD-036
  ///
  /// In en, this message translates to:
  /// **'Par bar example: 70% of your par'**
  String get welcomeParIllustration;

  /// [S-100] Hero body when steps_par_week is null AND no step source is connected (replaces the calibrating body)
  ///
  /// In en, this message translates to:
  /// **'Connect Apple Health or log activity, and we\'ll set your par.'**
  String get homeHeroNotConnectedBody;

  /// [units] Imperial distance (S-015). Added by Engineering, Brand-approved
  ///
  /// In en, this message translates to:
  /// **'{value} mi'**
  String unitMi(String value);

  /// Added by Engineering for the Phase 3 slice — pending Brand copy review (not in docs/design ARB).
  ///
  /// In en, this message translates to:
  /// **'[Approved legal text pending]'**
  String get legalTextPending;

  /// Added by Engineering for the Phase 3 slice — pending Brand copy review (not in docs/design ARB).
  ///
  /// In en, this message translates to:
  /// **'Continue with DEV sign-in (local build only)'**
  String get devSignIn;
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
      <String>['ar', 'en', 'tr'].contains(locale.languageCode);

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
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
