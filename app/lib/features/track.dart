import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:health/health.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';

import '../core/api.dart';
import '../core/device_timezone.dart';
import '../core/pending_logs.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'consent_sheets.dart';
import 'record.dart' show showRecordEntrySheet;
import 'home.dart'
    show
        daySemantic,
        fetchWeek,
        parWeekStart,
        stepsText,
        weekDays,
        weekReference;

final trackProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final api = ref.watch(apiProvider);
  // D-073: logs kept after a daily-limit reject go out again once the local date has moved on.
  try {
    await ref.read(pendingLogsProvider.notifier).retryDue(api, DateTime.now());
  } catch (_) {}
  final today = DateTime.now();
  // The par week comes from the server (same in every language), not the locale.
  final summary = await api.get('/home/summary', {
    'day': isoDate(today),
  }) as Map<String, dynamic>;
  final start = parWeekStart(summary, today);
  final results = await Future.wait([
    fetchWeek(api, start),
    api.get('/track/activities'),
    api.get('/me/consents'),
  ]);
  return {
    'week': results[0],
    'weekStart': start,
    'activities': results[1],
    'summary': summary,
    'healthConsent': (results[2] as List).any(
      (c) => c['purpose'] == 'HEALTH_STEPS' && c['granted'] == true,
    ),
  };
});

const _families = <String, String>{
  'walking': 'sportWalking',
  'running': 'sportRunning',
  'cycling': 'sportCycling',
  'swimming': 'sportSwimming',
  'traditional_strength_training': 'sportStrength',
  'yoga': 'sportPilatesYoga',
  'soccer': 'sportTeam',
  'other': 'sportOther',
};

/// Distance in the user's unit (km, or mi when imperial; two decimals like the S-322 summary) for a live GPS
/// recording of run, walk, hike or ride; null for every other row, which keeps minutes as its value.
String? gpsDistance(Map<String, dynamic> a, String loc) {
  if (a['source'] != 'APP:gps' || a['distance_m'] == null) return null;
  const sports = {'running', 'walking', 'hiking', 'cycling'};
  if (!sports.contains(a['activity_type'])) return null;
  final f = appDecimal(loc)
    ..minimumFractionDigits = 2
    ..maximumFractionDigits = 2;
  return f.format(
    (a['distance_m'] as num) / (unitsImperial ? metresPerMile : 1000),
  );
}

LvIconData sportIcon(String type) => switch (type) {
  'walking' || 'hiking' => LvIcons.sportWalk,
  'running' || 'treadmill' => LvIcons.sportRun,
  'cycling' || 'biking' => LvIcons.sportCycle,
  'swimming' => LvIcons.sportSwim,
  'traditional_strength_training' ||
  'functional_strength_training' ||
  'strength_training' => LvIcons.sportStrength,
  'yoga' || 'pilates' => LvIcons.sportMindBody,
  'soccer' || 'basketball' => LvIcons.sportTeam,
  _ => LvIcons.activityOther,
};

String sportLabel(AppLocalizations l, String type) => switch (type) {
  'walking' || 'hiking' => l.sportWalking,
  'running' || 'treadmill' => l.sportRunning,
  'cycling' || 'biking' => l.sportCycling,
  'swimming' => l.sportSwimming,
  'traditional_strength_training' ||
  'functional_strength_training' ||
  'strength_training' => l.sportStrength,
  'yoga' || 'pilates' => l.sportPilatesYoga,
  'soccer' || 'basketball' => l.sportTeam,
  _ => l.sportOther,
};

/// S-300 Track.
class TrackScreen extends ConsumerStatefulWidget {
  const TrackScreen({super.key});
  @override
  ConsumerState<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends ConsumerState<TrackScreen> {
  String? healthStatus, healthError;
  bool syncing = false;

  /// Read-only HealthKit import: steps + workouts for the last 7 days, uploaded idempotently.
  Future<void> _readHealth() async {
    final l = AppLocalizations.of(context);
    // Brand P0-1/P0-2: consent via the S-331 primer first; the OS prompt only after Continue.
    if (!await hasConsent(ref, 'HEALTH_STEPS')) {
      if (!mounted || !await showHealthPrimer(context)) return;
      await grantConsents(ref, [
        'HEALTH_STEPS',
        'HEALTH_WORKOUTS',
        'HEALTH_DISTANCE',
      ]);
    }
    setState(() {
      syncing = true;
      healthError = null;
    });
    final health = Health();
    final types = [HealthDataType.STEPS, HealthDataType.WORKOUT];
    try {
      await health.configure();
      await health.requestAuthorization(
        types,
        permissions: [HealthDataAccess.READ, HealthDataAccess.READ],
      );
      final now = DateTime.now();
      final from = now.subtract(const Duration(days: 7));
      final steps = await health.getHealthDataFromTypes(
        types: [HealthDataType.STEPS],
        startTime: from,
        endTime: now,
      );
      final workouts = await health.getHealthDataFromTypes(
        types: [HealthDataType.WORKOUT],
        startTime: from,
        endTime: now,
      );
      final api = ref.read(apiProvider);
      if (steps.isNotEmpty) {
        await api.post('/track/step-samples/batch', {
          'items': [
            for (final p in steps)
              {
                'source': 'DEVICE:healthkit',
                'source_device_key': 'healthkit:${p.sourceId}',
                'source_id': p.uuid,
                'started_at': p.dateFrom.toUtc().toIso8601String(),
                'ended_at': p.dateTo.toUtc().toIso8601String(),
                'steps': (p.value as NumericHealthValue).numericValue,
              },
          ],
        });
      }
      if (workouts.isNotEmpty) {
        final tz = await deviceTimezone();
        await api.post('/track/device-activities/batch', {
          'items': [
            for (final w in workouts)
              {
                'source': 'DEVICE:healthkit',
                'source_id': w.uuid,
                'activity_type': (w.workoutSummary?.workoutType ?? 'other')
                    .toLowerCase(),
                'started_at': w.dateFrom.toUtc().toIso8601String(),
                'ended_at': w.dateTo.toUtc().toIso8601String(),
                'timezone': tz,
                'has_workout_summary': w.workoutSummary != null,
                'distance_m': w.workoutSummary?.totalDistance.toDouble(),
              },
          ],
        });
      }
      setState(
        () => healthStatus = steps.isEmpty && workouts.isEmpty
            ? l.healthNoDataTitle
            : l.healthResultIosTitle,
      );
      ref.invalidate(trackProvider);
    } catch (_) {
      setState(() => healthError = l.sourceSyncError(l.sourceAppleHealth));
    } finally {
      if (mounted) setState(() => syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final data = ref.watch(trackProvider);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final nf = appDecimal(loc);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const SingleChildScrollView(child: LvSkeleton()),
          error: (e, _) => Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: LvBanner.error(
              message: l.errorBody,
              actionLabel: l.actionRetry,
              onAction: () => ref.invalidate(trackProvider),
            ),
          ),
          data: (d) {
            final days = weekDays(
              d['week'] as List,
              d['weekStart'] as DateTime,
            );
            final summary = d['summary'] as Map;
            final all = d['activities'] as List;
            final pending =
                ref.watch(pendingLogsProvider).value ?? const <PendingLog>[];
            final acts = all
                .where((a) => a['merged_into_id'] == null)
                .take(10)
                .toList();
            final mergedInto = {
              for (final a in all)
                if (a['merged_into_id'] != null) a['merged_into_id'],
            };
            final total = days.fold<double>(0, (s, x) => s + x.value);
            final connected = d['healthConsent'] == true;
            final lastDevice = all
                .where((a) => (a['source'] as String).startsWith('DEVICE'))
                .map((a) => DateTime.parse(a['ended_at'] as String).toLocal())
                .fold<DateTime?>(
                  null,
                  (m, x) => m == null || x.isAfter(m) ? x : m,
                );
            final status =
                healthStatus ??
                (connected && lastDevice != null
                    ? l.sourceConnected(
                        appDigits(DateFormat.MMMd(loc))
                            .add_Hm()
                            .format(lastDevice),
                      )
                    : l.sourceNotConnected);
            final par = summary['steps_par_week'] as num?;
            final totalText = stepsText(l, nf, total);
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(trackProvider),
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  LevelSpace.gutter,
                  8,
                  LevelSpace.gutter,
                  32,
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.6,
                          child: Semantics(
                            header: true,
                            child: LvPageTitle(l.trackTitle),
                          ),
                        ),
                      ),
                      LvIconButton(
                        key: const Key('logActivity'),
                        icon: LvIcons.add,
                        tooltip: l.logTitle,
                        onPressed: () async {
                          // D-076 (Brand §1): live recording first, then the manual sheet.
                          final choice = await showRecordEntrySheet(
                            context,
                            ref.read(apiProvider),
                          );
                          if (!context.mounted || choice == null) return;
                          if (choice == 'live') {
                            final saved = await context.push<bool>('/record');
                            if (saved == true) ref.invalidate(trackProvider);
                            return;
                          }
                          final saved = await showLvSheet<bool>(
                            context: context,
                            isScrollControlled: true,
                            useSafeArea: true,
                            builder: (_) => const LogActivitySheet(),
                          );
                          if (saved == true) ref.invalidate(trackProvider);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: LevelSpace.s24),
                  // "Bu hafta" label + total, then the full chart; no card (v1.2 §5.3).
                  Row(
                    children: [
                      Expanded(child: Text(l.chartThisWeek, style: n.label)),
                      summary['steps_history_days'] == null
                          ? Text('–', style: n.row)
                          : LvValue(
                              text: totalText,
                              number: nf.format(total.round()),
                              style: n.row,
                            ),
                    ],
                  ),
                  const SizedBox(height: LevelSpace.s16),
                  LvWeekChart(
                    days: days,
                    reference: weekReference(summary),
                    showRest: summary['steps_history_days'] != null,
                    semanticFor: daySemantic(context),
                  ),
                  if (healthError != null) ...[
                    const SizedBox(height: LevelSpace.s12),
                    LvBanner.error(message: healthError!),
                  ],
                  LvSection(
                    title: l.trackSectionSources,
                    children: [
                      LvSourceRow(
                        title: l.sourceAppleHealth,
                        status: status,
                        connected: connected,
                        syncing: syncing,
                        onConnect: _readHealth,
                        onSync: _readHealth,
                      ),
                    ],
                  ),
                  LvSection(
                    title: l.trackSectionRecent,
                    children: [
                      if (acts.isEmpty && pending.isEmpty)
                        LvEmptyState(
                          icon: LvIcons.sportRun,
                          title: l.trackEmptyTitle,
                          body: l.trackEmptyBody,
                        )
                      else
                        LvListGroup(
                          children: [
                            // Not synced first: kept on the phone, never in any total (D-073).
                            for (final p in pending)
                              LvActivityRow(
                                key: ValueKey('pending-${p.key}'),
                                icon: sportIcon(
                                  p.body['activity_type'] as String,
                                ),
                                title: sportLabel(
                                  l,
                                  p.body['activity_type'] as String,
                                ),
                                subtitle:
                                    '${l.sourceManual} · '
                                    '${appDigits(DateFormat.MMMd(loc)).add_Hm().format(DateTime.parse(p.body['started_at'] as String).toLocal())}',
                                valueText: l.unitMinutes(_pendingMinutes(p)),
                                valueNumber: '${_pendingMinutes(p)}',
                                notSynced: true,
                                tooOld: p.isTooOld(DateTime.now()),
                                onTap: () => _showPending(context, p),
                              ),
                            for (final a in acts)
                              LvActivityRow(
                                icon: sportIcon(a['activity_type'] as String),
                                title: sportLabel(
                                  l,
                                  a['activity_type'] as String,
                                ),
                                subtitle:
                                    '${switch (a['source']) {
                                      'MANUAL' => l.sourceManual,
                                      'APP:gps' => l.sourceGpsRecording,
                                      _ => l.sourceAppleHealth,
                                    }} · '
                                    '${appDigits(DateFormat.MMMd(loc)).add_Hm().format(DateTime.parse(a['started_at'] as String).toLocal())}'
                                    // Brand: a live recording shows distance as the value, its time in the meta.
                                    '${gpsDistance(a, loc) != null ? ' · ${l.unitMinutes(((a['duration_s'] as num) / 60).round())}' : ''}',
                                valueText: gpsDistance(a, loc) != null
                                    ? (unitsImperial
                                          ? l.unitMi(gpsDistance(a, loc)!)
                                          : l.unitKm(gpsDistance(a, loc)!))
                                    : l.unitMinutes(
                                        ((a['duration_s'] as num) / 60).round(),
                                      ),
                                valueNumber:
                                    gpsDistance(a, loc) ??
                                    '${((a['duration_s'] as num) / 60).round()}',
                                merged: mergedInto.contains(a['id']),
                              ),
                          ],
                        ),
                    ],
                  ),
                  // My pars (§4.2 item 5). S-340 is not built yet, so this row has no chevron.
                  LvSection(
                    title: l.trackSectionPars,
                    children: [
                      Row(
                        children: [
                          const LvIconTile(icon: LvIcons.sportWalk),
                          const SizedBox(width: LevelSpace.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (par != null) ...[
                                  Text(l.homeHeroTitle, style: n.label),
                                  const SizedBox(height: 2),
                                  LvValue(
                                    text: stepsText(l, nf, par),
                                    number: nf.format(par),
                                    style: n.row,
                                  ),
                                ] else
                                  Text(
                                    l.myParsEmptyTitle,
                                    style: t.titleMedium,
                                  ),
                                const SizedBox(height: 2),
                                Text(
                                  par != null
                                      ? l.myParsUpdatesDaily
                                      : l.myParsEmptyBody,
                                  style: t.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Activity types for the log sheet, the user's S-016 shortcuts first.
List<String> _orderedFamilies() {
  const map = {
    'walking': 'walking',
    'running': 'running',
    'cycling': 'cycling',
    'swimming': 'swimming',
    'strength': 'traditional_strength_training',
    'pilates_yoga': 'yoga',
    'team': 'soccer',
    'other': 'other',
  };
  final first = [for (final s in sportShortcuts) ?map[s]];
  return [...first, ..._families.keys.where((t) => !first.contains(t))];
}

/// S-310 Log activity (manual).
class LogActivitySheet extends ConsumerStatefulWidget {
  const LogActivitySheet({super.key});
  @override
  ConsumerState<LogActivitySheet> createState() => _LogActivitySheetState();
}

class _LogActivitySheetState extends ConsumerState<LogActivitySheet> {
  String type = 'running';
  int minutes = 30;
  double km = 0;
  bool busy = false;

  /// One idempotency key per entry (ADV-24): saving again, or the midnight retry, never duplicates it.
  final String _key = newLogKey();
  final _scroll = ScrollController();

  /// Set when the server's daily limit turned the entry away (D-073): the form keeps its input and the
  /// entry stays on the phone as "Not synced".
  String? limitError;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => busy = true);
    final end = DateTime.now().toUtc();
    final start = end.subtract(Duration(minutes: minutes));
    final tz = await deviceTimezone();
    final body = {
      'activity_type': type,
      'started_at': start.toIso8601String(),
      'ended_at': end.toIso8601String(),
      'timezone': tz,
      if (km > 0) 'distance_m': unitsImperial ? km * metresPerMile : km * 1000,
    };
    try {
      await ref.read(apiProvider).post('/track/activities', body, {
        'Idempotency-Key': _key,
      });
    } on ApiError catch (e) {
      if (e.code != 'daily_limit_reached') rethrow;
      // Past start + backdate_hours the entry can never be added: it turns "too old" (D-059 window).
      DateTime? expiresAt;
      try {
        final cfg = await ref.read(apiProvider).get('/track/config') as Map;
        expiresAt = start.add(
          Duration(hours: (cfg['backdate_hours'] as num).toInt()),
        );
      } catch (_) {}
      await ref
          .read(pendingLogsProvider.notifier)
          .keep(_key, body, DateTime.now(), expiresAt: expiresAt);
      if (!mounted) return;
      setState(() {
        busy = false;
        limitError = AppLocalizations.of(context).logLimitCreate;
      });
      if (_scroll.hasClients) {
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
      return;
    } finally {
      if (mounted && limitError == null) setState(() => busy = false);
    }
    await ref.read(pendingLogsProvider.notifier).remove(_key);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      LvSnackBar(content: Text(AppLocalizations.of(context).logSaved)),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    Widget stepper(
      String label,
      String value,
      VoidCallback dec,
      VoidCallback inc,
    ) {
      final controls = [
        LvStepButton(
          tooltip: '−',
          onPressed: dec,
          icon: const LvIcon(LvIcons.stepDown),
        ),
        // LTR isolate so "30 min" never reorders to "min 30" in RTL (DD-032, Phase 5 sweep).
        Flexible(
          child: Text(
            bidi(context, value),
            style: LevelNumerics.of(context).row,
          ),
        ),
        LvStepButton(
          tooltip: '+',
          onPressed: inc,
          icon: const LvIcon(LvIcons.stepUp),
        ),
      ];
      final labelText = Text(
        label,
        style: Theme.of(context).textTheme.bodyLarge,
      );
      // Large text (>1.35×): label above the −/value/+ controls so neither squeezes (Phase 5 AX5).
      if (MediaQuery.textScalerOf(context).scale(1) > 1.35) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            labelText,
            Row(children: controls),
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: labelText),
          ...controls,
        ],
      );
    }

    const side = EdgeInsetsDirectional.symmetric(horizontal: 24);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        0,
        16,
        0,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      // Scrolls at large text sizes (AX5 overflowed by 854 px, Phase 5 sweep).
      child: SingleChildScrollView(
        controller: _scroll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: side,
              child: Text(
                l.logTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            // D-073 / Brand: the limit message sits at the top, is scrolled to and announced (live region).
            // Pist review R2 P2-4 (§3.5): the banner is a full-bleed strip between lane lines, edge to edge.
            if (limitError != null) ...[
              const Padding(padding: side, child: LvNotSyncedBadge()),
              const SizedBox(height: LevelSpace.s8),
              LvBanner.error(
                key: const Key('logLimitBanner'),
                message: limitError!,
              ),
            ],
            const SizedBox(height: LevelSpace.s16),
            Padding(
              padding: side,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.logFamily,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: LevelSpace.s8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in _orderedFamilies())
                        LvChoiceChip(
                          label: Text(sportLabel(l, t)),
                          selected: type == t,
                          onSelected: (_) => setState(() => type = t),
                        ),
                    ],
                  ),
                  const SizedBox(height: LevelSpace.s16),
                  stepper(
                    l.logDuration,
                    l.unitMinutes(minutes),
                    () => setState(() => minutes = (minutes - 5).clamp(5, 600)),
                    () => setState(() => minutes = (minutes + 5).clamp(5, 600)),
                  ),
                  stepper(
                    l.logDistance,
                    // `km` holds the value in the user's unit (S-015): miles when imperial.
                    unitsImperial
                        ? l.unitMi(bidi(context, appDecimal1(loc).format(km)))
                        : l.unitKm(bidi(context, appDecimal1(loc).format(km))),
                    () => setState(() => km = (km - 0.5).clamp(0, 300)),
                    () => setState(() => km = (km + 0.5).clamp(0, 300)),
                  ),
                  const SizedBox(height: LevelSpace.s16),
                  LvButton.primary(
                    key: const Key('saveActivity'),
                    label: l.logSave,
                    fullWidth: true,
                    loading: busy,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

int _pendingMinutes(PendingLog p) =>
    DateTime.parse(p.body['ended_at'] as String)
        .difference(DateTime.parse(p.body['started_at'] as String))
        .inMinutes;

/// S-310 detail for a log kept after the daily limit (D-073, Brand): why it is not counted yet, and a way
/// to delete it. It retries by itself after local midnight.
Future<void> _showPending(BuildContext context, PendingLog p) {
  return showLvSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => Consumer(
      builder: (ctx, ref, _) {
        final l = AppLocalizations.of(ctx);
        final tooOld = p.isTooOld(DateTime.now());
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sportLabel(l, p.body['activity_type'] as String),
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                LvNotSyncedBadge(tooOld: tooOld),
                const SizedBox(height: LevelSpace.s12),
                Text(tooOld ? l.logTooOldBody : l.logNotSyncedLimitBody),
                const SizedBox(height: LevelSpace.s16),
                LvButton.text(
                  key: const Key('deletePendingLog'),
                  label: l.logNotSyncedDelete,
                  fullWidth: true,
                  onPressed: () async {
                    await ref.read(pendingLogsProvider.notifier).remove(p.key);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
