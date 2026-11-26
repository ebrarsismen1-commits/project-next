import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';
import 'package:intl/intl.dart';

import '../core/api.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'consent_sheets.dart';
import 'home.dart' show weekSteps;

final trackProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final api = ref.watch(apiProvider);
  final today = DateTime.now();
  final week = await api.get('/track/daily-summary', {
    'from_date': isoDate(today.subtract(const Duration(days: 6))),
    'to_date': isoDate(today),
  }) as List;
  final acts = await api.get('/track/activities') as List;
  return {'week': week, 'activities': acts};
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

IconData sportIcon(String type) => switch (type) {
  'walking' || 'hiking' => Icons.directions_walk,
  'running' || 'treadmill' => Icons.directions_run,
  'cycling' || 'biking' => Icons.directions_bike,
  'swimming' => Icons.pool,
  'traditional_strength_training' ||
  'strength_training' => Icons.fitness_center,
  'yoga' || 'pilates' => Icons.self_improvement,
  'soccer' || 'basketball' => Icons.sports_soccer,
  _ => Icons.bolt,
};

String sportLabel(AppLocalizations l, String type) =>
    switch (_families[type] ?? 'sportOther') {
      'sportWalking' => l.sportWalking,
      'sportRunning' => l.sportRunning,
      'sportCycling' => l.sportCycling,
      'sportSwimming' => l.sportSwimming,
      'sportStrength' => l.sportStrength,
      'sportPilatesYoga' => l.sportPilatesYoga,
      'sportTeam' => l.sportTeam,
      _ => l.sportOther,
    };

/// S-300 Track.
class TrackScreen extends ConsumerStatefulWidget {
  const TrackScreen({super.key});
  @override
  ConsumerState<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends ConsumerState<TrackScreen> {
  String? healthStatus;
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
    setState(() => syncing = true);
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
                'timezone': 'Europe/Istanbul',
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
      setState(() => healthStatus = l.signInFailed);
    } finally {
      if (mounted) setState(() => syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final data = ref.watch(trackProvider);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final nf = NumberFormat.decimalPattern(loc);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.trackTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          IconButton(
            key: const Key('logActivity'),
            tooltip: l.logTitle,
            icon: const Icon(Icons.add),
            onPressed: () async {
              final saved = await showModalBottomSheet<bool>(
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
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: LvBanner.error(
            message: l.errorBody,
            actionLabel: l.actionRetry,
            onAction: () => ref.invalidate(trackProvider),
          ),
        ),
        data: (d) {
          final week = d['week'] as List;
          final acts = (d['activities'] as List)
              .where((a) => a['merged_into_id'] == null)
              .take(10)
              .toList();
          final total = week.fold<num>(
            0,
            (s, x) => s + ((x['steps'] as num?) ?? 0),
          );
          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
            children: [
              LvCard(
                child: LvWeekSummary(
                  days: weekSteps(context, week),
                  totalLabel: l.weekTotal(
                    l
                        .unitSteps(total.toInt())
                        .replaceAll('${total.toInt()}', nf.format(total)),
                  ),
                ),
              ),
              LvSection(
                title: l.trackSectionSources,
                children: [
                  LvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LvListRow(
                          leading: Icon(
                            Icons.favorite_border,
                            color: c.inkSecondary,
                          ),
                          title: l.sourceAppleHealth,
                          subtitle: healthStatus ?? l.sourceNotConnected,
                        ),
                        LvButton.tonal(
                          key: const Key('readHealth'),
                          label: syncing
                              ? l.loading
                              : (healthStatus == null
                                    ? l.sourceConnect
                                    : l.sourceSyncNow),
                          onPressed: syncing ? null : _readHealth,
                          disabledReason: l.loading,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              LvSection(
                title: l.trackSectionRecent,
                children: [
                  if (acts.isEmpty)
                    LvEmptyState(
                      icon: Icons.directions_run,
                      title: l.trackEmptyTitle,
                      body: l.trackEmptyBody,
                    )
                  else
                    LvCard(
                      child: Column(
                        children: [
                          for (final a in acts)
                            LvListRow(
                              leading: Icon(
                                sportIcon(a['activity_type'] as String),
                                color: c.inkSecondary,
                              ),
                              title: sportLabel(
                                l,
                                a['activity_type'] as String,
                              ),
                              subtitle:
                                  '${a['source'] == 'MANUAL' ? l.sourceManual : l.sourceAppleHealth} · '
                                  '${DateFormat.MMMd(loc).add_Hm().format(DateTime.parse(a['started_at'] as String).toLocal())}',
                              trailing: Text(
                                l.unitMinutes(
                                  ((a['duration_s'] as num) / 60).round(),
                                ),
                                style: LevelNumerics.of(context).inline,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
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

  Future<void> _save() async {
    setState(() => busy = true);
    final end = DateTime.now().toUtc();
    final start = end.subtract(Duration(minutes: minutes));
    await ref.read(apiProvider).post('/track/activities', {
      'activity_type': type,
      'started_at': start.toIso8601String(),
      'ended_at': end.toIso8601String(),
      'timezone': 'Europe/Istanbul',
      if (km > 0) 'distance_m': km * 1000,
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).logSaved)),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget stepper(
      String label,
      String value,
      VoidCallback dec,
      VoidCallback inc,
    ) => Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ),
        IconButton(
          tooltip: '−',
          onPressed: dec,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text(value, style: LevelNumerics.of(context).row),
        IconButton(
          tooltip: '+',
          onPressed: inc,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        24,
        16,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.logTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: LevelSpace.s16),
          Text(l.logFamily, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: LevelSpace.s8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _families.keys)
                ChoiceChip(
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
            l.unitKm(km.toStringAsFixed(1)),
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
    );
  }
}
