import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'env.dart';
import 'format.dart';

export 'env.dart' show apiBaseUrl, devAuthEnabled;

/// DEV-ONLY sign-in stub subject (stands in for Apple/Google until ADR-0006 + console setup).
const devSubject = String.fromEnvironment(
  'DEV_SUBJECT',
  defaultValue: 'demo-founder',
);

/// The only call to the DEV stub endpoint. [devAuthEnabled] is a compile-time `false` in release builds, so
/// this body is unreachable there, and the server refuses the stub outside local/test (core/config.py).
Future<Map<String, dynamic>> devSignIn(
  Api api, [
  Map<String, dynamic> extra = const {},
]) async {
  if (!devAuthEnabled) throw StateError('DEV sign-in is not available');
  return (await api.post('/auth/dev', {'subject': devSubject, ...extra}))
      as Map<String, dynamic>;
}

/// Feature flags (Arena and Crews are Phase 4; S-431 stays off until RK-026).
const flagArena = bool.fromEnvironment('FLAG_ARENA');

class ApiError implements Exception {
  ApiError(this.status, this.code);
  final int status;
  final String code;
  @override
  String toString() => 'ApiError($status, $code)';
}

class SessionState {
  const SessionState({
    this.token,
    this.region,
    this.consentsDone = false,
    this.onboardingDone = true,
    this.pendingPurge,
    this.userId,
  });
  final String? token;

  /// Server user id (`/me.id`), kept with the token. Scopes data stored on the phone (D-073 pending logs).
  final String? userId;
  final String? region;
  final bool consentsDone;

  /// S-015 → S-018 finished (server `onboarding_done`). New accounts start false.
  final bool onboardingDone;

  /// Set when the account is inside its 30-day deletion window (D-066): only S-004 restore is shown.
  final DateTime? pendingPurge;
  bool get signedIn => token != null;
  SessionState copyWith({
    String? token,
    String? region,
    bool? consentsDone,
    bool? onboardingDone,
    DateTime? pendingPurge,
    bool clearPendingPurge = false,
    String? userId,
  }) => SessionState(
    userId: userId ?? this.userId,
    token: token ?? this.token,
    region: region ?? this.region,
    consentsDone: consentsDone ?? this.consentsDone,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    pendingPurge: clearPendingPurge
        ? null
        : (pendingPurge ?? this.pendingPurge),
  );
}

class SessionController extends Notifier<SessionState> {
  static const _storage = FlutterSecureStorage();

  @override
  SessionState build() => const SessionState();

  Future<void> restore() async {
    try {
      final t = await _storage.read(key: 'access_token');
      if (t != null) {
        // Quitting mid-onboarding resumes there; an unreachable API falls back to Home.
        var done = true;
        // Offline launch: the id stored with the token still scopes the phone's pending logs.
        var uid = await _storage.read(key: 'user_id');
        try {
          final me = await Api(t).get('/me') as Map;
          done = me['onboarding_done'] != false;
          uid = me['id'] as String? ?? uid;
          applyPrefs(me);
        } catch (_) {}
        state = state.copyWith(
          token: t,
          consentsDone: true,
          onboardingDone: done,
          userId: uid,
        );
      }
    } catch (_) {
      /* keychain unavailable in tests */
    }
  }

  Future<void> setToken(String token, {required bool newAccount}) async {
    var done = !newAccount;
    DateTime? purge;
    String? uid;
    try {
      final me = await Api(token).get('/me') as Map;
      uid = me['id'] as String?;
      if (!newAccount) {
        // An existing account that quit mid-onboarding resumes at S-015; one inside its deletion
        // window is offered S-004 restore (D-066).
        done = me['onboarding_done'] != false;
        if (me['status'] == 'PENDING_DELETION' && me['purge_after'] != null) {
          purge = DateTime.parse(me['purge_after'] as String).toLocal();
        }
        applyPrefs(me);
      }
    } catch (_) {}
    // A different account on this phone never inherits the previous one's id.
    state = SessionState(
      token: token,
      region: state.region,
      consentsDone: !newAccount,
      onboardingDone: done,
      pendingPurge: purge,
      userId: uid,
    );
    try {
      await _storage.write(key: 'access_token', value: token);
      if (uid != null) await _storage.write(key: 'user_id', value: uid);
    } catch (_) {}
  }

  void setRegion(String region) => state = state.copyWith(region: region);
  void consentsCompleted() => state = state.copyWith(consentsDone: true);
  void onboardingCompleted() => state = state.copyWith(onboardingDone: true);
  void deletionCancelled() => state = state.copyWith(clearPendingPurge: true);

  Future<void> signOut() async {
    state = const SessionState();
    try {
      await _storage.delete(key: 'access_token');
      await _storage.delete(key: 'user_id');
    } catch (_) {}
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

class Api {
  Api(this._token, {this.onUnauthorized})
    : _dio = Dio(
        BaseOptions(
          baseUrl: apiBaseUrl,
          connectTimeout: const Duration(seconds: 5),
        ),
      );
  String? _token;
  final Dio _dio;

  /// Called on a 401 for a signed-in session with the API error code. Returns a fresh token to
  /// retry once, or null. Access tokens live 15 min and there is no refresh endpoint until ADR-0006.
  final Future<String?> Function(String code)? onUnauthorized;

  Options get _opts =>
      Options(headers: {if (_token != null) 'Authorization': 'Bearer $_token'});

  Future<dynamic> get(String path, [Map<String, dynamic>? q]) =>
      _wrap(() => _dio.get(path, queryParameters: q, options: _opts));
  Future<dynamic> post(
    String path, [
    Object? body,
    Map<String, String>? headers,
  ]) => _wrap(
    () => _dio.post(
      path,
      data: body,
      options: headers == null
          ? _opts
          : _opts.copyWith(headers: {..._opts.headers!, ...headers}),
    ),
  );
  Future<dynamic> patch(String path, [Object? body]) =>
      _wrap(() => _dio.patch(path, data: body, options: _opts));
  Future<dynamic> put(String path, [Object? body]) =>
      _wrap(() => _dio.put(path, data: body, options: _opts));
  Future<dynamic> delete(String path) =>
      _wrap(() => _dio.delete(path, options: _opts));

  Future<dynamic> _wrap(
    Future<Response<dynamic>> Function() call, {
    bool retried = false,
  }) async {
    try {
      return (await call()).data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 &&
          _token != null &&
          !retried &&
          onUnauthorized != null) {
        final data = e.response?.data;
        final code = data is Map && data['code'] is String
            ? data['code'] as String
            : 'unauthenticated';
        final fresh = await onUnauthorized!(code);
        if (fresh != null) {
          _token = fresh;
          return _wrap(call, retried: true);
        }
      }
      final data = e.response?.data;
      final code = data is Map && data['code'] is String
          ? data['code'] as String
          : 'network_error';
      throw ApiError(e.response?.statusCode ?? 0, code);
    }
  }
}

Future<String?>? _reauthInFlight;

final apiProvider = Provider<Api>((ref) {
  final session = ref.read(sessionProvider.notifier);
  Future<String?> reauth() async {
    // DEV builds re-run the DEV stub sign-in (local only). Release builds sign out cleanly
    // instead of leaving screens stuck on 401s.
    if (devAuthEnabled) {
      try {
        final r = await devSignIn(Api(null));
        final token = r['access_token'] as String;
        await session.setToken(token, newAccount: false);
        return token;
      } catch (_) {}
    }
    await session.signOut();
    return null;
  }

  return Api(
    ref.watch(sessionProvider).token,
    // Parallel 401s share one re-auth.
    onUnauthorized: (code) async {
      // D-066: a deletion request revoked this session; only a fresh sign-in may restore it.
      if (code == 'session_revoked') {
        await session.signOut();
        return null;
      }
      return _reauthInFlight ??= reauth().whenComplete(
        () => _reauthInFlight = null,
      );
    },
  );
});

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
