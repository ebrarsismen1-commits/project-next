import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api.dart';

/// A manual log the server turned away at save (D-073 G-7: `daily_limit_reached`). It is never dropped
/// silently: it stays on the phone, shows as "Not synced", keeps its original date and the same
/// idempotency key, and is retried after local midnight. It never counts toward par, challenge or crew
/// totals while here, because those come from the server only.
class PendingLog {
  const PendingLog({
    required this.key,
    required this.body,
    required this.rejectedOn,
    this.expiresAt,
    this.serverTooOld = false,
  });
  final String key;
  final Map<String, dynamic> body;

  /// Local date (yyyy-MM-dd) of the last rejection; a retry is due once the local date is later.
  final String rejectedOn;

  /// start + backdate_hours (GET /track/config, D-059). Past it the server can never accept the entry.
  final DateTime? expiresAt;

  /// The server answered `backdate_limit_exceeded` (covers an unknown [expiresAt]).
  final bool serverTooOld;

  /// "Too old to add" (governance + Brand): no more retries, delete is the only action, never auto-deleted.
  bool isTooOld(DateTime now) =>
      serverTooOld || (expiresAt != null && !now.isBefore(expiresAt!));

  PendingLog copyWith({String? rejectedOn, bool? serverTooOld}) => PendingLog(
    key: key,
    body: body,
    rejectedOn: rejectedOn ?? this.rejectedOn,
    expiresAt: expiresAt,
    serverTooOld: serverTooOld ?? this.serverTooOld,
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    'body': body,
    'rejected_on': rejectedOn,
    if (expiresAt != null) 'expires_at': expiresAt!.toUtc().toIso8601String(),
    if (serverTooOld) 'server_too_old': true,
  };
  factory PendingLog.fromJson(Map<String, dynamic> j) => PendingLog(
    key: j['key'] as String,
    body: Map<String, dynamic>.from(j['body'] as Map),
    rejectedOn: j['rejected_on'] as String,
    expiresAt: j['expires_at'] == null
        ? null
        : DateTime.parse(j['expires_at'] as String),
    serverTooOld: j['server_too_old'] == true,
  );
}

/// Where pending logs live. The app uses the keychain (activity data stays on the device, encrypted);
/// tests swap in [MemoryPendingLogStore].
abstract class PendingLogStore {
  Future<String?> read();
  Future<void> write(String value);
}

class SecurePendingLogStore implements PendingLogStore {
  static const _storage = FlutterSecureStorage();
  static const _k = 'pending_manual_logs_v1';
  @override
  Future<String?> read() => _storage.read(key: _k);
  @override
  Future<void> write(String value) => _storage.write(key: _k, value: value);
}

class MemoryPendingLogStore implements PendingLogStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String v) async => value = v;
}

final pendingLogStoreProvider = Provider<PendingLogStore>(
  (ref) => SecurePendingLogStore(),
);

/// A fresh idempotency key per log attempt (ADV-24): a retry of the same entry can never create a duplicate.
String newLogKey() {
  final r = Random.secure();
  return List.generate(
    16,
    (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

class PendingLogs extends AsyncNotifier<List<PendingLog>> {
  @override
  Future<List<PendingLog>> build() async {
    final raw = await ref.read(pendingLogStoreProvider).read();
    if (raw == null) return const [];
    return [
      for (final j in jsonDecode(raw) as List)
        PendingLog.fromJson(Map<String, dynamic>.from(j as Map)),
    ];
  }

  Future<void> _save(List<PendingLog> logs) async {
    await ref
        .read(pendingLogStoreProvider)
        .write(jsonEncode([for (final p in logs) p.toJson()]));
    state = AsyncData(logs);
  }

  /// Adds or refreshes the entry for [key] (saving the same sheet twice keeps one entry).
  Future<void> keep(
    String key,
    Map<String, dynamic> body,
    DateTime now, {
    DateTime? expiresAt,
  }) async {
    final logs = [...await future];
    logs.removeWhere((p) => p.key == key);
    logs.add(
      PendingLog(
        key: key,
        body: body,
        rejectedOn: isoDate(now),
        expiresAt: expiresAt,
      ),
    );
    await _save(logs);
  }

  /// Leaving the account (sign out, account deleted): the unsynced entries belong to that account and must
  /// never be sent later under whoever signs in next on this phone.
  Future<void> clearForSignOut() => _save(const []);

  Future<void> remove(String key) async {
    await _save([...await future]..removeWhere((p) => p.key == key));
  }

  /// After local midnight, sends each pending log again with its own key. Accepted ones leave the list;
  /// another `daily_limit_reached` moves the retry to the next day. Any other error keeps the entry as it
  /// is (never a silent drop); `backdate_limit_exceeded` marks it too old. Too-old entries are not sent.
  /// Returns how many were accepted.
  Future<int> retryDue(Api api, DateTime now) async {
    final today = isoDate(now);
    final logs = [...await future];
    var accepted = 0;
    for (var i = 0; i < logs.length; i++) {
      final p = logs[i];
      if (p.isTooOld(now) || p.rejectedOn.compareTo(today) >= 0) continue;
      try {
        await api.post('/track/activities', p.body, {'Idempotency-Key': p.key});
        logs.removeAt(i--);
        accepted++;
      } on ApiError catch (e) {
        if (e.code == 'daily_limit_reached') {
          logs[i] = p.copyWith(rejectedOn: today);
        } else if (e.code == 'backdate_limit_exceeded') {
          logs[i] = p.copyWith(serverTooOld: true);
        }
      }
    }
    await _save(logs);
    return accepted;
  }
}

final pendingLogsProvider =
    AsyncNotifierProvider<PendingLogs, List<PendingLog>>(PendingLogs.new);
