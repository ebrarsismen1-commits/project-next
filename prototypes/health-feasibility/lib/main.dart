// THROWAWAY feasibility prototype (D-023). Not production code.
//
// Privacy rule for this prototype: it never prints health values
// (step counts, distances, durations, timestamps) or source/device names.
// It prints only counts, ratios, timings and whether metadata fields are filled.
//
// Run flags (--dart-define):
//   SEED=true     simulator only: request write access and write sample data
//   AUTORUN=true  run the probe right after launch
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:health/health.dart';

const bool kSeed = bool.fromEnvironment('SEED');
const bool kAutorun = bool.fromEnvironment('AUTORUN');

const readTypes = <HealthDataType>[
  HealthDataType.STEPS,
  HealthDataType.WORKOUT,
  HealthDataType.DISTANCE_WALKING_RUNNING,
];

void main() => runApp(const FeasibilityApp());

class FeasibilityApp extends StatelessWidget {
  const FeasibilityApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(home: ProbePage(), debugShowCheckedModeBanner: false);
}

class ProbePage extends StatefulWidget {
  const ProbePage({super.key});

  @override
  State<ProbePage> createState() => _ProbePageState();
}

class _ProbePageState extends State<ProbePage> {
  final Health health = Health();
  final List<String> lines = [];
  bool busy = false;

  @override
  void initState() {
    super.initState();
    if (kAutorun) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _run(_probe));
    }
  }

  void log(String key, Object? value) {
    final line = 'PNFEAS ${jsonEncode({key: value})}';
    debugPrint(line);
    // Release builds don't forward print() to the devicectl console, so the
    // same (value-free) lines also go to the app's tmp/ folder for pickup.
    try {
      File('${Directory.systemTemp.path}/pnfeas.log')
          .writeAsStringSync('$line\n', mode: FileMode.append, flush: true);
    } catch (_) {}
    setState(() => lines.add(line));
  }

  Future<void> _run(Future<void> Function() task) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await task();
    } catch (e, st) {
      log('error', {'type': e.runtimeType.toString(), 'message': '$e'});
      debugPrint('$st');
    } finally {
      setState(() => busy = false);
    }
  }

  List<HealthDataAccess> get _perms => readTypes
      .map((_) => kSeed ? HealthDataAccess.READ_WRITE : HealthDataAccess.READ)
      .toList();

  Future<void> _authorize() async {
    await health.configure();
    final before = await health.getRequestStatusForAuthorization(readTypes,
        permissions: _perms);
    log('auth.statusBefore', before?.name);
    final sw = Stopwatch()..start();
    final ok = await health.requestAuthorization(readTypes, permissions: _perms);
    log('auth.request', {'returned': ok, 'ms': sw.elapsedMilliseconds});
    final after = await health.getRequestStatusForAuthorization(readTypes,
        permissions: _perms);
    log('auth.statusAfter', after?.name);
    for (final t in readTypes) {
      log('auth.hasPermissions.${t.name}',
          await health.hasPermissions([t], permissions: [HealthDataAccess.READ]));
    }
  }

  // Simulator only. Writes data from this app, including deliberately
  // overlapping step samples, so dedup logic has something to find.
  Future<void> _seed() async {
    if (!kSeed) {
      log('seed', 'disabled (build without SEED=true)');
      return;
    }
    await _authorize();
    final now = DateTime.now();
    var written = 0;
    for (var d = 0; d < 7; d++) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: d));
      for (final h in [8, 13, 19]) {
        final s = day.add(Duration(hours: h));
        if (s.isAfter(now)) continue;
        final ok = await health.writeHealthData(
            value: 1000.0 + h * 10,
            type: HealthDataType.STEPS,
            startTime: s,
            endTime: s.add(const Duration(minutes: 30)));
        if (ok) written++;
      }
      // overlapping duplicate of the 08:00 sample
      final dup = day.add(const Duration(hours: 8, minutes: 10));
      if (dup.isBefore(now)) {
        if (await health.writeHealthData(
            value: 500,
            type: HealthDataType.STEPS,
            startTime: dup,
            endTime: dup.add(const Duration(minutes: 15)))) {
          written++;
        }
      }
    }
    for (var d = 1; d <= 2; d++) {
      final s = DateTime(now.year, now.month, now.day - d, 18);
      final ok = await health.writeWorkoutData(
          activityType: HealthWorkoutActivityType.RUNNING,
          start: s,
          end: s.add(const Duration(minutes: 35)),
          totalDistance: 5000,
          metadata: WorkoutMetadata(syncIdentifier: 'pn-seed-$d', syncVersion: 1));
      if (ok) written++;
    }
    log('seed.recordsWritten', written);
  }

  Map<String, Object?> _summarize(List<HealthDataPoint> pts) {
    int filled(bool Function(HealthDataPoint) f) => pts.where(f).length;
    final methods = <String, int>{};
    for (final p in pts) {
      methods.update(p.recordingMethod.name, (v) => v + 1, ifAbsent: () => 1);
    }
    return {
      'count': pts.length,
      'uuidFilled': filled((p) => p.uuid.isNotEmpty),
      'uuidDistinct': pts.map((p) => p.uuid).toSet().length,
      'sourceIdFilled': filled((p) => p.sourceId.isNotEmpty),
      'distinctSources': pts.map((p) => p.sourceId).toSet().length,
      'sourceNameFilled': filled((p) => p.sourceName.isNotEmpty),
      'deviceModelFilled': filled((p) => (p.deviceModel ?? '').isNotEmpty),
      'metadataFilled': filled((p) => (p.metadata ?? const {}).isNotEmpty),
      'workoutSummaryFilled': filled((p) => p.workoutSummary != null),
      'platforms': pts.map((p) => p.sourcePlatform.name).toSet().toList(),
      'recordingMethods': methods,
    };
  }

  // Pairs of overlapping samples, split by same vs different source.
  // Counts only; no values.
  ({int cross, int same}) _overlaps(List<HealthDataPoint> pts) {
    final s = [...pts]..sort((a, b) => a.dateFrom.compareTo(b.dateFrom));
    var cross = 0, same = 0;
    for (var i = 0; i < s.length; i++) {
      for (var j = i + 1; j < s.length && s[j].dateFrom.isBefore(s[i].dateTo); j++) {
        if (s[j].sourceId == s[i].sourceId) {
          same++;
        } else {
          cross++;
        }
      }
    }
    return (cross: cross, same: same);
  }

  Future<void> _probe() async {
    lines.clear();
    log('platform', defaultTargetPlatform.name);
    await _authorize();
    final now = DateTime.now();
    final from = now.subtract(const Duration(days: 30));

    for (final t in readTypes) {
      final sw = Stopwatch()..start();
      final pts = await health.getHealthDataFromTypes(
          types: [t], startTime: from, endTime: now);
      final ms = sw.elapsedMilliseconds;
      final o = _overlaps(pts);
      log('read30d.${t.name}', {
        'ms': ms,
        ..._summarize(pts),
        'crossSourceOverlaps': o.cross,
        'sameSourceOverlaps': o.same,
        'afterRemoveDuplicates': health.removeDuplicates(pts).length,
      });

      // Stable IDs: a second read must return the same UUID set.
      final again = await health.getHealthDataFromTypes(
          types: [t], startTime: from, endTime: now);
      final a = pts.map((p) => p.uuid).toSet();
      final b = again.map((p) => p.uuid).toSet();
      log('reread.${t.name}', {'sameUuidSet': a.length == b.length && a.containsAll(b)});
    }

    // Sample-volume metrics per step source (requested by Challenge for
    // DATA_MODEL §3.4). Sources are anonymised as S1, S2… with only a coarse
    // device class; no names, step counts or timestamps are printed.
    final steps30 = await health.getHealthDataFromTypes(
        types: [HealthDataType.STEPS], startTime: from, endTime: now);
    final bySource = <String, List<HealthDataPoint>>{};
    for (final p in steps30) {
      bySource.putIfAbsent(p.sourceId, () => []).add(p);
    }
    var idx = 0;
    for (final entry in bySource.entries) {
      idx++;
      final pts = entry.value;
      final hint = '${pts.first.sourceName} ${pts.first.deviceModel ?? ''}'.toLowerCase();
      final deviceClass = hint.contains('watch')
          ? 'watch'
          : (hint.contains('iphone') || hint.contains('phone')) ? 'phone' : 'other';
      final perDay = <String, List<HealthDataPoint>>{};
      for (final p in pts) {
        final d = p.dateFrom.toLocal();
        perDay.putIfAbsent('${d.year}-${d.month}-${d.day}', () => []).add(p);
      }
      final counts = perDay.values.map((l) => l.length).toList()..sort();
      num raw = 0, union = 0;
      for (final day in perDay.values) {
        raw += day.fold<num>(0, (s, p) => s + _numeric(p));
        union += _timeUnion(day);
      }
      log('stepSource.S$idx', {
        'deviceClass': deviceClass,
        'daysWithData': perDay.length,
        'samplesPerDayMedian': counts.isEmpty ? 0 : counts[counts.length ~/ 2],
        'samplesPerDayMax': counts.isEmpty ? 0 : counts.last,
        'deviceModelFilled': pts.where((p) => (p.deviceModel ?? '').isNotEmpty).length,
        'samples': pts.length,
        'overlapShare': raw == 0 ? 0 : double.parse(((raw - union) / raw).toStringAsFixed(4)),
      });
    }
    log('stepSources.distinct', bySource.length);

    // Naive sum of raw step samples vs HealthKit's de-duplicated statistics.
    // Ratio > 1 means summing raw samples would double count.
    final stepPts = await health.getHealthDataFromTypes(
        types: [HealthDataType.STEPS],
        startTime: now.subtract(const Duration(days: 7)),
        endTime: now);
    num rawSum = 0;
    for (final p in stepPts) {
      final v = p.value;
      if (v is NumericHealthValue) rawSum += v.numericValue;
    }
    var aggSum = 0;
    var aggNoManual = 0;
    var daysWithData = 0;
    final sw = Stopwatch()..start();
    for (var d = 0; d < 7; d++) {
      final end = now.subtract(Duration(days: d));
      final start = end.subtract(const Duration(days: 1));
      final day = await health.getTotalStepsInInterval(start, end);
      aggNoManual +=
          await health.getTotalStepsInInterval(start, end, includeManualEntry: false);
      aggSum += day;
      if (day > 0) daysWithData++;
    }
    double? ratio(num a, num b) =>
        b == 0 ? null : double.parse((a / b).toStringAsFixed(3));
    log('steps7d', {
      'aggregateCallsMs': sw.elapsedMilliseconds,
      'daysWithData': daysWithData,
      'rawSumOverAggregate': ratio(rawSum, aggSum),
      'aggregateWithoutManualOverAll': ratio(aggNoManual, aggSum),
    });
    log('done', true);
  }

  num _numeric(HealthDataPoint p) {
    final v = p.value;
    return v is NumericHealthValue ? v.numericValue : 0;
  }

  // Same-source time-union (DATABASE_SCHEMA §4.2): max rate per segment.
  num _timeUnion(List<HealthDataPoint> pts) {
    final bounds = <int>{};
    for (final p in pts) {
      bounds
        ..add(p.dateFrom.millisecondsSinceEpoch)
        ..add(p.dateTo.millisecondsSinceEpoch);
    }
    final b = bounds.toList()..sort();
    num total = 0;
    for (final p in pts.where((p) => !p.dateTo.isAfter(p.dateFrom))) {
      total += _numeric(p); // zero-duration samples count as points
    }
    for (var i = 0; i + 1 < b.length; i++) {
      final s = b[i], e = b[i + 1];
      double maxRate = 0;
      for (final p in pts) {
        final ps = p.dateFrom.millisecondsSinceEpoch, pe = p.dateTo.millisecondsSinceEpoch;
        if (pe <= ps || ps > s || pe < e) continue;
        final r = _numeric(p) / (pe - ps);
        if (r > maxRate) maxRate = r.toDouble();
      }
      total += maxRate * (e - s);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Health feasibility (throwaway)')),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(spacing: 12, children: [
              FilledButton(
                  key: const Key('probe'),
                  onPressed: busy ? null : () => _run(_probe),
                  child: const Text('Run probe')),
              if (kSeed)
                OutlinedButton(
                    key: const Key('seed'),
                    onPressed: busy ? null : () => _run(_seed),
                    child: const Text('Seed (simulator)')),
            ]),
          ),
          if (busy) const LinearProgressIndicator(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final l in lines) Text(l, style: const TextStyle(fontSize: 11))
              ],
            ),
          ),
        ]),
      );
}
