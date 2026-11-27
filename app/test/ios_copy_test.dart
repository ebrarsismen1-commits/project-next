// D-071: v1 is iOS only, so no iOS-rendered string may mention Health Connect (Brand + governance, Phase 5).
// `{platform}` copy is filled by healthPlatformName(); Android-only keys stay unreachable from lib/.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/format.dart';
import 'package:project_next/design_system/level_components.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/features/onboarding.dart' show ConsentScreen;
import 'package:project_next/features/profile.dart' show DeleteAccountScreen;
import 'package:project_next/l10n/gen/app_localizations.dart';

const _hc = 'Health Connect';

/// Android-only copy (Brand): reachable only behind an Android gate, which v1 (iOS) does not have.
bool _androidOnly(String key) =>
    key.startsWith('hc') ||
    key.startsWith('healthResultAndroid') ||
    key == 'sourceHealthConnect' ||
    key == 'disconnectHowToRemoveAndroid';

Widget _app(Widget child, Locale locale) => ProviderScope(
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: levelTheme(Brightness.dark, locale),
    home: child,
  ),
);

void main() {
  for (final lang in ['en', 'tr']) {
    test(
      '$lang: no shipped string names Health Connect once {platform} is filled for iOS',
      () {
        final l = lookupAppLocalizations(Locale(lang));
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        final platform = healthPlatformName(l);
        debugDefaultTargetPlatformOverride = null;
        expect(platform, 'Apple Health');
        final arb = jsonDecode(
          File('lib/l10n/app_$lang.arb').readAsStringSync(),
        ) as Map<String, dynamic>;
        final offenders = [
          for (final e in arb.entries)
            if (!e.key.startsWith('@') &&
                !_androidOnly(e.key) &&
                e.value is String)
              if ((e.value as String)
                  .replaceAll('{platform}', platform)
                  .contains(_hc))
                e.key,
        ];
        expect(offenders, isEmpty);
      },
    );
  }

  test(
    'Android-only health keys are not reachable from lib/ in the iOS-only v1',
    () {
      final keys =
          (jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
                  as Map<String, dynamic>)
              .keys
              .where((k) => !k.startsWith('@') && _androidOnly(k))
              .toList();
      expect(keys, isNotEmpty);
      final used = <String>[];
      for (final f in Directory(
        'lib',
      ).listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart') || f.path.contains('l10n/gen')) continue;
        final src = f.readAsStringSync();
        for (final k in keys) {
          if (src.contains('l.$k')) used.add('${f.path}: $k');
        }
      }
      // The one gated site: healthPlatformName() returns Health Connect only on TargetPlatform.android.
      expect(used, ['lib/core/format.dart: sourceHealthConnect']);
    },
  );

  test('healthPlatformName follows the platform', () {
    final l = lookupAppLocalizations(const Locale('en'));
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(healthPlatformName(l), _hc);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(healthPlatformName(l), 'Apple Health');
    debugDefaultTargetPlatformOverride = null;
  });

  for (final lang in ['en', 'tr']) {
    final screens = <String, Widget>{
      'S-014 consents': const ConsentScreen(),
      'S-536 delete account': const DeleteAccountScreen(),
      'par hero, not connected': const Scaffold(
        body: LvParHero(state: LvParHeroState.notConnected),
      ),
    };
    for (final s in screens.entries) {
      testWidgets(
        '$lang ${s.key} on iOS says Apple Health, never Health Connect',
        (t) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
          t.view.physicalSize = const Size(390 * 3, 3000 * 3);
          t.view.devicePixelRatio = 3;
          addTearDown(t.view.reset);
          await t.pumpWidget(_app(s.value, Locale(lang)));
          await t.pumpAndSettle();
          expect(find.textContaining(_hc), findsNothing);
          expect(find.textContaining('Apple Health'), findsWidgets);
          debugDefaultTargetPlatformOverride = null;
        },
      );
    }
  }
}
