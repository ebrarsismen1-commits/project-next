// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionBack => 'Back';

  @override
  String get actionNotNow => 'Not now';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDone => 'Done';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionClose => 'Close';

  @override
  String get actionLearnMore => 'Learn more';

  @override
  String get actionQuickLog => 'Log';

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get lockedNotAvailable => 'Not available on your account';

  @override
  String get loading => 'Loading';

  @override
  String get syncWaiting => 'Waiting to sync';

  @override
  String get offlineBanner => 'You\'re offline. Changes will sync later.';

  @override
  String lastUpdated(String time) {
    return 'Last updated $time';
  }

  @override
  String get tabHome => 'Home';

  @override
  String get tabArena => 'Arena';

  @override
  String get tabTrack => 'Track';

  @override
  String get tabFuel => 'Fuel';

  @override
  String get tabProfile => 'Profile';

  @override
  String percentOfPar(String percent) {
    return '$percent of your par';
  }

  @override
  String get parLabel => 'Par';

  @override
  String get welcomeTitle => 'Everyone aims for their own par.';

  @override
  String get welcomeCard1Title => 'Any sport counts';

  @override
  String get welcomeCard1Body =>
      'Walk, run, lift or swim. Your par comes from your own recent activity.';

  @override
  String get welcomeCard2Title => 'Fair with friends';

  @override
  String get welcomeCard2Body =>
      'Reach 100 % of your own par and you share the top spot.';

  @override
  String get welcomeCard3Title => 'Food stays private';

  @override
  String get welcomeCard3Body =>
      'Only you can see what you eat. It\'s never part of a challenge.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get welcomeSignIn => 'I already have an account';

  @override
  String get signInTitle => 'Sign in to continue';

  @override
  String get signInApple => 'Continue with Apple';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get signInLegal =>
      'By continuing you agree to the Terms. Read how we use your data in the Privacy Notice.';

  @override
  String get signInFailed => 'Sign-in didn\'t work. Please try again.';

  @override
  String get signInLinkRequired =>
      'This email already has an account. Sign in the way you did before, then link this method in Settings.';

  @override
  String get restoreTitle => 'Restore your account?';

  @override
  String restoreBody(String date) {
    return 'Your account is scheduled for deletion on $date. Restore it to keep everything.';
  }

  @override
  String get restoreConfirm => 'Restore account';

  @override
  String get restoreContinueDeletion => 'Continue with deletion';

  @override
  String get regionTitle => 'Where do you live?';

  @override
  String get regionBody =>
      'This decides which privacy rules apply to your data.';

  @override
  String get ageGateTitle => 'When were you born?';

  @override
  String get ageGateBody =>
      'We ask so we can apply the right rules for your age. We only keep the month and year.';

  @override
  String get ageGateMonth => 'Month';

  @override
  String get ageGateYear => 'Year';

  @override
  String get ageGateChooseBoth => 'Choose month and year';

  @override
  String get under16Title => 'You can\'t create an account yet';

  @override
  String get under16Body =>
      'This app is for people aged 16 and over. Nothing you entered has been saved.';

  @override
  String get guardianTitle => 'A parent or guardian needs to agree first';

  @override
  String get consentTitle => 'Your privacy choices';

  @override
  String get consentIntro =>
      'Each choice stays off until you turn it on. You can change any of them later in Settings.';

  @override
  String get consentReadFull => 'Read the full privacy notice';

  @override
  String get consentPurposeSensitive => 'Food logging (Fuel)';

  @override
  String get consentPurposeHealthSteps =>
      'Steps from Apple Health or Health Connect';

  @override
  String get consentPurposeHealthWorkouts => 'Workouts and active time';

  @override
  String get consentPurposeHealthDistance => 'Distance';

  @override
  String get consentPurposeAnalytics => 'Help improve the app with usage data';

  @override
  String get consentFooter =>
      'You can use the app without turning any of these on.';

  @override
  String get aboutTitle => 'About you';

  @override
  String get aboutName => 'Display name';

  @override
  String get aboutNameHelp => 'Your crew sees this name.';

  @override
  String get aboutUnits => 'Units';

  @override
  String get aboutUnitsMetric => 'Metric (km, kg)';

  @override
  String get aboutUnitsImperial => 'Imperial (mi, lb)';

  @override
  String get aboutDigits => 'Numbers';

  @override
  String get aboutDigitsWestern => '0 1 2 3';

  @override
  String get aboutDigitsEastern => '٠ ١ ٢ ٣';

  @override
  String get activitiesTitle => 'What do you usually do?';

  @override
  String get activitiesBody => 'Pick any. This only sets up your shortcuts.';

  @override
  String get sportWalking => 'Walking';

  @override
  String get sportRunning => 'Running';

  @override
  String get sportCycling => 'Cycling';

  @override
  String get sportSwimming => 'Swimming';

  @override
  String get sportStrength => 'Strength';

  @override
  String get sportPilatesYoga => 'Pilates & yoga';

  @override
  String get sportTeam => 'Team sports';

  @override
  String get sportOther => 'Other';

  @override
  String get parIntroTitle => 'Everyone aims for their own par.';

  @override
  String get parIntroBody =>
      'Your par comes from your own recent activity, so a walker, a lifter and a runner can share the same challenge.';

  @override
  String get parIntroHow => 'How it works';

  @override
  String get parHowTitle => 'How par works';

  @override
  String get parHowStep1 =>
      'We work out your par from your recent weeks of activity. New here? Pick a starter par, and we\'ll learn your level as you go.';

  @override
  String get parHowStep2 =>
      'Workouts that match the challenge\'s rules count, up to a daily limit. So one huge day can\'t decide the challenge.';

  @override
  String get parHowStep3 =>
      'Reach 100 % of your par to share the top spot. The board ranks how close everyone is to their own par, whatever the sport.';

  @override
  String get parHowWhyNotLow =>
      'Why can\'t I just pick a low par? Your par comes from what you\'ve actually done. It\'s locked when a challenge starts and only updates between challenges.';

  @override
  String get healthPrimerTitle => 'Count your workouts automatically';

  @override
  String get healthPrimerReads => 'What we read';

  @override
  String get healthPrimerReadSteps => 'Steps';

  @override
  String get healthPrimerReadWorkouts => 'Workouts';

  @override
  String get healthPrimerReadActiveTime => 'Active time';

  @override
  String get healthPrimerReadDistance => 'Distance';

  @override
  String get healthPrimerNever => 'What we never do';

  @override
  String get healthPrimerNeverAds => 'Use it for ads';

  @override
  String get healthPrimerNeverSell => 'Sell it';

  @override
  String get healthPrimerNeverShare => 'Show it to your crew unless you choose';

  @override
  String get healthPrimerNeverWrite => 'Write anything to your Health data';

  @override
  String get primerChangeLater => 'You can change this anytime in Settings.';

  @override
  String get healthResultIosTitle => 'You\'re set up';

  @override
  String get healthResultIosBody =>
      'New activity from Apple Health will appear in Track. If nothing shows up, check Health → Sharing → Apps.';

  @override
  String get healthResultAndroidTitle => 'Here\'s what you shared';

  @override
  String get healthResultAndroidGranted => 'Shared';

  @override
  String get healthResultAndroidNotGranted => 'Not shared';

  @override
  String get healthNoDataTitle => 'No activity found yet';

  @override
  String get healthNoDataBody =>
      'It can take a few minutes. You can also log activity yourself.';

  @override
  String get healthNoDataManual => 'Log manually';

  @override
  String get hcUnavailableTitle => 'Health Connect is needed';

  @override
  String get hcUnavailableBody =>
      'Install or update Health Connect to import activity, or log it yourself.';

  @override
  String get hcUnavailableInstall => 'Open Play Store';

  @override
  String get hcRationaleTitle => 'How we use your Health Connect data';

  @override
  String get cameraPrimerTitle => 'Scan food barcodes';

  @override
  String get cameraPrimerBody =>
      'We use the camera only to read barcodes. No photos are saved.';

  @override
  String get notifPrimerTitle => 'Know when a challenge starts or ends';

  @override
  String get notifPrimerBody => 'You choose which notifications you get.';

  @override
  String get notifPrimerQuietHours =>
      'No challenge notifications between 21:00 and 09:00.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeSectionChallenges => 'Challenges';

  @override
  String get homeSectionWeek => 'This week';

  @override
  String get homeSectionFuel => 'Fuel';

  @override
  String get homeEmptyTitle => 'Your week starts here';

  @override
  String get homeEmptyBody =>
      'Log an activity or connect Apple Health or Health Connect.';

  @override
  String get homeEmptyAction => 'Log your first activity';

  @override
  String challengeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Last day',
    );
    return '$_temp0';
  }

  @override
  String inviteFrom(String name) {
    return 'Invite from $name';
  }

  @override
  String get inviteJoin => 'Join';

  @override
  String get modeParChallenge => 'Par Challenge';

  @override
  String get modeConsistencyChallenge => 'Consistency Challenge';

  @override
  String get modeCrewGoal => 'Crew Goal';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'Nothing new';

  @override
  String get notificationsEmptyBody =>
      'Invitations and challenge results will show up here.';

  @override
  String get quickLogTitle => 'What do you want to log?';

  @override
  String get quickLogActivity => 'Activity';

  @override
  String get quickLogFood => 'Food';

  @override
  String get trackTitle => 'Track';

  @override
  String get trackSectionRecent => 'Recent activity';

  @override
  String get trackSectionSources => 'Sources';

  @override
  String get trackSectionPars => 'My pars';

  @override
  String get trackEmptyTitle => 'No activity yet';

  @override
  String get trackEmptyBody =>
      'Log a workout or connect a source to see your week.';

  @override
  String weekTotal(String value) {
    return 'Total: $value';
  }

  @override
  String unitSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String unitSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0';
  }

  @override
  String unitMinutes(int count) {
    return '$count min';
  }

  @override
  String unitKm(String value) {
    return '$value km';
  }

  @override
  String unitKcal(String value) {
    return '$value kcal';
  }

  @override
  String get logTitle => 'Log activity';

  @override
  String get logFamily => 'Type';

  @override
  String get logDuration => 'Duration';

  @override
  String get logDistance => 'Distance';

  @override
  String get logSessions => 'Sessions';

  @override
  String get logDate => 'Date';

  @override
  String logBackdateHint(int hours) {
    return 'You can add activity from the last $hours hours.';
  }

  @override
  String get logSave => 'Save activity';

  @override
  String get logSaved => 'Activity saved';

  @override
  String get logSavedOffline => 'Saved. It will sync when you\'re online.';

  @override
  String get logErrorDuration => 'Enter a duration';

  @override
  String get sourceAppleHealth => 'Apple Health';

  @override
  String get sourceHealthConnect => 'Health Connect';

  @override
  String get sourceManual => 'Added by you';

  @override
  String activityCountedIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Counted in $count challenges',
      one: 'Counted in 1 challenge',
      zero: 'Not counted in a challenge',
    );
    return '$_temp0';
  }

  @override
  String get activityMerged =>
      'Merged with a matching Health workout, so it isn\'t counted twice.';

  @override
  String get deleteActivityTitle => 'Delete this activity?';

  @override
  String deleteActivityBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It will be removed from your history and from $count challenges.',
      one: 'It will be removed from your history and from 1 challenge.',
      zero: 'It will be removed from your history.',
    );
    return '$_temp0';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get historyList => 'List';

  @override
  String get historyCalendar => 'Calendar';

  @override
  String get historyEmptyTitle => 'Nothing logged yet';

  @override
  String get sourcesTitle => 'Sources';

  @override
  String sourceConnected(String time) {
    return 'Connected · synced $time';
  }

  @override
  String get sourceNotConnected => 'Not connected';

  @override
  String sourcePartial(String types) {
    return 'Partly connected: $types';
  }

  @override
  String get sourceConnect => 'Connect';

  @override
  String sourceSyncError(String source) {
    return 'Couldn\'t sync with $source.';
  }

  @override
  String disconnectTitle(String source) {
    return 'Disconnect $source?';
  }

  @override
  String get disconnectKeep => 'Keep activities already imported';

  @override
  String disconnectDelete(String source) {
    return 'Delete activities imported from $source';
  }

  @override
  String get disconnectConfirm => 'Disconnect';

  @override
  String get disconnectHowToRemoveIos =>
      'To remove access completely, also turn it off in Health → Sharing → Apps.';

  @override
  String get disconnectHowToRemoveAndroid =>
      'To remove access completely, also turn it off in Health Connect → App permissions.';

  @override
  String get myParsTitle => 'My pars';

  @override
  String myParsNextUpdate(String date) {
    return 'Updates after your current challenges end, on $date at the earliest.';
  }

  @override
  String get myParsEmptyTitle => 'No par yet';

  @override
  String get myParsEmptyBody =>
      'Your par appears after about 2 weeks of activity, or when you pick a starter par in a challenge.';

  @override
  String get parBreakdownTitle => 'How your par was set';

  @override
  String get parBreakdownBody => 'Your par is based on your last 4 weeks.';

  @override
  String get parFloorNote =>
      'This par also uses your longer history, so one quiet month doesn\'t lower it too much.';

  @override
  String get parComeback => 'Comeback par';

  @override
  String get parStarter => 'Starter par';

  @override
  String get fuelTitle => 'Fuel';

  @override
  String get fuelPrivacyLine => 'Only you can see Fuel';

  @override
  String get fuelToday => 'Today';

  @override
  String get fuelYesterday => 'Yesterday';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnacks => 'Snacks';

  @override
  String get fuelAdd => 'Add';

  @override
  String fuelAddTo(String meal) {
    return 'Add to $meal';
  }

  @override
  String macroProtein(String grams) {
    return 'Protein $grams g';
  }

  @override
  String macroCarbs(String grams) {
    return 'Carbs $grams g';
  }

  @override
  String macroFat(String grams) {
    return 'Fat $grams g';
  }

  @override
  String get fuelSplitNote => 'Today\'s split by grams';

  @override
  String get fuelEmptyTitle => 'Nothing logged today';

  @override
  String get fuelEmptyBody =>
      'Add what you eat when it suits you. No targets, no judgement.';

  @override
  String fuelDailyReference(String kcal) {
    return 'Your daily reference: $kcal';
  }

  @override
  String get fuelDeleted => 'Entry deleted';

  @override
  String get foodSearchHint => 'Search foods';

  @override
  String get foodSearchRecents => 'Recent';

  @override
  String get foodSearchFavourites => 'Favourites';

  @override
  String foodSearchNoResults(String query) {
    return 'No match for “$query”';
  }

  @override
  String get foodSearchCreate => 'Create a food';

  @override
  String get foodSearchOffline =>
      'You\'re offline, so only your recent foods are shown.';

  @override
  String get foodSourceYours => 'Your food';

  @override
  String get foodSourceDatabase => 'Database';

  @override
  String get scanTitle => 'Scan a barcode';

  @override
  String get scanTorch => 'Light';

  @override
  String get scanEnterManually => 'Enter manually';

  @override
  String get scanLookupQueued =>
      'Saved. We\'ll look it up when you\'re online.';

  @override
  String get barcodeNotFoundTitle => 'We don\'t know this one yet';

  @override
  String get barcodeNotFoundBody =>
      'Add it once and it will be in your foods next time.';

  @override
  String get barcodeNotFoundCreate => 'Add this food';

  @override
  String get portionTitle => 'How much?';

  @override
  String get portionServing => 'Serving';

  @override
  String get portionGrams => 'Grams';

  @override
  String get myFoodsTitle => 'My foods';

  @override
  String get myFoodsEmpty => 'Foods you create appear here.';

  @override
  String get createFoodTitle => 'Create a food';

  @override
  String get createFoodName => 'Name';

  @override
  String get createFoodServing => 'Serving size';

  @override
  String get createFoodEnergy => 'Energy (kcal)';

  @override
  String get createFoodProtein => 'Protein (g)';

  @override
  String get createFoodCarbs => 'Carbs (g)';

  @override
  String get createFoodFat => 'Fat (g)';

  @override
  String get createFoodErrorName => 'Enter a name';

  @override
  String get savedMealsTitle => 'Saved meals';

  @override
  String get savedMealsEmpty =>
      'Save a meal you often eat to add it in one tap.';

  @override
  String get mealSaveAs => 'Save as meal';

  @override
  String get mealCopyTo => 'Copy to another day';

  @override
  String get fuelHistoryTitle => 'Fuel history';

  @override
  String fuelHistoryWeekAvg(String kcal) {
    return 'Weekly average: $kcal a day';
  }

  @override
  String get fuelReferenceTitle => 'Daily reference';

  @override
  String get fuelReferenceToggle => 'Show a daily reference';

  @override
  String get fuelReferenceBody =>
      'Off by default. It appears as a plain number next to your total. It never counts down or marks a day.';

  @override
  String fuelReferenceMinimum(String kcal) {
    return 'The lowest reference you can set is $kcal.';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileStatsActiveDays => 'Active days';

  @override
  String get profileStatsWorkouts => 'Workouts';

  @override
  String get profileStatsThisMonth => 'This month';

  @override
  String get profileBadges => 'Badges';

  @override
  String get profileSettings => 'Settings';

  @override
  String xpEntry(int xp, String reason) {
    return '+$xp XP · $reason';
  }

  @override
  String get statsEmpty => 'Your stats grow as you log activity.';

  @override
  String get badgeHowToEarn => 'How to earn';

  @override
  String badgeEarnedOn(String date) {
    return 'Earned $date';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPrivacy => 'Privacy & visibility';

  @override
  String get settingsConsents => 'Your consents';

  @override
  String get settingsSafety => 'Safety';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsLanguage => 'Language, region & units';

  @override
  String get settingsHelp => 'Help & legal';

  @override
  String get settingsAccount => 'Account';

  @override
  String get privacyProfileVisibility => 'Who can see my profile';

  @override
  String get privacyCrewOnly => 'My crews only';

  @override
  String consentsVersion(String version, String date) {
    return 'Notice $version · $date';
  }

  @override
  String get consentsOn => 'On';

  @override
  String get consentsOff => 'Off';

  @override
  String get revokeTitle => 'Turn this off?';

  @override
  String get revokeBody =>
      'We\'ll stop using this data. You can also delete the data we already have.';

  @override
  String get revokeKeep => 'Turn off, keep my data';

  @override
  String get revokeDelete => 'Turn off and delete my data';

  @override
  String get safetyEmpty => 'You haven\'t blocked or reported anyone.';

  @override
  String get notifSettingsQuietHours => 'Quiet hours';

  @override
  String get notifSettingsQuietFixed => '21:00–09:00 on your account';

  @override
  String get localeLanguage => 'Language';

  @override
  String get localeRegion => 'Region';

  @override
  String get localeRegionChange =>
      'If you change your region, we may ask you to review your privacy choices again.';

  @override
  String get helpPrivacyNotice => 'Privacy notice';

  @override
  String get helpTerms => 'Terms';

  @override
  String get helpContact => 'Contact us';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountSignInMethods => 'Sign-in methods';

  @override
  String get accountExport => 'Download my data';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get exportTitle => 'Download your data';

  @override
  String get exportBody =>
      'We\'ll prepare a file (JSON) with your account, activity, food logs and settings.';

  @override
  String get exportRequest => 'Prepare my file';

  @override
  String get exportPending =>
      'We\'re preparing your file. You can leave this screen.';

  @override
  String exportReady(String date) {
    return 'Your file is ready. The link works until $date.';
  }

  @override
  String get exportDownload => 'Download';

  @override
  String get exportExpired => 'This link has expired. Prepare a new file.';

  @override
  String get deleteWhatTitle => 'What happens when you delete your account';

  @override
  String get deleteWhatToday => 'Today';

  @override
  String get deleteWhatTodayBody =>
      'Your account is deactivated and you\'re signed out. Your crews no longer see you.';

  @override
  String deleteWhatWindow(String date) {
    return 'Until $date';
  }

  @override
  String get deleteWhatWindowBody => 'Sign in to restore everything.';

  @override
  String deleteWhatPurge(String date) {
    return 'On $date';
  }

  @override
  String get deleteWhatPurgeBody =>
      'Your data is permanently deleted. Your rows in past challenges become anonymous.';

  @override
  String get deleteWhatHealthNote =>
      'Apple Health and Health Connect data stays on your phone. Remove our access there too.';

  @override
  String get deleteWhatExportFirst => 'Download my data first';

  @override
  String get deleteReauthTitle => 'Confirm it\'s you';

  @override
  String get deleteReauthBody => 'Sign in again to continue.';

  @override
  String get deleteConfirmTitle => 'Delete your account?';

  @override
  String deleteConfirmBody(String date) {
    return 'You can restore it until $date. After that, everything is deleted.';
  }

  @override
  String get deleteConfirmAction => 'Delete account';

  @override
  String deleteDone(String date) {
    return 'Your account will be deleted on $date. Sign in before then to restore it.';
  }

  @override
  String get signedOutTitle => 'You\'re signed out';

  @override
  String get errorTitle => 'Something went wrong on our side';

  @override
  String get errorBody => 'Your data is safe. Try again in a moment.';

  @override
  String get errorGetHelp => 'Get help';

  @override
  String errorCode(String code) {
    return 'Error code: $code';
  }

  @override
  String get updateRequiredTitle => 'Update needed';

  @override
  String get updateRequiredBody =>
      'This version is no longer supported. Update to keep going.';

  @override
  String get updateRequiredAction => 'Update';

  @override
  String get regionUnavailableTitle => 'Not available in your region yet';

  @override
  String get regionUnavailableBody =>
      'We\'re working on it. Nothing you entered has been saved.';

  @override
  String get sourceSyncNow => 'Sync now';

  @override
  String get arenaComingTitle => 'Challenges are coming';

  @override
  String get arenaComingBody =>
      'Crews and challenges arrive in a later update. The activity you log now already builds your par.';

  @override
  String get regionTurkey => 'Türkiye';

  @override
  String get regionEurope => 'Europe';

  @override
  String get regionAmericas => 'The Americas';

  @override
  String get regionArab => 'Arab countries';

  @override
  String get profileStatsXp => 'XP';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get homeHeroTitle => 'Your personal weekly par';

  @override
  String homeHeroProgress(String done, String par) {
    return '$done of $par';
  }

  @override
  String homeHeroDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Last day of the week',
    );
    return '$_temp0';
  }

  @override
  String get homeHeroOnPar => 'You\'ve reached your par this week.';

  @override
  String get homeHeroCalibratingTitle => 'Your par is on its way';

  @override
  String homeHeroCalibratingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'As your steps sync, your par will be set in about $count days.',
      one: 'As your steps sync, your par will be set in about 1 day.',
    );
    return '$_temp0';
  }

  @override
  String weekActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days',
      one: '1 active day',
      zero: 'No active days yet',
    );
    return '$_temp0';
  }

  @override
  String get todaySteps => 'Steps today';

  @override
  String get todayActiveMinutes => 'Active minutes';

  @override
  String get todayWorkouts => 'Workouts';

  @override
  String get homeSectionMonth => 'This month';

  @override
  String xpThisMonth(int xp) {
    return '+$xp XP';
  }

  @override
  String activeDaysThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days',
      one: '1 active day',
    );
    return '$_temp0';
  }

  @override
  String get chartThisWeek => 'This week';

  @override
  String get chartToday => 'Today';

  @override
  String get chartRest => 'Rest';

  @override
  String chartParPerDay(String value) {
    return 'Par/day $value';
  }

  @override
  String chartAvgPerDay(String value) {
    return '4-week avg $value';
  }

  @override
  String get mealEmpty => 'Nothing here yet';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get badgesEmpty => 'Badges you earn will show up here.';

  @override
  String get badgesSeeAll => 'See all';

  @override
  String get settingsSectionAccount => 'Account & privacy';

  @override
  String get settingsSectionHelp => 'Help';

  @override
  String get homeHeroInfo =>
      'Based on your recent weeks and updated daily. Your longer history keeps one quiet month from lowering it too much. When you join a challenge, it sets its own par for that challenge, so the two can differ.';

  @override
  String get homeHeroCalibratingBodyGeneric =>
      'Keep your steps syncing and we\'ll set it.';

  @override
  String get myParsUpdatesDaily =>
      'Your personal par updates daily from your recent weeks.';

  @override
  String get fuelConsentTitle => 'Turn on food logging';

  @override
  String get fuelConsentBody =>
      'Fuel needs your permission to store what you log. It stays private to you, and you can turn it off anytime in Settings.';

  @override
  String get fuelConsentAction => 'Review and turn on';

  @override
  String get welcomeParIllustration => 'Par bar example: 70% of your par';

  @override
  String get homeHeroNotConnectedBody =>
      'Connect Apple Health or log activity, and we\'ll set your par.';

  @override
  String unitMi(String value) {
    return '$value mi';
  }

  @override
  String get legalTextPending => '[Approved legal text pending]';

  @override
  String get devSignIn => 'Continue with DEV sign-in (local build only)';
}
