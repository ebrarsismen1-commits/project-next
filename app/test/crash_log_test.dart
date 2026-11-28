// T-6 (RELEASE_READINESS): an on-device crash log, sent only when the user opted in (default off).
import 'dart:convert';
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

  test('records the type and our own frames, newest last, at most 20', () async {
    await log.setOptIn(true);
    for (var i = 0; i < 25; i++) {
      await log.record(
        StateError('e$i ${'x' * 400}'),
        StackTrace.fromString(List.filled(40, '#0 f (package:project_next/a.dart:1:1)').join('\n')),
      );
    }
    final e = await log.entries();
    expect(e.length, 20);
    expect(e.last['type'], 'StateError');
    expect(e.last['message'], ''); // not one of ours: the type only, never the free text
    expect((e.last['stack'] as List).length, 20);
  });

  test('off by default: nothing is stored and nothing is sent', () async {
    await log.record(Exception('boom'), StackTrace.empty);
    final api = _Api();
    expect(await log.optedIn(), isFalse);
    expect(await log.entries(), isEmpty); // stored only after opt-in (Brand)
    expect(await log.sendIfOptedIn(api), isFalse);
    expect(api.posts, isEmpty);
  });

  test('when opted in, sends the entries once and clears them', () async {
    await log.setOptIn(true);
    await log.record(Exception('boom'), StackTrace.empty);
    final api = _Api();
    expect(await log.sendIfOptedIn(api), isTrue);
    expect(api.posts.single.$1, '/diagnostics/crash-reports');
    final body = api.posts.single.$2 as Map;
    expect(body.keys, containsAll(['app_version', 'platform', 'entries']));
    expect((body['entries'] as List).single['type'], '_Exception');
    expect(await log.entries(), isEmpty);
    expect(await log.sendIfOptedIn(api), isFalse); // nothing left
  });

  test('the payload leaving the phone holds no email, no digits in messages, and only our own frames', () async {
    await log.setOptIn(true);
    await log.record(
      StateError("Crew 'Sabah Ekibi' of Deniz not found; deniz.y@example.com weighed 81.5 kg on 2026-11-28"),
      StackTrace.fromString(
        '#0      Record._save (package:project_next/features/record.dart:300:5)\n'
        '#1      main (file:///Users/deniz/Developer/app/lib/main.dart:12:3)\n'
        '#2      _rootRun (dart:async/zone.dart:1525:13)\n'
        '#3      Api.post (package:dio/src/dio.dart:44:7)',
      ),
    );
    final api = _Api();
    expect(await log.sendIfOptedIn(api), isTrue);
    final sent = jsonEncode(api.posts.single.$2);
    expect(sent, isNot(contains('@')));
    expect(sent, isNot(contains('example.com')));
    expect(sent, isNot(contains('Users')));
    expect(sent, isNot(contains('deniz')));
    expect(sent, isNot(contains('Deniz')));
    expect(sent, isNot(contains('Sabah')));
    // Not the whole payload: its timestamp can contain "81" by chance (e.g. ...:12.381Z).
    final sentEntry = ((api.posts.single.$2 as Map)['entries'] as List).single as Map;
    expect(jsonEncode([sentEntry['message'], sentEntry['stack'], sentEntry['type']]), isNot(contains('81.5')));
    final entry = ((api.posts.single.$2 as Map)['entries'] as List).single as Map;
    expect(entry['message'], ''); // free text never leaves the phone
    expect(entry['stack'], ['Record._save (package:project_next/features/record.dart:300:5)']);
  });

  test('our own API errors send their code only; older stored free text is dropped on the way out', () async {
    await log.setOptIn(true);
    await log.record(ApiError(404, 'not_found'), StackTrace.empty);
    // An entry written by an older build that still held free text.
    final f = File('${dir.path}/crash_log.json');
    final old = (jsonDecode(await f.readAsString()) as List)
      ..add({'at': 'x', 'type': 'StateError', 'message': 'Bad state: Deniz', 'stack': []});
    await f.writeAsString(jsonEncode(old));
    final api = _Api();
    expect(await log.sendIfOptedIn(api), isTrue);
    final entries = ((api.posts.single.$2 as Map)['entries'] as List).cast<Map>();
    expect(entries.first['type'], 'ApiError');
    expect(entries.first['message'], 'code:not_found');
    expect(entries.last['message'], '');
    expect(jsonEncode(api.posts.single.$2), isNot(contains('Deniz')));
  });

  test('turning it off deletes what was kept', () async {
    await log.setOptIn(true);
    await log.record(Exception('boom'), StackTrace.empty);
    await log.setOptIn(false);
    expect(await log.entries(), isEmpty);
  });

  test('a corrupt file is treated as empty', () async {
    await log.setOptIn(true);
    await File('${dir.path}/crash_log.json').writeAsString('{not json');
    expect(await log.entries(), isEmpty);
    await log.record(Exception('after'), StackTrace.empty);
    expect((await log.entries()).length, 1);
  });
}
