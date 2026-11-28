// D-076: the Dart side of the native CoreLocation channel (ios/Runner/AppDelegate.swift, LocationBridge).
// No location package. Location is used only while a recording runs: start() turns on updates (and the
// background indicator), stop() turns them off.
import 'dart:async';

import 'package:flutter/services.dart';

import 'gps_recording.dart';

/// When In Use is the only grant the app asks for (never Always).
enum LocationPermission { notDetermined, denied, restricted, whenInUse, always }

LocationPermission _perm(String? s) => switch (s) {
  'whenInUse' => LocationPermission.whenInUse,
  'always' => LocationPermission.always,
  'restricted' => LocationPermission.restricted,
  'notDetermined' => LocationPermission.notDetermined,
  _ => LocationPermission.denied,
};

class LocationChannel {
  const LocationChannel();
  static const _methods = MethodChannel('project_next/location');
  static const _fixes = EventChannel('project_next/location/fixes');

  Future<LocationPermission> status() async =>
      _perm(await _methods.invokeMethod<String>('status'));

  /// Shows the system prompt only the first time; afterwards returns the current grant.
  Future<LocationPermission> requestWhenInUse() async =>
      _perm(await _methods.invokeMethod<String>('requestWhenInUse'));

  /// True when updates started; false when there is no permission.
  Future<bool> start(String sport) async =>
      await _methods.invokeMethod<String>('start', {'sport': sport}) ==
      'recording';

  Future<void> stop() => _methods.invokeMethod<void>('stop');

  /// The app's page in iOS Settings (permission denied, Brand §7).
  Future<void> openSettings() => _methods.invokeMethod<void>('openSettings');

  /// Precise Location (Brand §7): true when full accuracy is on.
  Future<bool> preciseOn() async =>
      await _methods.invokeMethod<String>('accuracy') == 'full';

  /// Asks for one-time full accuracy (purpose key PreciseRoute). True when granted.
  Future<bool> requestPrecise() async =>
      await _methods.invokeMethod<String>('requestPrecise') == 'full';

  /// Application Support path for the crash-safe in-progress file.
  Future<String?> storageDir() => _methods.invokeMethod<String>('storageDir');

  /// Fixes while recording. Errors: `permission_revoked`, `location_error`.
  Stream<GpsFix> fixes() => _fixes.receiveBroadcastStream().map(
    (e) => GpsFix.fromChannel(e as Map<Object?, Object?>),
  );
}

/// Wires the channel to a [GpsRecording] and keeps it on disk while it runs (a crash or a killed app
/// restores it paused). Screens come with Brand's GPS spec; this is the engine they will drive.
class GpsRecorder {
  GpsRecorder({
    required this.store,
    this.channel = const LocationChannel(),
    this.saveEvery = const Duration(seconds: 5),
    this.minor = false,
    this.autoPause = false,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  /// 16–17: the crash file holds totals only (Brand §6).
  final bool minor;

  /// Brand §2.4: no client auto-pause in v1.
  final bool autoPause;

  final RecordingStore store;
  final LocationChannel channel;
  final Duration saveEvery;
  final DateTime Function() _now;

  GpsRecording? recording;
  StreamSubscription<GpsFix>? _sub;
  DateTime? _lastSave;

  /// A recording left by a crash, if any (comes back paused).
  Future<GpsRecording?> restore() async => recording = await store.load();

  Future<bool> start(String sport) async {
    var p = await channel.status();
    if (p == LocationPermission.notDetermined) {
      p = await channel.requestWhenInUse();
    }
    if (p != LocationPermission.whenInUse && p != LocationPermission.always) {
      return false;
    }
    recording ??= GpsRecording(
      sport: sport,
      startedAt: _now().toUtc(),
      rules: autoPause
          ? GpsRules.forSport(sport)
          : GpsRules.forSport(sport).withoutAutoPause,
    );
    recording!.resume(); // continuing a recording restored after a crash
    if (!await channel.start(sport)) return false;
    _sub = channel.fixes().listen(feed, onError: (_) => pause());
    await store.save(recording!, points: !minor);
    return true;
  }

  /// One fix into the model; saves at most every [saveEvery].
  Future<void> feed(GpsFix f) async {
    final r = recording;
    if (r == null) return;
    r.add(f);
    final now = _now();
    if (_lastSave == null || now.difference(_lastSave!) >= saveEvery) {
      _lastSave = now;
      await store.save(r, points: !minor);
    }
  }

  Future<void> pause() async {
    recording?.pause(at: _now().toUtc());
    if (recording != null) await store.save(recording!, points: !minor);
  }

  void resume() => recording?.resume(at: _now().toUtc());

  /// Ends the session: location off, the result is returned. The file stays (now `stopped`) until the server
  /// acknowledges the upload (Challenge §3.3: late uploads must survive a crash or no network).
  Future<GpsRecording?> stop() async {
    // Finishing must never fail because the platform side is already gone (permission revoked, a
    // torn-down stream): the recording still ends and is kept.
    try {
      await _sub?.cancel().timeout(const Duration(seconds: 2));
    } catch (_) {}
    _sub = null;
    try {
      await channel.stop();
    } catch (_) {}
    final r = recording?..stop();
    recording = null;
    if (r != null) await store.save(r, points: !minor);
    return r;
  }

  /// The server accepted the upload (or the user discarded the recording): now the file can go.
  Future<void> uploadAcknowledged() => store.clear();
}
