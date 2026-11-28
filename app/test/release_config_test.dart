// T-2 (RELEASE_READINESS): production configuration per flavor, and the DEV sign-in stub can't exist in a
// release build.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/env.dart';

void main() {
  group('resolveConfig', () {
    test('dev defaults to the local backend and honours DEV_AUTH outside release', () {
      final c = resolveConfig(flavor: 'dev', apiOverride: '', devAuth: true, release: false);
      expect(c.flavor, Flavor.dev);
      expect(c.apiBaseUrl, 'http://127.0.0.1:8000/api/v1');
      expect(c.devAuth, isTrue);
      expect(c.errors, isEmpty);
    });

    test('a release build never has the DEV stub, whatever the defines say', () {
      for (final f in ['dev', 'staging', 'prod']) {
        final c = resolveConfig(
          flavor: f,
          apiOverride: 'https://api.example.invalid/api/v1',
          devAuth: true,
          release: true,
        );
        expect(c.devAuth, isFalse, reason: f);
        expect(c.errors, contains('dev_auth_in_release'), reason: f);
      }
    });

    test('staging and prod need an explicit https API URL', () {
      expect(
        resolveConfig(flavor: 'prod', apiOverride: '', devAuth: false, release: true).errors,
        contains('api_base_url_missing'),
      );
      expect(
        resolveConfig(flavor: 'staging', apiOverride: 'http://10.0.0.2/api/v1', devAuth: false, release: true).errors,
        contains('api_base_url_insecure'),
      );
      final ok = resolveConfig(
        flavor: 'prod',
        apiOverride: 'https://api.example.invalid/api/v1',
        devAuth: false,
        release: true,
      );
      expect(ok.errors, isEmpty);
      expect(ok.flavor, Flavor.prod);
    });

    test('the DEV stub is off in staging and prod even in debug', () {
      final c = resolveConfig(flavor: 'staging', apiOverride: 'https://s.example.invalid', devAuth: true, release: false);
      expect(c.devAuth, isFalse);
    });

    test('an unknown flavor is an error', () {
      expect(
        resolveConfig(flavor: 'qa1', apiOverride: '', devAuth: false, release: false).errors,
        contains('unknown_flavor'),
      );
    });
  });

  group('sources', () {
    test('the DEV endpoint is called from one guarded function only', () {
      final hits = <String>[];
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart')) continue;
        if (f.readAsStringSync().contains("'/auth/dev'")) hits.add(f.path);
      }
      expect(hits, ['lib/core/api.dart']);
      final api = File('lib/core/api.dart').readAsStringSync();
      expect(RegExp("'/auth/dev'").allMatches(api).length, 1);
      expect(api, contains('if (!devAuthEnabled) throw StateError'));
    });

    test('devAuthEnabled is a compile-time constant that is false in release', () {
      final env = File('lib/core/env.dart').readAsStringSync();
      expect(env, contains('const devAuthEnabled = !kReleaseMode &&'));
    });

    test('flavor files: staging and prod carry no DEV flag and use https', () {
      for (final name in ['staging', 'prod']) {
        final j = jsonDecode(File('config/$name.json').readAsStringSync()) as Map<String, dynamic>;
        expect(j['FLAVOR'], name);
        expect(j.containsKey('DEV_AUTH'), isFalse, reason: name);
        expect((j['API_BASE_URL'] as String).startsWith('https://'), isTrue, reason: name);
      }
      final dev = jsonDecode(File('config/dev.json').readAsStringSync()) as Map<String, dynamic>;
      expect(dev['FLAVOR'], 'dev');
    });
  });
}
