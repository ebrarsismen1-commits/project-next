// D-076 live GPS recording (Brand GPS_RECORDING.md, DD-041; Challenge GPS_RECORDING.md): Track "+" entry
// sheet, S-323 primer, S-320 pre-start, S-321 live, S-322 summary. One focused flow outside the tab shell.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../core/api.dart';
import '../core/device_timezone.dart';
import '../core/format.dart';
import '../core/gps_recording.dart';
import '../core/location_channel.dart';
import '../design_system/arena_components.dart' show LvSegmented;
import '../design_system/level_theme.dart';
import '../design_system/tokens.g.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'track.dart' show trackProvider;

const _sports = ['RUN', 'WALK', 'RIDE'];
const locationPurpose = 'LOCATION_RECORDING';

/// GPS unit labels in the user's unit (S-015), taken from the copy keys (Brand P2: TR imperial reads "mil",
/// "/mil", "mil/sa"), without the placeholder or the bidi isolates the ar strings carry.
({String dist, String pace, String speed}) gpsUnits(AppLocalizations l) {
  String label(String formatted) =>
      formatted.replaceAll(RegExp('[\u2066-\u2069]'), '').trim();
  return unitsImperial
      ? (
          dist: label(l.unitMi('')),
          pace: label(l.recPaceValueMi('')),
          speed: label(l.recSpeedValueMph('')),
        )
      : (
          dist: label(l.unitKm('')),
          pace: label(l.recPaceValue('')),
          speed: label(l.recSpeedValue('')),
        );
}

/// Server activity type for a recording sport (the same values HealthKit imports use).
String apiActivityType(String sport) => switch (sport) {
  'WALK' => 'walking',
  'RIDE' => 'cycling',
  _ => 'running',
};

String _sportLabel(AppLocalizations l, String sport) => switch (sport) {
  'WALK' => l.sportWalking,
  'RIDE' => l.sportCycling,
  _ => l.sportRunning,
};

/// Brand §1: Track "+" offers live recording first, then the manual sheet (S-310). Returns 'live', 'manual'
/// or null.
Future<String?> showRecordEntrySheet(BuildContext context, Api api) async {
  final l = AppLocalizations.of(context);
  // Consent turned off explicitly (a row says granted=false) disables the live row (Brand §4). Never asked
  // yet: the primer asks.
  bool? consent;
  try {
    final rows = await api.get('/me/consents') as List;
    for (final r in rows) {
      if (r['purpose'] == locationPurpose) consent = r['granted'] == true;
    }
  } catch (_) {}
  if (!context.mounted) return null;
  final off = consent == false;
  return showLvSheet<String>(
    context: context,
    useSafeArea: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(0, 8, 0, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LvListRow(
              key: const Key('recEntryLive'),
              leading: const LvIconTile(icon: LvIcons.trackOutline, size: 24),
              title: l.recEntryLive,
              subtitle: off ? l.recConsentOff : l.recEntryLiveSub,
              onTap: off ? null : () => Navigator.of(ctx).pop('live'),
            ),
            LvListRow(
              key: const Key('recEntryManual'),
              leading: const LvIconTile(icon: LvIcons.add, size: 24),
              title: l.recEntryManual,
              onTap: () => Navigator.of(ctx).pop('manual'),
            ),
          ],
        ),
      ),
    ),
  );
}

enum _Phase { loading, primer, preStart, live, summary }

class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({this.channel = const LocationChannel(), super.key});
  final LocationChannel channel;
  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen> {
  static const _prefs = FlutterSecureStorage();
  _Phase phase = _Phase.loading;
  String sport = 'RUN';
  bool minor = false;
  LocationPermission perm = LocationPermission.notDetermined;
  bool precise = true;
  GpsRecorder? rec;
  GpsRecording? done;
  bool interrupted = false;
  bool timeOnly = false;

  /// Brand GPS_RECORDING §2.4: in-app touch lock for a phone in a pocket or on a bar mount.
  bool _locked = false;

  // Live clock: whole seconds counted by the 1 s tick while recording; stops while paused (Brand §2.4).
  int _seconds = 0;
  Timer? _tick;
  int _heroMode =
      0; // 0 distance, 1 time, 2 pace/speed (Brand §2.1: tap cycles)
  int _kmAnnounced = 0;
  bool _searchTimeout = false;
  Timer? _searchTimer;
  bool saving = false;
  String? saveError;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final api = ref.read(apiProvider);
    try {
      final me = await api.get('/me') as Map;
      minor = me['is_minor'] == true;
    } catch (_) {}
    try {
      sport = await _prefs.read(key: 'rec_last_sport') ?? 'RUN';
    } catch (_) {}
    if (!_sports.contains(sport)) sport = 'RUN';
    var consent = false;
    try {
      final rows = await api.get('/me/consents') as List;
      consent = rows.any(
        (r) => r['purpose'] == locationPurpose && r['granted'] == true,
      );
    } catch (_) {}
    try {
      perm = await widget.channel.status();
      if (perm == LocationPermission.whenInUse) {
        precise = await widget.channel.preciseOn();
      }
    } catch (_) {}
    String? dir;
    try {
      dir = await widget.channel.storageDir();
    } catch (_) {}
    rec = GpsRecorder(
      store: dir == null ? MemoryRecordingStore() : FileRecordingStore(dir),
      channel: widget.channel,
      minor: minor,
    );
    // Brand §7: an app killed mid-recording comes back here with everything up to the last fix.
    final left = await rec!.restore();
    if (!mounted) return;
    setState(() {
      if (left != null) {
        sport = left.sport;
        interrupted = left.state != RecordingState.stopped;
        if (left.state == RecordingState.stopped) {
          done = left;
          phase = _Phase.summary;
        } else {
          phase = _Phase.live;
          _seconds = left.moving.inSeconds;
          _startTick();
        }
      } else {
        phase = consent && perm != LocationPermission.notDetermined
            ? _Phase.preStart
            : _Phase.primer;
      }
    });
    if (phase == _Phase.preStart) _armSearchTimer();
  }

  void _armSearchTimer() {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(seconds: 10), () {
      if (mounted) setState(() => _searchTimeout = true);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _searchTimer?.cancel();
    super.dispose();
  }

  void _startTick() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final st = rec?.recording?.state;
      if (st != null &&
          st != RecordingState.paused &&
          st != RecordingState.stopped) {
        _seconds++;
      }
      _announceKm();
      setState(() {});
    });
  }

  // Brand §2.1: one announcement and one light haptic per full km.
  void _announceKm() {
    final r = rec?.recording;
    if (r == null) return;
    final km = (r.distanceMetres / _unitM).floor();
    if (km > _kmAnnounced) {
      _kmAnnounced = km;
      HapticFeedback.lightImpact();
      final l = AppLocalizations.of(context);
      // ignore: deprecated_member_use (sendAnnouncement needs a FlutterView; one window here)
      SemanticsService.announce(
        unitsImperial
            ? l.recSplitAnnounceMi(km, _paceText(r.paceSecPerKm))
            : l.recSplitAnnounce(km, _paceText(r.paceSecPerKm)),
        Directionality.of(context),
      );
    }
  }

  // --- actions ---

  Future<void> _primerContinue() async {
    final api = ref.read(apiProvider);
    try {
      await api.post('/me/consents', {
        'purpose': locationPurpose,
        'granted': true,
        'notice_version': 'pending-legal-v0',
      });
    } catch (_) {}
    try {
      perm = await widget.channel.requestWhenInUse();
      if (perm == LocationPermission.whenInUse) {
        precise = await widget.channel.preciseOn();
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() => phase = _Phase.preStart);
    _armSearchTimer();
  }

  Future<void> _start({bool withoutGps = false}) async {
    try {
      await _prefs.write(key: 'rec_last_sport', value: sport);
    } catch (_) {}
    var ok = false;
    if (!withoutGps) {
      try {
        ok = await rec!.start(sport);
      } catch (_) {}
    }
    timeOnly = !ok;
    rec!.recording ??= GpsRecording(
      sport: sport,
      startedAt: DateTime.now().toUtc(),
    );
    _seconds = 0;
    _startTick();
    if (mounted) setState(() => phase = _Phase.live);
  }

  Future<void> _pauseResume() async {
    final r = rec!.recording!;
    if (r.state == RecordingState.paused) {
      rec!.resume();
    } else {
      await rec!.pause();
    }
    setState(() {});
  }

  Future<void> _finish() async {
    _tick?.cancel();
    final elapsed = _elapsed;
    final r = await rec!.stop();
    setState(() {
      done = r;
      _finalElapsed = elapsed;
      phase = _Phase.summary;
    });
  }

  Duration? _finalElapsed;

  Future<void> _confirmFinish() async {
    final l = AppLocalizations.of(context);
    final yes = await showLvDialog<bool>(
      context: context,
      builder: (ctx) => LvDialog(
        title: Text(l.recFinishConfirmTitle),
        content: Text(l.recFinishConfirmBody),
        actions: [
          LvButton.text(
            label: l.recCancel,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          LvButton.primary(
            label: l.recFinish,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (yes == true) await _finish();
  }

  /// Live: the stopwatch. Restored after a crash: the recorded moving time. Summary: frozen at Finish.
  Duration get _elapsed {
    if (_finalElapsed != null) return _finalElapsed!;
    final r = done ?? rec?.recording;
    if (r == null) return Duration.zero;
    return _seconds > 0 ? Duration(seconds: _seconds) : r.moving;
  }

  Future<void> _save({bool keepRoute = true}) async {
    final r = done!;
    setState(() {
      saving = true;
      saveError = null;
    });
    final tz = await deviceTimezone();
    final elapsed = _elapsed;
    final body = {
      'recording_id': r.id,
      'activity_type': apiActivityType(r.sport),
      'started_at': r.startedAt.toIso8601String(),
      'ended_at': r.startedAt.add(elapsed).toIso8601String(),
      'timezone': tz,
      'summary': {
        'distance_m': r.distanceMetres,
        'moving_s': r.moving.inSeconds,
        'elapsed_s': elapsed.inSeconds,
        'pause_count': r.pauses.length,
      },
      // Challenge §2.1: raw, untrimmed points; minors' points are processed in memory and never stored.
      'points': [for (final p in r.raw) p.toJson()],
      'pauses': [
        for (final (a, b) in r.pauses)
          [a.millisecondsSinceEpoch, b?.millisecondsSinceEpoch],
      ],
      'keep_route': keepRoute && !minor,
    };
    try {
      await ref.read(apiProvider).post('/track/gps-activities', body, {
        'Idempotency-Key': r.id,
      });
      await rec!.uploadAcknowledged();
      ref.invalidate(trackProvider);
      if (mounted) context.pop(true);
    } catch (_) {
      // Brand §7: kept on the phone (the crash file stays until acknowledged) and tried again later.
      if (mounted) {
        setState(() {
          saving = false;
          saveError = AppLocalizations.of(context).recErrorSaveFailed;
        });
      }
    }
  }

  Future<void> _discard() async {
    final l = AppLocalizations.of(context);
    final yes = await showLvDialog<bool>(
      context: context,
      builder: (ctx) => LvDialog(
        title: Text(l.recDiscardConfirmTitle),
        content: Text(l.recDiscardConfirmBody),
        actions: [
          LvButton.text(
            label: l.recCancel,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          LvButton.destructive(
            label: l.recDiscard,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await rec!.uploadAcknowledged();
    if (mounted) context.pop(false);
  }

  // --- formatting ---

  // D-079 (US launch): GPS follows the units preference (S-015): miles, /mi and mph when imperial; splits and the
  // VoiceOver announcement go per mile. Display only: the server always gets metres.
  double get _unitM => unitsImperial ? metresPerMile : 1000;
  String _distUnit(AppLocalizations l) => gpsUnits(l).dist;
  String _paceUnit(AppLocalizations l) => gpsUnits(l).pace;
  String _speedUnit(AppLocalizations l) => gpsUnits(l).speed;

  String _dist(double m) {
    final loc = Localizations.localeOf(context).toLanguageTag();
    final f = appDecimal(loc)
      ..minimumFractionDigits = 2
      ..maximumFractionDigits = 2;
    return f.format(m / _unitM);
  }

  String _clock(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    String two(int x) => x.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  /// Pace per the user's distance unit, from seconds per km.
  String _paceText(double? secPerKm) =>
      _mmss(secPerKm == null ? null : secPerKm * _unitM / 1000);

  String _mmss(double? secPerUnit) {
    if (secPerUnit == null || secPerUnit.isInfinite || secPerUnit > 3600) {
      return '–:–';
    }
    final s = secPerUnit.round();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  /// Brand §2.1: rolling 30 s pace, "–:–" until 100 m.
  double? _livePace(GpsRecording r) {
    if (r.distanceMetres < 100) return null;
    final pts = r.points;
    if (pts.length < 2) return r.paceSecPerKm;
    final end = pts.last;
    var i = pts.length - 1;
    var d = 0.0;
    while (i > 0 && end.time.difference(pts[i - 1].time).inSeconds <= 30) {
      d += haversineMetres(
        pts[i - 1].lat,
        pts[i - 1].lon,
        pts[i].lat,
        pts[i].lon,
      );
      i--;
    }
    final dt = end.time.difference(pts[i].time).inMilliseconds / 1000;
    if (d < 20 || dt <= 0) return r.paceSecPerKm;
    return dt / (d / 1000);
  }

  String _speedText(double? secPerKm) {
    if (secPerKm == null || secPerKm <= 0) return '–';
    final loc = Localizations.localeOf(context).toLanguageTag();
    return appDecimal1(loc).format(3600 / (secPerKm * _unitM / 1000));
  }

  List<List<LatLon>> _lane(GpsRecording r) => [
    for (final s in r.segments) [for (final p in s) (lat: p.lat, lon: p.lon)],
  ];

  // --- build ---

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: LvAppBar(
        automaticallyImplyLeading: false,
        leading: phase == _Phase.live || phase == _Phase.summary
            ? null
            : LvIconButton(
                icon: LvIcons.back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.pop(),
              ),
        actions: [
          if (phase == _Phase.live && !_locked)
            LvIconButton(
              key: const Key('recLock'),
              icon: LvIcons.private,
              tooltip: l.recLock,
              onPressed: () => setState(() => _locked = true),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: switch (phase) {
          _Phase.loading => const LvSkeleton(rows: 3),
          _Phase.primer => _primer(l),
          _Phase.preStart => _preStart(l),
          _Phase.live => Stack(
            children: [
              // While locked, the live screen keeps updating but takes no touches.
              AbsorbPointer(absorbing: _locked, child: _live(l)),
              if (_locked) _unlockLayer(l),
            ],
          ),
          _Phase.summary => _summary(l),
        },
      ),
    );
  }

  /// Hold to unlock. Holds are not accessible gestures, so with VoiceOver, Switch Control or Full Keyboard
  /// Access a single activation unlocks (as the Finish hold does).
  Widget _unlockLayer(AppLocalizations l) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final assistive = MediaQuery.of(context).accessibleNavigation;
    void unlock() => setState(() => _locked = false);
    return Align(
      alignment: AlignmentDirectional.bottomCenter,
      child: Padding(
        // Above the Pause/Finish row (64 pt + its padding), so it never covers the controls it locks.
        padding: const EdgeInsetsDirectional.only(bottom: 120),
        child: Semantics(
          button: true,
          label: l.recUnlockHold,
          onTap: unlock,
          excludeSemantics: true,
          child: GestureDetector(
            key: const Key('recUnlock'),
            onLongPress: unlock,
            onTap: assistive ? unlock : null,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: c.surface,
                shape: StadiumBorder(side: BorderSide(color: c.lineStrong)),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: LevelSpace.s24,
                  vertical: LevelSpace.s16,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LvIcon(LvIcons.private, size: 20, color: c.inkPrimary),
                    const SizedBox(width: LevelSpace.s8),
                    Text(l.recUnlockHold, style: t.labelLarge),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// S-323 (Brand §4): the S-017 layout; Continue turns on LOCATION_RECORDING and asks When In Use only.
  Widget _primer(AppLocalizations l) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    Widget point(String s) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: leadAlign(context),
        children: [
          LvIcon(LvIcons.check, size: 22, color: c.inkPrimary),
          const SizedBox(width: LevelSpace.s12),
          Expanded(child: Text(s, style: t.bodyLarge)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: LevelSpace.gutter,
            ),
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: LvIcon(
                  LvIcons.trackOutline,
                  size: 48,
                  color: c.inkPrimary,
                ),
              ),
              const SizedBox(height: LevelSpace.s20),
              Semantics(
                header: true,
                child: Text(l.recPrimerTitle, style: t.questionTitle),
              ),
              const SizedBox(height: LevelSpace.s12),
              Text(l.recPrimerBody, style: t.bodyLarge),
              const SizedBox(height: LevelSpace.s16),
              point(l.recPrimerPoint1),
              point(minor ? l.recPrimerPoint2Minor : l.recPrimerPoint2),
              point(l.recPrimerPoint3),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
          child: Column(
            children: [
              LvButton.primary(
                key: const Key('recPrimerContinue'),
                label: l.actionContinue,
                fullWidth: true,
                onPressed: _primerContinue,
              ),
              const SizedBox(height: LevelSpace.s8),
              LvButton.text(
                label: l.actionNotNow,
                fullWidth: true,
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// S-320 (Brand §1): kicker, sport lanes, GPS row, Start, privacy line.
  Widget _preStart(AppLocalizations l) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final denied =
        perm == LocationPermission.denied ||
        perm == LocationPermission.restricted;
    final ready =
        perm == LocationPermission.whenInUse ||
        perm == LocationPermission.always;
    return ListView(
      padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
      children: [
        LvKicker(l.recKicker),
        const SizedBox(height: LevelSpace.s16),
        LvSegmented(
          labels: [for (final s in _sports) _sportLabel(l, s)],
          index: _sports.indexOf(sport),
          onChanged: (i) => setState(() => sport = _sports[i]),
        ),
        const SizedBox(height: LevelSpace.s24),
        if (denied) ...[
          LvBanner.error(
            message: '${l.recPermDeniedTitle}. ${l.recPermDeniedBody}',
          ),
          LvButton.text(
            label: l.recPermOpenSettings,
            onPressed: () => widget.channel.openSettings(),
          ),
        ] else
          Row(
            children: [
              LvSignalBars(bars: ready ? 3 : 0, searching: !ready),
              const SizedBox(width: LevelSpace.s12),
              Expanded(
                child: Text(
                  ready ? l.recGpsReady : l.recGpsSearching,
                  style: t.bodyLarge,
                ),
              ),
            ],
          ),
        if (ready && !precise) ...[
          const SizedBox(height: LevelSpace.s12),
          LvBanner.info(message: l.recPreciseOffBody),
          LvButton.text(
            label: l.recPreciseAllowOnce,
            onPressed: () async {
              final ok = await widget.channel.requestPrecise();
              if (mounted) setState(() => precise = ok);
            },
          ),
        ],
        const SizedBox(height: LevelSpace.s32),
        LvButton.primary(
          key: const Key('recStart'),
          label: l.recStart,
          fullWidth: true,
          tall: true, // Brand §1: Start is 64 tall
          onPressed: denied ? null : () => _start(),
          disabledReason: l.recPermDeniedTitle,
        ),
        if (denied || (_searchTimeout && !ready))
          LvButton.text(
            key: const Key('recStartWithoutGps'),
            label: l.recStartWithoutGps,
            fullWidth: true,
            onPressed: () => _start(withoutGps: true),
          ),
        const SizedBox(height: LevelSpace.s12),
        Text(
          minor ? l.recPrivacyLineMinor : l.recPrivacyLine,
          textAlign: TextAlign.center,
          style: t.bodySmall!.copyWith(color: c.inkSecondary),
        ),
      ],
    );
  }

  Widget _label(String s) => Text(
    upperFor(Localizations.localeOf(context), s),
    semanticsLabel: s,
    style: pistStyle(
      LevelTypePist.label,
      color: LevelColors.of(context).inkSecondary,
    ),
  );

  /// S-321 (Brand §2).
  Widget _live(AppLocalizations l) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final r = rec?.recording;
    if (r == null) return const SizedBox.shrink();
    final paused = r.state == RecordingState.paused;
    final ride = r.sport == 'RIDE';
    final values = [
      (l.recLabelDistance, _dist(r.distanceMetres), _distUnit(l)),
      (l.recLabelTime, _clock(_elapsed), ''),
      ride
          ? (l.recLabelSpeed, _speedText(r.paceSecPerKm), _speedUnit(l))
          : (l.recLabelPace, _paceText(_livePace(r)), _paceUnit(l)),
    ];
    final hero = values[_heroMode];
    final stats = [
      for (var i = 0; i < 3; i++)
        if (i != _heroMode) values[i],
    ];
    final ink = paused ? c.inkSecondary : c.inkPrimary;
    final big = MediaQuery.textScalerOf(context).scale(1) >= 2.0;
    final lastFix = r.points.isEmpty ? null : r.points.last;
    final weak = lastFix != null && lastFix.accuracy > 30;
    final lost =
        !timeOnly &&
        !paused &&
        lastFix != null &&
        DateTime.now().toUtc().difference(lastFix.time).inSeconds > 15;
    Widget stat((String, String, String) v) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            LvFixedDigits(
              v.$2,
              style: pistStyle(LevelTypePist.stat, color: ink),
            ),
            if (v.$3.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(v.$3, style: t.bodyMedium),
            ],
          ],
        ),
        _label(v.$1),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (paused) LvBanner.info(message: l.recPausedBanner),
        if (interrupted && paused)
          LvBanner.info(message: l.recErrorInterrupted),
        if (weak) LvBanner.info(message: l.recGpsWeak),
        if (lost) LvBanner.info(message: l.recGpsLost),
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: LevelSpace.gutter,
              vertical: LevelSpace.s12,
            ),
            children: [
              Row(
                children: [
                  Expanded(child: LvKicker(_sportLabel(l, r.sport))),
                  if (!timeOnly) ...[
                    const SizedBox(width: LevelSpace.s8),
                    LvSignalBars(bars: weak ? 1 : (lost ? 0 : 3)),
                  ],
                ],
              ),
              const SizedBox(height: LevelSpace.s16),
              // Hero: one live region; tap cycles distance → time → pace (Brand §2.1).
              Semantics(
                liveRegion: true,
                button: true,
                label: '${values[0].$2} km, ${values[1].$2}',
                excludeSemantics: true,
                child: GestureDetector(
                  key: const Key('recHero'),
                  onTap: () => setState(() => _heroMode = (_heroMode + 1) % 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: LvFixedDigits(
                            hero.$2,
                            style: pistStyle(LevelTypePist.hero, color: ink),
                          ),
                        ),
                      ),
                      if (hero.$3.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text(hero.$3, style: t.titleMedium),
                      ],
                    ],
                  ),
                ),
              ),
              _label(hero.$1),
              const SizedBox(height: LevelSpace.s16),
              if (big) ...[
                stat(stats[0]),
                const SizedBox(height: LevelSpace.s12),
                stat(stats[1]),
              ] else
                Row(
                  children: [
                    Expanded(child: stat(stats[0])),
                    Expanded(child: stat(stats[1])),
                  ],
                ),
              const SizedBox(height: LevelSpace.s20),
              if (!timeOnly) LvRouteLane(segments: _lane(r)),
              const SizedBox(height: LevelSpace.s12),
              // Q1 (governance): a recording never counts toward the steps par; the server decides.
              Text(l.recParAfterSave, style: t.bodySmall),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
          child: big
              ? Column(
                  children: [
                    _pauseButton(l, paused),
                    const SizedBox(height: LevelSpace.s16),
                    _finishButton(l),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _pauseButton(l, paused)),
                    const SizedBox(width: LevelSpace.s16),
                    _finishButton(l),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _pauseButton(AppLocalizations l, bool paused) => LvButton.outline(
    key: const Key('recPause'),
    label: paused ? l.recResume : l.recPause,
    fullWidth: true,
    onPressed: _pauseResume,
  );

  Widget _finishButton(AppLocalizations l) => LvHoldButton(
    key: const Key('recFinish'),
    label: l.recFinish,
    hint: l.recFinishHold,
    onComplete: _finish,
    onAssistiveActivate: _confirmFinish,
  );

  /// S-322 (Brand §3).
  Widget _summary(AppLocalizations l) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final r = done!;
    final loc = Localizations.localeOf(context).toLanguageTag();
    final ride = r.sport == 'RIDE';
    final elapsed = _elapsed;
    final tooShort =
        elapsed.inSeconds < 60 || (r.raw.isNotEmpty && r.distanceMetres < 50);
    final start = appDigits(DateFormat.Hm(loc)).format(r.startedAt.toLocal());
    // Splits (≥ 1 km, or 1 mi when imperial): time at each full unit along the accepted points.
    final splits = <Duration>[];
    if (r.distanceMetres >= _unitM) {
      var acc = 0.0;
      var lastKmTime = r.startedAt;
      for (final seg in r.segments) {
        for (var i = 1; i < seg.length; i++) {
          acc += haversineMetres(
            seg[i - 1].lat,
            seg[i - 1].lon,
            seg[i].lat,
            seg[i].lon,
          );
          if (acc >= (splits.length + 1) * _unitM) {
            splits.add(seg[i].time.difference(lastKmTime));
            lastKmTime = seg[i].time;
          }
        }
      }
    }
    final avg = splits.isEmpty
        ? 1.0
        : splits.map((d) => d.inSeconds).reduce((a, b) => a + b) /
              splits.length;
    return ListView(
      padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
      children: [
        if (interrupted) LvBanner.info(message: l.recErrorInterrupted),
        Semantics(
          header: true,
          child: LvKicker('${_sportLabel(l, r.sport)} · $start'),
        ),
        const SizedBox(height: LevelSpace.s8),
        Text(l.recSummaryTitle, style: t.titleMedium),
        const SizedBox(height: LevelSpace.s12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            LvFixedDigits(
              _dist(r.distanceMetres),
              style: pistStyle(LevelTypePist.hero, color: c.inkPrimary),
            ),
            const SizedBox(width: 6),
            Text(_distUnit(l), style: t.titleMedium),
          ],
        ),
        const SizedBox(height: LevelSpace.s12),
        Row(
          children: [
            Expanded(
              child: LvDayTotal(
                label: l.recLabelTime,
                number: _clock(elapsed),
                unit: '',
              ),
            ),
            Expanded(
              child: ride
                  ? LvDayTotal(
                      label: l.recLabelSpeed,
                      number: _speedText(r.paceSecPerKm),
                      unit: _speedUnit(l),
                    )
                  : LvDayTotal(
                      label: l.recLabelPace,
                      number: _paceText(r.paceSecPerKm),
                      unit: _paceUnit(l),
                    ),
            ),
          ],
        ),
        const SizedBox(height: LevelSpace.s20),
        if (minor)
          LvBanner.info(message: l.recRouteMinorNote)
        else if (r.points.length > 1) ...[
          LvRouteLane(runner: false, height: 220, segments: _lane(r)),
          const SizedBox(height: LevelSpace.s8),
          Text(l.recRoutePrivateNote, style: t.bodySmall),
        ],
        if (splits.isNotEmpty) ...[
          const SizedBox(height: LevelSpace.s24),
          LvKicker(l.recSplitsTitle),
          for (var i = 0; i < splits.length; i++)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    child: Text(
                      '${i + 1}',
                      style: pistStyle(
                        LevelTypePist.rowValue,
                        color: c.inkPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: (splits[i].inSeconds / avg / 2).clamp(
                        0.05,
                        1.0,
                      ),
                      child: SizedBox(
                        height: 2,
                        child: ColoredBox(color: c.inkSecondary),
                      ),
                    ),
                  ),
                  const SizedBox(width: LevelSpace.s12),
                  Text(
                    bidi(
                      context,
                      unitsImperial
                          ? l.recPaceValueMi(
                              _mmss(splits[i].inSeconds.toDouble()),
                            )
                          : l.recPaceValue(
                              _mmss(splits[i].inSeconds.toDouble()),
                            ),
                    ),
                    style: t.bodyMedium,
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: LevelSpace.s24),
        // Q1: the server decides what counts (distance and minutes only, never steps).
        Row(
          children: [
            SizedBox(
              width: 2,
              height: 14,
              child: ColoredBox(color: LevelPistColors.of(context).finishLine),
            ),
            const SizedBox(width: LevelSpace.s8),
            Expanded(child: Text(l.recParAfterSave, style: t.bodyMedium)),
          ],
        ),
        if (r.rejected[FixRejection.jump]! > 0) ...[
          const SizedBox(height: LevelSpace.s12),
          LvBanner.info(message: l.recSpeedFiltered),
        ],
        if (saveError != null) ...[
          const SizedBox(height: LevelSpace.s12),
          LvBanner.error(message: saveError!),
        ],
        const SizedBox(height: LevelSpace.s24),
        if (tooShort) ...[
          Text(l.recTooShort, style: t.bodyLarge),
          const SizedBox(height: LevelSpace.s12),
        ] else ...[
          LvButton.primary(
            key: const Key('recSave'),
            label: l.recSave,
            fullWidth: true,
            loading: saving,
            onPressed: saving ? null : () => _save(),
          ),
          if (!minor && r.points.length > 1)
            LvButton.text(
              key: const Key('recRouteDelete'),
              label: l.recRouteDelete,
              fullWidth: true,
              onPressed: () {
                if (!saving) _save(keepRoute: false);
              },
            ),
        ],
        LvButton.destructive(
          key: const Key('recDiscard'),
          label: l.recDiscard,
          fullWidth: true,
          onPressed: () {
            if (!saving) _discard();
          },
        ),
      ],
    );
  }
}
