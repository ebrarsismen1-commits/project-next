import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';

import '../core/api.dart';
import '../design_system/level_theme.dart';
import '../design_system/tokens.g.dart';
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

/// The par week is the server's week, the same in every language (governance ruling, Pist flag (a)):
/// `/home/summary` returns `week_start`. The device locale's first weekday is never used for it, so an
/// `ar` phone on a Saturday shows the same week and % as `tr`. Older servers without the field fall back
/// to the same ISO Monday rule.
DateTime parWeekStart(Map summary, DateTime today) {
  final s = summary['week_start'] as String?;
  return s != null ? DateTime.parse(s) : weekStart(today, 1);
}

/// Daily summaries for the par week up to today (future days are not requested).
Future<List> fetchWeek(Api api, DateTime start) async {
  final today = DateTime.now();
  return await api.get('/track/daily-summary', {
    'from_date': isoDate(start),
    'to_date': isoDate(today),
  }) as List;
}

/// 7 chart days for the par week starting at [start], from daily summaries.
List<WeekDayValue> weekDays(List week, DateTime start, {DateTime? now}) {
  final today = now ?? DateTime.now();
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

final homeProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final api = ref.watch(apiProvider);
  final today = DateTime.now();
  final summary = await api.get('/home/summary', {
    'day': isoDate(today),
  }) as Map<String, dynamic>;
  final start = parWeekStart(summary, today);
  final results = await Future.wait([
    fetchWeek(api, start),
    api.get('/progression/xp'),
    api.get('/me'),
  ]);
  applyPrefs(results[2] as Map); // S-015/S-016 preferences (digits, units)
  return {
    ...summary,
    'weekStart': start,
    'week': results[0],
    'xpLedger': results[1],
    'me': results[2],
  };
});

/// Store captures (Brand): a debug build can fix the greeting's hour with --dart-define=CAPTURE_HOUR=9 so the
/// kicker matches the 09:41 status bar. Only the greeting uses it; a release build ignores it.
const _captureHour = int.fromEnvironment('CAPTURE_HOUR', defaultValue: -1);

DateTime greetingClock(
  DateTime now, {
  int captureHour = _captureHour,
  bool release = kReleaseMode,
}) => release || captureHour < 0 || captureHour > 23
    ? now
    : DateTime(now.year, now.month, now.day, captureHour);

String greeting(AppLocalizations l, String name, DateTime now) {
  final h = now.hour;
  if (h >= 5 && h < 12) return l.greetingMorning(name);
  if (h >= 12 && h < 18) return l.greetingAfternoon(name);
  return l.greetingEvening(name);
}

/// The greeting without the name: the kicker line of the two-line Home greeting (PIST_SPECS P-3).
String greetingLabel(AppLocalizations l, DateTime now) {
  final h = now.hour;
  if (h >= 5 && h < 12) return l.greetingMorningLabel;
  if (h >= 12 && h < 18) return l.greetingAfternoonLabel;
  return l.greetingEveningLabel;
}

/// S-100 Home (REDESIGN_V1_1 §4.1).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(homeProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const SingleChildScrollView(child: LvSkeleton()),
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
            child: _HomeBody(d: d),
          ),
        ),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.d});
  final Map<String, dynamic> d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final n = LevelNumerics.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final nf = appDecimal(loc);
    final now = DateTime.now();
    final me = d['me'] as Map;
    final xp = d['xpLedger'] as Map;
    final track = d['track'] as Map;
    final week = d['week'] as List;
    final days = weekDays(week, d['weekStart'] as DateTime);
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
                      child: name.isEmpty
                          ? Semantics(
                              header: true,
                              child: LvPageTitle(l.homeTitle),
                            )
                          // PIST_SPECS P-3: two lines. The greeting is our label (painted kicker, upper); the
                          // name is user text, so it stays as typed in the pageTitle face.
                          : Semantics(
                              header: true,
                              label: greeting(l, name, greetingClock(now)),
                              excludeSemantics: true,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    key: const Key('greetingLabel'),
                                    upperFor(
                                      Localizations.localeOf(context),
                                      greetingLabel(l, greetingClock(now)),
                                    ),
                                    style: pistStyle(
                                      LevelTypePist.label,
                                      color: LevelColors.of(context)
                                          .inkTertiary,
                                    ),
                                  ),
                                  LvPageTitle(name, asTyped: [name]),
                                ],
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
                icon: LvIcons.add,
                tooltip: l.logTitle,
                onPressed: () async {
                  final saved = await showLvSheet<bool>(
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
                  icon: LvIcons.sportWalk,
                  title: l.homeEmptyTitle,
                  body: l.homeEmptyBody(healthPlatformName(l)),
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
                    leading: const LvIconTile(icon: LvIcons.activityOther),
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
    showLvSheet<void>(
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
        leading: const LvIconTile(icon: LvIcons.private),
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
            icon: LvIcons.add,
            onPressed: () => context.go('/fuel'),
          ),
        ],
      );
    }
    final kcal = nf.format((f['kcal'] as num).round());
    return LvTapArea(
      onTap: () => context.go('/fuel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LvPrivacyLine(),
          const SizedBox(height: LevelSpace.s12),
          LvValue(text: l.unitKcal(kcal), number: kcal, style: n.scoreLarge),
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
