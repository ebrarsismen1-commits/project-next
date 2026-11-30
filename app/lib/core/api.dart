import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show ValueNotifier, visibleForTesting;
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
    this.refreshToken,
  });
  final String? token;

  /// T-15: the rotating refresh token (ADR-0006). Each use returns a new one; the old one stops working.
  final String? refreshToken;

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
    String? refreshToken,
  }) => SessionState(
    userId: userId ?? this.userId,
    token: token ?? this.token,
    refreshToken: refreshToken ?? this.refreshToken,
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

  /// App start: the stored session is used at once (no network wait). An expired access token is refreshed
  /// first, then /me is read; that part waits at most [restoreWait] so a server that is waking up (Render free tier,
  /// ~50 s) never holds the launch screen. A network error never signs out (T-15).
  Future<void> restore({
    Duration restoreWait = const Duration(seconds: 4),
  }) async {
    try {
      final t = await _storage.read(key: 'access_token');
      if (t == null) return;
      final rt = await _storage.read(key: 'refresh_token');
      // Offline launch: the id stored with the token still scopes the phone's pending logs.
      final uid = await _storage.read(key: 'user_id');
      state = state.copyWith(
        token: t,
        refreshToken: rt,
        consentsDone: true,
        onboardingDone: true,
        userId: uid,
      );
    } catch (_) {
      return; // keychain unavailable in tests
    }
    await _hydrate().timeout(restoreWait, onTimeout: () {});
  }

  Future<void> _hydrate() async {
    try {
      if (accessTokenExpired(state.token) && state.refreshToken != null) {
        await refresh();
        if (!state.signedIn) return;
      }
      final api = Api(state.token, onUnauthorized: reauthorize);
      final me = await api.get('/me') as Map;
      // Quitting mid-onboarding resumes there.
      state = state.copyWith(
        onboardingDone: me['onboarding_done'] != false,
        userId: me['id'] as String?,
      );
      applyPrefs(me);
    } catch (_) {
      /* offline or waking up: keep the session; screens retry */
    }
  }

  /// T-15 policy for a 401, shared by every client (parallel 401s share one refresh). `session_revoked` (D-066)
  /// signs out at once; otherwise refresh, and sign out only if the server rejects the refresh token. Network
  /// errors propagate and keep the session. DEV builds (local only) fall back to the DEV stub sign-in.
  Future<String?> reauthorize(String code) async {
    if (code == 'session_revoked') {
      await signOut();
      return null;
    }
    return _reauthInFlight ??= _reauth().whenComplete(
      () => _reauthInFlight = null,
    );
  }

  Future<String?> _reauth() async {
    final fresh = await refresh();
    if (fresh != null) return fresh;
    if (devAuthEnabled) {
      try {
        final r = await devSignIn(Api(null));
        final token = r['access_token'] as String;
        await setToken(
          token,
          newAccount: false,
          refreshToken: r['refresh_token'] as String?,
        );
        return token;
      } catch (_) {}
    }
    await signOut();
    return null;
  }

  /// T-15: exchange the refresh token. Returns the new access token, or null when the server rejected it (401:
  /// expired, revoked, reused). Network and timeout errors are rethrown and never sign out.
  Future<String?> refresh() async {
    final rt = state.refreshToken;
    if (rt == null) return null;
    final Map r;
    try {
      r = await ref.read(authApiProvider).post('/auth/refresh', {
        'refresh_token': rt,
      }) as Map;
    } on ApiError catch (e) {
      if (e.status == 401 || e.status == 422) return null;
      rethrow;
    }
    final access = r['access_token'] as String;
    final next = r['refresh_token'] as String;
    state = state.copyWith(token: access, refreshToken: next);
    try {
      await _storage.write(key: 'access_token', value: access);
      await _storage.write(key: 'refresh_token', value: next);
    } catch (_) {}
    return access;
  }

  Future<void> setToken(
    String token, {
    required bool newAccount,
    String? refreshToken,
  }) async {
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
      refreshToken: refreshToken,
      region: state.region,
      consentsDone: !newAccount,
      onboardingDone: done,
      pendingPurge: purge,
      userId: uid,
    );
    try {
      await _storage.write(key: 'access_token', value: token);
      if (refreshToken != null) {
        await _storage.write(key: 'refresh_token', value: refreshToken);
      } else {
        await _storage.delete(key: 'refresh_token');
      }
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
      await _storage.delete(key: 'refresh_token');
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
          // T-15: the free staging instance cold-starts in ~50 s; the app shows "Connecting…" meanwhile.
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 60),
        ),
      ) {
    if (testAdapter != null) _dio.httpClientAdapter = testAdapter!;
  }

  /// Tests answer requests in memory (dio's own adapter interface; no network, no package).
  @visibleForTesting
  static HttpClientAdapter? testAdapter;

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
    var slow = false;
    final timer = retried
        ? null
        : Timer(slowRequestAfter, () {
            slow = true;
            slowRequests.value++;
          });
    try {
      return await _send(call, retried: retried);
    } finally {
      timer?.cancel();
      if (slow) slowRequests.value--;
    }
  }

  Future<dynamic> _send(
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

/// T-15: requests still waiting after [slowRequestAfter] (a server waking up). The app shows "Connecting…".
final slowRequests = ValueNotifier<int>(0);
const slowRequestAfter = Duration(milliseconds: 2500);

/// The client for `/auth/refresh` (no access token, no re-auth loop). Tests replace it.
final authApiProvider = Provider<Api>((_) => Api(null));

/// The access token's `exp` has passed (or is within [skew]). Unreadable tokens count as expired.
bool accessTokenExpired(
  String? jwt, {
  DateTime? now,
  Duration skew = const Duration(seconds: 30),
}) {
  if (jwt == null) return true;
  try {
    final part = jwt.split('.')[1];
    final claims = json.decode(
      utf8.decode(base64Url.decode(base64Url.normalize(part))),
    ) as Map;
    final exp = DateTime.fromMillisecondsSinceEpoch(
      (claims['exp'] as num).toInt() * 1000,
      isUtc: true,
    );
    return !exp.isAfter((now ?? DateTime.now().toUtc()).add(skew));
  } catch (_) {
    return true;
  }
}

@visibleForTesting
void resetReauthForTest() => _reauthInFlight = null;

final apiProvider = Provider<Api>((ref) {
  final session = ref.read(sessionProvider.notifier);
  return Api(
    ref.watch(sessionProvider).token,
    onUnauthorized: session.reauthorize,
  );
});

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
