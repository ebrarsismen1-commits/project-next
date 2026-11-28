// DEV ONLY (D-076 engineering check, not a product screen): drives the native CoreLocation channel and the
// recording model on a simulator route. Shown only in builds with --dart-define=DEV_GPS_HARNESS=true; the
// real screens come from Brand's GPS spec.
import 'dart:async';

import 'package:flutter/material.dart';

import '../core/gps_recording.dart';
import '../core/location_channel.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';

const devGpsHarness = bool.fromEnvironment('DEV_GPS_HARNESS');

class GpsHarnessApp extends StatelessWidget {
  const GpsHarnessApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: levelTheme(Brightness.dark, const Locale('en')),
    home: const _Harness(),
  );
}

class _Harness extends StatefulWidget {
  const _Harness();
  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  GpsRecorder? _rec;
  String _status = '…';
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    const ch = LocationChannel();
    final dir = await ch.storageDir();
    final rec = GpsRecorder(store: FileRecordingStore(dir!));
    final restored = await rec.restore();
    final p = await ch.status();
    setState(() {
      _rec = rec;
      _status =
          'permission: ${p.name}${restored != null ? ' · restored (paused)' : ''}';
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = _rec?.recording;
    final pace = r?.paceSecPerKm;
    String fmt(Duration d) =>
        '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
    final lines = [
      _status,
      'state: ${r?.state.name ?? '-'}',
      'distance: ${r == null ? '-' : '${(r.distanceMetres / 1000).toStringAsFixed(3)} km'}',
      'moving: ${r == null ? '-' : fmt(r.moving)}',
      'pace: ${pace == null ? '-' : '${fmt(Duration(seconds: pace.round()))} /km'}',
      'points: ${r?.points.length ?? 0} · rejected: ${r?.rejected.values.fold<int>(0, (a, b) => a + b) ?? 0}',
      if (r != null && r.points.isNotEmpty)
        'last: ${r.points.last.lat.toStringAsFixed(5)}, ${r.points.last.lon.toStringAsFixed(5)} ±${r.points.last.accuracy.toStringAsFixed(0)} m',
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const LvPageTitle('GPS harness (DEV)'),
            const SizedBox(height: 16),
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(l, key: Key('gps-$l'.split(':').first)),
              ),
            const SizedBox(height: 24),
            LvButton.primary(
              label: 'Start (RUN)',
              fullWidth: true,
              disabledReason: 'Loading',
              onPressed: _rec == null
                  ? null
                  : () async {
                      final ok = await _rec!.start('RUN');
                      final p = await const LocationChannel().status();
                      setState(
                        () => _status = 'permission: ${p.name} · start: $ok',
                      );
                    },
            ),
            const SizedBox(height: 8),
            LvButton.outline(
              label: 'Stop',
              fullWidth: true,
              disabledReason: 'Not recording',
              onPressed: _rec?.recording == null
                  ? null
                  : () async {
                      final done = await _rec!.stop();
                      // DEV: no upload exists yet, so discard the kept file now.
                      await _rec!.uploadAcknowledged();
                      setState(
                        () => _status =
                            'stopped: ${(done!.distanceMetres / 1000).toStringAsFixed(3)} km, '
                            'polyline ${encodePolyline(done.trimmedRoute()).length} chars',
                      );
                    },
            ),
          ],
        ),
      ),
    );
  }
}
