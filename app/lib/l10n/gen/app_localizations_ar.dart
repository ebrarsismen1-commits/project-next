// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get actionContinue => '⁦Continue⁩';

  @override
  String get actionCancel => '⁦Cancel⁩';

  @override
  String get actionBack => '⁦Back⁩';

  @override
  String get actionNotNow => '⁦Not now⁩';

  @override
  String get actionSave => '⁦Save⁩';

  @override
  String get actionDelete => '⁦Delete⁩';

  @override
  String get actionEdit => '⁦Edit⁩';

  @override
  String get actionDone => '⁦Done⁩';

  @override
  String get actionRetry => '⁦Try again⁩';

  @override
  String get actionUndo => '⁦Undo⁩';

  @override
  String get actionClose => '⁦Close⁩';

  @override
  String get actionLearnMore => '⁦Learn more⁩';

  @override
  String get actionQuickLog => '⁦Log⁩';

  @override
  String stepOf(int step, int total) {
    return '⁦Step $step of $total⁩';
  }

  @override
  String get lockedNotAvailable => '⁦Not available on your account⁩';

  @override
  String get loading => '⁦Loading⁩';

  @override
  String get syncWaiting => '⁦Waiting to sync⁩';

  @override
  String get offlineBanner => '⁦You\'re offline. Changes will sync later.⁩';

  @override
  String lastUpdated(String time) {
    return '⁦Last updated $time⁩';
  }

  @override
  String get tabHome => '⁦Home⁩';

  @override
  String get tabArena => '⁦Arena⁩';

  @override
  String get tabTrack => '⁦Track⁩';

  @override
  String get tabFuel => '⁦Fuel⁩';

  @override
  String get tabProfile => '⁦Profile⁩';

  @override
  String percentOfPar(String percent) {
    return '⁦$percent of your par⁩';
  }

  @override
  String get parLabel => '⁦Par⁩';

  @override
  String get welcomeTitle => '⁦Everyone aims for their own par.⁩';

  @override
  String get welcomeCard1Title => '⁦Any sport counts⁩';

  @override
  String get welcomeCard1Body =>
      '⁦Walk, run, lift or swim. Your par comes from your own recent activity.⁩';

  @override
  String get welcomeCard2Title => '⁦Fair with friends⁩';

  @override
  String get welcomeCard2Body =>
      '⁦Reach 100 % of your own par and you share the top spot.⁩';

  @override
  String get welcomeCard3Title => '⁦Food stays private⁩';

  @override
  String get welcomeCard3Body =>
      '⁦Only you can see what you eat. It\'s never part of a challenge.⁩';

  @override
  String get welcomeStart => '⁦Get started⁩';

  @override
  String get welcomeSignIn => '⁦I already have an account⁩';

  @override
  String get signInTitle => '⁦Sign in to continue⁩';

  @override
  String get signInApple => '⁦Continue with Apple⁩';

  @override
  String get signInGoogle => '⁦Continue with Google⁩';

  @override
  String get signInLegal =>
      '⁦By continuing you agree to the Terms. Read how we use your data in the Privacy Notice.⁩';

  @override
  String get signInFailed => '⁦Sign-in didn\'t work. Please try again.⁩';

  @override
  String get signInLinkRequired =>
      '⁦This email already has an account. Sign in the way you did before, then link this method in Settings.⁩';

  @override
  String get restoreTitle => '⁦Restore your account?⁩';

  @override
  String restoreBody(String date) {
    return '⁦Your account is scheduled for deletion on $date. Restore it to keep everything.⁩';
  }

  @override
  String get restoreConfirm => '⁦Restore account⁩';

  @override
  String get restoreContinueDeletion => '⁦Continue with deletion⁩';

  @override
  String get regionTitle => '⁦Where do you live?⁩';

  @override
  String get regionBody =>
      '⁦This decides which privacy rules apply to your data.⁩';

  @override
  String get ageGateTitle => '⁦When were you born?⁩';

  @override
  String get ageGateBody =>
      '⁦We ask so we can apply the right rules for your age. We only keep the month and year.⁩';

  @override
  String get ageGateMonth => '⁦Month⁩';

  @override
  String get ageGateYear => '⁦Year⁩';

  @override
  String get ageGateChooseBoth => '⁦Choose month and year⁩';

  @override
  String get under16Title => '⁦You can\'t create an account yet⁩';

  @override
  String get under16Body =>
      '⁦This app is for people aged 16 and over. Nothing you entered has been saved.⁩';

  @override
  String get guardianTitle => '⁦A parent or guardian needs to agree first⁩';

  @override
  String get consentTitle => '⁦Your privacy choices⁩';

  @override
  String get consentIntro =>
      '⁦Each choice stays off until you turn it on. You can change any of them later in Settings.⁩';

  @override
  String get consentReadFull => '⁦Read the full privacy notice⁩';

  @override
  String get consentPurposeSensitive => '⁦Food logging (Fuel)⁩';

  @override
  String consentPurposeHealthSteps(String platform) {
    return '⁦Steps from $platform⁩';
  }

  @override
  String get consentPurposeHealthWorkouts => '⁦Workouts and active time⁩';

  @override
  String get consentPurposeHealthDistance => '⁦Distance⁩';

  @override
  String get consentPurposeAnalytics =>
      '⁦Help improve the app with usage data⁩';

  @override
  String get consentFooter =>
      '⁦You can use the app without turning any of these on.⁩';

  @override
  String get aboutTitle => '⁦About you⁩';

  @override
  String get aboutName => '⁦Display name⁩';

  @override
  String get aboutNameHelp => '⁦Your crew sees this name.⁩';

  @override
  String get aboutUnits => '⁦Units⁩';

  @override
  String get aboutUnitsMetric => '⁦Metric (km, kg)⁩';

  @override
  String get aboutUnitsImperial => '⁦Imperial (mi, lb)⁩';

  @override
  String get aboutDigits => '⁦Numbers⁩';

  @override
  String get aboutDigitsWestern => '0 1 2 3';

  @override
  String get aboutDigitsEastern => '٠ ١ ٢ ٣';

  @override
  String get activitiesTitle => '⁦What do you usually do?⁩';

  @override
  String get activitiesBody => '⁦Pick any. This only sets up your shortcuts.⁩';

  @override
  String get sportWalking => '⁦Walking⁩';

  @override
  String get sportRunning => '⁦Running⁩';

  @override
  String get sportCycling => '⁦Cycling⁩';

  @override
  String get sportSwimming => '⁦Swimming⁩';

  @override
  String get sportStrength => '⁦Strength⁩';

  @override
  String get sportPilatesYoga => '⁦Pilates & yoga⁩';

  @override
  String get sportTeam => '⁦Team sports⁩';

  @override
  String get sportOther => '⁦Other⁩';

  @override
  String get parIntroTitle => '⁦Everyone aims for their own par.⁩';

  @override
  String get parIntroBody =>
      '⁦Your par comes from your own recent activity, so a walker, a lifter and a runner can share the same challenge.⁩';

  @override
  String get parIntroHow => '⁦How it works⁩';

  @override
  String get parHowTitle => '⁦How par works⁩';

  @override
  String get parHowStep1 =>
      '⁦We work out your par from your recent weeks of activity. New here? Pick a starter par, and we\'ll learn your level as you go.⁩';

  @override
  String get parHowStep2 =>
      '⁦Workouts that match the challenge\'s rules count, up to a daily limit. So one huge day can\'t decide the challenge.⁩';

  @override
  String get parHowStep3 =>
      '⁦Reach 100 % of your par to share the top spot. The board ranks how close everyone is to their own par, whatever the sport.⁩';

  @override
  String get parHowWhyNotLow =>
      '⁦Why can\'t I just pick a low par? Your par comes from what you\'ve actually done. It\'s locked when a challenge starts and only updates between challenges.⁩';

  @override
  String get healthPrimerTitle => '⁦Count your workouts automatically⁩';

  @override
  String get healthPrimerReads => '⁦What we read⁩';

  @override
  String get healthPrimerReadSteps => '⁦Steps⁩';

  @override
  String get healthPrimerReadWorkouts => '⁦Workouts⁩';

  @override
  String get healthPrimerReadActiveTime => '⁦Active time⁩';

  @override
  String get healthPrimerReadDistance => '⁦Distance⁩';

  @override
  String get healthPrimerNever => '⁦What we never do⁩';

  @override
  String get healthPrimerNeverAds => '⁦Use it for ads⁩';

  @override
  String get healthPrimerNeverSell => '⁦Sell it⁩';

  @override
  String get healthPrimerNeverShare =>
      '⁦Show it to your crew unless you choose⁩';

  @override
  String get healthPrimerNeverWrite => '⁦Write anything to your Health data⁩';

  @override
  String get primerChangeLater => '⁦You can change this anytime in Settings.⁩';

  @override
  String get healthResultIosTitle => '⁦You\'re set up⁩';

  @override
  String get healthResultIosBody =>
      '⁦New activity from Apple Health will appear in Track. If nothing shows up, check Health → Sharing → Apps.⁩';

  @override
  String get healthResultAndroidTitle => '⁦Here\'s what you shared⁩';

  @override
  String get healthResultAndroidGranted => '⁦Shared⁩';

  @override
  String get healthResultAndroidNotGranted => '⁦Not shared⁩';

  @override
  String get healthNoDataTitle => '⁦No activity found yet⁩';

  @override
  String get healthNoDataBody =>
      '⁦It can take a few minutes. You can also log activity yourself.⁩';

  @override
  String get healthNoDataManual => '⁦Log manually⁩';

  @override
  String get hcUnavailableTitle => '⁦Health Connect is needed⁩';

  @override
  String get hcUnavailableBody =>
      '⁦Install or update Health Connect to import activity, or log it yourself.⁩';

  @override
  String get hcUnavailableInstall => '⁦Open Play Store⁩';

  @override
  String get hcRationaleTitle => '⁦How we use your Health Connect data⁩';

  @override
  String get cameraPrimerTitle => '⁦Scan food barcodes⁩';

  @override
  String get cameraPrimerBody =>
      '⁦We use the camera only to read barcodes. No photos are saved.⁩';

  @override
  String get notifPrimerTitle => '⁦Know when a challenge starts or ends⁩';

  @override
  String get notifPrimerBody => '⁦You choose which notifications you get.⁩';

  @override
  String get notifPrimerQuietHours =>
      '⁦No challenge notifications between 21:00 and 09:00.⁩';

  @override
  String get homeTitle => '⁦Home⁩';

  @override
  String get homeSectionChallenges => '⁦Challenges⁩';

  @override
  String get homeSectionWeek => '⁦This week⁩';

  @override
  String get homeSectionFuel => '⁦Fuel⁩';

  @override
  String get homeEmptyTitle => '⁦Your week starts here⁩';

  @override
  String homeEmptyBody(String platform) {
    return '⁦Log an activity or connect $platform.⁩';
  }

  @override
  String get homeEmptyAction => '⁦Log your first activity⁩';

  @override
  String challengeDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Last day',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String inviteFrom(String name) {
    return '⁦Invite from $name⁩';
  }

  @override
  String get inviteJoin => '⁦Join⁩';

  @override
  String get modeParChallenge => '⁦Par Challenge⁩';

  @override
  String get modeConsistencyChallenge => '⁦Consistency Challenge⁩';

  @override
  String get modeCrewGoal => '⁦Crew Goal⁩';

  @override
  String get notificationsTitle => '⁦Notifications⁩';

  @override
  String get notificationsEmptyTitle => '⁦Nothing new⁩';

  @override
  String get notificationsEmptyBody =>
      '⁦Invitations and challenge results will show up here.⁩';

  @override
  String get quickLogTitle => '⁦What do you want to log?⁩';

  @override
  String get quickLogActivity => '⁦Activity⁩';

  @override
  String get quickLogFood => '⁦Food⁩';

  @override
  String get trackTitle => '⁦Track⁩';

  @override
  String get trackSectionRecent => '⁦Recent activity⁩';

  @override
  String get trackSectionSources => '⁦Sources⁩';

  @override
  String get trackSectionPars => '⁦My pars⁩';

  @override
  String get trackEmptyTitle => '⁦No activity yet⁩';

  @override
  String get trackEmptyBody =>
      '⁦Log a workout or connect a source to see your week.⁩';

  @override
  String weekTotal(String value) {
    return '⁦Total: $value⁩';
  }

  @override
  String unitSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String unitSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String unitMinutes(int count) {
    return '⁦$count min⁩';
  }

  @override
  String unitKm(String value) {
    return '⁦$value km⁩';
  }

  @override
  String unitKcal(String value) {
    return '⁦$value kcal⁩';
  }

  @override
  String get logTitle => '⁦Log activity⁩';

  @override
  String get logFamily => '⁦Type⁩';

  @override
  String get logDuration => '⁦Duration⁩';

  @override
  String get logDistance => '⁦Distance⁩';

  @override
  String get logSessions => '⁦Sessions⁩';

  @override
  String get logDate => '⁦Date⁩';

  @override
  String logBackdateHint(int hours) {
    return '⁦You can add activity from the last $hours hours.⁩';
  }

  @override
  String get logSave => '⁦Save activity⁩';

  @override
  String get logSaved => '⁦Activity saved⁩';

  @override
  String get logSavedOffline => '⁦Saved. It will sync when you\'re online.⁩';

  @override
  String get logErrorDuration => '⁦Enter a duration⁩';

  @override
  String get sourceAppleHealth => '⁦Apple Health⁩';

  @override
  String get sourceHealthConnect => '⁦Health Connect⁩';

  @override
  String get sourceManual => '⁦Added by you⁩';

  @override
  String activityCountedIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Counted in $count challenges',
      one: 'Counted in 1 challenge',
      zero: 'Not counted in a challenge',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String get activityMerged =>
      '⁦Merged with a matching Health workout, so it isn\'t counted twice.⁩';

  @override
  String get deleteActivityTitle => '⁦Delete this activity?⁩';

  @override
  String deleteActivityBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It will be removed from your history and from $count challenges.',
      one: 'It will be removed from your history and from 1 challenge.',
      zero: 'It will be removed from your history.',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String get historyTitle => '⁦History⁩';

  @override
  String get historyList => '⁦List⁩';

  @override
  String get historyCalendar => '⁦Calendar⁩';

  @override
  String get historyEmptyTitle => '⁦Nothing logged yet⁩';

  @override
  String get sourcesTitle => '⁦Sources⁩';

  @override
  String sourceConnected(String time) {
    return '⁦Connected · synced $time⁩';
  }

  @override
  String get sourceNotConnected => '⁦Not connected⁩';

  @override
  String sourcePartial(String types) {
    return '⁦Partly connected: $types⁩';
  }

  @override
  String get sourceConnect => '⁦Connect⁩';

  @override
  String sourceSyncError(String source) {
    return '⁦Couldn\'t sync with $source.⁩';
  }

  @override
  String disconnectTitle(String source) {
    return '⁦Disconnect $source?⁩';
  }

  @override
  String get disconnectKeep => '⁦Keep activities already imported⁩';

  @override
  String disconnectDelete(String source) {
    return '⁦Delete activities imported from $source⁩';
  }

  @override
  String get disconnectConfirm => '⁦Disconnect⁩';

  @override
  String get disconnectHowToRemoveIos =>
      '⁦To remove access completely, also turn it off in Health → Sharing → Apps.⁩';

  @override
  String get disconnectHowToRemoveAndroid =>
      '⁦To remove access completely, also turn it off in Health Connect → App permissions.⁩';

  @override
  String get myParsTitle => '⁦My pars⁩';

  @override
  String myParsNextUpdate(String date) {
    return '⁦Updates after your current challenges end, on $date at the earliest.⁩';
  }

  @override
  String get myParsEmptyTitle => '⁦No par yet⁩';

  @override
  String get myParsEmptyBody =>
      '⁦Your par appears after about 2 weeks of activity, or when you pick a starter par in a challenge.⁩';

  @override
  String get parBreakdownTitle => '⁦How your par was set⁩';

  @override
  String get parBreakdownBody => '⁦Your par is based on your last 4 weeks.⁩';

  @override
  String get parFloorNote =>
      '⁦This par also uses your longer history, so one quiet month doesn\'t lower it too much.⁩';

  @override
  String get parComeback => '⁦Comeback par⁩';

  @override
  String get parStarter => '⁦Starter par⁩';

  @override
  String get fuelTitle => '⁦Fuel⁩';

  @override
  String get fuelPrivacyLine => '⁦Only you can see Fuel⁩';

  @override
  String get fuelToday => '⁦Today⁩';

  @override
  String get fuelYesterday => '⁦Yesterday⁩';

  @override
  String get mealBreakfast => '⁦Breakfast⁩';

  @override
  String get mealLunch => '⁦Lunch⁩';

  @override
  String get mealDinner => '⁦Dinner⁩';

  @override
  String get mealSnacks => '⁦Snacks⁩';

  @override
  String get fuelAdd => '⁦Add⁩';

  @override
  String fuelAddTo(String meal) {
    return '⁦Add to $meal⁩';
  }

  @override
  String macroProtein(String grams) {
    return '⁦Protein $grams g⁩';
  }

  @override
  String macroCarbs(String grams) {
    return '⁦Carbs $grams g⁩';
  }

  @override
  String macroFat(String grams) {
    return '⁦Fat $grams g⁩';
  }

  @override
  String get fuelSplitNote => '⁦Split by grams⁩';

  @override
  String get fuelEmptyTitle => '⁦Nothing logged today⁩';

  @override
  String get fuelEmptyBody =>
      '⁦Add what you eat when it suits you. No targets, no judgement.⁩';

  @override
  String fuelDailyReference(String kcal) {
    return '⁦Your daily reference: $kcal⁩';
  }

  @override
  String get fuelDeleted => '⁦Entry deleted⁩';

  @override
  String get foodSearchHint => '⁦Search foods⁩';

  @override
  String get foodSearchRecents => '⁦Recent⁩';

  @override
  String get foodSearchFavourites => '⁦Favourites⁩';

  @override
  String foodSearchNoResults(String query) {
    return '⁦No match for “$query”⁩';
  }

  @override
  String get foodSearchCreate => '⁦Create a food⁩';

  @override
  String get foodSearchOffline =>
      '⁦You\'re offline, so only your recent foods are shown.⁩';

  @override
  String get foodSourceYours => '⁦Your food⁩';

  @override
  String get foodSourceDatabase => '⁦Database⁩';

  @override
  String get scanTitle => '⁦Scan a barcode⁩';

  @override
  String get scanTorch => '⁦Light⁩';

  @override
  String get scanEnterManually => '⁦Enter manually⁩';

  @override
  String get scanLookupQueued =>
      '⁦Saved. We\'ll look it up when you\'re online.⁩';

  @override
  String get barcodeNotFoundTitle => '⁦We don\'t know this one yet⁩';

  @override
  String get barcodeNotFoundBody =>
      '⁦Add it once and it will be in your foods next time.⁩';

  @override
  String get barcodeNotFoundCreate => '⁦Add this food⁩';

  @override
  String get portionTitle => '⁦How much?⁩';

  @override
  String get portionServing => '⁦Serving⁩';

  @override
  String get portionGrams => '⁦Grams⁩';

  @override
  String get myFoodsTitle => '⁦My foods⁩';

  @override
  String get myFoodsEmpty => '⁦Foods you create appear here.⁩';

  @override
  String get createFoodTitle => '⁦Create a food⁩';

  @override
  String get createFoodName => '⁦Name⁩';

  @override
  String get createFoodServing => '⁦Serving size⁩';

  @override
  String get createFoodEnergy => '⁦Energy (kcal)⁩';

  @override
  String get createFoodProtein => '⁦Protein (g)⁩';

  @override
  String get createFoodCarbs => '⁦Carbs (g)⁩';

  @override
  String get createFoodFat => '⁦Fat (g)⁩';

  @override
  String get createFoodErrorName => '⁦Enter a name⁩';

  @override
  String get savedMealsTitle => '⁦Saved meals⁩';

  @override
  String get savedMealsEmpty =>
      '⁦Save a meal you often eat to add it in one tap.⁩';

  @override
  String get mealSaveAs => '⁦Save as meal⁩';

  @override
  String get mealCopyTo => '⁦Copy to another day⁩';

  @override
  String get fuelHistoryTitle => '⁦Fuel history⁩';

  @override
  String fuelHistoryWeekAvg(String kcal) {
    return '⁦Weekly average: $kcal a day⁩';
  }

  @override
  String get fuelReferenceTitle => '⁦Daily reference⁩';

  @override
  String get fuelReferenceToggle => '⁦Show a daily reference⁩';

  @override
  String get fuelReferenceBody =>
      '⁦Off by default. It appears as a plain number next to your total. It never counts down or marks a day.⁩';

  @override
  String fuelReferenceMinimum(String kcal) {
    return '⁦The lowest reference you can set is $kcal.⁩';
  }

  @override
  String get profileTitle => '⁦Profile⁩';

  @override
  String get profileStatsActiveDays => '⁦Active days⁩';

  @override
  String get profileStatsWorkouts => '⁦Workouts⁩';

  @override
  String get profileStatsThisMonth => '⁦This month⁩';

  @override
  String get profileBadges => '⁦Badges⁩';

  @override
  String get profileSettings => '⁦Settings⁩';

  @override
  String xpEntry(int xp, String reason) {
    return '⁦+$xp XP · $reason⁩';
  }

  @override
  String get statsEmpty => '⁦Your stats grow as you log activity.⁩';

  @override
  String get badgeHowToEarn => '⁦How to earn⁩';

  @override
  String badgeEarnedOn(String date) {
    return '⁦Earned $date⁩';
  }

  @override
  String get settingsTitle => '⁦Settings⁩';

  @override
  String get settingsPrivacy => '⁦Privacy & visibility⁩';

  @override
  String get settingsConsents => '⁦Your consents⁩';

  @override
  String get settingsSafety => '⁦Safety⁩';

  @override
  String get settingsNotifications => '⁦Notifications⁩';

  @override
  String get settingsLanguage => '⁦Language, region & units⁩';

  @override
  String get settingsHelp => '⁦Help & legal⁩';

  @override
  String get settingsAccount => '⁦Account⁩';

  @override
  String get privacyProfileVisibility => '⁦Who can see my profile⁩';

  @override
  String get privacyCrewOnly => '⁦My crews only⁩';

  @override
  String consentsVersion(String version, String date) {
    return '⁦Notice $version · $date⁩';
  }

  @override
  String get consentsOn => '⁦On⁩';

  @override
  String get consentsOff => '⁦Off⁩';

  @override
  String get revokeTitle => '⁦Turn this off?⁩';

  @override
  String get revokeBody =>
      '⁦We\'ll stop using this data. You can also delete the data we already have.⁩';

  @override
  String get revokeKeep => '⁦Turn off, keep my data⁩';

  @override
  String get revokeDelete => '⁦Turn off and delete my data⁩';

  @override
  String get safetyEmpty => '⁦You haven\'t blocked or reported anyone.⁩';

  @override
  String get notifSettingsQuietHours => '⁦Quiet hours⁩';

  @override
  String get notifSettingsQuietFixed => '⁦21:00–09:00 on your account⁩';

  @override
  String get localeLanguage => '⁦Language⁩';

  @override
  String get localeRegion => '⁦Region⁩';

  @override
  String get localeRegionChange =>
      '⁦If you change your region, we may ask you to review your privacy choices again.⁩';

  @override
  String get helpPrivacyNotice => '⁦Privacy notice⁩';

  @override
  String get helpTerms => '⁦Terms⁩';

  @override
  String get helpContact => '⁦Contact us⁩';

  @override
  String get accountTitle => '⁦Account⁩';

  @override
  String get accountSignInMethods => '⁦Sign-in methods⁩';

  @override
  String get accountExport => '⁦Download my data⁩';

  @override
  String get accountSignOut => '⁦Sign out⁩';

  @override
  String get accountDelete => '⁦Delete account⁩';

  @override
  String get exportTitle => '⁦Download your data⁩';

  @override
  String get exportBody =>
      '⁦We\'ll prepare a file (JSON) with your account, activity, food logs, challenges, crews and settings.⁩';

  @override
  String get exportRequest => '⁦Prepare my file⁩';

  @override
  String get exportPending =>
      '⁦We\'re preparing your file. You can leave this screen.⁩';

  @override
  String exportReady(String date) {
    return '⁦Your file is ready. The link works until $date.⁩';
  }

  @override
  String get exportDownload => '⁦Download⁩';

  @override
  String get exportExpired => '⁦This link has expired. Prepare a new file.⁩';

  @override
  String get deleteWhatTitle => '⁦What happens when you delete your account⁩';

  @override
  String get deleteWhatToday => '⁦Today⁩';

  @override
  String get deleteWhatTodayBody =>
      '⁦Your account is deactivated and you\'re signed out. Your crews no longer see you.⁩';

  @override
  String deleteWhatWindow(String date) {
    return '⁦Until $date⁩';
  }

  @override
  String get deleteWhatWindowBody => '⁦Sign in to restore everything.⁩';

  @override
  String deleteWhatPurge(String date) {
    return '⁦On $date⁩';
  }

  @override
  String get deleteWhatPurgeBody =>
      '⁦Your data is permanently deleted. Your rows in past challenges become anonymous.⁩';

  @override
  String deleteWhatHealthNote(String platform) {
    return '⁦$platform data stays on your phone. Remove our access there too.⁩';
  }

  @override
  String get deleteWhatExportFirst => '⁦Download my data first⁩';

  @override
  String get deleteReauthTitle => '⁦Confirm it\'s you⁩';

  @override
  String get deleteReauthBody => '⁦Sign in again to continue.⁩';

  @override
  String get deleteConfirmTitle => '⁦Delete your account?⁩';

  @override
  String deleteConfirmBody(String date) {
    return '⁦You can restore it until $date. After that, everything is deleted.⁩';
  }

  @override
  String get deleteConfirmAction => '⁦Delete account⁩';

  @override
  String deleteDone(String date) {
    return '⁦Your account will be deleted on $date. Sign in before then to restore it.⁩';
  }

  @override
  String get signedOutTitle => '⁦You\'re signed out⁩';

  @override
  String get errorTitle => '⁦Something went wrong on our side⁩';

  @override
  String get errorBody => '⁦Your data is safe. Try again in a moment.⁩';

  @override
  String get errorGetHelp => '⁦Get help⁩';

  @override
  String errorCode(String code) {
    return '⁦Error code: $code⁩';
  }

  @override
  String get updateRequiredTitle => '⁦Update needed⁩';

  @override
  String get updateRequiredBody =>
      '⁦This version is no longer supported. Update to keep going.⁩';

  @override
  String get updateRequiredAction => '⁦Update⁩';

  @override
  String get regionUnavailableTitle => '⁦Not available in your region yet⁩';

  @override
  String get regionUnavailableBody =>
      '⁦We\'re working on it. Nothing you entered has been saved.⁩';

  @override
  String get sourceSyncNow => '⁦Sync now⁩';

  @override
  String get arenaComingTitle => '⁦Challenges are coming⁩';

  @override
  String get arenaComingBody =>
      '⁦Crews and challenges arrive in a later update. The activity you log now already builds your par.⁩';

  @override
  String get regionTurkey => '⁦Türkiye⁩';

  @override
  String get regionUnitedStates => 'United States';

  @override
  String get regionEurope => '⁦Europe⁩';

  @override
  String get regionAmericas => '⁦The Americas⁩';

  @override
  String get regionArab => '⁦Arab countries⁩';

  @override
  String get profileStatsXp => '⁦XP⁩';

  @override
  String greetingMorning(String name) {
    return '⁦Good morning, $name⁩';
  }

  @override
  String greetingAfternoon(String name) {
    return '⁦Good afternoon, $name⁩';
  }

  @override
  String greetingEvening(String name) {
    return '⁦Good evening, $name⁩';
  }

  @override
  String get homeHeroTitle => '⁦Your personal weekly par⁩';

  @override
  String homeHeroProgress(String done, String par) {
    return '⁨$done⁩ / ⁨$par⁩';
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
    return '⁦$_temp0⁩';
  }

  @override
  String get homeHeroOnPar => '⁦You\'ve reached your par this week.⁩';

  @override
  String get homeHeroCalibratingTitle => '⁦Your par is on its way⁩';

  @override
  String homeHeroCalibratingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'As your steps sync, your par will be set in about $count days.',
      one: 'As your steps sync, your par will be set in about 1 day.',
    );
    return '⁦$_temp0⁩';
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
    return '⁦$_temp0⁩';
  }

  @override
  String get todaySteps => '⁦Steps today⁩';

  @override
  String get todayActiveMinutes => '⁦Active minutes⁩';

  @override
  String get todayWorkouts => '⁦Workouts⁩';

  @override
  String get homeSectionMonth => '⁦This month⁩';

  @override
  String xpThisMonth(int xp) {
    return '⁦+$xp XP⁩';
  }

  @override
  String activeDaysThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days',
      one: '1 active day',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String get chartThisWeek => '⁦This week⁩';

  @override
  String get chartToday => '⁦Today⁩';

  @override
  String get chartRest => '⁦Rest⁩';

  @override
  String chartParPerDay(String value) {
    return '⁦Par/day $value⁩';
  }

  @override
  String chartAvgPerDay(String value) {
    return '⁦4-week avg $value⁩';
  }

  @override
  String get mealEmpty => '⁦Nothing here yet⁩';

  @override
  String profileMemberSince(String date) {
    return '⁦Member since $date⁩';
  }

  @override
  String get profileEdit => '⁦Edit profile⁩';

  @override
  String get badgesEmpty => '⁦Badges you earn will show up here.⁩';

  @override
  String get badgesSeeAll => '⁦See all⁩';

  @override
  String get settingsSectionAccount => '⁦Account & privacy⁩';

  @override
  String get settingsSectionHelp => '⁦Help⁩';

  @override
  String get homeHeroInfo =>
      '⁦Based on your recent weeks and updated daily. Your longer history keeps one quiet month from lowering it too much. When you join a challenge, it sets its own par for that challenge, so the two can differ.⁩';

  @override
  String get homeHeroCalibratingBodyGeneric =>
      '⁦Keep your steps syncing and we\'ll set it.⁩';

  @override
  String get myParsUpdatesDaily =>
      '⁦Your personal par updates daily from your recent weeks.⁩';

  @override
  String get fuelConsentTitle => '⁦Turn on food logging⁩';

  @override
  String get fuelConsentBody =>
      '⁦Fuel needs your permission to store what you log. It stays private to you, and you can turn it off anytime in Settings.⁩';

  @override
  String get fuelConsentAction => '⁦Review and turn on⁩';

  @override
  String get welcomeParIllustration => '⁦Par bar example: 70% of your par⁩';

  @override
  String homeHeroNotConnectedBody(String platform) {
    return '⁦Connect $platform or log activity, and we\'ll set your par.⁩';
  }

  @override
  String unitMi(String value) {
    return '⁦$value mi⁩';
  }

  @override
  String get arenaTabChallenges => '⁦Challenges⁩';

  @override
  String get arenaTabCrews => '⁦Crews⁩';

  @override
  String get arenaInvitations => '⁦Invitations⁩';

  @override
  String get arenaActive => '⁦Active⁩';

  @override
  String get arenaUpcoming => '⁦Upcoming⁩';

  @override
  String get arenaFinished => '⁦Finished⁩';

  @override
  String get arenaSeeAll => '⁦See all⁩';

  @override
  String arenaStartsOn(String date) {
    return '⁦Starts $date⁩';
  }

  @override
  String get arenaSetupNeeded => '⁦Finish setup⁩';

  @override
  String arenaRank(int rank, int total) {
    return '⁦$rank/$total⁩';
  }

  @override
  String get arenaEmptyNoCrewTitle => '⁦Start with a crew⁩';

  @override
  String get arenaEmptyNoCrewBody =>
      '⁦Challenges happen inside crews. Create one or join with a code from a friend.⁩';

  @override
  String get arenaEmptyTitle => '⁦No challenges yet⁩';

  @override
  String get arenaEmptyBody =>
      '⁦Set one up for your crew. Everyone aims for their own par.⁩';

  @override
  String get arenaLimitUser => '⁦You can be in 3 challenges at a time.⁩';

  @override
  String get arenaLimitCrew =>
      '⁦This crew already has 3 challenges running or scheduled.⁩';

  @override
  String get modeParDesc => '⁦Everyone aims for 100 % of their own par.⁩';

  @override
  String get modeConsistencyDesc =>
      '⁦Hit your own number of active days each week.⁩';

  @override
  String get modeCrewGoalDesc =>
      '⁦One shared goal. Everyone pledges the same.⁩';

  @override
  String get modeHowItWorks => '⁦How it works⁩';

  @override
  String get createChallenge => '⁦New challenge⁩';

  @override
  String get createModeTitle => '⁦What kind of challenge?⁩';

  @override
  String get createLimitsNote =>
      '⁦Up to 10 people. You can be in 3 challenges at a time.⁩';

  @override
  String get createCrewTitle => '⁦Which crew?⁩';

  @override
  String get createTemplate => '⁦What counts⁩';

  @override
  String get tplMoveYourWay => '⁦Move your way⁩';

  @override
  String get tplMinutesOnly => '⁦Active minutes only⁩';

  @override
  String get tplActiveDays => '⁦Active days⁩';

  @override
  String get tplMinutesTogether => '⁦Minutes together⁩';

  @override
  String get createPledge => '⁦Each person, per week⁩';

  @override
  String createPledgeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days',
      one: '1 active day',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String get createName => '⁦Name⁩';

  @override
  String get createNameHelp => '⁦3–40 characters. Your crew sees it.⁩';

  @override
  String get createNameError => '⁦Use 3–40 characters, without links.⁩';

  @override
  String get createNameModeration => '⁦Please choose a different name.⁩';

  @override
  String get createScheduleTitle => '⁦When?⁩';

  @override
  String get createDuration => '⁦Length⁩';

  @override
  String createDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String get createStart => '⁦Starts⁩';

  @override
  String get createStartHelp => '⁦Earliest tomorrow, at most 30 days ahead.⁩';

  @override
  String get createLateJoin => '⁦Allow late joining⁩';

  @override
  String createLateJoinHelp(int day) {
    return '⁦People can join until the end of day $day.⁩';
  }

  @override
  String get createReviewTitle => '⁦Check and publish⁩';

  @override
  String get createInviteNote => '⁦Everyone in the crew gets an invitation.⁩';

  @override
  String get createPublish => '⁦Publish challenge⁩';

  @override
  String get createPublished =>
      '⁦Challenge published. Your crew has been invited.⁩';

  @override
  String get createGoToChallenge => '⁦Go to challenge⁩';

  @override
  String get createBlockedMinor =>
      '⁦You can\'t create a challenge in this crew.⁩';

  @override
  String get joinLateBanner =>
      '⁦You\'re joining late: counting starts tomorrow.⁩';

  @override
  String get joinTzTitle => '⁦Your time zone⁩';

  @override
  String get joinTzHelp => '⁦It stays fixed for this challenge.⁩';

  @override
  String get joinUnitTitle => '⁦What will you count?⁩';

  @override
  String get joinUnitHelp =>
      '⁦Pick what fits how you move. Your par is set in this unit.⁩';

  @override
  String get joinParTitle => '⁦Your par⁩';

  @override
  String joinParValue(String value) {
    return '⁦$value a week⁩';
  }

  @override
  String get joinParLocked => '⁦It locks when the challenge starts for you.⁩';

  @override
  String get joinComeback => '⁦I\'m coming back after a break⁩';

  @override
  String get joinComebackHelp =>
      '⁦Your par then uses only your most recent weeks.⁩';

  @override
  String joinComebackUsed(String date) {
    return '⁦Available again from $date.⁩';
  }

  @override
  String get joinStarterTitle => '⁦Pick a starter par⁩';

  @override
  String get joinStarterLight => '⁦Easy⁩';

  @override
  String get joinStarterMedium => '⁦Moderate⁩';

  @override
  String get joinStarterStrong => '⁦Strong⁩';

  @override
  String get joinDaysParHelp =>
      '⁦We set this from your recent weeks. Rest is part of the plan.⁩';

  @override
  String get joinPlanTitle => '⁦Active days per week⁩';

  @override
  String get joinPlanHelp => '⁦Pick what fits your normal week.⁩';

  @override
  String get joinSharingTitle => '⁦What your crew sees⁩';

  @override
  String get joinCrewSees => '⁦Your crew sees⁩';

  @override
  String get joinCrewSeesList =>
      '⁦Progress %, rank, par and unit, number of pause days, markers⁩';

  @override
  String get joinOnlyYou => '⁦Only you see⁩';

  @override
  String get joinOnlyYouList => '⁦What counted each day, pause reasons⁩';

  @override
  String get joinShareActivities => '⁦Show my activity list⁩';

  @override
  String get joinShareContribution => '⁦Show my contribution⁩';

  @override
  String get joinConfirm => '⁦Accept rules and join⁩';

  @override
  String rulesVersion(String version) {
    return '⁦Rules $version⁩';
  }

  @override
  String challengeTodayCap(String value) {
    return '⁦Today counts up to $value⁩';
  }

  @override
  String get boardHowScored => '⁦How is this scored?⁩';

  @override
  String get boardTitle => '⁦Board⁩';

  @override
  String get boardYou => '⁦You⁩';

  @override
  String get boardShared => '⁦Shared⁩';

  @override
  String get boardOnPar => '⁦On par⁩';

  @override
  String get boardNotRanked => '⁦No activity yet⁩';

  @override
  String get markerStarter => '⁦Starter par⁩';

  @override
  String get markerComeback => '⁦Comeback par⁩';

  @override
  String markerLateJoin(int day) {
    return '⁦Joined day $day⁩';
  }

  @override
  String markerPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pause days',
      one: '1 pause day',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String get markerDisputed => '⁦Under review⁩';

  @override
  String get markerSteppedBack => '⁦Stepped back⁩';

  @override
  String get markerStarterHelp =>
      '⁦Started with a starter par because there wasn\'t enough history yet.⁩';

  @override
  String get markerComebackHelp => '⁦Chose a comeback par after a break.⁩';

  @override
  String get markerLateJoinHelp =>
      '⁦Joined later, so their goal fits a shorter window.⁩';

  @override
  String get markerPausedHelp =>
      '⁦Paused some days. Their goal shrank to match.⁩';

  @override
  String get markerDisputedHelp => '⁦An activity is being checked.⁩';

  @override
  String get breakdownTitle => '⁦How this is calculated⁩';

  @override
  String get breakdownPar => '⁦Par per week⁩';

  @override
  String get breakdownTarget => '⁦Goal for this challenge⁩';

  @override
  String get breakdownCounted => '⁦Counted so far⁩';

  @override
  String get breakdownDailyCap => '⁦Counts up to per day⁩';

  @override
  String crewGoalProgress(String done, String goal) {
    return '⁦$done of $goal⁩';
  }

  @override
  String crewGoalPledge(String value) {
    return '⁦Each person $value a week⁩';
  }

  @override
  String crewGoalReached(int day) {
    return '⁦Goal reached on day $day⁩';
  }

  @override
  String get crewGoalReopened =>
      '⁦A new member joined, so the goal grew a little.⁩';

  @override
  String crewGoalYours(String mine, String share) {
    return '⁦Your contribution: $mine · your share $share⁩';
  }

  @override
  String get crewGoalCapNote => '⁦Each person counts up to 1.5× their share.⁩';

  @override
  String get memberParticipating => '⁦Taking part⁩';

  @override
  String memberPaused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pause days',
      one: '1 pause day',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String get memberSteppedBack => '⁦Stepped back⁩';

  @override
  String get memberLeft => '⁦Left⁩';

  @override
  String get crewGoalReachedShort => '⁦Crew goal reached⁩';

  @override
  String crewGoalNotReached(String percent) {
    return '⁦Not reached · $percent of the goal⁩';
  }

  @override
  String get pauseTitle => '⁦Pause days⁩';

  @override
  String pauseLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pause days left',
      one: '1 pause day left',
      zero: 'No pause days left',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String get pauseHelp => '⁦Your goal shrinks to match. We don\'t ask why.⁩';

  @override
  String get pauseConfirm => '⁦Pause these days⁩';

  @override
  String get leaveTitle => '⁦Leave this challenge?⁩';

  @override
  String get leaveBody =>
      '⁦You can\'t rejoin this one. Anything you added to a crew goal stays.⁩';

  @override
  String get leaveConfirm => '⁦Leave⁩';

  @override
  String get stepBackOption => '⁦Step back for health reasons⁩';

  @override
  String get stepBackBody =>
      '⁦You\'ll be shown as \"stepped back\". If something feels wrong, it\'s worth talking to a professional.⁩';

  @override
  String get resultOnPar => '⁦You reached your par⁩';

  @override
  String resultPercent(String percent) {
    return '⁦You reached $percent of your par⁩';
  }

  @override
  String resultCoWinners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people reached their par and share the top spot.',
      one: '1 person reached their par and takes the top spot.',
    );
    return '⁦$_temp0⁩';
  }

  @override
  String get resultNoResult => '⁦No ranking this time.⁩';

  @override
  String get crewCreate => '⁦Create a crew⁩';

  @override
  String get crewJoinWithCode => '⁦Join with a code⁩';

  @override
  String crewMembers(int count) {
    return '⁦$count/10 members⁩';
  }

  @override
  String get crewFounder => '⁦Founder⁩';

  @override
  String get crewInvite => '⁦Invite⁩';

  @override
  String crewInviteTitle(String crew) {
    return '⁦Invite to $crew⁩';
  }

  @override
  String crewInviteExpires(String date) {
    return '⁦Valid until $date⁩';
  }

  @override
  String get crewShareLink => '⁦Share invite link⁩';

  @override
  String crewShareMessage(String crew, String link) {
    return '⁦Join my crew $crew: $link⁩';
  }

  @override
  String get crewCopyCode => '⁦Copy code⁩';

  @override
  String get crewCodeCopied => '⁦Code copied⁩';

  @override
  String get crewInviteNote => '⁦Only people you invite can join.⁩';

  @override
  String get crewFull => '⁦This crew is full (10 members).⁩';

  @override
  String get crewJoinTitle => '⁦Enter invite code⁩';

  @override
  String get crewJoinConfirm => '⁦Join crew⁩';

  @override
  String get crewCodeInvalid =>
      '⁦This code doesn\'t work. Check it and try again.⁩';

  @override
  String get crewCodeExpired => '⁦This invite has expired. Ask for a new one.⁩';

  @override
  String get crewNameLabel => '⁦Crew name⁩';

  @override
  String get crewColorLabel => '⁦Crest colour⁩';

  @override
  String get crewFeed => '⁦Crew activity⁩';

  @override
  String feedJoined(String name) {
    return '⁦$name joined the crew⁩';
  }

  @override
  String feedChallengeStarted(String name) {
    return '⁦$name started⁩';
  }

  @override
  String feedChallengeEnded(String name) {
    return '⁦$name ended⁩';
  }

  @override
  String feedReachedPar(String name) {
    return '⁦$name reached their par⁩';
  }

  @override
  String get feedCrewGoalReached => '⁦The crew reached its goal⁩';

  @override
  String get crewLeave => '⁦Leave crew⁩';

  @override
  String get crewLeaveBody =>
      '⁦You\'ll also leave this crew\'s ongoing challenges.⁩';

  @override
  String get crewEmptyTitle => '⁦It\'s just you so far⁩';

  @override
  String get reactionsLabel => '⁦React⁩';

  @override
  String get reportAction => '⁦Report⁩';

  @override
  String get blockAction => '⁦Block⁩';

  @override
  String get removeAction => '⁦Remove from crew⁩';

  @override
  String get removeNotDuringChallenge =>
      '⁦You can\'t remove someone while a challenge is running.⁩';

  @override
  String get reportTitle => '⁦What\'s wrong?⁩';

  @override
  String get reportReasonHarassment => '⁦Harassment or bullying⁩';

  @override
  String get reportReasonSpam => '⁦Spam⁩';

  @override
  String get reportReasonInappropriate => '⁦Inappropriate name or image⁩';

  @override
  String get reportReasonCheating => '⁦Suspected cheating⁩';

  @override
  String get reportReasonOther => '⁦Something else⁩';

  @override
  String get reportNoteHelp => '⁦Optional. Only our review team sees this.⁩';

  @override
  String get reportAnonymous => '⁦They won\'t see who reported them.⁩';

  @override
  String get reportSend => '⁦Send report⁩';

  @override
  String get reportSentTitle => '⁦Thanks for letting us know⁩';

  @override
  String get reportSentBody =>
      '⁦We\'ll review it. You can see your reports in Settings → Safety.⁩';

  @override
  String blockTitle(String name) {
    return '⁦Block $name?⁩';
  }

  @override
  String get blockBody =>
      '⁦You won\'t see each other\'s activity or board rows. They won\'t be told.⁩';

  @override
  String get blockConfirm => '⁦Block⁩';

  @override
  String get blockAlsoLeave => '⁦Also leave this crew⁩';

  @override
  String get disputeFlag => '⁦Question this activity⁩';

  @override
  String rulesTitle(String mode) {
    return '⁦How $mode works⁩';
  }

  @override
  String get rulesPinned => '⁦These rules are fixed for this challenge.⁩';

  @override
  String get rulesPar1 =>
      '⁦Pick what you\'ll count. Your par for this challenge comes from your own recent activity.⁩';

  @override
  String get rulesPar2 =>
      '⁦Your goal locks when the challenge starts for you.⁩';

  @override
  String get rulesPar3 =>
      '⁦Everyone is ranked by how much of their own goal they\'ve completed. 100 % is the top; going over doesn\'t move you up.⁩';

  @override
  String get rulesPar4 =>
      '⁦Each day counts only up to a limit, so spreading activity out works better than one huge day.⁩';

  @override
  String get rulesPar5 =>
      '⁦Feeling unwell or injured? Pause days. Your goal shrinks to match.⁩';

  @override
  String get rulesPar6 => '⁦Everyone who reaches 100 % shares first place.⁩';

  @override
  String get rulesCons1 =>
      '⁦Pick what you\'ll count. We set what an active day means for you, and how many you aim for each week, from your recent weeks.⁩';

  @override
  String get rulesCons2 =>
      '⁦Your weekly number is never more than 6. Rest is part of the plan.⁩';

  @override
  String get rulesCons3 =>
      '⁦Each week you hit your number, you\'re on target. Extra days are good for you but don\'t add points.⁩';

  @override
  String get rulesCons4 =>
      '⁦Pausing removes days from your week, and your weekly number shrinks to match.⁩';

  @override
  String get rulesCons5 =>
      '⁦Your score is the share of your required active days that you hit.⁩';

  @override
  String get rulesCrew1 =>
      '⁦The crew shares one goal. Everyone pledges the same number of active days or minutes per week.⁩';

  @override
  String get rulesCrew2 =>
      '⁦Each person counts up to 1.5× their share, so reaching the goal takes the whole crew and nobody has to overdo it.⁩';

  @override
  String get rulesCrew3 =>
      '⁦If someone pauses or leaves, the goal shrinks to match. Nobody is penalised for taking care of themselves.⁩';

  @override
  String get rulesCrew4 =>
      '⁦Your individual contribution is private unless you choose to share it.⁩';

  @override
  String get crewLinkCopied => '⁦Invite link copied⁩';

  @override
  String inviteFromCrew(String crew) {
    return '⁦Invite from $crew⁩';
  }

  @override
  String get joinCrewSeesListMinor => '⁦Progress %, rank, outcome, markers⁩';

  @override
  String get markerLateJoinNoDay => '⁦Joined later⁩';

  @override
  String joinErrorFull(int max) {
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '⁦This challenge is full ($maxString people).⁩';
  }

  @override
  String get joinErrorConsentRequired =>
      '⁦To join, turn on the data permission this challenge needs.⁩';

  @override
  String get joinErrorConsentAction => '⁦Review permissions⁩';

  @override
  String get logLimitCreate =>
      '⁦You\'ve reached today\'s limit for logging activities. You can log more tomorrow.⁩';

  @override
  String get logLimitEdit =>
      '⁦You\'ve reached today\'s limit for editing activities. You can edit again tomorrow.⁩';

  @override
  String get logNotSyncedBadge => '⁦Not synced⁩';

  @override
  String get logNotSyncedLimitBody =>
      '⁦This activity is saved on your phone, but it went over today\'s logging limit. We\'ll try again tomorrow. Until then it doesn\'t count toward your par.⁩';

  @override
  String get logNotSyncedDelete => '⁦Delete this entry⁩';

  @override
  String get logTooOldBadge => '⁦Couldn\'t add⁩';

  @override
  String get logTooOldBody =>
      '⁦This activity is too old to be added now. You can delete it.⁩';

  @override
  String get fuelEmptyTitleOtherDay => '⁦Nothing logged on this day⁩';

  @override
  String get recEntryLive => '⁦Record live (GPS)⁩';

  @override
  String get recEntryLiveSub => '⁦Time, distance and route as you move⁩';

  @override
  String get recEntryManual => '⁦Add manually⁩';

  @override
  String get recKicker => '⁦LIVE RECORDING⁩';

  @override
  String get recStart => '⁦Start⁩';

  @override
  String get recGpsSearching => '⁦Finding GPS…⁩';

  @override
  String get recGpsReady => '⁦GPS ready⁩';

  @override
  String get recGpsWeak => '⁦Weak GPS. Distance may come out short.⁩';

  @override
  String get recGpsLost =>
      '⁦GPS lost. Time keeps running, and distance picks up when the signal returns.⁩';

  @override
  String get recStartWithoutGps => '⁦Start without GPS (time only)⁩';

  @override
  String get recPrivacyLine => '⁦Only you see your route.⁩';

  @override
  String get recPrivacyLineMinor =>
      '⁦Your route isn\'t saved. Only time and distance are kept.⁩';

  @override
  String get recLabelDistance => '⁦DISTANCE⁩';

  @override
  String get recLabelTime => '⁦TIME⁩';

  @override
  String get recLabelPace => '⁦PACE⁩';

  @override
  String get recLabelSpeed => '⁦SPEED⁩';

  @override
  String recParProgress(String done, String cap) {
    return '⁦Today\'s par share: $done of $cap⁩';
  }

  @override
  String get recParCapped =>
      '⁦Today\'s share is full. The rest stays in your log.⁩';

  @override
  String get recParAfterSave => '⁦Counts toward your par when you save.⁩';

  @override
  String get recPause => '⁦Pause⁩';

  @override
  String get recResume => '⁦Resume⁩';

  @override
  String get recPausedBanner => '⁦Paused⁩';

  @override
  String get recFinish => '⁦Finish⁩';

  @override
  String get recFinishHold => '⁦Hold to finish⁩';

  @override
  String get recFinishConfirmTitle => '⁦Finish recording?⁩';

  @override
  String get recFinishConfirmBody =>
      '⁦You\'ll see a summary before anything is saved.⁩';

  @override
  String get recCancel => '⁦Cancel⁩';

  @override
  String get recLock => '⁦Lock screen⁩';

  @override
  String get recUnlockHold => '⁦Hold to unlock⁩';

  @override
  String get recKeepAwake => '⁦Keep screen on while recording⁩';

  @override
  String get recShowRoute => '⁦Show route⁩';

  @override
  String recLiveActivityTitle(String sport) {
    return '⁦Recording: $sport⁩';
  }

  @override
  String get recSummaryTitle => '⁦Recording finished⁩';

  @override
  String get recSplitsTitle => '⁦SPLITS⁩';

  @override
  String get recRoutePrivateNote =>
      '⁦Only you see this route. Crews and challenges only see the totals.⁩';

  @override
  String get recRouteMinorNote =>
      '⁦Your route wasn\'t saved. Only time and distance are kept.⁩';

  @override
  String recCountedTowardPar(String amount) {
    return '⁦Counts toward your par: $amount⁩';
  }

  @override
  String recCountedCapped(String cap) {
    return '⁦Up to $cap counts today. The rest stays in your log.⁩';
  }

  @override
  String recCountsForChallenge(String challenge) {
    return '⁦Counts for $challenge⁩';
  }

  @override
  String get recSpeedFiltered =>
      '⁦Some parts were unusually fast for this activity, so they weren\'t added to the distance.⁩';

  @override
  String get recSave => '⁦Save⁩';

  @override
  String get recDiscard => '⁦Discard⁩';

  @override
  String get recDiscardConfirmTitle => '⁦Discard this recording?⁩';

  @override
  String get recDiscardConfirmBody =>
      '⁦Time, distance and route will be deleted. This can\'t be undone.⁩';

  @override
  String get recRouteDelete => '⁦Delete route only⁩';

  @override
  String get recTooShort => '⁦This recording is too short to save.⁩';

  @override
  String get recPrimerTitle => '⁦Record your route while you move⁩';

  @override
  String get recPrimerBody =>
      '⁦We use your location only while a recording is running, to measure distance and draw your route.⁩';

  @override
  String get recPrimerPoint1 => '⁦Only during a recording you start⁩';

  @override
  String get recPrimerPoint2 => '⁦Only you see your route⁩';

  @override
  String get recPrimerPoint2Minor => '⁦Your route isn\'t saved⁩';

  @override
  String get recPrimerPoint3 =>
      '⁦Never used for ads, and you can turn it off in Settings⁩';

  @override
  String get recPermDeniedTitle => '⁦Location is off⁩';

  @override
  String get recPermDeniedBody =>
      '⁦To measure distance, allow location \"While Using the App\" in Settings. You can still record time without it.⁩';

  @override
  String get recPermOpenSettings => '⁦Open Settings⁩';

  @override
  String get recPreciseOffBody =>
      '⁦Precise Location is off, so distance can be far off.⁩';

  @override
  String get recPreciseAllowOnce => '⁦Use precise location for this recording⁩';

  @override
  String get recConsentOff => '⁦Live recording is off in your consents.⁩';

  @override
  String get recLowBattery =>
      '⁦Battery is low. Recording continues, and GPS uses extra power.⁩';

  @override
  String get recErrorInterrupted =>
      '⁦The recording stopped unexpectedly. We kept everything up to the last location.⁩';

  @override
  String get recResumeAfterCrash => '⁦Resume recording⁩';

  @override
  String get recErrorSaveFailed =>
      '⁦Couldn\'t save. Your recording is kept on this phone and we\'ll try again.⁩';

  @override
  String get consentPurposeLocation => '⁦Location during live recordings⁩';

  @override
  String get consentPurposeLocationBody =>
      '⁦Used only while you record an activity, to measure distance and draw your route. Only you see your route. For under-18s, routes aren\'t stored.⁩';

  @override
  String recSplitAnnounce(int km, String pace) {
    String _temp0 = intl.Intl.pluralLogic(
      km,
      locale: localeName,
      other: '$km kilometres',
      one: '1 kilometre',
    );
    return '⁦$_temp0. Pace $pace per kilometre.⁩';
  }

  @override
  String recPaceValue(String pace) {
    return '⁦$pace /km⁩';
  }

  @override
  String recSpeedValue(String speed) {
    return '⁦$speed km/h⁩';
  }

  @override
  String get sourceGpsRecording => '⁦Live recording⁩';

  @override
  String get settingsCrashReports => '⁦Send crash reports⁩';

  @override
  String get settingsCrashReportsBody =>
      '⁦Off unless you turn it on. When on, the app sends what went wrong and where in the app, so we can fix it. Your health data and account details are never included. Turning it off deletes the reports stored on this phone.⁩';

  @override
  String get greetingMorningLabel => '⁦Good morning⁩';

  @override
  String get greetingAfternoonLabel => '⁦Good afternoon⁩';

  @override
  String get greetingEveningLabel => '⁦Good evening⁩';

  @override
  String recPaceValueMi(String pace) {
    return '$pace /mi';
  }

  @override
  String recSpeedValueMph(String speed) {
    return '$speed mph';
  }

  @override
  String recSplitAnnounceMi(int mi, String pace) {
    String _temp0 = intl.Intl.pluralLogic(
      mi,
      locale: localeName,
      other: '$mi miles',
      one: '1 mile',
    );
    return '$_temp0. Pace $pace per mile.';
  }

  @override
  String get profileYourPar => '⁦Your par⁩';

  @override
  String get devSignIn => '⁦Continue with DEV sign-in (local build only)⁩';

  @override
  String get legalTextPending => '⁦[Approved legal text pending]⁩';

  @override
  String get under18UsBody =>
      'You must be 18 or older to use this app in the United States. Nothing you entered has been saved.';

  @override
  String get fuelAddFromPhoto => 'Add from photo';

  @override
  String get photoSourceCamera => 'Take a photo';

  @override
  String get photoSourceLibrary => 'Choose a photo';

  @override
  String get photoConsentTitle => 'Estimate meals from a photo';

  @override
  String get photoConsentBody =>
      'Your photo is sent to our analysis provider to suggest items, then discarded. It is never stored. Nothing is logged until you confirm.';

  @override
  String get photoAnalyzing => 'Estimating…';

  @override
  String get photoReviewTitle => 'Check the estimate';

  @override
  String get photoReviewBody =>
      'These are estimates from your photo, not measurements. Edit or remove items, then confirm.';

  @override
  String photoEstimateConfidence(String percent) {
    return 'Estimate · confidence $percent';
  }

  @override
  String get photoItemName => 'Name';

  @override
  String get photoItemGrams => 'Grams';

  @override
  String photoRemoveItem(String name) {
    return 'Remove $name';
  }

  @override
  String photoConfirm(String meal) {
    return 'Add to $meal';
  }

  @override
  String get photoNoItems => 'No items left. Cancel, or try another photo.';

  @override
  String get photoNothingFound =>
      'No food found in this photo. Try another photo, or search instead.';

  @override
  String get photoLimitReached =>
      'You\'ve reached today\'s photo limit. Try again tomorrow, or search instead.';

  @override
  String get photoCameraUnavailable =>
      'The camera isn\'t available. Choose a photo instead.';

  @override
  String get fuelEstimateTag => 'Estimate';

  @override
  String get consentPurposeMealPhoto => 'Meal estimates from photos';

  @override
  String get photoItemInvalid =>
      'Each item needs a name and its grams (up to 3,000 g).';

  @override
  String get connectingServer => 'Connecting to the server…';
}
