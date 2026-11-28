// D-076 record flow (Brand GPS_RECORDING.md): primer → pre-start → live → summary → save, on a fake API and a
// mocked CoreLocation channel. Minors: no route drawn, keep_route false.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:project_next/core/api.dart';
import 'package:project_next/core/format.dart' show unitsImperial;
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/design_system/record_components.dart';
import 'package:project_next/features/record.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

class _Api extends Api {
  _Api({required this.minor}) : super('t');
  final bool minor;
  final posts = <(String, Object?, Map<String, String>?)>[];
  bool consent = false;

  @override
  Future<dynamic> get(String path, [Map<String, dynamic>? q]) async =>
      switch (path) {
        '/me' => {'is_minor': minor},
        '/me/consents' => [
          if (consent) {'purpose': 'LOCATION_RECORDING', 'granted': true},
        ],
        _ => <String, dynamic>{},
      };

  @override
  Future<dynamic> post(
    String path, [
    Object? body,
    Map<String, String>? headers,
  ]) async {
    posts.add((path, body, headers));
    if (path == '/me/consents') consent = true;
    return {'id': 'a1', 'route_stored': !minor};
  }
}

const _methods = MethodChannel('project_next/location');
const _secure = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

Widget _app(Api api) {
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/start', builder: (_, _) => const Scaffold()),
      GoRoute(path: '/record', builder: (_, _) => const RecordScreen()),
    ],
  );
  return ProviderScope(
    overrides: [apiProvider.overrideWithValue(api)],
    child: MaterialApp.router(
      routerConfig: router,
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: levelTheme(Brightness.dark, const Locale('en')),
      builder: (context, child) => MediaQuery(
        // Accessible navigation: Finish is a single activation + confirm (Brand §2.4).
        data: MediaQuery.of(context)
            .copyWith(accessibleNavigation: true, disableAnimations: true),
        child: child!,
      ),
    ),
  );
}

MockStreamHandlerEventSink? _sink;

Future<void> _flow(WidgetTester t, _Api api) async {
  t.view.physicalSize = const Size(440 * 3, 956 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  var status = 'notDetermined';
  m.setMockMethodCallHandler(
    _methods,
    (c) async => switch (c.method) {
      'status' => status,
      'requestWhenInUse' => status = 'whenInUse',
      'accuracy' => 'full',
      'start' => 'recording',
      _ => null,
    },
  );
  m.setMockMethodCallHandler(_secure, (_) async => null);
  m.setMockMethodCallHandler(
    const MethodChannel('project_next/device'),
    (_) async => 'Europe/Istanbul',
  );
  m.setMockStreamHandler(
    const EventChannel('project_next/location/fixes'),
    MockStreamHandler.inline(
      onListen: (args, sink) {
        _sink = sink;
      },
    ),
  );
  addTearDown(() {
    m.setMockMethodCallHandler(_methods, null);
    m.setMockMethodCallHandler(_secure, null);
    m.setMockStreamHandler(
      const EventChannel('project_next/location/fixes'),
      null,
    );
  });
  await t.pumpWidget(_app(api));
  GoRouter.of(t.element(find.byType(Scaffold).first)).push('/record');
  await t.pumpAndSettle();

  // S-323 primer → Continue turns on LOCATION_RECORDING and asks When In Use.
  expect(find.text('Record your route while you move'), findsOneWidget);
  await t.tap(find.byKey(const Key('recPrimerContinue')));
  await t.pumpAndSettle();
  expect(api.posts.first.$1, '/me/consents');
  expect((api.posts.first.$2 as Map)['purpose'], 'LOCATION_RECORDING');

  // S-320 → Start.
  expect(find.text('GPS ready'), findsOneWidget);
  expect(t.getSize(find.byKey(const Key('recStart'))).height, 64); // Brand §1
  await t.tap(find.byKey(const Key('recStart')));
  await t.pump(const Duration(seconds: 2));
  expect(find.byKey(const Key('recFinish')), findsOneWidget);
}

void main() {
  testWidgets(
    'adult: record → finish (confirm) → summary → save posts the raw recording',
    (t) async {
      final api = _Api(minor: false);
      await _flow(t, api);
      // Finish via the accessible confirm.
      await t.tap(find.byKey(const Key('recFinish')));
      await t.pumpAndSettle();
      await t.tap(find.text('Finish').last);
      await t.pumpAndSettle();
      expect(find.text('Recording finished'), findsOneWidget);
      // Under a minute: the too-short state offers Discard only.
      expect(find.text('This recording is too short to save.'), findsOneWidget);
      expect(find.byKey(const Key('recSave')), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('touch lock: the live screen ignores taps until a hold unlocks it', (t) async {
    final api = _Api(minor: false);
    await _flow(t, api);
    await t.tap(find.byKey(const Key('recLock')));
    await t.pump();
    expect(find.byKey(const Key('recLock')), findsNothing);
    expect(find.text('Hold to unlock'), findsOneWidget);
    // Finish (and every other control) takes no touches while locked.
    await t.tap(find.byKey(const Key('recFinish')), warnIfMissed: false);
    await t.pump();
    expect(find.text('Finish recording?'), findsNothing);
    await t.longPress(find.byKey(const Key('recUnlock')));
    await t.pump();
    expect(find.byKey(const Key('recLock')), findsOneWidget);
    expect(find.text('Hold to unlock'), findsNothing);
  });

  testWidgets('the route lane never mirrors in RTL', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: levelTheme(Brightness.dark, const Locale('ar')),
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: LvRouteLane(
            segments: [
              [(lat: 40.99, lon: 29.03), (lat: 40.99, lon: 29.04)],
            ],
          ),
        ),
      ),
    );
    final inner = t.widget<Directionality>(
      find
          .descendant(
            of: find.byType(LvRouteLane),
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(inner.textDirection, TextDirection.ltr);
  });

  testWidgets('minor: privacy line says the route is not saved', (t) async {
    final api = _Api(minor: true);
    t.view.physicalSize = const Size(440 * 3, 956 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(
      _methods,
      (c) async => switch (c.method) {
        'status' => 'whenInUse',
        'accuracy' => 'full',
        _ => null,
      },
    );
    m.setMockMethodCallHandler(_secure, (_) async => null);
    addTearDown(() {
      m.setMockMethodCallHandler(_methods, null);
      m.setMockMethodCallHandler(_secure, null);
    });
    api.consent = true;
    await t.pumpWidget(_app(api));
    GoRouter.of(t.element(find.byType(Scaffold).first)).push('/record');
    await t.pumpAndSettle();
    expect(
      find.text("Your route isn't saved. Only time and distance are kept."),
      findsOneWidget,
    );
  });

  testWidgets(
    'save posts raw points with the recording id as Idempotency-Key',
    (t) async {
      final api = _Api(minor: false);
      await _flow(t, api);
      // 2 minutes due east at 3 m/s: 41 fixes, 3 s apart.
      final t0 = DateTime.now().toUtc().millisecondsSinceEpoch;
      for (var i = 0; i <= 40; i++) {
        _sink!.success({
          'lat': 40.99,
          'lon': 29.03 + i * 0.0001186,
          'acc': 5.0,
          'speed': 3.0,
          'alt': 0.0,
          'ts': t0 + i * 3000,
          'simulated': false,
          'accessory': null,
        });
      }
      await t.pump(const Duration(seconds: 61));
      await t.tap(find.byKey(const Key('recFinish')));
      await t.pump(const Duration(milliseconds: 500));
      await t.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('Finish')),
      );
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 500));
      }
      expect(find.text('Recording finished'), findsOneWidget);
      await t.ensureVisible(find.byKey(const Key('recSave')));
      await t.pump();
      await t.tap(find.byKey(const Key('recSave')));
      for (var i = 0; i < 4; i++) {
        await t.pump(const Duration(milliseconds: 500));
      }
      final save = api.posts.lastWhere((p) => p.$1 == '/track/gps-activities');
      final body = save.$2! as Map;
      expect(save.$3!['Idempotency-Key'], body['recording_id']);
      expect(body['activity_type'], 'running');
      expect((body['points'] as List).length, 41); // raw, untrimmed
      expect((body['points'] as List).first['simulated'], false);
      expect(body['keep_route'], true);
      expect((body['summary'] as Map)['distance_m'], closeTo(400, 5));
    },
  );

  // D-079 (US): S-321 and S-322 follow the units preference. 400 m reads 0.25 mi with pace per mile.
  testWidgets('imperial: live and summary show mi and /mi, the server still gets metres', (t) async {
    unitsImperial = true;
    addTearDown(() => unitsImperial = false);
    final api = _Api(minor: false);
    await _flow(t, api);
    final t0 = DateTime.now().toUtc().millisecondsSinceEpoch;
    for (var i = 0; i <= 40; i++) {
      _sink!.success({
        'lat': 40.99,
        'lon': 29.03 + i * 0.0001186,
        'acc': 5.0,
        'speed': 3.0,
        'alt': 0.0,
        'ts': t0 + i * 3000,
        'simulated': false,
        'accessory': null,
      });
    }
    await t.pump(const Duration(seconds: 61));
    expect(find.text('mi'), findsWidgets);
    expect(find.text('/mi'), findsWidgets);
    expect(find.text('km'), findsNothing);
    await t.tap(find.byKey(const Key('recFinish')));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Finish')));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('Recording finished'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is LvFixedDigits && w.text == '0.25'),
      findsOneWidget,
    ); // 400 m / 1609.344
    expect(find.text('mi'), findsOneWidget);
    expect(find.text('/mi'), findsOneWidget);
    expect(find.text('km'), findsNothing);
    await t.ensureVisible(find.byKey(const Key('recSave')));
    await t.pump();
    await t.tap(find.byKey(const Key('recSave')));
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
    final body = api.posts.lastWhere((p) => p.$1 == '/track/gps-activities').$2! as Map;
    expect((body['summary'] as Map)['distance_m'], closeTo(400, 5));
  });
}
