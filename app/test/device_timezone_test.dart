// Governance (c): manual logs, device imports and sign-in send the phone's IANA timezone, never a literal.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/device_timezone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('project_next/device');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    resetDeviceTimezoneForTest();
  });

  test('returns the IANA id the platform reports, once', () async {
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls++;
      return call.method == 'timezone' ? 'America/New_York' : null;
    });
    expect(await deviceTimezone(), 'America/New_York');
    expect(await deviceTimezone(), 'America/New_York');
    expect(calls, 1);
  });

  test(
    'falls back to UTC when the platform has no answer or a non-IANA one',
    () async {
      expect(
        await deviceTimezone(),
        'UTC',
      ); // no handler: MissingPluginException
      resetDeviceTimezoneForTest();
      messenger.setMockMethodCallHandler(channel, (_) async => '+03');
      expect(await deviceTimezone(), 'UTC');
    },
  );

  test('no screen sends a hard-coded timezone', () async {
    final hits = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.contains('l10n/gen')) continue;
      if (RegExp(r"'timezone':\s*'").hasMatch(f.readAsStringSync())) {
        hits.add(f.path);
      }
    }
    expect(hits, isEmpty);
  });
}
