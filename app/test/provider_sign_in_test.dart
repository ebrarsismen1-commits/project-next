// T-3 / ADR-0006: Sign in with Apple / Google on the client, against local doubles (a mocked native channel
// and a fake API). No provider account is involved.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/api.dart';
import 'package:project_next/core/auth_providers.dart';

class _Api extends Api {
  _Api() : super(null);
  final posts = <(String, Object?)>[];
  int nonces = 0;
  ApiError? failSignIn;

  @override
  Future<dynamic> post(String path, [Object? body, Map<String, String>? headers]) async {
    posts.add((path, body));
    if (path == '/auth/nonce') return {'nonce': 'raw-${++nonces}', 'expires_in': 600};
    if (failSignIn != null && path.startsWith('/auth/')) throw failSignIn!;
    return {'access_token': 'tok', 'created': true};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('project_next/auth');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (c) async {
      calls.add(c);
      final args = c.arguments as Map;
      if (args['provider'] == 'google' && args['simulateCancel'] == true) {
        throw PlatformException(code: 'cancelled');
      }
      return {'id_token': 'idtok-${args['provider']}-${args['nonce']}'};
    });
  });

  test('off by default: no provider is enabled without its build define', () {
    expect(authAppleEnabled, isFalse);
    expect(authGoogleEnabled, isFalse);
  });

  test('sign-in: server nonce → native sheet with that nonce → POST /auth/{provider}', () async {
    final api = _Api();
    final r = await providerSignIn(api, const AuthChannel(), 'apple', {'birth_year_month': '1990-01'});
    expect(r['access_token'], 'tok');
    expect(calls.single.method, 'signIn');
    expect((calls.single.arguments as Map)['provider'], 'apple');
    expect((calls.single.arguments as Map)['nonce'], 'raw-1'); // native hashes it (SHA-256) for the provider
    expect(api.posts.map((p) => p.$1), ['/auth/nonce', '/auth/apple']);
    final body = api.posts.last.$2 as Map;
    expect(body['id_token'], 'idtok-apple-raw-1');
    expect(body['nonce'], 'raw-1');
    expect(body['birth_year_month'], '1990-01');
  });

  test('a new account surfaces age_gate_required so the app can ask for birth month first', () async {
    final api = _Api()..failSignIn = ApiError(422, 'age_gate_required');
    await expectLater(
      providerSignIn(api, const AuthChannel(), 'google'),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'age_gate_required')),
    );
    expect(pendingSignInProvider, 'google'); // the age gate continues with the same provider
  });

  test('cancelling the native sheet is not an error screen', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (c) async => throw PlatformException(code: 'cancelled'),
    );
    await expectLater(
      providerSignIn(_Api(), const AuthChannel(), 'apple'),
      throwsA(isA<ProviderSignInCancelled>()),
    );
  });

  test('deletion re-auth: a fresh credential (provider, id_token, nonce), never a stored subject', () async {
    final api = _Api();
    final c = await providerCredential(api, const AuthChannel(), 'apple');
    expect(c, {'provider': 'apple', 'id_token': 'idtok-apple-raw-1', 'nonce': 'raw-1'});
  });
}
