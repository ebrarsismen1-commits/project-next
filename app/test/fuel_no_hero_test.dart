// Pist R2-P1-1 (D-017, P-2 amended): Fuel never has a hero numeral. Every figure on the Fuel screen is at
// data size (≤ pist.stat 34); the day total sits under a kicker; minors get no calorie emphasis at all.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/api.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/design_system/pist_components.dart';
import 'package:project_next/design_system/tokens.g.dart';
import 'package:project_next/features/fuel.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

class _FuelApi extends Api {
  _FuelApi({required this.minor}) : super('t');
  final bool minor;

  @override
  Future<dynamic> get(String path, [Map<String, dynamic>? q]) async {
    final day = (q?['from_date'] ?? q?['date'] ?? '2026-11-28') as String;
    Map<String, dynamic> log(
      String id,
      String meal,
      String food,
      double kcal,
    ) => {
      'id': id,
      'local_date': day,
      'meal': meal,
      'food_id': food,
      'serving_id': '$food-1',
      'quantity': 1.0,
      'grams': 100.0,
      'kcal': kcal,
      'protein': 9.0,
      'carb': 55.0,
      'fat': 5.0,
    };
    return switch (path) {
      '/fuel/summary' => [
        {
          'local_date': day,
          'kcal': 1260.3,
          'protein': 83.8,
          'carb': 159.7,
          'fat': 33.7,
          'entries': 2,
        },
      ],
      '/fuel/logs' => [
        log('a', 'BREAKFAST', 'simit', 300),
        log('b', 'LUNCH', 'lentil', 960.3),
      ],
      '/fuel/foods' => {
        'items': [
          {
            'id': 'simit',
            'name_en': 'Simit',
            'name_tr': 'Simit',
            'servings': [],
          },
          {
            'id': 'lentil',
            'name_en': 'Lentil soup',
            'name_tr': 'Mercimek çorbası',
            'servings': [],
          },
        ],
      },
      '/me' => {'is_minor': minor, 'display_name': 'Deniz'},
      _ => <String, dynamic>{},
    };
  }
}

Widget _app(Api api) => ProviderScope(
  overrides: [apiProvider.overrideWithValue(api)],
  child: MaterialApp(
    locale: const Locale('tr'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: levelTheme(Brightness.dark, const Locale('tr')),
    home: const FuelScreen(),
  ),
);

/// Largest font size of any painted text that contains a digit (the figures; the page title is a word).
double _largestFigure(WidgetTester t) => t
    .renderObjectList<RenderParagraph>(find.byType(RichText))
    .where((p) => RegExp(r'\d').hasMatch(p.text.toPlainText()))
    .map((p) => p.textScaler.scale(_maxSize(p.text)))
    .fold(0.0, (a, b) => a > b ? a : b);

double _maxSize(InlineSpan s) {
  var m = s.style?.fontSize ?? 0;
  s.visitChildren((c) {
    final f = c.style?.fontSize ?? 0;
    if (f > m) m = f;
    return true;
  });
  return m;
}

void main() {
  setUpAll(() async {
    // Real fonts: the default test font (Ahem) is far wider than Plex and would overflow the day strip.
    for (final (family, files) in [
      ('IBMPlexSans', ['Regular', 'Medium', 'SemiBold', 'Bold']),
      ('BigShouldersDisplay', ['Variable']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        final bytes = File('assets/fonts/$family-$f.ttf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
    }
  });

  testWidgets(
    'Fuel: every figure is at most data size (34), the total sits under a kicker',
    (t) async {
      t.view.physicalSize = const Size(440 * 3, 2400 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(_FuelApi(minor: false)));
      await t.pumpAndSettle();
      expect(find.byType(LvDayTotal), findsOneWidget);
      expect(find.text('1.260'), findsOneWidget);
      expect(_largestFigure(t), lessThanOrEqualTo(LevelTypePist.stat.size));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Fuel for minors: no calorie emphasis (a plain row, no stat figure)',
    (t) async {
      t.view.physicalSize = const Size(440 * 3, 2400 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(_app(_FuelApi(minor: true)));
      await t.pumpAndSettle();
      expect(find.byType(LvDayTotal), findsNothing);
      expect(_largestFigure(t), lessThanOrEqualTo(LevelTypePist.rowValue.size));
      expect(t.takeException(), isNull);
    },
  );
}
