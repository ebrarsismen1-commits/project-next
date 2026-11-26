import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';

import '../core/api.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'track.dart' show LogActivitySheet, trackProvider;

/// First day of the current calendar week for the locale (Brand P1-1).
/// `firstDayOfWeekIndex`: 0 = Sunday, 1 = Monday (MaterialLocalizations).
DateTime weekStart(DateTime today, int firstDayOfWeekIndex) {
  final d = DateTime(today.year, today.month, today.day);
  final offset = (d.weekday % 7 - firstDayOfWeekIndex + 7) % 7;
  return d.subtract(Duration(days: offset));
}

/// Daily summaries for the calendar week up to today (future days are not requested).
Future<List> fetchWeek(Api api, int firstDayOfWeekIndex) async {
  final today = DateTime.now();
  return await api.get('/track/daily-summary', {
    'from_date': isoDate(weekStart(today, firstDayOfWeekIndex)),
    'to_date': isoDate(today),
  }) as List;
}

/// 7 chart days for the current calendar week from daily summaries.
List<WeekDayValue> weekDays(List week, int firstDayOfWeekIndex) {
  final today = DateTime.now();
  final start = weekStart(today, firstDayOfWeekIndex);
  final byDate = {
    for (final d in week)
      d['local_date'] as String: ((d['steps'] as num?) ?? 0).toDouble(),
  };
  final todayIso = isoDate(today);
  return [
    for (var i = 0; i < 7; i++)
      WeekDayValue(
        date: start.add(Duration(days: i)),
        value: byDate[isoDate(start.add(Duration(days: i)))] ?? 0,
        isToday: isoDate(start.add(Duration(days: i))) == todayIso,
        isFuture: isoDate(start.add(Duration(days: i))).compareTo(todayIso) > 0,
      ),
  ];
}

/// "8.900 adım": the ARB plural with a locale-formatted number.
String stepsText(AppLocalizations l, NumberFormat nf, num steps) {
  final n = steps.round();
  return l.unitSteps(n).replaceAll('$n', nf.format(n));
}

String Function(WeekDayValue) daySemantic(BuildContext context) {
  final l = AppLocalizations.of(context);
  final loc = Localizations.localeOf(context).toLanguageTag();
  final nf = appDecimal(loc);
  return (d) =>
      '${appDigits(DateFormat.EEEE(loc)).format(d.date)} · ${stepsText(l, nf, d.value)}';
}

/// Chart reference (§5): amber par ÷ 7 when the user has a personal par; otherwise the grey dashed
/// 4-week average, only with ≥ 7 days of history. Never both.
WeekReference? weekReference(Map summary) {
  final par = summary['steps_par_week'] as num?;
  if (par != null) return WeekReference(WeekReferenceKind.par, par / 7);
  final avg = summary['typical_daily_steps'] as num?;
  final days = (summary['steps_history_days'] as num?) ?? 0;
  if (avg != null && days >= 7) {
    return WeekReference(WeekReferenceKind.average, avg.toDouble());
  }
  return null;
}

/// Non-reversed ACTIVE_DAY dates in [from, to] from the XP ledger.
int activeDaysBetween(Map xp, DateTime from, DateTime to) {
  final ledger = (xp['ledger'] as List?) ?? const [];
  final reversed = {
    for (final e in ledger)
      if (e['reverses_id'] != null) e['reverses_id'],
  };
  final a = isoDate(from), b = isoDate(to);
  return {
    for (final e in ledger)
      if (e['source'] == 'ACTIVE_DAY' &&
          !reversed.contains(e['id']) &&
          (e['local_date'] as String).compareTo(a) >= 0 &&
          (e['local_date'] as String).compareTo(b) <= 0)
        e['local_date'],
  }.length;
}

int xpBetween(Map xp, DateTime from, DateTime to) {
  final a = isoDate(from), b = isoDate(to);
  return ((xp['ledger'] as List?) ?? const [])
      .where(
        (e) =>
            (e['local_date'] as String).compareTo(a) >= 0 &&
            (e['local_date'] as String).compareTo(b) <= 0,
      )
      .fold<int>(0, (s, e) => s + (e['amount'] as num).toInt());
}

final homeProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, int>((ref, firstDayOfWeekIndex) async {
      final api = ref.watch(apiProvider);
      final today = DateTime.now();
      final results = await Future.wait([
        api.get('/home/summary', {'day': isoDate(today)}),
        fetchWeek(api, firstDayOfWeekIndex),
        api.get('/progression/xp'),
        api.get('/me'),
      ]);
      applyPrefs(results[3] as Map); // S-015/S-016 preferences (digits, units)
      return {
        ...(results[0] as Map<String, dynamic>),
        'week': results[1],
        'xpLedger': results[2],
        'me': results[3],
      };
    });

String greeting(AppLocalizations l, String name, DateTime now) {
  final h = now.hour;
  if (h >= 5 && h < 12) return l.greetingMorning(name);
  if (h >= 12 && h < 18) return l.greetingAfternoon(name);
  return l.greetingEvening(name);
}

/// S-100 Home (REDESIGN_V1_1 §4.1).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final data = ref.watch(homeProvider(firstDay));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => Center(
            child: Semantics(
              label: l.loading,
              child: const CircularProgressIndicator(),
            ),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
            child: LvBanner.error(
              message: l.errorBody,
              actionLabel: l.actionRetry,
              onAction: () => ref.invalidate(homeProvider),
            ),
          ),
          data: (d) => RefreshIndicator(
            onRefresh: () async => ref.invalidate(homeProvider),
            child: _HomeBody(d: d, firstDay: firstDay),
          ),
        ),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.d, required this.firstDay});
  final Map<String, dynamic> d;
  final int firstDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toLanguageTag();
    final nf = appDecimal(loc);
    final now = DateTime.now();
    final me = d['me'] as Map;
    final xp = d['xpLedger'] as Map;
    final track = d['track'] as Map;
    final week = d['week'] as List;
    final days = weekDays(week, firstDay);
    final todayIdx = days.indexWhere((x) => x.isToday);
    final stepsOk = d['steps_history_days'] != null;
    final weekSteps = days.fold<double>(0, (s, x) => s + x.value);
    final par = d['steps_par_week'] as num?;
    final fuel = d['fuel'] as Map<String, dynamic>?;
    final name = ((me['display_name'] as String?) ?? '')
        .trim()
        .split(' ')
        .first;
    final noActivity =
        weekSteps == 0 &&
        week.every((x) => (x['active_minutes'] as num) == 0) &&
        ((d['steps_history_days'] as num?) ?? 0) == 0;

    // Hero (§4.1 item 2).
    final Widget hero;
    if (par != null) {
      final frac = weekSteps / par;
      hero = LvParHero(
        state: frac >= 1 ? LvParHeroState.onPar : LvParHeroState.par,
        fraction: frac,
        percentText: appPercent(loc).format(frac >= 1 ? 1 : frac),
        progressText: l.homeHeroProgress(
          bidi(context, nf.format(weekSteps.round())),
          bidi(context, stepsText(l, nf, par)),
        ),
        daysLeft: 6 - todayIdx,
        activeDays: activeDaysBetween(xp, days.first.date, days.last.date),
        onInfo: () => _showHeroInfo(context),
      );
    } else {
      hero = LvParHero(
        state: stepsOk
            ? LvParHeroState.calibrating
            : LvParHeroState.notConnected,
        calibrationDone: ((d['steps_history_days'] as num?) ?? 0)
            .clamp(0, 4)
            .toInt(),
        calibrationDaysLeft: (d['par_days_left'] as num?)?.toInt(),
        onConnect: () => context.go('/track'),
      );
    }

    final monthStart = DateTime(now.year, now.month);
    final monthXp = xpBetween(xp, monthStart, now);
    final monthActive = activeDaysBetween(xp, monthStart, now);
    final minutesUnit = l.unitMinutes(0).replaceAll('0', '').trim();
    const g = EdgeInsetsDirectional.symmetric(horizontal: LevelSpace.gutter);

    return ListView(
      padding: const EdgeInsetsDirectional.only(top: 8, bottom: 32),
      children: [
        // Greeting header (§4.1 item 1).
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            LevelSpace.gutter,
            0,
            8,
            0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // R2-2: screen titles clamp at 1.6× (words never break mid-word).
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.6,
                      child: Semantics(
                        header: true,
                        child: Text(
                          name.isEmpty ? l.homeTitle : greeting(l, name, now),
                          style: t.headlineMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      appDigits(DateFormat.MMMMEEEEd(loc)).format(now),
                      style: n.label,
                    ),
                  ],
                ),
              ),
              LvIconButton(
                key: const Key('quickLog'),
                icon: Icons.add_rounded,
                tooltip: l.logTitle,
                onPressed: () async {
                  final saved = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (_) => const LogActivitySheet(),
                  );
                  if (saved == true) {
                    ref.invalidate(homeProvider);
                    ref.invalidate(trackProvider);
                  }
                },
              ),
            ],
          ),
        ),
        SizedBox(height: c.isDark ? 20 : 24),
        hero, // full-bleed: pads itself by the gutter
        Padding(
          padding: g,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: LevelSpace.s24),
              // Today strip (§4.1 item 3), or the empty state for a new user.
              if (noActivity)
                LvEmptyState(
                  icon: Icons.directions_walk_rounded,
                  title: l.homeEmptyTitle,
                  body: l.homeEmptyBody,
                  actionLabel: l.homeEmptyAction,
                  tonalAction: true,
                  onAction: () => context.go('/track'),
                )
              else
                LvStatStrip(
                  stats: [
                    LvStat(
                      value: track['steps'] == null
                          ? '–'
                          : nf.format(track['steps'] as num),
                      label: l.todaySteps,
                    ),
                    LvStat(
                      value: nf.format(
                        ((track['active_minutes'] as num?) ?? 0).round(),
                      ),
                      unit: minutesUnit,
                      label: l.todayActiveMinutes,
                    ),
                    LvStat(
                      value: nf.format((track['sessions'] as num?) ?? 0),
                      label: l.todayWorkouts,
                    ),
                  ],
                ),
              // This week (§4.1 item 4).
              LvSection(
                title: l.homeSectionWeek,
                actionLabel: l.tabTrack,
                onAction: () => context.go('/track'),
                children: [
                  LvWeekChart(
                    compact: true,
                    days: days,
                    reference: weekReference(d),
                    showRest: stepsOk,
                    semanticFor: daySemantic(context),
                  ),
                ],
              ),
              // Fuel (§4.1 item 5): private, never competitive, volt-free (D-017, D-064).
              FuelScope(
                child: LvSection(
                  title: l.homeSectionFuel,
                  children: [_HomeFuelSummary(fuel: fuel)],
                ),
              ),
              // This month (§4.1 item 6): activity only (D-040).
              LvSection(
                title: l.homeSectionMonth,
                children: [
                  LvListRow(
                    leading: const LvIconTile(icon: Icons.bolt_rounded),
                    title:
                        '${l.xpThisMonth(monthXp)} · ${l.activeDaysThisMonth(monthActive)}',
                    onTap: () => context.go('/profile'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showHeroInfo(BuildContext context) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.homeHeroTitle, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: LevelSpace.s12),
            Text(
              l.homeHeroInfo,
              style: Theme.of(ctx).textTheme.bodyLarge!
                  .copyWith(color: LevelColors.of(ctx).inkSecondary),
            ),
            const SizedBox(height: LevelSpace.s24),
            LvButton.tonal(
              label: l.actionDone,
              fullWidth: true,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }
}

/// Home Fuel summary (no card): privacy line, energy 32/700 + kcal, 12 px split, legend. Volt-free.
class _HomeFuelSummary extends StatelessWidget {
  const _HomeFuelSummary({required this.fuel});
  final Map<String, dynamic>? fuel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final nf = appDecimal(Localizations.localeOf(context).toLanguageTag());
    final f = fuel;
    if (f == null) {
      // Consent off: neutral, links to consent settings; never an error.
      return LvListRow(
        leading: const LvIconTile(icon: Icons.lock_outline_rounded),
        title: l.consentPurposeSensitive,
        onTap: () => context.push('/profile/consents'),
      );
    }
    if ((f['entries'] as num) == 0) {
      // No zeros (Brand P2-3).
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LvPrivacyLine(),
          const SizedBox(height: LevelSpace.s12),
          Text(l.fuelEmptyTitle, style: t.titleMedium),
          const SizedBox(height: LevelSpace.s4),
          Text(
            l.fuelEmptyBody,
            style: t.bodyMedium!.copyWith(color: c.inkSecondary),
          ),
          const SizedBox(height: LevelSpace.s12),
          LvButton.neutral(
            label: l.fuelAdd,
            icon: Icons.add_rounded,
            onPressed: () => context.go('/fuel'),
          ),
        ],
      );
    }
    final kcal = nf.format((f['kcal'] as num).round());
    return InkWell(
      onTap: () => context.go('/fuel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LvPrivacyLine(),
          const SizedBox(height: LevelSpace.s12),
          LvValue(
            text: l.unitKcal(kcal),
            number: kcal,
            style: n.score.copyWith(fontSize: 32),
          ),
          const SizedBox(height: LevelSpace.s12),
          LvMacroSplitBar(
            protein: (f['protein'] as num).toDouble(),
            carbs: (f['carb'] as num).toDouble(),
            fat: (f['fat'] as num).toDouble(),
          ),
          const SizedBox(height: LevelSpace.s16),
          LvMacroLegend(
            protein: (f['protein'] as num).toDouble(),
            carbs: (f['carb'] as num).toDouble(),
            fat: (f['fat'] as num).toDouble(),
          ),
        ],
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
          icon: Icons.flag_rounded,
          title: l.arenaComingTitle,
          body: l.arenaComingBody,
        ),
      ),
    );
  }
}
