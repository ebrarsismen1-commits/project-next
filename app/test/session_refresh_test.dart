// T-15 (P0, TestFlight sign-outs): on a 401 the app refreshes once (shared by parallel calls) and retries; it signs
// out only when the refresh itself is rejected; network errors never sign out; app start refreshes an expired
// access token before the first call; sign-out clears both tokens; slow requests show "Connecting…".
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/app.dart' show ConnectingBanner;
import 'package:project_next/core/api.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

String _jwt(Duration fromNow) {
  String b(Map m) =>
      base64Url.encode(utf8.encode(json.encode(m))).replaceAll('=', '');
  final exp = DateTime.now().add(fromNow).millisecondsSinceEpoch ~/ 1000;
  return '${b({'alg': 'HS256'})}.${b({'sub': 'u1', 'exp': exp})}.sig';
}

final _expired = _jwt(const Duration(minutes: -5));
final _fresh = _jwt(const Duration(minutes: 15));

/// The server, in memory: `valid` access tokens pass; one refresh token is current.
class _Server implements HttpClientAdapter {
  _Server({required this.refreshToken});
  String refreshToken;
  final valid = <String>{};
  var refreshCalls = 0;
  var refreshStatus = 200; // 401 = rejected
  var networkDown = false;
  var refreshNetworkDown = false;
  var revoked = false;
  final seen = <String>[];

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    json.encode(body),
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add('${o.method} ${o.path}');
    if (o.path == '/auth/refresh') {
      if (refreshNetworkDown) {
        throw DioException(
          requestOptions: o,
          type: DioExceptionType.connectionTimeout,
        );
      }
      refreshCalls++;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final given = (o.data as Map)['refresh_token'];
      if (refreshStatus != 200 || given != refreshToken) {
        return _json(401, {'code': 'refresh_invalid'});
      }
      final access = _jwt(const Duration(minutes: 15));
      valid.add(access);
      refreshToken = 'rt-${refreshCalls + 1}';
      return _json(200, {
        'access_token': access,
        'refresh_token': refreshToken,
      });
    }
    if (networkDown) {
      throw DioException(
        requestOptions: o,
        type: DioExceptionType.connectionError,
      );
    }
    if (revoked) return _json(401, {'code': 'session_revoked'});
    final auth = (o.headers['Authorization'] as String?)?.substring(7);
    if (auth == null || !valid.contains(auth)) {
      return _json(401, {'code': 'unauthenticated'});
    }
    return _json(200, {'id': 'u1', 'onboarding_done': true, 'path': o.path});
  }

  @override
  void close({bool force = false}) {}
}

const _secure = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, String> keychain;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    keychain = {};
    resetReauthForTest();
    messenger.setMockMethodCallHandler(_secure, (call) async {
      final args = (call.arguments as Map?) ?? {};
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return keychain[key];
        case 'write':
          keychain[key!] = args['value'] as String;
        case 'delete':
          keychain.remove(key);
      }
      return null;
    });
  });
  tearDown(() {
    Api.testAdapter = null;
    messenger.setMockMethodCallHandler(_secure, null);
  });

  /// A container signed in with [access] and refresh token `rt-1`, as after an app restart.
  Future<(ProviderContainer, _Server)> signedIn(
    String access, {
    bool validAccess = false,
  }) async {
    final server = _Server(refreshToken: 'rt-1');
    if (validAccess) server.valid.add(access);
    Api.testAdapter = server;
    keychain
      ..['access_token'] = access
      ..['refresh_token'] = 'rt-1'
      ..['user_id'] = 'u1';
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await c.read(sessionProvider.notifier).restore();
    return (c, server);
  }

  test(
    'app start with an expired access token refreshes before the first call',
    () async {
      final (c, server) = await signedIn(_expired);
      expect(server.refreshCalls, 1);
      expect(server.seen.first, 'POST /auth/refresh');
      expect(server.seen.where((s) => s == 'GET /me'), hasLength(1));
      final s = c.read(sessionProvider);
      expect(s.signedIn, isTrue);
      expect(s.token, isNot(_expired));
      expect(s.refreshToken, 'rt-2');
      expect(keychain['refresh_token'], 'rt-2');
      expect(keychain['access_token'], s.token);
    },
  );

  test('401 → one refresh → the call is retried and succeeds', () async {
    // The token looks valid locally but the server answers 401: the 401 path refreshes.
    final (c, server) = await signedIn(_fresh);
    expect(server.refreshCalls, 1); // restore's /me went through the 401 path
    server.valid.clear(); // and now that access token is refused too
    final r = await c.read(apiProvider).get('/fuel/summary') as Map;
    expect(r['path'], '/fuel/summary');
    expect(server.refreshCalls, 2);
    expect(c.read(sessionProvider).signedIn, isTrue);
    expect(c.read(sessionProvider).refreshToken, 'rt-3');
  });

  test('parallel 401s share a single refresh', () async {
    final (c, server) = await signedIn(_fresh, validAccess: true);
    expect(server.refreshCalls, 0);
    server.valid.clear();
    final api = c.read(apiProvider);
    final results = await Future.wait([
      api.get('/a'),
      api.get('/b'),
      api.get('/c'),
    ]);
    expect(results, hasLength(3));
    expect(server.refreshCalls, 1);
  });

  test('refresh rejected (401) → signed out, both tokens cleared', () async {
    final (c, server) = await signedIn(_fresh, validAccess: true);
    server
      ..valid.clear()
      ..refreshStatus = 401;
    await expectLater(
      c.read(apiProvider).get('/me'),
      throwsA(isA<ApiError>().having((e) => e.status, 'status', 401)),
    );
    expect(c.read(sessionProvider).signedIn, isFalse);
    expect(keychain.containsKey('access_token'), isFalse);
    expect(keychain.containsKey('refresh_token'), isFalse);
  });

  test('a network error keeps the session', () async {
    final (c, server) = await signedIn(_fresh, validAccess: true);
    server.networkDown = true;
    await expectLater(
      c.read(apiProvider).get('/me'),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'network_error')),
    );
    expect(c.read(sessionProvider).signedIn, isTrue);
    expect(keychain['refresh_token'], 'rt-1');
  });

  test('a refresh that times out keeps the session and its token', () async {
    final (c, server) = await signedIn(_fresh, validAccess: true);
    server
      ..valid.clear()
      ..refreshNetworkDown = true;
    await expectLater(
      c.read(apiProvider).get('/me'),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'network_error')),
    );
    expect(c.read(sessionProvider).signedIn, isTrue);
    expect(c.read(sessionProvider).refreshToken, 'rt-1');
    // Back online: the same refresh token still works.
    server.refreshNetworkDown = false;
    expect(await c.read(apiProvider).get('/me'), isA<Map>());
    expect(c.read(sessionProvider).signedIn, isTrue);
  });

  test('app start offline keeps the stored session', () async {
    final server = _Server(refreshToken: 'rt-1')..refreshNetworkDown = true;
    Api.testAdapter = server;
    keychain
      ..['access_token'] = _expired
      ..['refresh_token'] = 'rt-1';
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await c.read(sessionProvider.notifier).restore();
    expect(c.read(sessionProvider).signedIn, isTrue);
    expect(keychain['refresh_token'], 'rt-1');
  });

  test(
    'session_revoked (deletion request, D-066) signs out without a refresh',
    () async {
      final (c, server) = await signedIn(_fresh, validAccess: true);
      server.revoked = true;
      await expectLater(
        c.read(apiProvider).get('/me'),
        throwsA(isA<ApiError>()),
      );
      expect(server.refreshCalls, 0);
      expect(c.read(sessionProvider).signedIn, isFalse);
    },
  );

  test('accessTokenExpired reads exp with a skew', () {
    expect(accessTokenExpired(_expired), isTrue);
    expect(accessTokenExpired(_fresh), isFalse);
    expect(accessTokenExpired(_jwt(const Duration(seconds: 10))), isTrue);
    expect(accessTokenExpired('not-a-jwt'), isTrue);
    expect(accessTokenExpired(null), isTrue);
  });

  for (final (lang, text) in [
    ('en', 'Connecting to the server…'),
    ('tr', 'Sunucuya bağlanılıyor…'),
  ]) {
    testWidgets('a slow request shows the calm connecting banner ($lang)', (
      t,
    ) async {
      await t.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: levelTheme(Brightness.dark, Locale(lang)),
          builder: (context, child) => ConnectingBanner(child: child!),
          home: const Scaffold(body: Text('home')),
        ),
      );
      expect(find.byKey(const Key('connectingBanner')), findsNothing);
      slowRequests.value = 1;
      await t.pump();
      expect(find.text(text), findsOneWidget);
      slowRequests.value = 0;
      await t.pump();
      expect(find.byKey(const Key('connectingBanner')), findsNothing);
      expect(t.takeException(), isNull);
    });
  }
}
