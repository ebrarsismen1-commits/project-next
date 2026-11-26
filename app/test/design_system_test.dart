// Core component tests + goldens (FLUTTER_COMPONENT_SPECS §2). Fonts are loaded for real (no Ahem).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/api.dart' show devAuthEnabled;
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/design_system/tokens.g.dart';
import 'package:project_next/design_system/widgets.dart';
import 'package:project_next/features/onboarding.dart';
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
    expect(LevelColors.light.brandPrimary, const Color(0xFF0F6B4F));
    expect(LevelColors.dark.par, const Color(0xFFFFC233));
    expect(LevelColors.light.crew.length, 6);
  });

  testWidgets('disabled button shows its reason (spec §3.2)', (t) async {
    await t.pumpWidget(harness(const LvButton.primary(label: 'Continue', disabledReason: 'Choose month and year')));
    expect(find.text('Choose month and year'), findsOneWidget);
    final btn = t.widget<FilledButton>(find.byType(FilledButton));
    expect(btn.onPressed, isNull);
  });

  testWidgets('age gate has no default and Continue stays disabled until both are set (S-011)', (t) async {
    await t.pumpWidget(harness(const AgeGateScreen()));
    await t.pumpAndSettle();
    expect(find.text('Choose month and year'), findsOneWidget);
    final cont = find.descendant(of: find.byKey(const Key('ageContinue')), matching: find.byType(FilledButton));
    expect(t.widget<FilledButton>(cont).onPressed, isNull);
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

  testWidgets('Fuel widgets never paint par, brand or error colours (spec §2.3 rule 7)', (t) async {
    await t.pumpWidget(harness(const Column(children: [
      LvMacroSplitBar(protein: 82, carbs: 180, fat: 54),
      LvMacroLegend(protein: 82, carbs: 180, fat: 54),
      LvPrivacyLine(),
    ])));
    final c = LevelColors.light;
    final forbidden = {c.par, c.brandPrimary, c.error};
    final painted = <Color>{
      ...t.widgetList<ColoredBox>(find.byType(ColoredBox)).map((w) => w.color),
      ...t.widgetList<Container>(find.byType(Container)).map((w) => w.color).whereType<Color>(),
    };
    expect(painted.intersection(forbidden), isEmpty);
    expect(painted, containsAll({c.macroProtein, c.macroCarbs, c.macroFat}));
  });

  for (final (name, b, locale, scale) in [
    ('light_en_1.0', Brightness.light, const Locale('en'), 1.0),
    ('dark_ar_2.0', Brightness.dark, const Locale('ar'), 2.0),
    ('light_tr_1.0', Brightness.light, const Locale('tr'), 1.0),
  ]) {
    testWidgets('golden fuel_summary__$name', (t) async {
      t.view.physicalSize = const Size(360 * 2, 420 * 2); // height = content (spec §2.1)
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(harness(
        const Padding(
          padding: EdgeInsetsDirectional.all(16),
          child: LvCard(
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
      await expectLater(find.byType(LvCard), matchesGoldenFile('goldens/fuel_summary__$name.png'));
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

}
