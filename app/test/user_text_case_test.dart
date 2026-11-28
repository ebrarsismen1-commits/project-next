// Governance rule: locale uppercasing is for our own labels only. User-entered text (challenge, crew and person
// names) is shown as typed, so a Turkish locale never turns "Mixed-sport week" into "MİXED-SPORT WEEK".
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/features/home.dart' show greetingLabel;
import 'package:project_next/design_system/widgets.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

Widget _app(Widget child, Locale locale) => MaterialApp(
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  theme: levelTheme(Brightness.dark, locale),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('our own labels are uppercased for the locale', (t) async {
    await t.pumpWidget(_app(const LvPageTitle('Takip'), const Locale('tr')));
    expect(find.text('TAKİP'), findsOneWidget);
  });

  testWidgets('a user-entered name in a page title is shown as typed', (t) async {
    await t.pumpWidget(
      _app(const LvPageTitle('Mixed-sport week', asTyped: ['Mixed-sport week']), const Locale('tr')),
    );
    expect(find.text('Mixed-sport week'), findsOneWidget);
    expect(find.textContaining('İ'), findsNothing);
  });

  testWidgets('a greeting uppercases the label but keeps the person name as typed', (t) async {
    await t.pumpWidget(_app(const LvPageTitle('İyi akşamlar, deniz', asTyped: ['deniz']), const Locale('tr')));
    expect(find.text('İYİ AKŞAMLAR, deniz'), findsOneWidget);
  });

  testWidgets('kickers keep user-entered text as typed too', (t) async {
    await t.pumpWidget(_app(const LvKicker('Sabah ekibi', asTyped: ['Sabah ekibi']), const Locale('tr')));
    expect(find.text('Sabah ekibi'), findsOneWidget);
    await t.pumpWidget(_app(const LvKicker('Bu hafta'), const Locale('tr')));
    expect(find.text('BU HAFTA'), findsOneWidget);
  });

  test('two-line Home greeting: the label has no name in it (PIST_SPECS P-3)', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(greetingLabel(tr, DateTime(2026, 11, 29, 20)), 'İyi akşamlar');
    expect(greetingLabel(en, DateTime(2026, 11, 29, 8)), 'Good morning');
    expect(greetingLabel(en, DateTime(2026, 11, 29, 14)), 'Good afternoon');
  });

  test('screens pass challenge, crew and person names as asTyped', () {
    final challenge = File('lib/features/challenge.dart').readAsStringSync();
    final crew = File('lib/features/crew.dart').readAsStringSync();
    final home = File('lib/features/home.dart').readAsStringSync();
    expect(RegExp(r"LvPageTitle\(\s*c\['name'\] as String,\s*asTyped:").hasMatch(challenge), isTrue);
    expect(RegExp(r"LvPageTitle\(\s*crew\['name'\] as String,\s*asTyped:").hasMatch(crew), isTrue);
    expect(home, contains('asTyped: [name]'));
    final header = File('lib/design_system/level_components.dart').readAsStringSync();
    expect(RegExp(r'LvPageTitle\(\s*name,\s*asTyped: \[name\]').hasMatch(header), isTrue);
  });
}
