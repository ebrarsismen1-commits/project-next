// D-076: the GPS recording model on synthetic tracks (no device, no channel).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/gps_recording.dart';
import 'package:project_next/core/location_channel.dart';

final _t0 = DateTime.utc(2026, 11, 28, 7);

/// Due east from Kadıköy along the latitude: [n] fixes, [stepM] metres apart, [dtS] seconds apart.
List<GpsFix> _eastward(
  int n, {
  double stepM = 10,
  int dtS = 3,
  double acc = 5,
  int startS = 0,
}) {
  const lat = 40.99, lon0 = 29.03;
  final mPerDegLon = haversineMetres(lat, lon0, lat, lon0 + 1);
  return [
    for (var i = 0; i < n; i++)
      GpsFix(
        lat: lat,
        lon: lon0 + i * stepM / mPerDegLon,
        accuracy: acc,
        time: _t0.add(Duration(seconds: startS + i * dtS)),
      ),
  ];
}

void main() {
  test('haversine: one degree of latitude is about 111.2 km', () {
    expect(haversineMetres(40, 29, 41, 29), closeTo(111195, 50));
  });

  test('a steady 1 km run: distance, moving time and pace', () {
    final r = GpsRecording(sport: 'RUN', startedAt: _t0);
    for (final f in _eastward(101)) {
      expect(r.add(f), isNull);
    }
    expect(r.distanceMetres, closeTo(1000, 1)); // 100 steps × 10 m
    expect(r.moving, const Duration(seconds: 300)); // 100 × 3 s
    expect(r.paceSecPerKm, closeTo(300, 0.5)); // 5:00 /km
  });

  test('inaccurate, out-of-order and jump fixes are dropped, not counted', () {
    final r = GpsRecording(sport: 'RUN', startedAt: _t0);
    final track = _eastward(11);
    for (final f in track) {
      r.add(f);
    }
    final before = r.distanceMetres;
    expect(
      r.add(
        GpsFix(
          lat: 40.99,
          lon: 29.05,
          accuracy: 80,
          time: _t0.add(const Duration(seconds: 40)),
        ),
      ),
      FixRejection.inaccurate,
    );
    expect(r.add(track[3]), FixRejection.outOfOrder);
    // 1 km away 3 s later = 333 m/s: a glitch or a spoof.
    expect(
      r.add(
        GpsFix(
          lat: 40.999,
          lon: 29.03,
          accuracy: 5,
          time: _t0.add(const Duration(seconds: 33)),
        ),
      ),
      FixRejection.jump,
    );
    expect(r.distanceMetres, before);
    expect(r.rejected[FixRejection.jump], 1);
  });

  test('auto-pause: standing still stops the clock; moving again resumes without bridging', () {
    var paused = 0, resumed = 0;
    final r = GpsRecording(sport: 'RUN', startedAt: _t0)
      ..onAutoPause = (() => paused++)
      ..onAutoResume = (() => resumed++);
    for (final f in _eastward(11)) {
      r.add(f); // 100 m in 30 s
    }
    // 60 s standing at the last point (speed reported 0).
    final last = r.points.last;
    for (var s = 3; s <= 60; s += 3) {
      r.add(
        GpsFix(
          lat: last.lat,
          lon: last.lon,
          accuracy: 5,
          speed: 0,
          time: last.time.add(Duration(seconds: s)),
        ),
      );
    }
    expect(paused, 1);
    expect(r.state, RecordingState.autoPaused);
    // Off again ~60 m further east (walked to a crossing while paused): nothing counted across the pause.
    for (final f in _eastward(11, startS: 120)) {
      r.add(
        GpsFix(
          lat: f.lat,
          lon: f.lon + 0.0019,
          accuracy: 5,
          speed: 3.3,
          time: f.time,
        ),
      );
    }
    expect(resumed, 1);
    expect(r.state, RecordingState.recording);
    expect(r.distanceMetres, closeTo(200, 2)); // 100 m before + 100 m after
    expect(
      r.moving.inSeconds,
      lessThan(70),
    ); // ~30 s before + ~30 s after, not the minute standing
    expect(
      r.route.where((p) => p == null),
      hasLength(1),
    ); // one gap in the drawn route
  });

  test('manual pause ignores fixes; resume starts a new segment', () {
    final r = GpsRecording(sport: 'WALK', startedAt: _t0);
    for (final f in _eastward(6, stepM: 4)) {
      r.add(f);
    }
    r.pause();
    for (final f in _eastward(6, stepM: 4, startS: 100)) {
      r.add(f);
    }
    final d = r.distanceMetres;
    expect(d, closeTo(20, 0.5));
    r.resume();
    for (final f in _eastward(6, stepM: 4, startS: 200)) {
      r.add(f);
    }
    expect(r.distanceMetres, closeTo(40, 0.5));
  });

  test('start and end are trimmed (200 m) for privacy; distance is not', () {
    final r = GpsRecording(sport: 'RUN', startedAt: _t0);
    for (final f in _eastward(101)) {
      r.add(f);
    }
    final t = r.trimmedRoute();
    expect(
      haversineMetres(
        r.points.first.lat,
        r.points.first.lon,
        t.first.lat,
        t.first.lon,
      ),
      closeTo(200, 1),
    );
    expect(
      haversineMetres(
        t.last.lat,
        t.last.lon,
        r.points.last.lat,
        r.points.last.lon,
      ),
      closeTo(200, 1),
    );
    expect(r.distanceMetres, closeTo(1000, 1));
    // A route shorter than both trims together reveals nothing.
    final short = GpsRecording(sport: 'RUN', startedAt: _t0);
    for (final f in _eastward(30)) {
      short.add(f);
    }
    expect(short.trimmedRoute(), isEmpty);
  });

  test('polyline matches the reference encoding', () {
    // Google's documented example.
    final pts = [
      GpsFix(lat: 38.5, lon: -120.2, accuracy: 5, time: _t0),
      GpsFix(lat: 40.7, lon: -120.95, accuracy: 5, time: _t0),
      GpsFix(lat: 43.252, lon: -126.453, accuracy: 5, time: _t0),
    ];
    expect(encodePolyline(pts), '_p~iF~ps|U_ulLnnqC_mqNvxq`@');
  });

  test(
    'crash safety: the file store round-trips and restores paused',
    () async {
      final dir = await Directory.systemTemp.createTemp('gps');
      addTearDown(() => dir.delete(recursive: true));
      final store = FileRecordingStore(dir.path);
      final r = GpsRecording(sport: 'RIDE', startedAt: _t0);
      for (final f in _eastward(21, stepM: 20)) {
        r.add(f);
      }
      await store.save(r);
      final back = (await store.load())!;
      expect(back.sport, 'RIDE');
      expect(back.distanceMetres, closeTo(r.distanceMetres, 1e-9));
      expect(back.moving, r.moving);
      expect(back.points, hasLength(r.points.length));
      expect(back.state, RecordingState.paused);
      await store.clear();
      expect(await store.load(), isNull);
    },
  );

  group('GpsRecorder with a fake channel', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const methods = MethodChannel('project_next/location');
    late List<String> calls;
    late String status;

    setUp(() {
      calls = [];
      status = 'whenInUse';
      messenger.setMockMethodCallHandler(methods, (c) async {
        calls.add(c.method);
        return switch (c.method) {
          'status' => status,
          'requestWhenInUse' => status = 'whenInUse',
          'start' => status == 'whenInUse' ? 'recording' : status,
          _ => null,
        };
      });
    });
    tearDown(() => messenger.setMockMethodCallHandler(methods, null));

    test('no permission: nothing starts and nothing is saved', () async {
      status = 'denied';
      final store = MemoryRecordingStore();
      final rec = GpsRecorder(store: store);
      expect(await rec.start('RUN'), isFalse);
      expect(calls, isNot(contains('start')));
      expect(store.value, isNull);
    });

    test(
      'asks When In Use once, saves while recording, clears at stop',
      () async {
        status = 'notDetermined';
        final store = MemoryRecordingStore();
        var now = _t0;
        final rec = GpsRecorder(store: store, clock: () => now);
        expect(await rec.start('RUN'), isTrue);
        expect(
          calls,
          containsAllInOrder(['status', 'requestWhenInUse', 'start']),
        );
        expect(store.value, isNotNull);
        for (final f in _eastward(11)) {
          now = f.time;
          await rec.feed(f);
        }
        expect(
          (await store.load())!.distanceMetres,
          greaterThan(50),
        ); // saved mid-run
        final done = (await rec.stop())!;
        expect(done.distanceMetres, closeTo(100, 1));
        expect(calls.last, 'stop');
        // Kept, stopped, until the server acknowledges the upload (Challenge §3.3).
        final pending = (await store.load())!;
        expect(pending.state, RecordingState.stopped);
        expect(pending.id, done.id);
        await rec.uploadAcknowledged();
        expect(store.value, isNull);
      },
    );
  });

  test(
    'source flags: null stays null (never false), and survive persistence',
    () async {
      final f = GpsFix.fromChannel({
        'lat': 40.99,
        'lon': 29.03,
        'acc': 5.0,
        'speed': 3.0,
        'ts': 0,
        'simulated': true,
        'accessory': null,
      });
      expect(f.simulated, isTrue);
      expect(f.accessory, isNull);
      final r = GpsRecording(sport: 'RUN', startedAt: _t0)..add(f);
      final store = MemoryRecordingStore();
      await store.save(r);
      final back = (await store.load())!;
      expect(back.id, r.id);
      expect(back.points.single.simulated, isTrue);
      expect(back.points.single.accessory, isNull);
      expect(
        r.id,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    },
  );
}
