// T-2 (RELEASE_READINESS): build configuration per flavor, from dart-defines only (no secrets in the app).
//   dev:     flutter run --dart-define-from-file=config/dev.json
//   staging: flutter build ipa --dart-define-from-file=config/staging.json
//   prod:    flutter build ipa --dart-define-from-file=config/prod.json
import 'package:flutter/foundation.dart' show kReleaseMode;

enum Flavor { dev, staging, prod }

const _flavorName = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
const _apiOverride = String.fromEnvironment('API_BASE_URL');
const _devAuthDefine = bool.fromEnvironment('DEV_AUTH');

const _localApi = 'http://127.0.0.1:8000/api/v1';

/// DEV-ONLY sign-in stub (ADR-0006 pending provider setup). A compile-time constant: in a release build it is
/// `false`, so every branch guarded by it, including the only call to `/auth/dev`, is removed by the compiler.
const devAuthEnabled = !kReleaseMode && _flavorName == 'dev' && _devAuthDefine;

/// The API every request goes to. A release build without a valid one refuses to start ([checkConfig]).
const apiBaseUrl = _apiOverride != ''
    ? _apiOverride
    : (_flavorName == 'dev' ? _localApi : '');

class AppConfig {
  const AppConfig(this.flavor, this.apiBaseUrl, this.devAuth, this.errors);
  final Flavor flavor;
  final String apiBaseUrl;
  final bool devAuth;

  /// Problem codes; a release build must have none.
  final List<String> errors;
}

/// Pure resolution, so tests can check every combination (the constants above are the compiled values).
AppConfig resolveConfig({
  required String flavor,
  required String apiOverride,
  required bool devAuth,
  required bool release,
}) {
  final errors = <String>[];
  final f = Flavor.values.where((v) => v.name == flavor).firstOrNull;
  if (f == null) errors.add('unknown_flavor');
  final fl = f ?? Flavor.dev;
  final url = apiOverride.isNotEmpty
      ? apiOverride
      : (fl == Flavor.dev ? _localApi : '');
  if (url.isEmpty) {
    errors.add('api_base_url_missing');
  } else if (fl != Flavor.dev && !url.startsWith('https://')) {
    errors.add('api_base_url_insecure');
  }
  if (release && devAuth) errors.add('dev_auth_in_release');
  return AppConfig(fl, url, devAuth && !release && fl == Flavor.dev, errors);
}

/// The compiled configuration.
final AppConfig appConfig = resolveConfig(
  flavor: _flavorName,
  apiOverride: _apiOverride,
  devAuth: _devAuthDefine,
  release: kReleaseMode,
);

/// Called first thing in `main`: a misconfigured release build stops at launch instead of talking to the
/// wrong server.
void checkConfig() {
  if (kReleaseMode && appConfig.errors.isNotEmpty) {
    throw StateError(
      'Invalid release configuration: ${appConfig.errors.join(', ')}',
    );
  }
}
