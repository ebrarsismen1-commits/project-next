// T-6 (RELEASE_READINESS): an on-device crash log, sent only when the user opted in (default off).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/api.dart';
import 'package:project_next/core/crash_log.dart';

class _Api extends Api {
  _Api() : super('t');
  final posts = <(String, Object?)>[];
  @override
  Future<dynamic> post(String path, [Object? body, Map<String, String>? headers]) async {
    posts.add((path, body));
    return {'accepted': 1};
  }
}

void main() {
  late Directory dir;
  late bool optIn;
  late CrashLog log;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('crash');
    optIn = false;
    log = CrashLog(
      dir: () async => dir.path,
      readOptIn: () async => optIn,
      writeOptIn: (v) async => optIn = v,
    );
  });

  tearDown(() => dir.delete(recursive: true));

  test('records type, a truncated message and the first stack frames, newest last, at most 20', () async {
    for (var i = 0; i < 25; i++) {
      await log.record(StateError('e$i ${'x' * 400}'), StackTrace.fromString(List.filled(40, '#0 f').join('\n')));
    }
    final e = await log.entries();
    expect(e.length, 20);
    expect(e.last['type'], 'StateError');
    expect((e.last['message'] as String).length, lessThanOrEqualTo(300));
    expect((e.last['message'] as String), startsWith('Bad state: e24'));
    expect((e.last['stack'] as List).length, 20);
  });

  test('off by default: nothing is sent and the local log stays', () async {
    await log.record(Exception('boom'), StackTrace.empty);
    final api = _Api();
    expect(await log.optedIn(), isFalse);
    expect(await log.sendIfOptedIn(api), isFalse);
    expect(api.posts, isEmpty);
    expect((await log.entries()).length, 1);
  });

  test('when opted in, sends the entries once and clears them', () async {
    await log.record(Exception('boom'), StackTrace.empty);
    await log.setOptIn(true);
    final api = _Api();
    expect(await log.sendIfOptedIn(api), isTrue);
    expect(api.posts.single.$1, '/diagnostics/crash-reports');
    final body = api.posts.single.$2 as Map;
    expect(body.keys, containsAll(['app_version', 'platform', 'entries']));
    expect((body['entries'] as List).single['type'], '_Exception');
    expect(await log.entries(), isEmpty);
    expect(await log.sendIfOptedIn(api), isFalse); // nothing left
  });

  test('turning it off deletes what was kept', () async {
    await log.record(Exception('boom'), StackTrace.empty);
    await log.setOptIn(false);
    expect(await log.entries(), isEmpty);
  });

  test('a corrupt file is treated as empty', () async {
    await File('${dir.path}/crash_log.json').writeAsString('{not json');
    expect(await log.entries(), isEmpty);
    await log.record(Exception('after'), StackTrace.empty);
    expect((await log.entries()).length, 1);
  });
}
