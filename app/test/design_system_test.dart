// Core component tests + goldens (FLUTTER_COMPONENT_SPECS §2). Fonts are loaded for real (no Ahem).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:project_next/app.dart' show routeGuard;
import 'package:project_next/core/api.dart' show SessionState, devAuthEnabled;
import 'package:project_next/core/format.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/design_system/tokens.g.dart';
import 'package:project_next/design_system/widgets.dart';
import 'package:project_next/features/home.dart' show weekStart, weekReference;
import 'package:project_next/features/onboarding.dart';
import 'package:project_next/features/onboarding_profile.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

Future<void> _loadFonts() async {
  for (final (family, files) in [
    ('IBMPlexSans', ['Regular', 'Medium', 'SemiBold', 'Bold']),
    ('IBMPlexSansArabic', ['Regular', 'SemiBold']),
    ('IBMPlexMono', ['Regular', 'SemiBold']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('assets/fonts/$family-$f.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }
}

Widget harness(Widget child, {Brightness b = Brightness.light, Locale locale = const Locale('en'), double scale = 1}) =>
    ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: levelTheme(b, locale),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale), disableAnimations: true),
          child: Scaffold(body: child),
        ),
      ),
    );

void main() {
  setUpAll(_loadFonts);

  test('semantic colours come from the generated tokens', () {
    expect(LevelColors.light.brandPrimary, LevelTokensLight.brandPrimary);
    expect(LevelColors.light.brandPrimary, const Color(0xFF0A0A0A)); // v1.2: ink is the light brand
    expect(LevelColors.dark.brandPrimary, const Color(0xFFC6F432)); // v1.2: volt (dark default)
    expect(LevelColors.dark.par, const Color(0xFFFFC233));
    expect(LevelColors.light.crew.length, 6);
  });

  testWidgets('disabled button shows its reason (spec §3.2)', (t) async {
    await t.pumpWidget(harness(const LvButton.primary(label: 'Continue', disabledReason: 'Choose month and year')));
    expect(find.text('Choose month and year'), findsOneWidget);
    final btn = t.widget<TextButton>(find.byType(TextButton));
    expect(btn.onPressed, isNull);
  });

  testWidgets('age gate has no default and Continue stays disabled until both are set (S-011)', (t) async {
    await t.pumpWidget(harness(const AgeGateScreen()));
    await t.pumpAndSettle();
    expect(find.text('Choose month and year'), findsOneWidget);
    // P2-6: labels above the fields, not in the outline notch.
    expect(t.widget<DropdownButtonFormField<int>>(find.byKey(const Key('month'))).decoration.labelText, isNull);
    expect(find.text('Month'), findsOneWidget);
    final cont = find.descendant(of: find.byKey(const Key('ageContinue')), matching: find.byType(TextButton));
    expect(t.widget<TextButton>(cont).onPressed, isNull);
    expect(t.widget<DropdownButtonFormField<int>>(find.byKey(const Key('month'))).initialValue, isNull);
    expect(t.widget<DropdownButtonFormField<int>>(find.byKey(const Key('year'))).initialValue, isNull);
  });

  testWidgets('consent toggles are all off by default (S-014)', (t) async {
    t.view.physicalSize = const Size(390 * 3, 1600 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(harness(const ConsentScreen()));
    await t.pumpAndSettle();
    final switches = t.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches, hasLength(5));
    expect(switches.every((s) => s.value == false), isTrue);
    expect(find.text('[Approved legal text pending]'), findsOneWidget);
  });

  // v1.2 §5.4 CI probe: Fuel never paints volt, par amber, today's-bar or error, in either mode.
  for (final b in [Brightness.dark, Brightness.light]) {
    testWidgets('Fuel widgets are volt-free and never paint par or error (${b.name})', (t) async {
      await t.pumpWidget(harness(
        const FuelScope(
          child: Column(children: [
            LvMacroSplitBar(protein: 82, carbs: 180, fat: 54),
            LvMacroLegend(protein: 82, carbs: 180, fat: 54),
            LvPrivacyLine(),
            LvButton.neutral(label: 'Add', onPressed: _noop),
            LvButton.primary(label: 'Continue', onPressed: _noop),
          ]),
        ),
        b: b,
      ));
      final c = b == Brightness.dark ? LevelColors.dark : LevelColors.light;
      const volt = Color(0xFFC6F432);
      final forbidden = {volt, c.par, c.error, if (c.isDark) c.chartBarToday};
      final painted = <Color>{
        ...t.widgetList<ColoredBox>(find.byType(ColoredBox)).map((w) => w.color),
        ...t.widgetList<Container>(find.byType(Container)).map((w) {
          final d = w.decoration;
          return w.color ?? (d is BoxDecoration ? d.color : null);
        }).whereType<Color>(),
        ...t.widgetList<TextButton>(find.byType(TextButton))
            .map((w) => w.style?.backgroundColor?.resolve({}))
            .whereType<Color>(),
      };
      expect(painted.intersection(forbidden), isEmpty);
      expect(painted, containsAll({c.macroProtein, c.macroCarbs, c.macroFat}));
    });
  }

  for (final (name, b, locale, scale) in [
    ('dark_en_1.0', Brightness.dark, const Locale('en'), 1.0),
    ('light_ar_2.0', Brightness.light, const Locale('ar'), 2.0),
    ('dark_tr_1.0', Brightness.dark, const Locale('tr'), 1.0),
  ]) {
    testWidgets('golden fuel_summary__$name', (t) async {
      t.view.physicalSize = Size(360 * 2, (scale > 1.35 ? 640 : 300) * 2); // height = content (spec §2.1)
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(harness(
        const Padding(
          padding: EdgeInsetsDirectional.all(16),
          child: FuelScope(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              LvPrivacyLine(),
              SizedBox(height: 12),
              LvMacroSplitBar(protein: 82, carbs: 180, fat: 54),
              SizedBox(height: 8),
              LvMacroLegend(protein: 82, carbs: 180, fat: 54),
            ]),
          ),
        ),
        b: b,
        locale: locale,
        scale: scale,
      ));
      expect(t.takeException(), isNull);
      await expectLater(find.byType(FuelScope), matchesGoldenFile('goldens/fuel_summary__$name.png'));
    });
  }

  // Brand P1-7: the DEV sign-in stub is compile-time only. Release builds are made without
  // --dart-define=DEV_AUTH=true, so the constant is false and the button is never built.
  test('DEV sign-in is off unless explicitly compiled in', () {
    expect(devAuthEnabled, isFalse);
  });

  testWidgets('sign-in screen has no DEV button in a default (release-like) build', (t) async {
    await t.pumpWidget(harness(const SignInScreen()));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('devSignIn')), findsNothing);
    expect(find.text('Continue with Apple'), findsOneWidget);
  });


  // REDESIGN_V1_1 §5 / Brand P1-1: the chart shows the locale's calendar week.
  test('week starts Monday (TR) or Sunday (EN US) in the current calendar week', () {
    final thu = DateTime(2026, 11, 26);
    expect(weekStart(thu, 1), DateTime(2026, 11, 23));
    expect(weekStart(thu, 0), DateTime(2026, 11, 22));
    expect(weekStart(DateTime(2026, 11, 22), 1), DateTime(2026, 11, 16));
  });

  // Amber is par-only (D-036): the 4-week average is never a par line; par wins when both exist.
  test('chart reference: par ÷ 7 when par exists, else dashed average with ≥ 7 days', () {
    final withPar = weekReference({'steps_par_week': 55800, 'typical_daily_steps': 9000, 'steps_history_days': 24})!;
    expect(withPar.kind, WeekReferenceKind.par);
    expect(withPar.value, closeTo(7971.4, 0.1));
    final avg = weekReference({'steps_par_week': null, 'typical_daily_steps': 9000, 'steps_history_days': 10})!;
    expect(avg.kind, WeekReferenceKind.average);
    expect(weekReference({'steps_par_week': null, 'typical_daily_steps': 9000, 'steps_history_days': 6}), isNull);
  });

  List<Color> paintedColors(WidgetTester t) => [
    ...t.widgetList<ColoredBox>(find.byType(ColoredBox)).map((w) => w.color),
    ...t.widgetList<DecoratedBox>(find.byType(DecoratedBox)).map((w) {
      final d = w.decoration;
      return d is BoxDecoration ? d.color : null;
    }).whereType<Color>(),
    ...t.widgetList<Container>(find.byType(Container)).map((w) {
      final d = w.decoration;
      return w.color ?? (d is BoxDecoration ? d.color : null);
    }).whereType<Color>(),
  ];

  WeekDayValue day(int i, double v) => WeekDayValue(
    date: DateTime(2026, 11, 23 + i),
    value: v,
    isToday: i == 3,
    isFuture: i > 3,
  );

  testWidgets('week chart paints amber only for a par reference; today uses the today-bar role', (t) async {
    final days = [for (var i = 0; i < 7; i++) day(i, i == 2 ? 0 : 8000)];
    await t.pumpWidget(harness(LvWeekChart(
      days: days,
      semanticFor: (d) => '${d.value}',
      reference: const WeekReference(WeekReferenceKind.average, 9000),
    )));
    expect(paintedColors(t), isNot(contains(LevelColors.light.par)));
    expect(paintedColors(t), contains(LevelColors.light.chartBarToday));
    expect(paintedColors(t), isNot(contains(const Color(0xFFC6F432)))); // volt never on white
    expect(find.text('Rest'), findsOneWidget); // past zero day
    await t.pumpWidget(harness(LvWeekChart(
      days: days,
      semanticFor: (d) => '${d.value}',
      reference: const WeekReference(WeekReferenceKind.par, 7971),
    )));
    expect(paintedColors(t), contains(LevelColors.light.par));
    expect(t.takeException(), isNull);
  });

  testWidgets('par hero: amber line with a par, none while calibrating', (t) async {
    await t.pumpWidget(harness(const LvParHero(
      state: LvParHeroState.par, percentText: '54%', fraction: .54, progressText: '30,300 of 55,800 steps',
      daysLeft: 3, activeDays: 4,
    )));
    // D-075 Pist: the par is the amber finish line painted on the lap.
    final lap = t.widget<LvLapTrack>(find.byType(LvLapTrack));
    // Pist light is mono: the finish line is #A87400 (light par), no ink block.
    expect(lap.par, LevelColors.light.par);
    expect(lap.fraction, .54);
    await t.pumpWidget(harness(const LvParHero(state: LvParHeroState.calibrating, calibrationDone: 2, calibrationDaysLeft: 9)));
    expect(find.byType(LvLapTrack), findsNothing);
    expect(paintedColors(t), isNot(contains(LevelColors.light.par)));
    expect(find.text('Your par is on its way'), findsOneWidget);
  });

  testWidgets('stat strip and legend stack above 1.35× text without overflow', (t) async {
    await t.pumpWidget(harness(
      const SingleChildScrollView(child: Column(children: [
        LvStatStrip(stats: [LvStat(value: '5,200', label: 'Steps today'), LvStat(value: '30', unit: 'min', label: 'Active minutes'), LvStat(value: '1', label: 'Workouts')]),
        LvMacroLegend(protein: 82, carbs: 180, fat: 54),
      ])),
      scale: 2,
    ));
    expect(t.takeException(), isNull);
    expect(find.byType(VerticalDivider), findsNothing);
  });

  // R2-4 / R4-1: one digit setting for dates and numbers; Western by default, Eastern when chosen.
  test('one digit setting drives every number and date format', () {
    final day = DateTime(2026, 11, 26);
    final easternDigit = RegExp('[\u0660-\u0669]');
    expect(digitStyle, DigitStyle.western);
    expect(easternDigit.hasMatch(appDigits(DateFormat.MMMMEEEEd('ar')).format(day)), isFalse);
    expect(easternDigit.hasMatch(appDecimal('ar').format(41912)), isFalse);
    digitStyle = DigitStyle.eastern;
    addTearDown(() => digitStyle = DigitStyle.western);
    expect(easternDigit.hasMatch(appDigits(DateFormat.MMMMEEEEd('ar')).format(day)), isTrue);
    expect(easternDigit.hasMatch(appDecimal('ar').format(41912)), isTrue);
    expect(appDecimal('tr').format(41912), '41.912'); // other locales unchanged
  });

  // R2-5: values inside RTL sentences are LTR-isolated, so "41,912 / 55,800" keeps its order.
  testWidgets('golden hero_progress__dark_ar_1.0 (bidi order)', (t) async {
    t.view.physicalSize = const Size(360 * 2, 120 * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(harness(
      Builder(builder: (context) {
        final l = AppLocalizations.of(context);
        return Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Text(
            l.homeHeroProgress(bidi(context, '41,912'), bidi(context, '55,800 steps')),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        );
      }),
      b: Brightness.dark,
      locale: const Locale('ar'),
    ));
    final text = t.widget<Text>(find.byType(Text)).data!;
    expect(text, contains('\u206641,912\u2069'));
    await expectLater(find.byType(Padding).first, matchesGoldenFile('goldens/hero_progress__dark_ar_1.0.png'));
  });

  // R2-2: screen titles clamp at 1.6× and never break inside a word at AX5.
  testWidgets('Fuel title at AX5 stays on one line', (t) async {
    await t.pumpWidget(harness(
      MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.6,
        child: Builder(builder: (c) => Text('Beslenme', style: Theme.of(c).textTheme.headlineMedium)),
      ),
      locale: const Locale('tr'),
      scale: 3.1,
    ));
    // One line: D-075 titles are Big Shoulders at 1.35× the old size with line height 1.0.
    expect(t.getSize(find.text('Beslenme')).height, lessThan(30 * 1.35 * 1.6 * 1.3));
  });

  // S-015 (R4-1): the digits choice is offered only where it changes something (Arabic);
  // no weight, height or body-goal fields.
  testWidgets('S-015 shows digits only in ar and never asks for body data', (t) async {
    await t.pumpWidget(harness(const AboutScreen(), locale: const Locale('tr')));
    await t.pump();
    await t.pump(const Duration(seconds: 6));
    expect(find.text('Seni tanıyalım'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing); // R7-1: back blocked on 4/7
    expect(find.text('Rakamlar'), findsNothing);
    expect(find.text('Metrik (km, kg)'), findsOneWidget);
    expect(find.textContaining(RegExp('Kilo|Boy|Weight|Height', caseSensitive: false)), findsNothing);
    await t.pumpWidget(harness(const AboutScreen(), locale: const Locale('ar')));
    await t.pump();
    expect(find.text('٠ ١ ٢ ٣'), findsOneWidget);
    await t.pump(const Duration(seconds: 6)); // let the offline /me request time out
    expect(t.takeException(), isNull);
  });

  // S-018: the example bar carries the amber par line (par content), 3 numbered steps, step 7/7.
  testWidgets('S-018 shows the par example and three steps', (t) async {
    t.view.physicalSize = const Size(402 * 3, 1400 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(harness(const ParIntroScreen(), b: Brightness.dark));
    expect(find.bySemanticsLabel('Step 7 of 7'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is LvIcon && w.icon == LvIcons.back), findsOneWidget); // R7-1: back on 5/7–7/7
    for (final n in ['1', '2', '3']) {
      expect(find.text(n), findsOneWidget);
    }
    // Pist §4.3: the par example is the empty lap; its finish line is the amber par.
    expect(find.byWidgetPredicate((w) => w is LvLapTrack && w.par == LevelColors.dark.heroPar), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  // Onboarding routing: no redirect loops, unfinished accounts resume at S-015, done → app.
  test('route guard walks consents → S-015..S-018 → home without loops', () {
    const out = SessionState();
    expect(routeGuard(out, '/home'), '/welcome');
    expect(routeGuard(out, '/sign-in'), isNull);
    const newAcct = SessionState(token: 't', onboardingDone: false);
    expect(routeGuard(newAcct, '/consents'), isNull); // the loop that shipped briefly
    expect(routeGuard(newAcct, '/home'), '/consents');
    const consented = SessionState(token: 't', consentsDone: true, onboardingDone: false);
    expect(routeGuard(consented, '/consents'), '/about');
    for (final r in ['/about', '/activities', '/health-intro', '/par-intro']) {
      expect(routeGuard(consented, r), isNull);
    }
    expect(routeGuard(consented, '/home'), '/about');
    const done = SessionState(token: 't', consentsDone: true);
    expect(routeGuard(done, '/home'), isNull);
    expect(routeGuard(done, '/welcome'), '/home');
    // D-066: an account inside its deletion window only sees S-004 restore after a fresh sign-in.
    final pending = SessionState(token: 't', consentsDone: true, pendingPurge: DateTime(2026, 12, 26));
    expect(routeGuard(pending, '/home'), '/restore');
    expect(routeGuard(pending, '/restore'), isNull);
    expect(routeGuard(pending.copyWith(clearPendingPurge: true), '/restore'), isNull);
    expect(routeGuard(pending.copyWith(clearPendingPurge: true), '/home'), isNull);
    // every redirect target is itself allowed (no ping-pong)
    for (final s in [out, newAcct, consented, done, pending]) {
      for (final r in ['/home', '/welcome', '/consents', '/about', '/par-intro', '/delete', '/restore']) {
        final to = routeGuard(s, r);
        if (to != null) expect(routeGuard(s, to), isNull, reason: '$r → $to');
      }
    }
  });
}


void _noop() {}
