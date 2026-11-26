import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Local backend by default (`make app-run` passes it explicitly).
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8000/api/v1',
);

/// DEV-ONLY sign-in stub (stands in for Apple/Google until ADR-0006 + console setup). Off unless set.
const devAuthEnabled = bool.fromEnvironment('DEV_AUTH');
const devSubject = String.fromEnvironment(
  'DEV_SUBJECT',
  defaultValue: 'demo-founder',
);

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
  const SessionState({this.token, this.region, this.consentsDone = false});
  final String? token;
  final String? region;
  final bool consentsDone;
  bool get signedIn => token != null;
  SessionState copyWith({String? token, String? region, bool? consentsDone}) =>
      SessionState(
        token: token ?? this.token,
        region: region ?? this.region,
        consentsDone: consentsDone ?? this.consentsDone,
      );
}

class SessionController extends Notifier<SessionState> {
  static const _storage = FlutterSecureStorage();

  @override
  SessionState build() => const SessionState();

  Future<void> restore() async {
    try {
      final t = await _storage.read(key: 'access_token');
      if (t != null) state = state.copyWith(token: t, consentsDone: true);
    } catch (_) {
      /* keychain unavailable in tests */
    }
  }

  Future<void> setToken(String token, {required bool newAccount}) async {
    state = state.copyWith(token: token, consentsDone: !newAccount);
    try {
      await _storage.write(key: 'access_token', value: token);
    } catch (_) {}
  }

  void setRegion(String region) => state = state.copyWith(region: region);
  void consentsCompleted() => state = state.copyWith(consentsDone: true);

  Future<void> signOut() async {
    state = const SessionState();
    try {
      await _storage.delete(key: 'access_token');
    } catch (_) {}
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

class Api {
  Api(this._token)
    : _dio = Dio(
        BaseOptions(
          baseUrl: apiBaseUrl,
          connectTimeout: const Duration(seconds: 5),
        ),
      );
  final String? _token;
  final Dio _dio;

  Options get _opts =>
      Options(headers: {if (_token != null) 'Authorization': 'Bearer $_token'});

  Future<dynamic> get(String path, [Map<String, dynamic>? q]) =>
      _wrap(() => _dio.get(path, queryParameters: q, options: _opts));
  Future<dynamic> post(String path, [Object? body]) =>
      _wrap(() => _dio.post(path, data: body, options: _opts));
  Future<dynamic> put(String path, [Object? body]) =>
      _wrap(() => _dio.put(path, data: body, options: _opts));
  Future<dynamic> delete(String path) =>
      _wrap(() => _dio.delete(path, options: _opts));

  Future<dynamic> _wrap(Future<Response<dynamic>> Function() call) async {
    try {
      return (await call()).data;
    } on DioException catch (e) {
      final data = e.response?.data;
      final code = data is Map && data['code'] is String
          ? data['code'] as String
          : 'network_error';
      throw ApiError(e.response?.statusCode ?? 0, code);
    }
  }
}

final apiProvider = Provider<Api>(
  (ref) => Api(ref.watch(sessionProvider).token),
);

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
