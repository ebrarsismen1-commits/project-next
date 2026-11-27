// Challenge detail (S-220 → S-226): hero, par-relative board with co-winners, Crew Goal, breakdown,
// pause, leave and rules sheets. Brand ARENA_CREWS_V1_2 §5, §7. No red, no "behind", no losers.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../design_system/arena_components.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'arena.dart';

final challengeDetailProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, id) async {
      final api = ref.watch(apiProvider);
      final c = await api.get('/arena/challenges/$id') as Map<String, dynamic>;
      Map<String, dynamic>? board;
      List<dynamic> days = const [];
      final me = c['me'] as Map?;
      if (me != null &&
          const {
            'ACTIVE',
            'GRACE',
            'PROVISIONAL',
            'FINAL',
          }.contains(c['state'])) {
        board = await api.get(
          '/arena/challenges/$id/board',
        ) as Map<String, dynamic>;
        try {
          days = await api.get('/arena/challenges/$id/me/days') as List;
        } catch (_) {}
      }
      return {'challenge': c, 'board': board, 'days': days};
    });

const _markerOrder = [
  'STARTER',
  'COMEBACK',
  'LATE_JOIN',
  'PAUSED',
  'DISPUTED',
  'STEPPED_BACK',
  'SELF_CONFIRMED',
];

List<Widget> markerChips(AppLocalizations l, Map e) {
  final out = <Widget>[];
  final markers = ((e['markers'] as List?) ?? const []).cast<String>();
  for (final m in _markerOrder) {
    if (m == 'PAUSED') {
      final n = (e['paused_days_count'] ?? 0) as int;
      if (n > 0) out.add(LvMarkerChip(label: l.markerPaused(n)));
      continue;
    }
    if (!markers.contains(m)) continue;
    out.add(switch (m) {
      'STARTER' => LvMarkerChip(label: l.markerStarter, tone: MarkerTone.par),
      'COMEBACK' => LvMarkerChip(label: l.markerComeback, tone: MarkerTone.par),
      // D-069: a minor's row for others has no late-join day; never a placeholder number.
      'LATE_JOIN' => LvMarkerChip(
        label: e['late_join_day'] == null
            ? l.markerLateJoinNoDay
            : l.markerLateJoin(e['late_join_day'] as int),
      ),
      'DISPUTED' => LvMarkerChip(label: l.markerDisputed),
      'STEPPED_BACK' => LvMarkerChip(label: l.markerSteppedBack),
      _ => const SizedBox.shrink(),
    });
  }
  return out;
}

class ChallengeDetailScreen extends ConsumerWidget {
  const ChallengeDetailScreen({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(challengeDetailProvider(id));
    return Scaffold(
      appBar: AppBar(
        leading: LvIconButton(
          icon: Icons.chevron_left_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/arena'),
        ),
        actions: [
          if (data.hasValue)
            _Menu(c: data.value!['challenge'] as Map<String, dynamic>),
        ],
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Padding(
          padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
          child: LvBanner.error(
            message: l.errorBody,
            actionLabel: l.actionRetry,
            onAction: () => ref.invalidate(challengeDetailProvider(id)),
          ),
        ),
        data: (d) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(challengeDetailProvider(id)),
          child: _Body(
            c: d['challenge'] as Map<String, dynamic>,
            board: d['board'] as Map<String, dynamic>?,
            days: d['days'] as List,
          ),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.c, required this.board, required this.days});
  final Map<String, dynamic> c;
  final Map<String, dynamic>? board;
  final List days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final cl = LevelColors.of(context);
    final me = c['me'] as Map?;
    final crewGoal = c['mode'] == 'CREW_GOAL';
    final state = c['state'] as String;
    final closed = state == 'PROVISIONAL' || state == 'FINAL';
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.35;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        LevelSpace.gutter,
        0,
        LevelSpace.gutter,
        LevelSpace.s48,
      ),
      children: [
        Text(
          modeName(l, c['mode'] as String),
          style: LevelNumerics.of(context).label,
        ),
        const SizedBox(height: LevelSpace.s4),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.6,
          child: Semantics(
            header: true,
            child: Text(c['name'] as String, style: t.headlineMedium),
          ),
        ),
        const SizedBox(height: LevelSpace.s8),
        Wrap(
          spacing: LevelSpace.s8,
          runSpacing: LevelSpace.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            InkWell(
              onTap: () => context.push('/crew/${c['crew_id']}'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LvCrewCrest(
                    crewId: c['crew_id'] as String,
                    name: (c['crew_name'] ?? '') as String,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    (c['crew_name'] ?? '') as String,
                    style: t.bodySmall!.copyWith(color: cl.inkPrimary),
                  ),
                ],
              ),
            ),
            Text(
              dateRange(
                context,
                c['start_date'] as String,
                c['end_date'] as String,
              ),
              style: t.bodySmall,
            ),
            if (state == 'ACTIVE')
              Text(l.challengeDaysLeft(daysLeft(c)), style: t.bodySmall),
          ],
        ),
        const SizedBox(height: LevelSpace.s24),
        if (me == null || board == null)
          _Pending(c: c)
        else if (crewGoal)
          _CrewGoal(c: c, board: board!, days: days)
        else ...[
          if (closed)
            _Result(c: c, board: board!)
          else
            _Hero(c: c, board: board!, days: days),
          LvSection(
            title:
                '${l.boardTitle} · ${appDecimal(Localizations.localeOf(context).toLanguageTag()).format(((board!['entries'] as List?) ?? const []).length)}',
            trailing: big
                ? null
                : LvButton.text(
                    label: l.boardHowScored,
                    compact: true,
                    onPressed: () => showRules(context, c),
                  ),
            children: [
              _Board(c: c, board: board!),
              // Large text: the link gets its own full-width line instead of breaking mid-word.
              if (big)
                LvButton.text(
                  label: l.boardHowScored,
                  fullWidth: true,
                  onPressed: () => showRules(context, c),
                ),
            ],
          ),
        ],
        if (me != null && me['state'] == 'JOINED') ...[
          const SizedBox(height: LevelSpace.s24),
          LvButton.primary(
            label: l.arenaSetupNeeded,
            fullWidth: true,
            onPressed: () => context.push('/arena/join/${c['id']}'),
          ),
        ],
        if (closed) ...[
          const SizedBox(height: LevelSpace.s16),
          Text(
            l.rulesVersion(ruleVersionLabel(c['rule_version'])),
            style: t.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// Before the window: setup state and the rules.
class _Pending extends StatelessWidget {
  const _Pending({required this.c});
  final Map<String, dynamic> c;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final me = c['me'] as Map?;
    final unit =
        (me?['unit'] ?? unitOfMetric(me?['metric'] as String?)) as String;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LvListGroup(
          children: [
            LvListRow(
              leading: const LvIconTile(icon: Icons.event_rounded),
              title: l.arenaStartsOn(
                appDigits(DateFormat.yMMMd(loc))
                    .format(DateTime.parse(c['start_date'] as String)),
              ),
              subtitle: modeDesc(l, c['mode'] as String),
              showChevron: false,
            ),
            if (me?['par_value'] != null)
              LvListRow(
                leading: const LvIconTile(icon: Icons.flag_rounded),
                title: l.joinParValue(
                  bidi(
                    context,
                    metricValue(l, loc, unit, me!['par_value'] as num),
                  ),
                ),
                subtitle: l.joinParLocked,
                showChevron: false,
              ),
          ],
        ),
        const SizedBox(height: LevelSpace.s8),
        LvButton.text(
          label: l.boardHowScored,
          onPressed: () => showRules(context, c),
        ),
      ],
    );
  }
}

/// Your hero: % mega, progress, par bar (volt fill, amber tick), today's cap, your markers.
class _Hero extends StatelessWidget {
  const _Hero({required this.c, required this.board, required this.days});
  final Map<String, dynamic> c, board;
  final List days;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final cl = LevelColors.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final me = c['me'] as Map;
    final e = myEntry(board) ?? const {};
    final frac = ((e['completion'] ?? 0) as num).toDouble();
    final unit = (me['unit'] ?? 'min') as String;
    final counted = days.fold<num>(
      0,
      (s, d) => s + ((d['counted_amount'] ?? 0) as num),
    );
    final target = (me['target_total'] ?? 0) as num;
    final today = isoDate(DateTime.now());
    final todayRow = days.where((d) => d['local_date'] == today).toList();
    final cap = me['cap_day'] as num?;
    final remainingToday = cap == null
        ? null
        : (cap -
                  (todayRow.isEmpty
                      ? 0
                      : (todayRow.first['counted_amount'] as num)))
              .clamp(0, cap);
    final percent = pct(loc, frac);
    return Semantics(
      container: true,
      label:
          '$percent, ${l.homeHeroProgress(metricValue(l, loc, unit, counted), metricValue(l, loc, unit, target))}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.joinParTitle, style: n.label),
            LvMegaPercent(text: bidi(context, percent)),
            Text(
              bidi(
                context,
                l.homeHeroProgress(
                  metricValue(l, loc, unit, counted),
                  metricValue(l, loc, unit, target),
                ),
              ),
              style: t.bodyLarge!.copyWith(color: cl.inkSecondary),
            ),
            const SizedBox(height: LevelSpace.s12),
            LvParBar(fraction: frac),
            const SizedBox(height: LevelSpace.s8),
            Wrap(
              spacing: LevelSpace.s8,
              runSpacing: LevelSpace.s4,
              children: [
                if (frac >= 1)
                  LvMarkerChip(
                    label: l.boardOnPar,
                    tone: MarkerTone.you,
                    icon: Icons.check_rounded,
                  ),
                ...markerChips(l, e),
              ],
            ),
            if (remainingToday != null && c['state'] == 'ACTIVE') ...[
              const SizedBox(height: LevelSpace.s8),
              Text(
                l.challengeTodayCap(metricValue(l, loc, unit, remainingToday)),
                style: t.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// S-225 result: on par / percent + co-winners; frozen board below. The amber tick brightens once.
class _Result extends StatelessWidget {
  const _Result({required this.c, required this.board});
  final Map<String, dynamic> c, board;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toLanguageTag();
    final e = myEntry(board) ?? const {};
    final frac = ((e['completion'] ?? 0) as num).toDouble();
    final topCount = ((board['entries'] as List?) ?? const [])
        .where((x) => x['rank_group'] == 1)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Display-size headline: clamped like the screen title (1.6×) so AX5 keeps it on a few lines.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.6,
          child: Text(outcomeText(l, loc, c, board), style: t.headlineSmall),
        ),
        const SizedBox(height: LevelSpace.s12),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: frac),
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : LevelMotion.fill,
          builder: (_, v, _) => LvParBar(fraction: v),
        ),
        if (topCount > 1 && board['outcome'] != 'NO_RESULT') ...[
          const SizedBox(height: LevelSpace.s8),
          Text(l.resultCoWinners(topCount), style: t.bodyMedium),
        ],
      ],
    );
  }
}

/// S-221 board: rank (shared on ties) · avatar (you: volt ring + "Sen") · name, unit · par · % · bar.
class _Board extends ConsumerWidget {
  const _Board({required this.c, required this.board});
  final Map<String, dynamic> c, board;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final entries = ((board['entries'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();
    final ranked = entries.where((e) => e['rank_group'] != null).toList();
    final unranked = entries.where((e) => e['rank_group'] == null).toList();
    final ties = <int, int>{};
    for (final e in ranked) {
      ties[e['rank_group'] as int] = (ties[e['rank_group'] as int] ?? 0) + 1;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LvListGroup(
          indent: 0,
          children: [
            for (final e in ranked)
              BoardRow(c: c, e: e, shared: (ties[e['rank_group']] ?? 0) > 1),
          ],
        ),
        if (unranked.isNotEmpty) ...[
          const SizedBox(height: LevelSpace.s16),
          Text(l.boardNotRanked, style: LevelNumerics.of(context).label),
          LvListGroup(
            indent: 0,
            children: [for (final e in unranked) BoardRow(c: c, e: e)],
          ),
        ],
      ],
    );
  }
}

class BoardRow extends ConsumerWidget {
  const BoardRow({
    required this.c,
    required this.e,
    this.shared = false,
    super.key,
  });
  final Map<String, dynamic> c, e;
  final bool shared;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final cl = LevelColors.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final me = e['is_me'] == true;
    final frac = ((e['completion'] ?? 0) as num).toDouble();
    final rank = e['rank_group'] as int?;
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.35;
    // "Dakika · haftada 197 dk" (Brand R1 P2); omitted when the viewer may not see it (API §4).
    String? parLine;
    if (e['par_week'] != null) {
      final par = l.joinParValue(
        bidi(
          context,
          metricValue(l, loc, e['unit'] as String?, e['par_week'] as num),
        ),
      );
      final lower = par.isEmpty ? par : par[0].toLowerCase() + par.substring(1);
      parLine = '${unitWord(l, e['metric'] as String?)} · $lower';
    }
    final name = (e['display_name'] as String?)?.isNotEmpty == true
        ? e['display_name'] as String
        : '—';
    return InkWell(
      onTap: () => _breakdown(context, ref),
      onLongPress: me ? null : () => _react(context, ref),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: LevelSpace.s12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  rank == null ? '–' : appDecimal(loc).format(rank),
                  style: n.row.copyWith(color: cl.inkPrimary),
                ),
              ),
              LvAvatar(name: name, me: me),
              const SizedBox(width: LevelSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (stacked) ...[
                      // Above 1.35× text: the full name gets its own line; chips and % follow (Brand AX5).
                      Text(
                        name,
                        style: t.bodyLarge!.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (me)
                            LvMarkerChip(
                              label: l.boardYou,
                              tone: MarkerTone.you,
                            ),
                          if (shared) LvMarkerChip(label: l.boardShared),
                          Text(bidi(context, pct(loc, frac)), style: n.row),
                        ],
                      ),
                    ] else
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    name,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.bodyLarge!.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                if (me) ...[
                                  const SizedBox(width: 6),
                                  LvMarkerChip(
                                    label: l.boardYou,
                                    tone: MarkerTone.you,
                                  ),
                                ],
                                if (shared) ...[
                                  const SizedBox(width: 6),
                                  LvMarkerChip(label: l.boardShared),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: LevelSpace.s8),
                          Text(bidi(context, pct(loc, frac)), style: n.row),
                        ],
                      ),
                    if (parLine != null) Text(parLine, style: t.bodySmall),
                    LvBoardBar(fraction: frac, me: me),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (frac >= 1)
                          LvMarkerChip(
                            label: l.boardOnPar,
                            tone: MarkerTone.you,
                            icon: Icons.check_rounded,
                          ),
                        ...markerChips(l, e),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// S-222 breakdown: others' rows show only Crew-visible fields (API §4).
  void _breakdown(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toLanguageTag();
    final my = c['me'] as Map?;
    final self = e['is_me'] == true;
    final unit = e['unit'] as String?;
    final markers = ((e['markers'] as List?) ?? const []).cast<String>();
    final helps = [
      if (markers.contains('STARTER')) l.markerStarterHelp,
      if (markers.contains('COMEBACK')) l.markerComebackHelp,
      if (markers.contains('LATE_JOIN')) l.markerLateJoinHelp,
      if ((e['paused_days_count'] ?? 0) as int > 0) l.markerPausedHelp,
      if (markers.contains('DISPUTED')) l.markerDisputedHelp,
    ];
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          LevelSpace.gutter,
          0,
          LevelSpace.gutter,
          LevelSpace.s32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.breakdownTitle, style: t.headlineSmall),
            const SizedBox(height: LevelSpace.s12),
            LvListGroup(
              indent: 0,
              children: [
                if (e['par_week'] != null)
                  _kv(
                    context,
                    l.breakdownPar,
                    metricValue(l, loc, unit, e['par_week'] as num),
                  ),
                if (self && my?['target_total'] != null)
                  _kv(
                    context,
                    l.breakdownTarget,
                    metricValue(l, loc, unit, my!['target_total'] as num),
                  ),
                if (self && my?['cap_day'] != null)
                  _kv(
                    context,
                    l.breakdownDailyCap,
                    metricValue(l, loc, unit, my!['cap_day'] as num),
                  ),
                _kv(
                  context,
                  l.homeHeroTitle,
                  bidi(context, pct(loc, (e['completion'] ?? 0) as num)),
                ),
              ],
            ),
            for (final h in helps) ...[
              const SizedBox(height: LevelSpace.s8),
              Text(h, style: t.bodySmall),
            ],
            const SizedBox(height: LevelSpace.s12),
            Text(
              l.rulesVersion(ruleVersionLabel(c['rule_version'])),
              style: t.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  /// Fixed reactions on someone's progress (no self-reaction, no free text).
  void _react(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.reactionsLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: LevelSpace.s12),
            Wrap(
              spacing: LevelSpace.s8,
              children: [
                for (final k in reactionGlyphs.keys)
                  LvReactionPill(
                    kind: k,
                    count: 0,
                    mine: false,
                    onTap: () async {
                      Navigator.pop(ctx);
                      await ref.read(apiProvider).post(
                        '/crews/${c['crew_id']}/reactions',
                        {
                          'target_type': 'CHALLENGE_PROGRESS',
                          'target_id': e['participant_id'],
                          'kind': k,
                        },
                      );
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget _kv(BuildContext context, String k, String v) => LvListRow(
  title: k,
  trailing: Text(v, style: LevelNumerics.of(context).row),
  showChevron: false,
);

/// Crew Goal (mode 3): ink meter, crew progress, pledge, members by status only; your own line.
class _CrewGoal extends StatelessWidget {
  const _CrewGoal({required this.c, required this.board, required this.days});
  final Map<String, dynamic> c, board;
  final List days;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final cl = LevelColors.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final unit = (board['unit'] ?? 'min') as String;
    final progress = ((board['crew_progress'] ?? 0) as num).toDouble();
    final goal = (board['crew_target_g'] ?? 0) as num;
    final done = goal * progress;
    final members = ((board['members'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();
    final mine = members.where((m) => m['is_me'] == true).toList();
    final myCounted = days.fold<num>(
      0,
      (s, d) => s + ((d['counted_amount'] ?? 0) as num),
    );
    final closed = c['state'] == 'PROVISIONAL' || c['state'] == 'FINAL';
    final reachedDay = board['reached_on_day'] as int?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (closed) ...[
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.6,
            child: Text(outcomeText(l, loc, c, board), style: t.headlineSmall),
          ),
          const SizedBox(height: LevelSpace.s12),
        ],
        // Mega numeral: clamp like LvMegaPercent and never wrap ("%37" split as "%3 / 7" at AX5, Phase 5 sweep).
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              bidi(context, pct(loc, progress)),
              maxLines: 1,
              style: n.mega.copyWith(fontSize: 72, color: cl.inkPrimary),
            ),
          ),
        ),
        Text(
          bidi(
            context,
            l.crewGoalProgress(
              metricValue(l, loc, unit, done),
              metricValue(l, loc, unit, goal),
            ),
          ),
          style: t.bodyLarge!.copyWith(color: cl.inkSecondary),
        ),
        const SizedBox(height: LevelSpace.s12),
        LvCrewGoalMeter(fraction: progress),
        const SizedBox(height: LevelSpace.s8),
        Row(
          children: [
            if (progress >= 1) ...[
              Icon(Icons.check_circle_rounded, size: 18, color: cl.inkPrimary),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                reachedDay != null
                    ? l.crewGoalReached(reachedDay)
                    : '${l.crewGoalPledge(metricValue(l, loc, unit, c['pledge_per_week'] as num?))}'
                          '${c['state'] == 'ACTIVE' ? ' · ${l.challengeDaysLeft(daysLeft(c))}' : ''}',
                style: t.bodySmall,
              ),
            ),
          ],
        ),
        if (mine.isNotEmpty) ...[
          const SizedBox(height: LevelSpace.s16),
          Text(
            // R2-1: amounts in the goal's unit, never a percentage.
            bidi(
              context,
              l.crewGoalYours(
                metricValue(
                  l,
                  loc,
                  unit,
                  (mine.first['contribution'] as num?) ?? myCounted,
                ),
                metricValue(l, loc, unit, (mine.first['share'] ?? 0) as num),
              ),
            ),
            style: t.bodyMedium,
          ),
          // R2-2: the cap note only once your counted amount reached your cap.
          if (mine.first['capped'] == true)
            Text(l.crewGoalCapNote, style: t.bodySmall),
        ],
        LvSection(
          title: l.crewMembers(members.length).replaceAll(RegExp(r'/\d+'), ''),
          trailing: MediaQuery.textScalerOf(context).scale(1) > 1.35
              ? null
              : LvButton.text(
                  label: l.boardHowScored,
                  compact: true,
                  onPressed: () => showRules(context, c),
                ),
          children: [
            LvListGroup(
              indent: 44,
              children: [
                for (final m in members)
                  LvListRow(
                    leading: LvAvatar(
                      name: m['display_name'] as String?,
                      me: m['is_me'] == true,
                    ),
                    title: (m['display_name'] as String?) ?? '—',
                    subtitle: switch (m['status']) {
                      'PAUSED' => l.memberPaused(1),
                      'STEPPED_BACK' => l.memberSteppedBack,
                      'LEFT' => l.memberLeft,
                      'SETTING_UP' => l.arenaSetupNeeded,
                      _ => l.memberParticipating,
                    },
                    trailing: m['contribution'] != null && m['is_me'] != true
                        ? Text(
                            bidi(
                              context,
                              metricValue(
                                l,
                                loc,
                                unit,
                                m['contribution'] as num,
                              ),
                            ),
                            style: t.bodySmall,
                          )
                        : null,
                    showChevron: false,
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ menu, pause, leave, rules

class _Menu extends ConsumerWidget {
  const _Menu({required this.c});
  final Map<String, dynamic> c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final me = c['me'] as Map?;
    final state = c['state'] as String;
    final inWindow =
        me != null &&
        const {'ACTIVE', 'PAUSED'}.contains(me['state']) &&
        state == 'ACTIVE';
    final canLeave =
        me != null &&
        const {'JOINED', 'READY', 'ACTIVE', 'PAUSED'}.contains(me['state']) &&
        const {'DRAFT', 'SCHEDULED', 'ACTIVE', 'GRACE'}.contains(state);
    final canCancel =
        c['is_creator'] == true && const {'DRAFT', 'SCHEDULED'}.contains(state);
    return PopupMenuButton<String>(
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      icon: const Icon(Icons.more_horiz_rounded),
      onSelected: (v) async {
        switch (v) {
          case 'rules':
            showRules(context, c);
          case 'pause':
            await showPauseSheet(context, ref, c);
          case 'leave':
            await confirmLeave(context, ref, c);
          case 'cancel':
            await ref
                .read(apiProvider)
                .post('/arena/challenges/${c['id']}/cancel', {});
            ref.invalidate(arenaHomeProvider);
            ref.invalidate(challengeDetailProvider(c['id'] as String));
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'rules', child: Text(l.boardHowScored)),
        if (inWindow) PopupMenuItem(value: 'pause', child: Text(l.pauseTitle)),
        if (canLeave)
          PopupMenuItem(value: 'leave', child: Text(l.leaveConfirm)),
        if (canCancel)
          PopupMenuItem(
            value: 'cancel',
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
      ],
    );
  }
}

/// S-223 rules sheet: numbered rules + pinned version.
void showRules(BuildContext context, Map c) {
  final l = AppLocalizations.of(context);
  final t = Theme.of(context).textTheme;
  final loc = Localizations.localeOf(context).toLanguageTag();
  final rules = switch (c['mode']) {
    'CONSISTENCY' => [
      l.rulesCons1,
      l.rulesCons2,
      l.rulesCons3,
      l.rulesCons4,
      l.rulesCons5,
    ],
    'CREW_GOAL' => [l.rulesCrew1, l.rulesCrew2, l.rulesCrew3, l.rulesCrew4],
    _ => [
      l.rulesPar1,
      l.rulesPar2,
      l.rulesPar3,
      l.rulesPar4,
      l.rulesPar5,
      l.rulesPar6,
    ],
  };
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      builder: (_, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsetsDirectional.fromSTEB(
          LevelSpace.gutter,
          0,
          LevelSpace.gutter,
          LevelSpace.s32,
        ),
        children: [
          Text(
            l.rulesTitle(modeName(l, c['mode'] as String)),
            style: t.headlineSmall,
          ),
          const SizedBox(height: LevelSpace.s16),
          for (final (i, r) in rules.indexed)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: LevelSpace.s12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      appDecimal(loc).format(i + 1),
                      style: LevelNumerics.of(context).row,
                    ),
                  ),
                  Expanded(child: Text(r, style: t.bodyLarge)),
                ],
              ),
            ),
          const SizedBox(height: LevelSpace.s8),
          Text(
            l.rulesVersion(ruleVersionLabel(c['rule_version'])),
            style: t.bodySmall,
          ),
          Text(l.rulesPinned, style: t.bodySmall),
        ],
      ),
    ),
  );
}

/// S-224 pause sheet: remaining days; today only if nothing counted yet (server decides).
Future<void> showPauseSheet(BuildContext context, WidgetRef ref, Map c) async {
  final l = AppLocalizations.of(context);
  final loc = Localizations.localeOf(context).toLanguageTag();
  final me = c['me'] as Map;
  final already = ((me['paused_dates'] as List?) ?? const [])
      .cast<String>()
      .toSet();
  final limit = (me['pause_limit'] ?? 0) as int;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final end = DateTime.parse(c['end_date'] as String);
  final days = [
    for (var d = today; !d.isAfter(end); d = d.add(const Duration(days: 1)))
      if (!already.contains(isoDate(d))) d,
  ];
  final picked = <String>{};
  String? error;
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final left = limit - already.length - picked.length;
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            LevelSpace.gutter,
            0,
            LevelSpace.gutter,
            LevelSpace.s32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.pauseTitle, style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: LevelSpace.s8),
              Text(
                l.pauseLeft(left < 0 ? 0 : left),
                style: LevelNumerics.of(ctx).label,
              ),
              const SizedBox(height: LevelSpace.s12),
              Wrap(
                spacing: LevelSpace.s8,
                runSpacing: LevelSpace.s8,
                children: [
                  for (final d in days)
                    FilterChip(
                      label: Text(appDigits(DateFormat.MMMEd(loc)).format(d)),
                      selected: picked.contains(isoDate(d)),
                      onSelected: (v) => set(() {
                        if (v && left > 0) {
                          picked.add(isoDate(d));
                        } else {
                          picked.remove(isoDate(d));
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: LevelSpace.s12),
              Text(l.pauseHelp, style: Theme.of(ctx).textTheme.bodySmall),
              if (error != null) ...[
                const SizedBox(height: 8),
                LvBanner.info(message: error!),
              ],
              const SizedBox(height: LevelSpace.s16),
              LvButton.primary(
                label: l.pauseConfirm,
                fullWidth: true,
                onPressed: picked.isEmpty
                    ? null
                    : () async {
                        try {
                          await ref.read(apiProvider).post(
                            '/arena/challenges/${c['id']}/me/pauses',
                            {'dates': picked.toList()..sort()},
                          );
                          ref.invalidate(
                            challengeDetailProvider(c['id'] as String),
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        } on ApiError catch (_) {
                          set(() => error = l.errorBody);
                        }
                      },
                disabledReason: l.pauseLeft(left < 0 ? 0 : left),
              ),
            ],
          ),
        );
      },
    ),
  );
}

/// S-226 leave: no rejoin; Crew Goal contributions stay. Step back is the neutral health option.
Future<void> confirmLeave(BuildContext context, WidgetRef ref, Map c) async {
  final l = AppLocalizations.of(context);
  final inWindow = const {
    'ACTIVE',
    'PAUSED',
  }.contains((c['me'] as Map)['state']);
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable:
          true, // AX5: long body scrolls, buttons stay pinned (Phase 5 sweep)
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 0),
      actionsPadding: const EdgeInsetsDirectional.all(24),
      title: Text(l.leaveTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.leaveBody),
          if (inWindow) ...[
            const SizedBox(height: LevelSpace.s12),
            Text(l.stepBackBody, style: Theme.of(ctx).textTheme.bodySmall),
          ],
        ],
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LvButton.destructive(
              label: l.leaveConfirm,
              fullWidth: true,
              onPressed: () => Navigator.pop(ctx, 'leave'),
            ),
            if (inWindow) ...[
              const SizedBox(height: LevelSpace.s4),
              LvButton.neutral(
                label: l.stepBackOption,
                fullWidth: true,
                onPressed: () => Navigator.pop(ctx, 'step'),
              ),
            ],
            const SizedBox(height: LevelSpace.s4),
            LvButton.text(
              label: l.actionCancel,
              fullWidth: true,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ],
    ),
  );
  if (choice == null) return;
  await ref.read(apiProvider).post('/arena/challenges/${c['id']}/me/leave', {
    'health_withdrawal': choice == 'step',
  });
  ref.invalidate(arenaHomeProvider);
  ref.invalidate(challengeDetailProvider(c['id'] as String));
}
