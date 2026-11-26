import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/api.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';

final homeProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final api = ref.watch(apiProvider);
  final today = DateTime.now();
  final summary = await api.get('/home/summary', {
    'day': isoDate(today),
  }) as Map<String, dynamic>;
  final week = await api.get('/track/daily-summary', {
    'from_date': isoDate(today.subtract(const Duration(days: 6))),
    'to_date': isoDate(today),
  }) as List;
  return {...summary, 'week': week};
});

List<DayValue> weekSteps(BuildContext context, List week) {
  final l = AppLocalizations.of(context);
  final loc = Localizations.localeOf(context).toLanguageTag();
  final nf = NumberFormat.decimalPattern(loc);
  return [
    for (final d in week)
      DayValue(
        DateFormat.E(loc).format(DateTime.parse(d['local_date'] as String)),
        '${DateFormat.EEEE(loc).format(DateTime.parse(d['local_date'] as String))}, '
        '${l.unitSteps(((d['steps'] as num?) ?? 0).toInt()).replaceAll('${((d['steps'] as num?) ?? 0).toInt()}', nf.format(d['steps']))}',
        ((d['steps'] as num?) ?? 0).toDouble(),
      ),
  ];
}

/// S-100 Home.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(homeProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.homeTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: data.when(
        loading: () => Center(
          child: Semantics(
            label: l.loading,
            child: const CircularProgressIndicator(),
          ),
        ),
        error: (e, _) => Padding(
          padding: const EdgeInsetsDirectional.all(LevelSpace.s16),
          child: LvBanner.error(
            message: l.errorBody,
            actionLabel: l.actionRetry,
            onAction: () => ref.invalidate(homeProvider),
          ),
        ),
        data: (d) {
          final week = d['week'] as List;
          final empty =
              week.every(
                (x) =>
                    ((x['steps'] as num?) ?? 0) == 0 &&
                    (x['active_minutes'] as num) == 0,
              ) &&
              (d['fuel'] == null || (d['fuel']['entries'] as num) == 0);
          final nf = NumberFormat.decimalPattern(
            Localizations.localeOf(context).toLanguageTag(),
          );
          final total = week.fold<num>(
            0,
            (s, x) => s + ((x['steps'] as num?) ?? 0),
          );
          final fuel = d['fuel'] as Map<String, dynamic>?;
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(homeProvider),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
              children: [
                if (empty)
                  LvEmptyState(
                    icon: Icons.directions_walk,
                    title: l.homeEmptyTitle,
                    body: l.homeEmptyBody,
                    actionLabel: l.homeEmptyAction,
                    onAction: () => context.go('/track'),
                  ),
                LvSection(
                  title: l.homeSectionWeek,
                  children: [
                    LvCard(
                      onTap: () => context.go('/track'),
                      child: LvWeekSummary(
                        compact: true,
                        days: weekSteps(context, week),
                        totalLabel: l.weekTotal(
                          l
                              .unitSteps(total.toInt())
                              .replaceAll('${total.toInt()}', nf.format(total)),
                        ),
                      ),
                    ),
                  ],
                ),
                LvSection(
                  title: l.homeSectionFuel,
                  children: [
                    if (fuel == null)
                      LvCard(
                        onTap: () => context.go('/fuel'),
                        child: Text(
                          l.consentPurposeSensitive,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      )
                    else
                      LvCard(
                        onTap: () => context.go('/fuel'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const LvPrivacyLine(),
                            const SizedBox(height: LevelSpace.s12),
                            Text(
                              l.unitKcal(
                                nf.format((fuel['kcal'] as num).round()),
                              ),
                              style: LevelNumerics.of(context).row,
                            ),
                            const SizedBox(height: LevelSpace.s8),
                            LvMacroLegend(
                              protein: (fuel['protein'] as num).toDouble(),
                              carbs: (fuel['carb'] as num).toDouble(),
                              fat: (fuel['fat'] as num).toDouble(),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Arena tab until Phase 4 (flag `arena` off).
class ArenaScreen extends StatelessWidget {
  const ArenaScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.tabArena,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: Center(
        child: LvEmptyState(
          icon: Icons.flag_outlined,
          title: l.arenaComingTitle,
          body: l.arenaComingBody,
        ),
      ),
    );
  }
}
