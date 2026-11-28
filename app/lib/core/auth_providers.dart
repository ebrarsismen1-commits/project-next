// T-3 / ADR-0006: Sign in with Apple and Google. Off until the Founder's Apple Developer / Google Cloud setup
// exists (RELEASE_READINESS F-1, F-5); then a build turns each on with its define:
//   --dart-define=AUTH_APPLE=true
//   --dart-define=AUTH_GOOGLE=true --dart-define=GOOGLE_IOS_CLIENT_ID=<id>.apps.googleusercontent.com
// The native side (ios/Runner/AppDelegate.swift, AuthBridge) shows the system sheet and returns the provider's
// ID token; the server verifies it (signature, audience, our single-use nonce) and issues our own session.
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api.dart';

const authAppleEnabled = bool.fromEnvironment('AUTH_APPLE');
const authGoogleEnabled = bool.fromEnvironment('AUTH_GOOGLE');
const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

/// The user closed the Apple / Google sheet: not an error to show.
class ProviderSignInCancelled implements Exception {}

/// The provider the current sign-in attempt used. A new account answers `age_gate_required`; the age gate
/// (S-011) then signs in again with this provider and the birth month.
String? pendingSignInProvider;

const _storage = FlutterSecureStorage();
const _providerKey = 'auth_provider';

class AuthChannel {
  const AuthChannel();
  static const _ch = MethodChannel('project_next/auth');

  /// Shows the provider's sheet. The raw nonce goes to native code, which sends SHA-256(nonce) to the
  /// provider; the ID token carries that hash back for the server to match.
  Future<String> idToken(String provider, String rawNonce) async {
    try {
      final r = await _ch.invokeMapMethod<String, Object?>('signIn', {
        'provider': provider,
        'nonce': rawNonce,
        if (provider == 'google') 'clientId': googleIosClientId,
      });
      final token = r?['id_token'];
      if (token is! String || token.isEmpty) throw ProviderSignInCancelled();
      return token;
    } on PlatformException catch (e) {
      if (e.code == 'cancelled') throw ProviderSignInCancelled();
      rethrow;
    }
  }
}

/// A fresh provider credential: our nonce, then the provider's ID token for it.
Future<Map<String, String>> providerCredential(
  Api api,
  AuthChannel channel,
  String provider,
) async {
  final n = (await api.post('/auth/nonce', const {}))['nonce'] as String;
  final token = await channel.idToken(provider, n);
  return {'provider': provider, 'id_token': token, 'nonce': n};
}

/// Sign in (or, with `birth_year_month` etc. in [extra], create the account). Throws [ApiError]
/// `age_gate_required` for a new user, [ProviderSignInCancelled] when the sheet is closed.
Future<Map<String, dynamic>> providerSignIn(
  Api api,
  AuthChannel channel,
  String provider, [
  Map<String, dynamic> extra = const {},
]) async {
  pendingSignInProvider = provider;
  final c = await providerCredential(api, channel, provider);
  final r = (await api.post('/auth/$provider', {
    'id_token': c['id_token'],
    'nonce': c['nonce'],
    ...extra,
  })) as Map<String, dynamic>;
  pendingSignInProvider = null;
  try {
    await _storage.write(key: _providerKey, value: provider);
  } catch (_) {}
  return r;
}

/// The provider this phone last signed in with (for deletion re-authentication), or null.
Future<String?> lastSignInProvider() async {
  try {
    return await _storage.read(key: _providerKey);
  } catch (_) {
    return null;
  }
}
