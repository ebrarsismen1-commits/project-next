// D-079 (US launch), governance B-2/B-3 and imperial end to end: a "United States" region at S-010, imperial
// preselected at S-015 for a US account, and Track's GPS rows in miles when the unit setting is imperial.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/format.dart' show unitsImperial;
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/features/onboarding.dart' show RegionScreen;
import 'package:project_next/features/onboarding_profile.dart' show initialUnits;
import 'package:project_next/features/track.dart' show gpsDistance;
import 'package:project_next/features/record.dart' show gpsUnits;
import 'package:project_next/l10n/gen/app_localizations.dart';

void main() {
  group('S-015 units preselect', () {
    test('a US account in onboarding starts on imperial', () {
      expect(initialUnits({'data_region': 'US', 'units': 'metric', 'onboarding_done': false}), 'imperial');
    });
    test('other regions keep the stored unit', () {
      expect(initialUnits({'data_region': 'TR', 'units': 'metric', 'onboarding_done': false}), 'metric');
      expect(initialUnits({'data_region': 'EU', 'units': 'imperial', 'onboarding_done': false}), 'imperial');
    });
    test('after onboarding the saved choice wins, also for US', () {
      expect(initialUnits({'data_region': 'US', 'units': 'metric', 'onboarding_done': true}), 'metric');
    });
  });

  group('Track GPS rows', () {
    final run = {'source': 'APP:gps', 'activity_type': 'running', 'distance_m': 5000};
    test('metric: km with two decimals', () {
      expect(gpsDistance(run, 'en'), '5.00');
    });
    test('imperial: miles', () {
      unitsImperial = true;
      addTearDown(() => unitsImperial = false);
      expect(gpsDistance(run, 'en'), '3.11'); // 5000 m / 1609.344
      expect(gpsDistance(run, 'tr'), '3,11');
    });
    test('non-GPS rows keep minutes', () {
      expect(gpsDistance({...run, 'source': 'DEVICE:healthkit'}, 'en'), isNull);
    });
  });

  group('GPS unit labels come from the copy (Brand P2)', () {
    test('imperial: en mi, /mi, mph; tr mil, /mil, mil/sa', () {
      unitsImperial = true;
      addTearDown(() => unitsImperial = false);
      final en = gpsUnits(lookupAppLocalizations(const Locale('en')));
      expect((en.dist, en.pace, en.speed), ('mi', '/mi', 'mph'));
      final tr = gpsUnits(lookupAppLocalizations(const Locale('tr')));
      expect((tr.dist, tr.pace, tr.speed), ('mil', '/mil', 'mil/sa'));
    });
    test('metric: en km, /km, km/h; tr km/sa; ar without bidi isolates', () {
      final en = gpsUnits(lookupAppLocalizations(const Locale('en')));
      expect((en.dist, en.pace, en.speed), ('km', '/km', 'km/h'));
      expect(gpsUnits(lookupAppLocalizations(const Locale('tr'))).speed, 'km/sa');
      final ar = gpsUnits(lookupAppLocalizations(const Locale('ar')));
      expect((ar.dist, ar.pace, ar.speed), ('km', '/km', 'km/h'));
    });
  });

  for (final lang in ['en', 'tr']) {
    testWidgets('S-010 offers United States ($lang)', (t) async {
      await t.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(lang),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: levelTheme(Brightness.dark, Locale(lang)),
            home: const RegionScreen(),
          ),
        ),
      );
      await t.pump();
      expect(find.byKey(const Key('region-US')), findsOneWidget);
      expect(find.text(lang == 'tr' ? 'Amerika Birleşik Devletleri' : 'United States'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
