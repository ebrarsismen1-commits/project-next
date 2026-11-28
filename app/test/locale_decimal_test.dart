// Pist review R1 P1-1 / DD-032: decimals follow the locale. Turkish reads "0,0 km", never "0.0 km".
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/api.dart';
import 'package:project_next/core/format.dart';
import 'package:project_next/design_system/arena_components.dart'
    show metricValue;
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/features/track.dart' show LogActivitySheet;
import 'package:project_next/l10n/gen/app_localizations.dart';

class _Api extends Api {
  _Api() : super('t');
  @override
  Future<dynamic> get(String path, [Map<String, dynamic>? q]) async =>
      path == '/track/config' ? {'backdate_hours': 48} : <String, dynamic>{};
}

Future<void> _loadFonts() async {
  for (final (family, files) in [
    ('IBMPlexSans', ['Regular', 'Medium', 'SemiBold', 'Bold']),
    ('IBMPlexMono', ['Regular', 'SemiBold']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('assets/fonts/$family-$f.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }
  final bs = FontLoader('BigShouldersDisplay')
    ..addFont(
      Future.value(
        ByteData.view(
          File('assets/fonts/BigShouldersDisplay-Variable.ttf')
              .readAsBytesSync()
              .buffer,
        ),
      ),
    );
  await bs.load();
}

Widget _sheet(Locale locale) => ProviderScope(
  overrides: [apiProvider.overrideWithValue(_Api())],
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
    theme: levelTheme(Brightness.dark, locale),
    home: const MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: Scaffold(body: LogActivitySheet()),
    ),
  ),
);

void main() {
  setUpAll(_loadFonts);

  test('appDecimal1 uses the locale separator', () {
    expect(appDecimal1('tr').format(0), '0,0');
    expect(appDecimal1('tr').format(12.5), '12,5');
    expect(appDecimal1('en').format(12.5), '12.5');
  });

  test('targets in km follow the locale (tr comma)', () {
    final l = lookupAppLocalizations(const Locale('tr'));
    expect(metricValue(l, 'tr', 'km', 12.5), contains('12,5'));
    expect(metricValue(l, 'tr', 'km', 12.5), isNot(contains('12.5')));
  });

  testWidgets('S-310 log sheet reads "0,0 km" then "0,5 km" in tr (golden)', (
    t,
  ) async {
    t.view.physicalSize = const Size(440 * 2, 1100 * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(_sheet(const Locale('tr')));
    await t.pumpAndSettle();
    expect(find.textContaining('0,0'), findsOneWidget);
    expect(find.textContaining('0.0'), findsNothing);
    await t.tap(find.byTooltip('+').last); // distance + 0.5
    await t.pumpAndSettle();
    expect(find.textContaining('0,5'), findsOneWidget);
    await expectLater(
      find.byType(LogActivitySheet),
      matchesGoldenFile('goldens/log_sheet__dark_tr_1.0.png'),
    );
  });
}
