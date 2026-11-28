// T-6 (RELEASE_READINESS): an on-device crash log without a vendor SDK. Errors are kept on the phone (last 20)
// and sent to our API only if the user turned "Send crash reports" on (default off). The server logs them
// scrubbed (services/api modules/diagnostics). No health values: only the error type, a short message and
// stack frames.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api.dart';

const appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');

class CrashLog {
  CrashLog({
    Future<String?> Function()? dir,
    Future<bool> Function()? readOptIn,
    Future<void> Function(bool)? writeOptIn,
  }) : _dir = dir ?? _storageDir,
       _readOptIn = readOptIn ?? _readStoredOptIn,
       _writeOptIn = writeOptIn ?? _writeStoredOptIn;

  static const maxEntries = 20;
  static const maxMessage = 300;
  static const maxFrames = 20;

  final Future<String?> Function() _dir;
  final Future<bool> Function() _readOptIn;
  final Future<void> Function(bool) _writeOptIn;

  Future<File?> _file() async {
    final d = await _dir();
    return d == null ? null : File('$d/crash_log.json');
  }

  Future<List<Map<String, dynamic>>> entries() async {
    try {
      final f = await _file();
      if (f == null || !await f.exists()) return [];
      return (jsonDecode(await f.readAsString()) as List)
          .cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> record(Object error, StackTrace stack) async {
    try {
      final f = await _file();
      if (f == null) return;
      final msg = error.toString();
      final list = [
        ...await entries(),
        {
          'at': DateTime.now().toUtc().toIso8601String(),
          'type': error.runtimeType.toString(),
          'message': msg.length > maxMessage
              ? msg.substring(0, maxMessage)
              : msg,
          'stack': stack
              .toString()
              .split('\n')
              .where((l) => l.trim().isNotEmpty)
              .take(maxFrames)
              .toList(),
        },
      ];
      final kept = list.length > maxEntries
          ? list.sublist(list.length - maxEntries)
          : list;
      await f.writeAsString(jsonEncode(kept), flush: true);
    } catch (_) {
      // Recording a crash must never cause another one.
    }
  }

  Future<bool> optedIn() => _readOptIn();

  /// Turning it off also deletes what was kept on the phone.
  Future<void> setOptIn(bool on) async {
    await _writeOptIn(on);
    if (!on) await clear();
  }

  Future<void> clear() async {
    try {
      final f = await _file();
      if (f != null && await f.exists()) await f.delete();
    } catch (_) {}
  }

  /// Sends and clears the kept entries if the user opted in. True when something was sent.
  Future<bool> sendIfOptedIn(Api api) async {
    if (!await optedIn()) return false;
    final e = await entries();
    if (e.isEmpty) return false;
    final os = '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
    await api.post('/diagnostics/crash-reports', {
      'app_version': appVersion,
      'platform': os.length > 40
          ? os.substring(0, 40)
          : os, // OS and version only
      'entries': e,
    });
    await clear();
    return true;
  }
}

const _storage = FlutterSecureStorage();
const _optInKey = 'crash_reports_opt_in';

Future<bool> _readStoredOptIn() async {
  try {
    return await _storage.read(key: _optInKey) == 'true';
  } catch (_) {
    return false;
  }
}

Future<void> _writeStoredOptIn(bool on) async {
  try {
    await _storage.write(key: _optInKey, value: on ? 'true' : 'false');
  } catch (_) {}
}

/// The app-private Application Support directory (the same one the GPS recording uses).
Future<String?> _storageDir() async {
  try {
    return await const MethodChannel('project_next/location')
        .invokeMethod<String>('storageDir');
  } catch (_) {
    return null;
  }
}

final crashLog = CrashLog();
