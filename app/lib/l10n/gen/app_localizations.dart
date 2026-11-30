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

  /// [S-014] Purpose HEALTH_STEPS; counsel to confirm; D-071: only the platform name is parametrised, flag for counsel
  ///
  /// In en, this message translates to:
  /// **'Steps from {platform}'**
  String consentPurposeHealthSteps(String platform);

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
  /// **'Log an activity or connect {platform}.'**
  String homeEmptyBody(String platform);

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

  /// [units] US English: 'cal' (food-label convention). TR stays 'kcal'. en_GB later may use 'kcal'.
  ///
  /// In en, this message translates to:
  /// **'{value} cal'**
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

  /// [S-400] Never 'progress' Day-neutral (2026-11-28): the LvDayTotal kicker (BUGÜN/DÜN/date) already names the day.
  ///
  /// In en, this message translates to:
  /// **'Split by grams'**
  String get fuelSplitNote;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Nothing logged today'**
  String get fuelEmptyTitle;

  /// [S-400]
  ///
  /// In en, this message translates to:
  /// **'Add what you eat when it suits you. No targets, no judgment.'**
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
  /// **'Favorites'**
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
  /// **'Energy (cal)'**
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
  /// **'We\'ll prepare a file (JSON) with your account, activity, recorded routes (GPX), food logs, challenges, crews and settings.'**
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
  /// **'{platform} data stays on your phone. Remove our access there too.'**
  String deleteWhatHealthNote(String platform);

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

  /// [onboarding] S-010 region option (D-079, governance B-2). Code US; imperial is preselected at S-015. App-side key pending Brand's design ARB.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get regionUnitedStates;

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
  /// **'Connect {platform} or log activity, and we\'ll set your par.'**
  String homeHeroNotConnectedBody(String platform);

  /// [units] Imperial distance (S-015). Added by Engineering, Brand-approved
  ///
  /// In en, this message translates to:
  /// **'{value} mi'**
  String unitMi(String value);

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get arenaTabChallenges;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Crews'**
  String get arenaTabCrews;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get arenaInvitations;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get arenaActive;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get arenaUpcoming;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get arenaFinished;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get arenaSeeAll;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String arenaStartsOn(String date);

  /// [S-200] Phase 4. R-JOIN-3
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get arenaSetupNeeded;

  /// [S-200] Phase 4. Your rank of rankable participants
  ///
  /// In en, this message translates to:
  /// **'{rank}/{total}'**
  String arenaRank(int rank, int total);

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Start with a crew'**
  String get arenaEmptyNoCrewTitle;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Challenges happen inside crews. Create one or join with a code from a friend.'**
  String get arenaEmptyNoCrewBody;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'No challenges yet'**
  String get arenaEmptyTitle;

  /// [S-200] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Set one up for your crew. Everyone aims for their own par.'**
  String get arenaEmptyBody;

  /// [S-200] Phase 4. R-CRE-4
  ///
  /// In en, this message translates to:
  /// **'You can be in 3 challenges at a time.'**
  String get arenaLimitUser;

  /// [S-200] Phase 4. R-CRE-4
  ///
  /// In en, this message translates to:
  /// **'This crew already has 3 challenges running or scheduled.'**
  String get arenaLimitCrew;

  /// [S-230] Phase 4. MODE_NAMING descriptor
  ///
  /// In en, this message translates to:
  /// **'Everyone aims for 100 % of their own par.'**
  String get modeParDesc;

  /// [S-230] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Hit your own number of active days each week.'**
  String get modeConsistencyDesc;

  /// [S-230] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'One shared goal. Everyone pledges the same.'**
  String get modeCrewGoalDesc;

  /// [S-230] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get modeHowItWorks;

  /// [S-230] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'New challenge'**
  String get createChallenge;

  /// [S-230] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'What kind of challenge?'**
  String get createModeTitle;

  /// [S-230] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Up to 10 people. You can be in 3 challenges at a time.'**
  String get createLimitsNote;

  /// [S-231] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Which crew?'**
  String get createCrewTitle;

  /// [S-231] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'What counts'**
  String get createTemplate;

  /// [S-231] Phase 4. pgr.move_your_way
  ///
  /// In en, this message translates to:
  /// **'Move your way'**
  String get tplMoveYourWay;

  /// [S-231] Phase 4. pgr.minutes_only
  ///
  /// In en, this message translates to:
  /// **'Active minutes only'**
  String get tplMinutesOnly;

  /// [S-231] Phase 4. crew/cons active days
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get tplActiveDays;

  /// [S-231] Phase 4. crew.minutes_together
  ///
  /// In en, this message translates to:
  /// **'Minutes together'**
  String get tplMinutesTogether;

  /// [S-231] Phase 4. Crew Goal pledge
  ///
  /// In en, this message translates to:
  /// **'Each person, per week'**
  String get createPledge;

  /// [S-231] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active day} other{{count} active days}}'**
  String createPledgeDays(int count);

  /// [S-231] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get createName;

  /// [S-231] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'3–40 characters. Your crew sees it.'**
  String get createNameHelp;

  /// [S-231] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Use 3–40 characters, without links.'**
  String get createNameError;

  /// [S-231] Phase 4. Moderation reject; neutral
  ///
  /// In en, this message translates to:
  /// **'Please choose a different name.'**
  String get createNameModeration;

  /// [S-232] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'When?'**
  String get createScheduleTitle;

  /// [S-232] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get createDuration;

  /// [S-232] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} days}}'**
  String createDays(int count);

  /// [S-232] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get createStart;

  /// [S-232] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Earliest tomorrow, at most 30 days ahead.'**
  String get createStartHelp;

  /// [S-232] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Allow late joining'**
  String get createLateJoin;

  /// [S-232] Phase 4. R-LATE-1 cutoff
  ///
  /// In en, this message translates to:
  /// **'People can join until the end of day {day}.'**
  String createLateJoinHelp(int day);

  /// [S-234] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Check and publish'**
  String get createReviewTitle;

  /// [S-234] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Everyone in the crew gets an invitation.'**
  String get createInviteNote;

  /// [S-234] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Publish challenge'**
  String get createPublish;

  /// [S-234] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Challenge published. Your crew has been invited.'**
  String get createPublished;

  /// [S-234] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Go to challenge'**
  String get createGoToChallenge;

  /// [S-230] Phase 4. R-MIN-7; never mention age
  ///
  /// In en, this message translates to:
  /// **'You can\'t create a challenge in this crew.'**
  String get createBlockedMinor;

  /// [S-210] Phase 4. R-LATE-2
  ///
  /// In en, this message translates to:
  /// **'You\'re joining late: counting starts tomorrow.'**
  String get joinLateBanner;

  /// [S-240] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Your time zone'**
  String get joinTzTitle;

  /// [S-240] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'It stays fixed for this challenge.'**
  String get joinTzHelp;

  /// [S-241] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'What will you count?'**
  String get joinUnitTitle;

  /// [S-241] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Pick what fits how you move. Your par is set in this unit.'**
  String get joinUnitHelp;

  /// [S-242] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Your par'**
  String get joinParTitle;

  /// [S-242] Phase 4. value pre-formatted with unit
  ///
  /// In en, this message translates to:
  /// **'{value} a week'**
  String joinParValue(String value);

  /// [S-242] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'It locks when the challenge starts for you.'**
  String get joinParLocked;

  /// [S-242] Phase 4. No reason asked
  ///
  /// In en, this message translates to:
  /// **'I\'m coming back after a break'**
  String get joinComeback;

  /// [S-242] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Your par then uses only your most recent weeks.'**
  String get joinComebackHelp;

  /// [S-242] Phase 4. Once per 90 days
  ///
  /// In en, this message translates to:
  /// **'Available again from {date}.'**
  String joinComebackUsed(String date);

  /// [S-242] Phase 4. No history yet
  ///
  /// In en, this message translates to:
  /// **'Pick a starter par'**
  String get joinStarterTitle;

  /// [S-242] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get joinStarterLight;

  /// [S-242] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get joinStarterMedium;

  /// [S-242] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get joinStarterStrong;

  /// [S-242] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'We set this from your recent weeks. Rest is part of the plan.'**
  String get joinDaysParHelp;

  /// [S-243] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Active days per week'**
  String get joinPlanTitle;

  /// [S-243] Phase 4. Must not suggest gaming the cap
  ///
  /// In en, this message translates to:
  /// **'Pick what fits your normal week.'**
  String get joinPlanHelp;

  /// [S-245] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'What your crew sees'**
  String get joinSharingTitle;

  /// [S-245] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Your crew sees'**
  String get joinCrewSees;

  /// [S-245] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Progress %, rank, par and unit, number of pause days, markers'**
  String get joinCrewSeesList;

  /// [S-245] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Only you see'**
  String get joinOnlyYou;

  /// [S-245] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'What counted each day, pause reasons'**
  String get joinOnlyYouList;

  /// [S-245] Phase 4. Default off; locked for minors
  ///
  /// In en, this message translates to:
  /// **'Show my activity list'**
  String get joinShareActivities;

  /// [S-245] Phase 4. Crew Goal; default off; locked for minors
  ///
  /// In en, this message translates to:
  /// **'Show my contribution'**
  String get joinShareContribution;

  /// [S-245] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Accept rules and join'**
  String get joinConfirm;

  /// [S-245] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Rules {version}'**
  String rulesVersion(String version);

  /// [S-220] Phase 4. value pre-formatted with unit
  ///
  /// In en, this message translates to:
  /// **'Today counts up to {value}'**
  String challengeTodayCap(String value);

  /// [S-220] Phase 4. R-VER-4
  ///
  /// In en, this message translates to:
  /// **'How is this scored?'**
  String get boardHowScored;

  /// [S-221] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get boardTitle;

  /// [S-221] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get boardYou;

  /// [S-221] Phase 4. Tie chip (R-PGR-5)
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get boardShared;

  /// [S-221] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'On par'**
  String get boardOnPar;

  /// [S-221] Phase 4. R-PGR-7
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get boardNotRanked;

  /// [S-221] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Starter par'**
  String get markerStarter;

  /// [S-221] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Comeback par'**
  String get markerComeback;

  /// [S-221] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Joined day {day}'**
  String markerLateJoin(int day);

  /// [S-221] Phase 4. Count only, never reason
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pause day} other{{count} pause days}}'**
  String markerPaused(int count);

  /// [S-221] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get markerDisputed;

  /// [S-221] Phase 4. Neutral (R-HW-2)
  ///
  /// In en, this message translates to:
  /// **'Stepped back'**
  String get markerSteppedBack;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Started with a starter par because there wasn\'t enough history yet.'**
  String get markerStarterHelp;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Chose a comeback par after a break.'**
  String get markerComebackHelp;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Joined later, so their goal fits a shorter window.'**
  String get markerLateJoinHelp;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Paused some days. Their goal shrank to match.'**
  String get markerPausedHelp;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'An activity is being checked.'**
  String get markerDisputedHelp;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'How this is calculated'**
  String get breakdownTitle;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Par per week'**
  String get breakdownPar;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Goal for this challenge'**
  String get breakdownTarget;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Counted so far'**
  String get breakdownCounted;

  /// [S-222] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Counts up to per day'**
  String get breakdownDailyCap;

  /// [S-220] Phase 4. values pre-formatted with unit
  ///
  /// In en, this message translates to:
  /// **'{done} of {goal}'**
  String crewGoalProgress(String done, String goal);

  /// [S-220] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Each person {value} a week'**
  String crewGoalPledge(String value);

  /// [S-220] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Goal reached on day {day}'**
  String crewGoalReached(int day);

  /// [S-220] Phase 4. No blame (E-CREW-4)
  ///
  /// In en, this message translates to:
  /// **'A new member joined, so the goal grew a little.'**
  String get crewGoalReopened;

  /// [S-220] Phase 4. Visible to you only
  ///
  /// In en, this message translates to:
  /// **'Your contribution: {mine} · your share {share}'**
  String crewGoalYours(String mine, String share);

  /// [S-220] Phase 4. Shown to you only when capped
  ///
  /// In en, this message translates to:
  /// **'Each person counts up to 1.5× their share.'**
  String get crewGoalCapNote;

  /// [S-220] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Taking part'**
  String get memberParticipating;

  /// [S-220] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pause day} other{{count} pause days}}'**
  String memberPaused(int count);

  /// [S-220] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Stepped back'**
  String get memberSteppedBack;

  /// [S-220] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get memberLeft;

  /// [S-225] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Crew goal reached'**
  String get crewGoalReachedShort;

  /// [S-225] Phase 4. Neutral
  ///
  /// In en, this message translates to:
  /// **'Not reached · {percent} of the goal'**
  String crewGoalNotReached(String percent);

  /// [S-224] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Pause days'**
  String get pauseTitle;

  /// [S-224] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pause days left} =1{1 pause day left} other{{count} pause days left}}'**
  String pauseLeft(int count);

  /// [S-224] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Your goal shrinks to match. We don\'t ask why.'**
  String get pauseHelp;

  /// [S-224] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Pause these days'**
  String get pauseConfirm;

  /// [S-226] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Leave this challenge?'**
  String get leaveTitle;

  /// [S-226] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'You can\'t rejoin this one. Anything you added to a crew goal stays.'**
  String get leaveBody;

  /// [S-226] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveConfirm;

  /// [S-226] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Step back for health reasons'**
  String get stepBackOption;

  /// [S-226] Phase 4. R-HW-3; no medical claims
  ///
  /// In en, this message translates to:
  /// **'You\'ll be shown as \"stepped back\". If something feels wrong, it\'s worth talking to a professional.'**
  String get stepBackBody;

  /// [S-225] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'You reached your par'**
  String get resultOnPar;

  /// [S-225] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'You reached {percent} of your par'**
  String resultPercent(String percent);

  /// [S-225] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person reached their par and takes the top spot.} other{{count} people reached their par and share the top spot.}}'**
  String resultCoWinners(int count);

  /// [S-225] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'No ranking this time.'**
  String get resultNoResult;

  /// [S-252] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Create a crew'**
  String get crewCreate;

  /// [S-254] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get crewJoinWithCode;

  /// [S-250] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'{count}/10 members'**
  String crewMembers(int count);

  /// [S-251] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Founder'**
  String get crewFounder;

  /// [S-253] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get crewInvite;

  /// [S-253] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Invite to {crew}'**
  String crewInviteTitle(String crew);

  /// [S-253] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String crewInviteExpires(String date);

  /// [S-253] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Share invite link'**
  String get crewShareLink;

  /// [S-253] Phase 4. System share text
  ///
  /// In en, this message translates to:
  /// **'Join my crew {crew}: {link}'**
  String crewShareMessage(String crew, String link);

  /// [S-253] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get crewCopyCode;

  /// [S-253] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get crewCodeCopied;

  /// [S-253] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Only people you invite can join.'**
  String get crewInviteNote;

  /// [S-253] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'This crew is full (10 members).'**
  String get crewFull;

  /// [S-254] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Enter invite code'**
  String get crewJoinTitle;

  /// [S-254] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Join crew'**
  String get crewJoinConfirm;

  /// [S-254] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t work. Check it and try again.'**
  String get crewCodeInvalid;

  /// [S-254] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'This invite has expired. Ask for a new one.'**
  String get crewCodeExpired;

  /// [S-252] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Crew name'**
  String get crewNameLabel;

  /// [S-252] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Crest color'**
  String get crewColorLabel;

  /// [S-251] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Crew activity'**
  String get crewFeed;

  /// [S-251] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'{name} joined the crew'**
  String feedJoined(String name);

  /// [S-251] Phase 4. Challenge name
  ///
  /// In en, this message translates to:
  /// **'{name} started'**
  String feedChallengeStarted(String name);

  /// [S-251] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'{name} ended'**
  String feedChallengeEnded(String name);

  /// [S-251] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'{name} reached their par'**
  String feedReachedPar(String name);

  /// [S-251] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'The crew reached its goal'**
  String get feedCrewGoalReached;

  /// [S-251] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Leave crew'**
  String get crewLeave;

  /// [S-251] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'You\'ll also leave this crew\'s ongoing challenges.'**
  String get crewLeaveBody;

  /// [S-251] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'It\'s just you so far'**
  String get crewEmptyTitle;

  /// [S-221] Phase 4. Fixed set CHEER/FIRE/CLAP/STRONG; no free text
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get reactionsLabel;

  /// [S-260] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportAction;

  /// [S-260] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockAction;

  /// [S-260] Phase 4. Admin only
  ///
  /// In en, this message translates to:
  /// **'Remove from crew'**
  String get removeAction;

  /// [S-260] Phase 4. R-REM-2
  ///
  /// In en, this message translates to:
  /// **'You can\'t remove someone while a challenge is running.'**
  String get removeNotDuringChallenge;

  /// [S-261] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get reportTitle;

  /// [S-261] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Harassment or bullying'**
  String get reportReasonHarassment;

  /// [S-261] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportReasonSpam;

  /// [S-261] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate name or image'**
  String get reportReasonInappropriate;

  /// [S-261] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Suspected cheating'**
  String get reportReasonCheating;

  /// [S-261] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportReasonOther;

  /// [S-261] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Optional. Only our review team sees this.'**
  String get reportNoteHelp;

  /// [S-261] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'They won\'t see who reported them.'**
  String get reportAnonymous;

  /// [S-261] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSend;

  /// [S-263] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Thanks for letting us know'**
  String get reportSentTitle;

  /// [S-263] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'We\'ll review it. You can see your reports in Settings → Safety.'**
  String get reportSentBody;

  /// [S-262] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockTitle(String name);

  /// [S-262] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see each other\'s activity or board rows. They won\'t be told.'**
  String get blockBody;

  /// [S-262] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockConfirm;

  /// [S-262] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Also leave this crew'**
  String get blockAlsoLeave;

  /// [S-221] Phase 4. ANTI_CHEAT
  ///
  /// In en, this message translates to:
  /// **'Question this activity'**
  String get disputeFlag;

  /// [S-223] Phase 4. mode = localized mode name
  ///
  /// In en, this message translates to:
  /// **'How {mode} works'**
  String rulesTitle(String mode);

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'These rules are fixed for this challenge.'**
  String get rulesPinned;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Pick what you\'ll count. Your par for this challenge comes from your own recent activity.'**
  String get rulesPar1;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Your goal locks when the challenge starts for you.'**
  String get rulesPar2;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Everyone is ranked by how much of their own goal they\'ve completed. 100 % is the top; going over doesn\'t move you up.'**
  String get rulesPar3;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Each day counts only up to a limit, so spreading activity out works better than one huge day.'**
  String get rulesPar4;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Feeling unwell or injured? Pause days. Your goal shrinks to match.'**
  String get rulesPar5;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Everyone who reaches 100 % shares first place.'**
  String get rulesPar6;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Pick what you\'ll count. We set what an active day means for you, and how many you aim for each week, from your recent weeks.'**
  String get rulesCons1;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Your weekly number is never more than 6. Rest is part of the plan.'**
  String get rulesCons2;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Each week you hit your number, you\'re on target. Extra days are good for you but don\'t add points.'**
  String get rulesCons3;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Pausing removes days from your week, and your weekly number shrinks to match.'**
  String get rulesCons4;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Your score is the share of your required active days that you hit.'**
  String get rulesCons5;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'The crew shares one goal. Everyone pledges the same number of active days or minutes per week.'**
  String get rulesCrew1;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Each person counts up to 1.5× their share, so reaching the goal takes the whole crew and nobody has to overdo it.'**
  String get rulesCrew2;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'If someone pauses or leaves, the goal shrinks to match. Nobody is penalised for taking care of themselves.'**
  String get rulesCrew3;

  /// [S-223] Phase 4.
  ///
  /// In en, this message translates to:
  /// **'Your individual contribution is private unless you choose to share it.'**
  String get rulesCrew4;

  /// [S-253] Phase 4. Snackbar when share falls back to clipboard
  ///
  /// In en, this message translates to:
  /// **'Invite link copied'**
  String get crewLinkCopied;

  /// [S-210] Phase 4. Fallback when the creator's name is unavailable
  ///
  /// In en, this message translates to:
  /// **'Invite from {crew}'**
  String inviteFromCrew(String crew);

  /// [S-245] Phase 4. 16–17 variant per R-MIN-2 / D-069: others see only progress %, rank, outcome, markers. Never mention age
  ///
  /// In en, this message translates to:
  /// **'Progress %, rank, outcome, markers'**
  String get joinCrewSeesListMinor;

  /// [S-221] Phase 4. LATE_JOIN marker without a day number (minor's row seen by others, D-069). Help text: markerLateJoinHelp
  ///
  /// In en, this message translates to:
  /// **'Joined later'**
  String get markerLateJoinNoDay;

  /// [S-245 error challenge_full] Phase 5
  ///
  /// In en, this message translates to:
  /// **'This challenge is full ({max} people).'**
  String joinErrorFull(int max);

  /// [S-245 error consent_required] Phase 5
  ///
  /// In en, this message translates to:
  /// **'To join, turn on the data permission this challenge needs.'**
  String get joinErrorConsentRequired;

  /// [Opens the consent sheet] Phase 5
  ///
  /// In en, this message translates to:
  /// **'Review permissions'**
  String get joinErrorConsentAction;

  /// [S-310 error rate_limited create] D-073/G-7: shown inline on save; keep the form input. No number, no reason.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s limit for logging activities. You can log more tomorrow.'**
  String get logLimitCreate;

  /// [S-310 error rate_limited edit] D-073/G-7: shown inline on save; keep the edited values. No number, no reason.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s limit for editing activities. You can edit again tomorrow.'**
  String get logLimitEdit;

  /// [S-300 row / S-310] D-073: offline manual entry rejected by the daily limit at sync. Neutral text, no warning colour.
  ///
  /// In en, this message translates to:
  /// **'Not synced'**
  String get logNotSyncedBadge;

  /// [S-310 detail] D-073: shown when opening a not-synced entry. Auto-retry after local midnight.
  ///
  /// In en, this message translates to:
  /// **'This activity is saved on your phone, but it went over today\'s logging limit. We\'ll try again tomorrow. Until then it doesn\'t count toward your par.'**
  String get logNotSyncedLimitBody;

  /// [S-310 detail] D-073: secondary action. Deletes don't count toward the limit.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry'**
  String get logNotSyncedDelete;

  /// [S-300 row / S-310] D-073 follow-up: unsynced manual entry past the backdate limit; never retried. text.secondary, no red/amber.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add'**
  String get logTooOldBadge;

  /// [S-310 detail] D-059 backdate: unsynced entry can no longer be added; no retry, never auto-deleted. Pair with logNotSyncedDelete. No number.
  ///
  /// In en, this message translates to:
  /// **'This activity is too old to be added now. You can delete it.'**
  String get logTooOldBody;

  /// [S-400] Empty state when the selected day is not today (fuelEmptyTitle says 'today'). No judgement.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged on this day'**
  String get fuelEmptyTitleOtherDay;

  /// [GPS] D-076. [Track + sheet] D-076
  ///
  /// In en, this message translates to:
  /// **'Record live (GPS)'**
  String get recEntryLive;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Time, distance and route as you move'**
  String get recEntryLiveSub;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get recEntryManual;

  /// [GPS] D-076. [S-320/321] pist.label; already uppercase (tr-safe)
  ///
  /// In en, this message translates to:
  /// **'LIVE RECORDING'**
  String get recKicker;

  /// [GPS] D-076. [S-320] volt pill 64
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get recStart;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Finding GPS…'**
  String get recGpsSearching;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'GPS ready'**
  String get recGpsReady;

  /// [GPS] D-076. neutral info strip
  ///
  /// In en, this message translates to:
  /// **'Weak GPS. Distance may come out short.'**
  String get recGpsWeak;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'GPS lost. Time keeps running, and distance picks up when the signal returns.'**
  String get recGpsLost;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Start without GPS (time only)'**
  String get recStartWithoutGps;

  /// [GPS] D-076. adults
  ///
  /// In en, this message translates to:
  /// **'Only you see your route.'**
  String get recPrivacyLine;

  /// [GPS] D-076. 16–17 (R-MIN)
  ///
  /// In en, this message translates to:
  /// **'Your route isn\'t saved. Only time and distance are kept.'**
  String get recPrivacyLineMinor;

  /// [GPS] D-076. pist.label
  ///
  /// In en, this message translates to:
  /// **'DISTANCE'**
  String get recLabelDistance;

  /// [GPS] D-076. pist.label
  ///
  /// In en, this message translates to:
  /// **'TIME'**
  String get recLabelTime;

  /// [GPS] D-076. pist.label
  ///
  /// In en, this message translates to:
  /// **'PACE'**
  String get recLabelPace;

  /// [GPS] D-076. pist.label, Bisiklet
  ///
  /// In en, this message translates to:
  /// **'SPEED'**
  String get recLabelSpeed;

  /// [GPS] D-076. [S-321] values pre-formatted with unit, isolated
  ///
  /// In en, this message translates to:
  /// **'Today\'s par share: {done} of {cap}'**
  String recParProgress(String done, String cap);

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Today\'s share is full. The rest stays in your log.'**
  String get recParCapped;

  /// [GPS] D-076. when unit cannot be shown live (GPS_RECORDING Q1)
  ///
  /// In en, this message translates to:
  /// **'Counts toward your par when you save.'**
  String get recParAfterSave;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recPause;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get recResume;

  /// [GPS] D-076. also Live Activity
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recPausedBanner;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get recFinish;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Hold to finish'**
  String get recFinishHold;

  /// [GPS] D-076. assistive-tech path instead of hold
  ///
  /// In en, this message translates to:
  /// **'Finish recording?'**
  String get recFinishConfirmTitle;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see a summary before anything is saved.'**
  String get recFinishConfirmBody;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get recCancel;

  /// [GPS] D-076. in-app touch lock
  ///
  /// In en, this message translates to:
  /// **'Lock screen'**
  String get recLock;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Hold to unlock'**
  String get recUnlockHold;

  /// [GPS] D-076. recording setting, default off
  ///
  /// In en, this message translates to:
  /// **'Keep screen on while recording'**
  String get recKeepAwake;

  /// [GPS] D-076. AX3+ collapsed route
  ///
  /// In en, this message translates to:
  /// **'Show route'**
  String get recShowRoute;

  /// [GPS] D-076. Live Activity. No suffix on {sport} (DD-036)
  ///
  /// In en, this message translates to:
  /// **'Recording: {sport}'**
  String recLiveActivityTitle(String sport);

  /// [GPS] D-076. [S-322] neutral, no praise
  ///
  /// In en, this message translates to:
  /// **'Recording finished'**
  String get recSummaryTitle;

  /// [GPS] D-076. pist.label
  ///
  /// In en, this message translates to:
  /// **'SPLITS'**
  String get recSplitsTitle;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Only you see this route. Crews and challenges only see the totals.'**
  String get recRoutePrivateNote;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Your route wasn\'t saved. Only time and distance are kept.'**
  String get recRouteMinorNote;

  /// [GPS] D-076. server-computed, unit included
  ///
  /// In en, this message translates to:
  /// **'Counts toward your par: {amount}'**
  String recCountedTowardPar(String amount);

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Up to {cap} counts today. The rest stays in your log.'**
  String recCountedCapped(String cap);

  /// [GPS] D-076. no suffix on variable
  ///
  /// In en, this message translates to:
  /// **'Counts for {challenge}'**
  String recCountsForChallenge(String challenge);

  /// [GPS] D-076. ANTI_CHEAT; neutral, no numbers
  ///
  /// In en, this message translates to:
  /// **'Some parts were unusually fast for this activity, so they weren\'t added to the distance.'**
  String get recSpeedFiltered;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get recSave;

  /// [GPS] D-076. destructive text
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recDiscard;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Discard this recording?'**
  String get recDiscardConfirmTitle;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Time, distance and route will be deleted. This can\'t be undone.'**
  String get recDiscardConfirmBody;

  /// [GPS] D-076. adults; keeps the activity
  ///
  /// In en, this message translates to:
  /// **'Delete route only'**
  String get recRouteDelete;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'This recording is too short to save.'**
  String get recTooShort;

  /// [GPS] D-076. [S-323] location primer, before the OS prompt
  ///
  /// In en, this message translates to:
  /// **'Record your route while you move'**
  String get recPrimerTitle;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'We use your location only while a recording is running, to measure distance and draw your route.'**
  String get recPrimerBody;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Only during a recording you start'**
  String get recPrimerPoint1;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Only you see your route'**
  String get recPrimerPoint2;

  /// [GPS] D-076. 16–17
  ///
  /// In en, this message translates to:
  /// **'Your route isn\'t saved'**
  String get recPrimerPoint2Minor;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Never used for ads, and you can turn it off in Settings'**
  String get recPrimerPoint3;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Location is off'**
  String get recPermDeniedTitle;

  /// [GPS] D-076. iOS label wording must match the system
  ///
  /// In en, this message translates to:
  /// **'To measure distance, allow location \"While Using the App\" in Settings. You can still record time without it.'**
  String get recPermDeniedBody;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get recPermOpenSettings;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Precise Location is off, so distance can be far off.'**
  String get recPreciseOffBody;

  /// [GPS] D-076. requests temporary full accuracy (PreciseRoute)
  ///
  /// In en, this message translates to:
  /// **'Use precise location for this recording'**
  String get recPreciseAllowOnce;

  /// [GPS] D-076. links to Onaylarım
  ///
  /// In en, this message translates to:
  /// **'Live recording is off in your consents.'**
  String get recConsentOff;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Battery is low. Recording continues, and GPS uses extra power.'**
  String get recLowBattery;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'The recording stopped unexpectedly. We kept everything up to the last location.'**
  String get recErrorInterrupted;

  /// [GPS] D-076.
  ///
  /// In en, this message translates to:
  /// **'Resume recording'**
  String get recResumeAfterCrash;

  /// [GPS] D-076. then Not-synced states (D-073)
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Your recording is kept on this phone and we\'ll try again.'**
  String get recErrorSaveFailed;

  /// [GPS] D-076. [S-014] PENDING COUNSEL (D-053/D-054). Default off.
  ///
  /// In en, this message translates to:
  /// **'Location during live recordings'**
  String get consentPurposeLocation;

  /// [GPS] D-076. PENDING COUNSEL
  ///
  /// In en, this message translates to:
  /// **'Used only while you record an activity, to measure distance and draw your route. Only you see your route. For under-18s, routes aren\'t stored.'**
  String get consentPurposeLocationBody;

  /// [GPS] D-076. Pre-formatted, isolated number Metric only; imperial uses the *Mi/*Mph key (units from S-015).
  ///
  /// In en, this message translates to:
  /// **'{km, plural, =1{1 kilometer} other{{km} kilometers}}. Pace {pace} per kilometer.'**
  String recSplitAnnounce(int km, String pace);

  /// [GPS] D-076. Pre-formatted, isolated number Metric only; imperial uses the *Mi/*Mph key (units from S-015).
  ///
  /// In en, this message translates to:
  /// **'{pace} /km'**
  String recPaceValue(String pace);

  /// [GPS] D-076. Pre-formatted, isolated number Metric only; imperial uses the *Mi/*Mph key (units from S-015).
  ///
  /// In en, this message translates to:
  /// **'{speed} km/h'**
  String recSpeedValue(String speed);

  /// [S-300 row meta] D-076. Source label for an in-app GPS recording; sits like 'Apple Health' / 'Added by you' before ' · date'. Matches the entry name recEntryLive.
  ///
  /// In en, this message translates to:
  /// **'Live recording'**
  String get sourceGpsRecording;

  /// [Settings → Your consents] T-6. Device preference, default OFF, not a consent purpose. PENDING COUNSEL. The claim 'account details are never included' requires on-device scrubbing before send.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get settingsCrashReports;

  /// [Settings → Your consents] T-6. Device preference, default OFF, not a consent purpose. PENDING COUNSEL. The claim 'account details are never included' requires on-device scrubbing before send.
  ///
  /// In en, this message translates to:
  /// **'Off unless you turn it on. When on, the app sends what went wrong and where in the app, so we can fix it. Your health data and account details are never included. Turning it off deletes the reports stored on this phone.'**
  String get settingsCrashReportsBody;

  /// [S-100] Two-line greeting kicker (pist.label, uppercased by the app, tr-aware). The name follows on its own line in pageTitle, as typed. Never joined with the name in one string.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorningLabel;

  /// [S-100] Two-line greeting kicker (pist.label, uppercased by the app, tr-aware). The name follows on its own line in pageTitle, as typed. Never joined with the name in one string.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoonLabel;

  /// [S-100] Two-line greeting kicker (pist.label, uppercased by the app, tr-aware). The name follows on its own line in pageTitle, as typed. Never joined with the name in one string.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEveningLabel;

  /// [GPS] D-076/D-079. Pace when units = imperial. Pre-formatted, isolated.
  ///
  /// In en, this message translates to:
  /// **'{pace} /mi'**
  String recPaceValueMi(String pace);

  /// [GPS] Speed (Ride) when imperial.
  ///
  /// In en, this message translates to:
  /// **'{speed} mph'**
  String recSpeedValueMph(String speed);

  /// [GPS] VoiceOver split announcement when imperial; splits are per mile.
  ///
  /// In en, this message translates to:
  /// **'{mi, plural, =1{1 mile} other{{mi} miles}}. Pace {pace} per mile.'**
  String recSplitAnnounceMi(int mi, String pace);

  /// [S-500] Pist §4.2 kicker over the current weekly step par (shown uppercase).
  ///
  /// In en, this message translates to:
  /// **'Your par'**
  String get profileYourPar;

  /// Added by Engineering for the Phase 3 slice — pending Brand copy review (not in docs/design ARB).
  ///
  /// In en, this message translates to:
  /// **'Continue with DEV sign-in (local build only)'**
  String get devSignIn;

  /// Added by Engineering for the Phase 3 slice — pending Brand copy review (not in docs/design ARB).
  ///
  /// In en, this message translates to:
  /// **'[Approved legal text pending]'**
  String get legalTextPending;

  /// [S-012] D-081 US refusal: a US account needs 18+ (other regions 16+). Shown when sign-up answers age_gate_failed_region. Nothing is stored. Copy pending Brand and counsel (US-1..US-7).
  ///
  /// In en, this message translates to:
  /// **'You must be 18 or older to use this app in the United States. Nothing you entered has been saved.'**
  String get under18UsBody;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). S-400 entry, shown only when the server has the feature on and the account is not a minor
  ///
  /// In en, this message translates to:
  /// **'Add from photo'**
  String get fuelAddFromPhoto;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). source sheet
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoSourceCamera;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). source sheet; PHPicker, no photo-library permission
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get photoSourceLibrary;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). MEAL_PHOTO_ANALYSIS consent sheet title
  ///
  /// In en, this message translates to:
  /// **'Estimate meals from a photo'**
  String get photoConsentTitle;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). consent sheet summary; the provider is named once the Founder chooses it (D-084 rule 3)
  ///
  /// In en, this message translates to:
  /// **'Your photo is sent to our analysis provider to suggest items, then discarded. It is never stored. Nothing is logged until you confirm.'**
  String get photoConsentBody;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). while the photo is analysed
  ///
  /// In en, this message translates to:
  /// **'Estimating…'**
  String get photoAnalyzing;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). review screen title
  ///
  /// In en, this message translates to:
  /// **'Check the estimate'**
  String get photoReviewTitle;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). review screen intro; no health or weight-loss claims (D-084 rule 6)
  ///
  /// In en, this message translates to:
  /// **'These are estimates from your photo, not measurements. Edit or remove items, then confirm.'**
  String get photoReviewBody;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). per item; percent is a formatted percentage
  ///
  /// In en, this message translates to:
  /// **'Estimate · confidence {percent}'**
  String photoEstimateConfidence(String percent);

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). item name field
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get photoItemName;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). item grams field
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get photoItemGrams;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). remove button tooltip
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String photoRemoveItem(String name);

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). the one confirm button
  ///
  /// In en, this message translates to:
  /// **'Add to {meal}'**
  String photoConfirm(String meal);

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). all items removed
  ///
  /// In en, this message translates to:
  /// **'No items left. Cancel, or try another photo.'**
  String get photoNoItems;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). empty result
  ///
  /// In en, this message translates to:
  /// **'No food found in this photo. Try another photo, or search instead.'**
  String get photoNothingFound;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). 429 daily cap
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s photo limit. Try again tomorrow, or search instead.'**
  String get photoLimitReached;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). no camera (simulator)
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t available. Choose a photo instead.'**
  String get photoCameraUnavailable;

  /// [S-41x] D-084 photo meal analysis (T-14). Copy pending Brand; legal body pending counsel (F-3). S-400 row tag for a PHOTO_ESTIMATE log
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get fuelEstimateTag;

  /// [S-520] D-084 MEAL_PHOTO_ANALYSIS in privacy choices; listed once the user has answered the photo consent.
  ///
  /// In en, this message translates to:
  /// **'Meal estimates from photos'**
  String get consentPurposeMealPhoto;

  /// [S-41x] D-084 review: why Confirm is disabled when an item has no name or grams.
  ///
  /// In en, this message translates to:
  /// **'Each item needs a name and its grams (up to 3,000 g).'**
  String get photoItemInvalid;

  /// [global] T-15: calm banner while a request waits on a server that is waking up (not an error; screens keep their retry).
  ///
  /// In en, this message translates to:
  /// **'Connecting to the server…'**
  String get connectingServer;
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
