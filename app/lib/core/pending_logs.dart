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
    this.owner,
    this.expiresAt,
    this.serverTooOld = false,
  });
  final String key;

  /// The account that logged it (`/me.id`). Only that account ever sees or retries it; an entry with no
  /// owner (saved before tagging) belongs to nobody and is never sent.
  final String? owner;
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
    owner: owner,
    body: body,
    rejectedOn: rejectedOn ?? this.rejectedOn,
    expiresAt: expiresAt,
    serverTooOld: serverTooOld ?? this.serverTooOld,
  );

  Map<String, dynamic> toJson() => {
    'key': key,
    if (owner != null) 'owner': owner,
    'body': body,
    'rejected_on': rejectedOn,
    if (expiresAt != null) 'expires_at': expiresAt!.toUtc().toIso8601String(),
    if (serverTooOld) 'server_too_old': true,
  };
  factory PendingLog.fromJson(Map<String, dynamic> j) => PendingLog(
    key: j['key'] as String,
    owner: j['owner'] as String?,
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

/// The signed-in account, for scoping the phone's pending logs. Tests override it.
final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider.select((s) => s.userId)),
);

/// The state is the signed-in account's own entries only. Storage keeps everyone's (another account on
/// this phone, a 401 forced sign-out of the same user), but an entry is only ever shown or retried for the
/// account that logged it (governance, after the cross-account leak).
class PendingLogs extends AsyncNotifier<List<PendingLog>> {
  List<PendingLog> _all = const [];
  String? _owner;

  List<PendingLog> _mine() => _owner == null
      ? const []
      : [
          for (final p in _all)
            if (p.owner == _owner) p,
        ];

  @override
  Future<List<PendingLog>> build() async {
    _owner = ref.watch(currentUserIdProvider);
    final raw = await ref.read(pendingLogStoreProvider).read();
    _all = raw == null
        ? const []
        : [
            for (final j in jsonDecode(raw) as List)
              PendingLog.fromJson(Map<String, dynamic>.from(j as Map)),
          ];
    return _mine();
  }

  Future<void> _save(List<PendingLog> all) async {
    _all = all;
    await ref
        .read(pendingLogStoreProvider)
        .write(jsonEncode([for (final p in all) p.toJson()]));
    state = AsyncData(_mine());
  }

  /// Adds or refreshes the entry for [key] (saving the same sheet twice keeps one entry). Tagged with the
  /// signed-in account; with no known account it is not kept (it could never be sent safely).
  Future<void> keep(
    String key,
    Map<String, dynamic> body,
    DateTime now, {
    DateTime? expiresAt,
  }) async {
    await future;
    if (_owner == null) return;
    final all = [..._all]..removeWhere((p) => p.key == key);
    all.add(
      PendingLog(
        key: key,
        owner: _owner,
        body: body,
        rejectedOn: isoDate(now),
        expiresAt: expiresAt,
      ),
    );
    await _save(all);
  }

  Future<void> remove(String key) async {
    await future;
    await _save(
      [..._all]..removeWhere((p) => p.key == key && p.owner == _owner),
    );
  }

  /// Leaving the account on purpose (sign out, account deleted): drops this account's entries only.
  /// A 401 forced sign-out does not call this, so the same user keeps them.
  Future<void> clearForSignOut() async {
    await future;
    if (_owner == null) return;
    await _save([..._all]..removeWhere((p) => p.owner == _owner));
  }

  /// After local midnight, sends each of this account's pending logs again with its own key. Accepted
  /// ones leave the list; another `daily_limit_reached` moves the retry to the next day. Any other error
  /// keeps the entry as it is (never a silent drop); `backdate_limit_exceeded` marks it too old. Too-old
  /// entries and other accounts' entries are never sent. Returns how many were accepted.
  Future<int> retryDue(Api api, DateTime now) async {
    await future;
    final today = isoDate(now);
    final all = [..._all];
    var accepted = 0;
    for (var i = 0; i < all.length; i++) {
      final p = all[i];
      if (_owner == null || p.owner != _owner) continue;
      if (p.isTooOld(now) || p.rejectedOn.compareTo(today) >= 0) continue;
      try {
        await api.post('/track/activities', p.body, {'Idempotency-Key': p.key});
        all.removeAt(i--);
        accepted++;
      } on ApiError catch (e) {
        if (e.code == 'daily_limit_reached') {
          all[i] = p.copyWith(rejectedOn: today);
        } else if (e.code == 'backdate_limit_exceeded') {
          all[i] = p.copyWith(serverTooOld: true);
        }
      }
    }
    await _save(all);
    return accepted;
  }
}

final pendingLogsProvider =
    AsyncNotifierProvider<PendingLogs, List<PendingLog>>(PendingLogs.new);
