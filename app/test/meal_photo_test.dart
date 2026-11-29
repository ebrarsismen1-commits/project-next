// D-084 photo meal analysis (T-14): the S-400 entry shows only when the server has the feature on and the account
// is not a minor; review → confirm creates PHOTO_ESTIMATE logs (edited, removed items left out); Cancel creates none.
import 'dart:typed_data';

import 'package:dio/dio.dart' show FormData;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/api.dart';
import 'package:project_next/core/meal_photo.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/features/fuel.dart';
import 'package:project_next/features/fuel_photo.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

const _candidates = [
  {
    'name': 'Lentil soup',
    'food_id': 'lentil-soup',
    'grams': 250.0,
    'kcal': 230.0,
    'protein': 15.0,
    'carb': 35.0,
    'fat': 4.0,
    'confidence': 0.82,
  },
  {
    'name': 'Mixed green salad',
    'food_id': null,
    'grams': 120.0,
    'kcal': 40.0,
    'protein': 2.0,
    'carb': 6.0,
    'fat': 1.5,
    'confidence': 0.51,
  },
  {
    'name': 'Banana',
    'food_id': 'banana',
    'grams': 120.0,
    'kcal': 107.0,
    'protein': 1.3,
    'carb': 27.0,
    'fat': 0.4,
    'confidence': 0.64,
  },
];

class _Api extends Api {
  _Api({this.available = true, this.minor = false}) : super('t');
  final bool available, minor;
  final logs = <Map>[];
  var uploads = 0;

  @override
  Future<dynamic> get(String path, [Map<String, dynamic>? q]) async =>
      switch (path) {
        '/fuel/summary' => [
          {'kcal': 0, 'protein': 0, 'carb': 0, 'fat': 0},
        ],
        '/fuel/logs' => <Map>[],
        '/fuel/foods' => {'items': <Map>[]},
        '/me' => {'is_minor': minor},
        '/me/consents' => [
          {'purpose': 'SENSITIVE_DATA_PROCESSING', 'granted': true},
          {'purpose': 'MEAL_PHOTO_ANALYSIS', 'granted': true},
        ],
        '/fuel/photo-analyses/status' => {
          'enabled': available,
          'available': available && !minor,
        },
        _ => <String, dynamic>{},
      };

  @override
  Future<dynamic> post(
    String path, [
    Object? body,
    Map<String, String>? headers,
  ]) async {
    if (path == '/fuel/photo-analyses') {
      expect(body, isA<FormData>());
      final f = (body as FormData).files.single;
      expect(f.key, 'image');
      expect(f.value.contentType.toString(), 'image/jpeg');
      uploads++;
      return {'candidates': _candidates};
    }
    if (path == '/fuel/logs') logs.add(body as Map);
    return {'id': 'x'};
  }
}

class _Picker implements MealPhotoPicker {
  MealPhotoSource? asked;
  @override
  Future<Uint8List?> pick(MealPhotoSource source) async {
    asked = source;
    return Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]);
  }
}

Widget _app(Api api, Widget home, {MealPhotoPicker? picker}) => ProviderScope(
  overrides: [
    apiProvider.overrideWithValue(api),
    if (picker != null) mealPhotoPickerProvider.overrideWithValue(picker),
  ],
  child: MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: levelTheme(Brightness.dark, const Locale('en')),
    home: home,
  ),
);

bool? reviewResult;

/// Opens the review screen from a host page, so the pop result can be read.
class _Host extends StatelessWidget {
  const _Host();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        onPressed: () async {
          reviewResult = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => PhotoReviewScreen(
                jpeg: Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]),
                meal: 'LUNCH',
                day: DateTime(2026, 11, 29),
              ),
            ),
          );
        },
        child: const Text('open'),
      ),
    ),
  );
}

void _tall(WidgetTester t) {
  t.view.physicalSize = const Size(440 * 3, 2400 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

void main() {
  setUp(() => reviewResult = null);

  group('S-400 entry', () {
    for (final (label, available, minor, shown) in [
      ('feature off', false, false, false),
      ('minor', true, true, false),
      ('on, adult', true, false, true),
    ]) {
      testWidgets('Add from photo: $label', (t) async {
        _tall(t);
        await t.pumpWidget(
          _app(_Api(available: available, minor: minor), const FuelScreen()),
        );
        await t.pumpAndSettle();
        expect(
          find.byKey(const Key('fuelAddFromPhoto')),
          shown ? findsOneWidget : findsNothing,
        );
        expect(t.takeException(), isNull);
      });
    }
  });

  testWidgets('review → confirm logs the edited items as PHOTO_ESTIMATE', (
    t,
  ) async {
    _tall(t);
    final api = _Api();
    await t.pumpWidget(_app(api, const _Host()));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(api.uploads, 1);
    // Every item is labelled as an estimate with its confidence.
    expect(find.textContaining('Estimate · confidence'), findsNWidgets(3));
    expect(find.textContaining('82'), findsOneWidget);
    // Remove the banana, edit the soup's grams and the salad's name.
    await t.tap(find.byKey(const Key('photoRemove_Banana')));
    await t.pump();
    await t.enterText(find.byKey(const Key('photoGrams_Lentil soup')), '300');
    await t.enterText(
      find.byKey(const Key('photoName_Mixed green salad')),
      'Green salad',
    );
    await t.pump();
    await t.tap(find.byKey(const Key('photoConfirm')));
    await t.pumpAndSettle();
    expect(reviewResult, isTrue);
    expect(api.logs, hasLength(2));
    final soup = api.logs.firstWhere((b) => b['food_id'] == 'lentil-soup');
    expect(soup['source'], 'PHOTO_ESTIMATE');
    expect(soup['grams'], 300);
    expect(soup['meal'], 'LUNCH');
    expect(soup['local_date'], '2026-11-29');
    expect(soup.containsKey('kcal'), isFalse); // the server uses the catalogue
    final salad = api.logs.firstWhere((b) => b['food_id'] == null);
    expect(salad['name'], 'Green salad');
    expect(salad['kcal'], 40.0);
    expect(api.logs.any((b) => b['food_id'] == 'banana'), isFalse);
    expect(t.takeException(), isNull);
  });

  testWidgets('cancel logs nothing', (t) async {
    _tall(t);
    final api = _Api();
    await t.pumpWidget(_app(api, const _Host()));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('photoCancel')));
    await t.pumpAndSettle();
    expect(reviewResult, isFalse);
    expect(api.logs, isEmpty);
  });

  testWidgets('removing every item leaves confirm unable to log', (t) async {
    _tall(t);
    final api = _Api();
    await t.pumpWidget(_app(api, const _Host()));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    for (final n in ['Lentil soup', 'Mixed green salad', 'Banana']) {
      await t.tap(find.byKey(Key('photoRemove_$n')));
      await t.pump();
    }
    await t.tap(find.byKey(const Key('photoConfirm')), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(api.logs, isEmpty);
    expect(reviewResult, isNull); // still on the review screen
  });

  testWidgets('S-400 → source sheet → photo → review → confirm', (t) async {
    _tall(t);
    final api = _Api();
    final picker = _Picker();
    await t.pumpWidget(_app(api, const FuelScreen(), picker: picker));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('fuelAddFromPhoto')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('photoLibrary')));
    await t.pumpAndSettle();
    expect(picker.asked, MealPhotoSource.library);
    await t.tap(find.byKey(const Key('photoConfirm')));
    await t.pumpAndSettle();
    expect(api.logs, hasLength(3));
    expect(api.logs.every((b) => b['source'] == 'PHOTO_ESTIMATE'), isTrue);
    expect(t.takeException(), isNull);
  });

  test('an unmatched item scales its nutrients with the edited grams', () {
    final c = PhotoCandidate.fromJson(_candidates[1])..grams = 240;
    final b = c.logBody('2026-11-29', 'DINNER');
    expect(b['kcal'], 80.0);
    expect(b['protein'], 4.0);
    expect(b.containsKey('food_id'), isFalse);
  });
}
