// D-076 in-app GPS recording: the pure model (no platform code, fully unit-tested). A recording takes fixes
// from lib/core/location_channel.dart, keeps the plausible ones, and derives distance, moving time and
// pace. Trust and plausibility thresholds here are provisional hooks until Challenge's GPS_RECORDING.md;
// the server re-checks everything (the client is never trusted).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

/// One CoreLocation fix as the channel sends it.
class GpsFix {
  const GpsFix({
    required this.lat,
    required this.lon,
    required this.accuracy,
    required this.time,
    this.speed = -1,
    this.altitude = 0,
    this.simulated,
    this.accessory,
  });

  /// CLLocationSourceInformation (iOS 15+), Challenge §2.1 / G-P3. Null = unknown, never treated as false.
  final bool? simulated, accessory;

  /// Degrees (WGS84).
  final double lat, lon;

  /// Horizontal accuracy in metres; negative means invalid.
  final double accuracy;

  /// Metres per second from the device; negative means unknown.
  final double speed;
  final double altitude;
  final DateTime time;

  factory GpsFix.fromChannel(Map<Object?, Object?> m) => GpsFix(
    lat: (m['lat'] as num).toDouble(),
    lon: (m['lon'] as num).toDouble(),
    accuracy: (m['acc'] as num).toDouble(),
    speed: (m['speed'] as num? ?? -1).toDouble(),
    altitude: (m['alt'] as num? ?? 0).toDouble(),
    simulated: m['simulated'] as bool?,
    accessory: m['accessory'] as bool?,
    time: DateTime.fromMillisecondsSinceEpoch(
      (m['ts'] as num).toInt(),
      isUtc: true,
    ),
  );

  Map<String, Object?> toJson() => {
    'lat': lat,
    'lon': lon,
    'acc': accuracy,
    'speed': speed,
    'alt': altitude,
    'ts': time.millisecondsSinceEpoch,
    'simulated': simulated,
    'accessory': accessory,
  };
  factory GpsFix.fromJson(Map<String, dynamic> j) => GpsFix.fromChannel(j);
}

/// Great-circle distance in metres (haversine, mean Earth radius 6,371,008.8 m).
double haversineMetres(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371008.8;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLon = rad(lon2 - lon1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(a)));
}

/// Per-sport thresholds. PROVISIONAL until Challenge's GPS_RECORDING.md (plausibility, spoofing).
class GpsRules {
  const GpsRules({
    required this.maxSpeed,
    required this.autoPauseBelow,
    this.maxAccuracy = 25,
    this.autoPauseAfter = const Duration(seconds: 8),
  });

  /// Implied speed above this between two fixes is a jump (glitch or spoof); the fix is dropped. m/s.
  final double maxSpeed;

  /// Below this speed for [autoPauseAfter] the recording auto-pauses (time stops). m/s.
  final double autoPauseBelow;

  /// Fixes worse than this horizontal accuracy are ignored. Metres.
  final double maxAccuracy;
  final Duration autoPauseAfter;

  /// Challenge GPS_RECORDING.md §7 (Q4 ruling, [C3] placeholders until measured on a real iPhone, OQ-G4):
  /// segment ceilings walk/hike 4, run 8, ride 25 m/s; auto-pause below 0.5 m/s (ride 1.0); G-P1 h_acc ≤ 25 m.
  /// The same limits without client auto-pause (Brand §2.4: no auto-pause in v1; the server does its own).
  GpsRules get withoutAutoPause => GpsRules(
    maxSpeed: maxSpeed,
    autoPauseBelow: 0,
    maxAccuracy: maxAccuracy,
    autoPauseAfter: autoPauseAfter,
  );

  static GpsRules forSport(String sport) => switch (sport) {
    'WALK' || 'HIKE' => const GpsRules(maxSpeed: 4, autoPauseBelow: 0.5),
    'RIDE' => const GpsRules(maxSpeed: 25, autoPauseBelow: 1.0),
    _ => const GpsRules(maxSpeed: 8, autoPauseBelow: 0.5), // RUN
  };
}

enum RecordingState { recording, paused, autoPaused, stopped }

/// Why a fix was not used (diagnostics now; Challenge's trust signals later).
enum FixRejection { inaccurate, outOfOrder, jump }

class GpsRecording {
  GpsRecording({
    required this.sport,
    required this.startedAt,
    String? id,
    GpsRules? rules,
  }) : id = id ?? newRecordingId(),
       rules = rules ?? GpsRules.forSport(sport);

  /// The recording's UUID: Challenge §2.1 source_id and the upload's idempotency key.
  final String id;
  final String sport;
  final DateTime startedAt;
  final GpsRules rules;

  /// Accepted fixes, in order. A `null` entry marks a pause break (the route has a gap there).
  final List<GpsFix?> route = [];

  /// Every fix received while not manually paused, including the ones this client dropped. Challenge §2.1:
  /// the upload is the raw, untrimmed points; the server applies its own filters.
  final List<GpsFix> raw = [];

  /// Manual pauses as [start, end) (end null while paused). Sent with the upload.
  final List<(DateTime, DateTime?)> pauses = [];
  double distanceMetres = 0;
  Duration moving = Duration.zero;
  RecordingState state = RecordingState.recording;
  final Map<FixRejection, int> rejected = {
    for (final r in FixRejection.values) r: 0,
  };

  /// Auto-pause hooks (UI copy, haptics). Called on the transition only.
  void Function()? onAutoPause, onAutoResume;

  GpsFix? _last;
  DateTime? _slowSince;

  List<GpsFix> get points => [for (final p in route) ?p];

  /// Seconds per kilometre over moving time; null until there is distance.
  double? get paceSecPerKm => distanceMetres < 1
      ? null
      : moving.inMilliseconds / 1000 / (distanceMetres / 1000);

  /// Feeds one fix. Returns why it was dropped, or null when it was used (or ignored while paused).
  FixRejection? add(GpsFix f) {
    if (state == RecordingState.stopped || state == RecordingState.paused) {
      return null; // manual pause: the stream may still deliver; nothing is counted
    }
    raw.add(f);
    if (f.accuracy < 0 || f.accuracy > rules.maxAccuracy) {
      return _reject(FixRejection.inaccurate);
    }
    final last = _last;
    if (last != null && !f.time.isAfter(last.time)) {
      return _reject(FixRejection.outOfOrder);
    }
    if (last == null) {
      _keep(f);
      return null;
    }
    final d = haversineMetres(last.lat, last.lon, f.lat, f.lon);
    final dt = f.time.difference(last.time);
    final implied = d / (dt.inMilliseconds / 1000);
    if (implied > rules.maxSpeed) return _reject(FixRejection.jump);

    final speed = f.speed >= 0 ? f.speed : implied;
    if (speed < rules.autoPauseBelow) {
      _slowSince ??= last.time;
      if (state == RecordingState.recording &&
          f.time.difference(_slowSince!) >= rules.autoPauseAfter) {
        state = RecordingState.autoPaused;
        route.add(null);
        onAutoPause?.call();
      }
    } else {
      _slowSince = null;
      if (state == RecordingState.autoPaused) {
        // Resume: no distance or time across the pause; this fix starts the next segment.
        state = RecordingState.recording;
        onAutoResume?.call();
        _keep(f);
        return null;
      }
    }
    if (state == RecordingState.recording) {
      distanceMetres += d;
      moving += dt;
      _keep(f);
    } else {
      _last = f; // auto-paused: follow position without drawing or counting
    }
    return null;
  }

  void _keep(GpsFix f) {
    route.add(f);
    _last = f;
  }

  FixRejection _reject(FixRejection r) {
    rejected[r] = rejected[r]! + 1;
    return r;
  }

  /// Manual pause / resume (Start/Stop screen). A resume never bridges distance across the pause.
  void pause({DateTime? at}) {
    if (state == RecordingState.recording ||
        state == RecordingState.autoPaused) {
      if (state == RecordingState.recording) route.add(null);
      state = RecordingState.paused;
      pauses.add((at ?? _last?.time ?? DateTime.now().toUtc(), null));
    }
  }

  void resume({DateTime? at}) {
    if (state == RecordingState.paused) {
      state = RecordingState.recording;
      _last = null;
      _slowSince = null;
      if (pauses.isNotEmpty && pauses.last.$2 == null) {
        pauses.last = (pauses.last.$1, at ?? DateTime.now().toUtc());
      }
    }
  }

  /// The drawn route as segments (pause and GPS gaps split it), for LvRouteLane.
  List<List<GpsFix>> get segments {
    final out = <List<GpsFix>>[[]];
    for (final p in route) {
      if (p == null) {
        if (out.last.isNotEmpty) out.add([]);
      } else {
        out.last.add(p);
      }
    }
    return [
      for (final s in out)
        if (s.isNotEmpty) s,
    ];
  }

  void stop() => state = RecordingState.stopped;

  /// D-076: start and end trimmed, for DISPLAY on this device only (summary map). Challenge §2.1/§4.3: the
  /// upload is the untrimmed raw points; the server computes distance and runs G-P3 first, then trims
  /// before storing. Never use this (or its polyline) as a scoring input.
  List<GpsFix> trimmedRoute({double metres = 200}) {
    final pts = points;
    if (pts.length < 2) return const [];
    int cut(List<int> idx) {
      var acc = 0.0;
      for (var k = 1; k < idx.length; k++) {
        final a = pts[idx[k - 1]], b = pts[idx[k]];
        acc += haversineMetres(a.lat, a.lon, b.lat, b.lon);
        if (acc >= metres) return idx[k];
      }
      return -1;
    }

    final from = cut(List.generate(pts.length, (i) => i));
    final to = cut(List.generate(pts.length, (i) => pts.length - 1 - i));
    if (from < 0 || to < 0 || from >= to) return const [];
    return pts.sublist(from, to + 1);
  }

  /// [points] false: totals only (minors, Brand §6: coordinates are never written anywhere, not even the
  /// phone's crash file).
  Map<String, Object?> toJson({bool points = true}) => {
    'v': 1,
    'id': id,
    'sport': sport,
    'started_at': startedAt.toUtc().toIso8601String(),
    'state': state.name,
    'distance_m': distanceMetres,
    'moving_ms': moving.inMilliseconds,
    'route': points ? [for (final p in route) p?.toJson()] : const [],
    'raw': points ? [for (final p in raw) p.toJson()] : const [],
    'pauses': [
      for (final (a, b) in pauses)
        [a.millisecondsSinceEpoch, b?.millisecondsSinceEpoch],
    ],
    'rejected': {for (final e in rejected.entries) e.key.name: e.value},
  };

  /// A recording restored after a crash comes back paused (unless it was stopped): the user decides to
  /// continue or finish.
  factory GpsRecording.fromJson(Map<String, dynamic> j) {
    final r = GpsRecording(
      id: j['id'] as String?,
      sport: j['sport'] as String,
      startedAt: DateTime.parse(j['started_at'] as String),
    );
    r.distanceMetres = (j['distance_m'] as num).toDouble();
    r.moving = Duration(milliseconds: (j['moving_ms'] as num).toInt());
    r.state = j['state'] == RecordingState.stopped.name
        ? RecordingState.stopped
        : RecordingState.paused;
    for (final p in j['route'] as List) {
      r.route.add(
        p == null ? null : GpsFix.fromJson(Map<String, dynamic>.from(p as Map)),
      );
    }
    for (final p in (j['raw'] as List?) ?? const []) {
      r.raw.add(GpsFix.fromJson(Map<String, dynamic>.from(p as Map)));
    }
    for (final p in (j['pauses'] as List?) ?? const []) {
      final l = p as List;
      r.pauses.add((
        DateTime.fromMillisecondsSinceEpoch(l[0] as int, isUtc: true),
        l[1] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(l[1] as int, isUtc: true),
      ));
    }
    final rej = Map<String, dynamic>.from(j['rejected'] as Map? ?? const {});
    for (final f in FixRejection.values) {
      r.rejected[f] = (rej[f.name] as num? ?? 0).toInt();
    }
    return r;
  }
}

/// Random UUID v4 (no package).
String newRecordingId() {
  final r = math.Random.secure();
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

/// Encoded polyline (Google's algorithm, 1e-5 precision). DISPLAY only (Challenge §2.1): never a scoring
/// input; the upload carries the raw points.
String encodePolyline(List<GpsFix> pts) {
  final out = StringBuffer();
  var pLat = 0, pLon = 0;
  void enc(int v) {
    var x = v < 0 ? ~(v << 1) : v << 1;
    while (x >= 0x20) {
      out.writeCharCode((0x20 | (x & 0x1f)) + 63);
      x >>= 5;
    }
    out.writeCharCode(x + 63);
  }

  for (final p in pts) {
    final lat = (p.lat * 1e5).round(), lon = (p.lon * 1e5).round();
    enc(lat - pLat);
    enc(lon - pLon);
    pLat = lat;
    pLon = lon;
  }
  return out.toString();
}

/// Where the in-progress recording lives, so a crash or a killed app does not lose it.
abstract class RecordingStore {
  /// [points] false for minors (totals only).
  Future<void> save(GpsRecording r, {bool points = true});
  Future<GpsRecording?> load();
  Future<void> clear();
}

/// App-private file under Application Support (path from the location channel's `storageDir`).
class FileRecordingStore implements RecordingStore {
  FileRecordingStore(String dir)
    : _file = File('$dir/gps_recording_in_progress.json');
  final File _file;

  @override
  Future<void> save(GpsRecording r, {bool points = true}) async {
    // Write then rename, so a crash mid-write never leaves a torn file.
    final tmp = File('${_file.path}.tmp');
    await tmp.writeAsString(jsonEncode(r.toJson(points: points)), flush: true);
    await tmp.rename(_file.path);
  }

  @override
  Future<GpsRecording?> load() async {
    if (!await _file.exists()) return null;
    try {
      return GpsRecording.fromJson(
        jsonDecode(await _file.readAsString()) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clear() async {
    if (await _file.exists()) await _file.delete();
  }
}

class MemoryRecordingStore implements RecordingStore {
  String? value;
  @override
  Future<void> save(GpsRecording r, {bool points = true}) async =>
      value = jsonEncode(r.toJson(points: points));
  @override
  Future<GpsRecording?> load() async => value == null
      ? null
      : GpsRecording.fromJson(jsonDecode(value!) as Map<String, dynamic>);
  @override
  Future<void> clear() async => value = null;
}
