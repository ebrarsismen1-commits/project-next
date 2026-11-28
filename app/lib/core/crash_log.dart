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

  /// Kept only after opt-in (Brand: nothing is stored while the toggle is off), already scrubbed.
  Future<void> record(Object error, StackTrace stack) async {
    try {
      if (!await optedIn()) return;
      final f = await _file();
      if (f == null) return;
      final list = [
        ...await entries(),
        scrubEntry({
          'at': DateTime.now().toUtc().toIso8601String(),
          'type': error.runtimeType.toString(),
          // Brand: free text (names, foods, crews) never leaves the phone. Only our own API errors carry a
          // message, and only their code; every other exception is sent as its type alone.
          'message': error is ApiError ? 'code:${error.code}' : '',
          'stack': stack.toString().split('\n'),
        }),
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
      // Scrubbed again on the way out (entries written by an older build), and once more on the server.
      'entries': [for (final x in e) scrubEntry(x)],
    });
    await clear();
    return true;
  }
}

// Device-side scrub (Brand/governance: nothing identifying leaves the phone; the server repeats it).
final _email = RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+');
final _digits = RegExp(r'\d+(?:[.,]\d+)?');
final _ownFrame = RegExp(r'\(?(package:project_next/[^\s)]*)\)?');
const _ownPackage = 'package:project_next/';
final _ownCode = RegExp(r'^code:[a-z][a-z0-9_]{0,63}$');

/// Emails become `[email]`, numbers `#` (weights, dates, ids). Only our own stack frames are kept, without
/// the frame index; frames from the SDK, other packages or `file://` paths (which can hold the device user's
/// name) are dropped. File:line positions in our own code stay: they are code locations, not user data.
Map<String, Object?> scrubEntry(Map<String, dynamic> e) {
  // Allow-list: only "code:<our_error_code>" survives; anything else (e.g. free text stored by an older
  // build) is dropped, so no name or other user text can leave the phone.
  final raw = e['message'] as String? ?? '';
  final msg = _ownCode.hasMatch(raw) ? raw : '';
  final frames = <String>[];
  for (final raw in (e['stack'] as List? ?? const []).cast<Object?>()) {
    final line = '$raw'.trim();
    if (!line.contains(_ownPackage) || line.contains('file://')) continue;
    final m = _ownFrame.firstMatch(line);
    if (m == null) continue;
    final fn = line
        .replaceFirst(RegExp(r'^#\d+\s+'), '')
        .split(' (')
        .first
        .replaceAll(_email, '[email]');
    frames.add('$fn (${m.group(1)})');
    if (frames.length >= CrashLog.maxFrames) break;
  }
  return {
    'at': e['at'],
    'type': '${e['type']}'.replaceAll(_digits, '#'),
    'message': msg.length > CrashLog.maxMessage
        ? msg.substring(0, CrashLog.maxMessage)
        : msg,
    'stack': frames,
  };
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
