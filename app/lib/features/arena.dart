// Arena home (S-200), Crews list (S-250), create a challenge (S-230 → S-234) and join (S-210 → S-245).
// Brand ARENA_CREWS_V1_2. No nutrition anywhere in Arena (D-017); no "race" wording (MODE_NAMING).
import 'dart:math' as math;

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
import 'onboarding.dart' show LvStepHeader;
import 'profile.dart' show ConsentsSettingsScreen;

// ------------------------------------------------------------------ data

final myCrewsProvider = FutureProvider.autoDispose<List<dynamic>>(
  (ref) async => await ref.watch(apiProvider).get('/crews') as List,
);

final templatesProvider = FutureProvider.autoDispose<List<dynamic>>(
  (ref) async => await ref.watch(apiProvider).get('/arena/templates') as List,
);

/// My challenges plus the board for each one I'm in (to show my %, rank and outcome).
final arenaHomeProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final api = ref.watch(apiProvider);
  final res = await Future.wait([
    api.get('/arena/me/challenges'),
    api.get('/crews'),
  ]);
  final challenges = (res[0] as List).cast<Map<String, dynamic>>();
  final boards = <String, Map<String, dynamic>>{};
  await Future.wait([
    for (final c in challenges)
      if (c['me'] != null && _boardStates.contains(c['state']))
        api
            .get('/arena/challenges/${c['id']}/board')
            .then((b) => boards[c['id'] as String] = b as Map<String, dynamic>)
            .catchError((_) => <String, dynamic>{}),
  ]);
  return {'challenges': challenges, 'crews': res[1], 'boards': boards};
});

const _boardStates = {'ACTIVE', 'GRACE', 'PROVISIONAL', 'FINAL'};
const _active = {'ACTIVE', 'GRACE'};
const _upcoming = {'SCHEDULED', 'DRAFT'};
const _finished = {'PROVISIONAL', 'FINAL'};

/// "Ece seni davet etti" — the inviter's name; the Crew only when no person invited (Brand R1 Q4).
String inviteLine(AppLocalizations l, Map c) {
  final name = (c['inviter_name'] as String?)?.trim();
  return name != null && name.isNotEmpty
      ? l.inviteFrom(name)
      : l.inviteFromCrew((c['crew_name'] ?? '') as String);
}

String modeName(AppLocalizations l, String? mode) => switch (mode) {
  'CONSISTENCY' => l.modeConsistencyChallenge,
  'CREW_GOAL' => l.modeCrewGoal,
  _ => l.modeParChallenge,
};

String modeDesc(AppLocalizations l, String? mode) => switch (mode) {
  'CONSISTENCY' => l.modeConsistencyDesc,
  'CREW_GOAL' => l.modeCrewGoalDesc,
  _ => l.modeParDesc,
};

IconData modeIcon(String? mode) => switch (mode) {
  'CONSISTENCY' => Icons.event_repeat_rounded,
  'CREW_GOAL' => Icons.groups_rounded,
  _ => Icons.flag_rounded,
};

String dateRange(BuildContext context, String start, String end) {
  final loc = Localizations.localeOf(context).toLanguageTag();
  final f = appDigits(DateFormat.MMMd(loc));
  return bidi(
    context,
    '${f.format(DateTime.parse(start))} – ${f.format(DateTime.parse(end))}',
  );
}

int daysLeft(Map c) {
  final end = DateTime.parse(c['end_date'] as String);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return math.max(
    0,
    DateTime(end.year, end.month, end.day).difference(today).inDays + 1,
  );
}

/// My entry on an individual board, or null.
Map<String, dynamic>? myEntry(Map? board) {
  for (final e in (board?['entries'] as List?) ?? const []) {
    if (e['is_me'] == true) return e as Map<String, dynamic>;
  }
  return null;
}

int rankableCount(Map? board) => ((board?['entries'] as List?) ?? const [])
    .where((e) => e['rank_group'] != null)
    .length;

String unitOfMetric(String? metric) => switch (metric) {
  'STEPS' => 'steps',
  'SESSIONS' => 'sessions',
  'ACTIVE_MINUTES' => 'min',
  'QUALIFYING_DAYS' => 'days',
  _ => 'km',
};

// ------------------------------------------------------------------ Arena home

class ArenaScreen extends ConsumerStatefulWidget {
  const ArenaScreen({super.key});
  @override
  ConsumerState<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends ConsumerState<ArenaScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final data = ref.watch(arenaHomeProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: data.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Padding(
            padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
            child: LvBanner.error(
              message: l.errorBody,
              actionLabel: l.actionRetry,
              onAction: () => ref.invalidate(arenaHomeProvider),
            ),
          ),
          data: (d) {
            final challenges = (d['challenges'] as List)
                .cast<Map<String, dynamic>>();
            final crews = (d['crews'] as List).cast<Map<String, dynamic>>();
            final running = challenges.where((c) {
              final me = c['me'] as Map?;
              return me != null &&
                  const {
                    'JOINED',
                    'READY',
                    'ACTIVE',
                    'PAUSED',
                  }.contains(me['state']) &&
                  const {'DRAFT', 'SCHEDULED', 'ACTIVE'}.contains(c['state']);
            }).length;
            final atLimit = running >= 3;
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(arenaHomeProvider),
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  LevelSpace.gutter,
                  LevelSpace.s16,
                  LevelSpace.gutter,
                  LevelSpace.s48,
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.6,
                          child: Semantics(
                            header: true,
                            child: Text(l.tabArena, style: t.headlineMedium),
                          ),
                        ),
                      ),
                      if (crews.isNotEmpty)
                        Tooltip(
                          message: atLimit
                              ? l.arenaLimitUser
                              : l.createChallenge,
                          child: LvIconButton(
                            key: const Key('arenaCreate'),
                            icon: Icons.add_rounded,
                            tooltip: atLimit
                                ? l.arenaLimitUser
                                : l.createChallenge,
                            onPressed: atLimit
                                ? null
                                : () => context.push('/arena/create'),
                          ),
                        ),
                    ],
                  ),
                  if (crews.isEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(top: 64),
                      child: Column(
                        children: [
                          LvEmptyState(
                            icon: Icons.groups_rounded,
                            title: l.arenaEmptyNoCrewTitle,
                            body: l.arenaEmptyNoCrewBody,
                            actionLabel: l.crewCreate,
                            onAction: () => context.push('/crew/create'),
                          ),
                          LvButton.text(
                            label: l.crewJoinWithCode,
                            onPressed: () => context.push('/crew/join'),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    const SizedBox(height: LevelSpace.s16),
                    LvSegmented(
                      labels: [l.arenaTabChallenges, l.arenaTabCrews],
                      index: tab,
                      onChanged: (i) => setState(() => tab = i),
                    ),
                    if (tab == 0)
                      ..._challengesTab(
                        context,
                        challenges,
                        (d['boards'] as Map)
                            .cast<String, Map<String, dynamic>>(),
                      )
                    else
                      ..._crewsTab(context, crews),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _challengesTab(
    BuildContext context,
    List<Map<String, dynamic>> all,
    Map<String, Map<String, dynamic>> boards,
  ) {
    final l = AppLocalizations.of(context);
    final invites = all
        .where((c) => c['me'] == null && c['joinable'] == true)
        .toList();
    final active = all
        .where((c) => c['me'] != null && _active.contains(c['state']))
        .toList();
    final upcoming = all
        .where((c) => c['me'] != null && _upcoming.contains(c['state']))
        .toList();
    final finished = all
        .where((c) => c['me'] != null && _finished.contains(c['state']))
        .take(5)
        .toList();
    if (invites.isEmpty &&
        active.isEmpty &&
        upcoming.isEmpty &&
        finished.isEmpty) {
      return [
        const SizedBox(height: 64),
        LvEmptyState(
          icon: Icons.flag_rounded,
          title: l.arenaEmptyTitle,
          body: l.arenaEmptyBody,
          actionLabel: l.createChallenge,
          onAction: () => context.push('/arena/create'),
        ),
      ];
    }
    return [
      if (invites.isNotEmpty)
        LvSection(
          title: l.arenaInvitations,
          children: [
            LvListGroup(children: [for (final c in invites) _InviteRow(c: c)]),
          ],
        ),
      if (active.isNotEmpty)
        LvSection(
          title: l.arenaActive,
          children: [
            LvListGroup(
              children: [
                for (final c in active)
                  ChallengeRow(c: c, board: boards[c['id']]),
              ],
            ),
          ],
        ),
      if (upcoming.isNotEmpty)
        LvSection(
          title: l.arenaUpcoming,
          children: [
            LvListGroup(
              children: [for (final c in upcoming) ChallengeRow(c: c)],
            ),
          ],
        ),
      if (finished.isNotEmpty)
        LvSection(
          title: l.arenaFinished,
          children: [
            LvListGroup(
              children: [
                for (final c in finished)
                  ChallengeRow(c: c, board: boards[c['id']]),
              ],
            ),
          ],
        ),
    ];
  }

  List<Widget> _crewsTab(
    BuildContext context,
    List<Map<String, dynamic>> crews,
  ) {
    final l = AppLocalizations.of(context);
    return [
      const SizedBox(height: LevelSpace.s16),
      LvListGroup(
        children: [
          for (final c in crews)
            LvListRow(
              leading: LvCrewCrest(
                crewId: c['id'] as String,
                name: c['name'] as String,
              ),
              title: c['name'] as String,
              subtitle: l.crewMembers(c['member_count'] as int),
              onTap: () => context.push('/crew/${c['id']}'),
            ),
        ],
      ),
      const SizedBox(height: LevelSpace.s24),
      LvButton.primary(
        label: l.crewCreate,
        fullWidth: true,
        onPressed: () => context.push('/crew/create'),
      ),
      const SizedBox(height: LevelSpace.s8),
      LvButton.text(
        label: l.crewJoinWithCode,
        fullWidth: true,
        onPressed: () => context.push('/crew/join'),
      ),
    ];
  }
}

class _InviteRow extends ConsumerWidget {
  const _InviteRow({required this.c});
  final Map<String, dynamic> c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final crewName = (c['crew_name'] ?? '') as String;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: LevelSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              LvCrewCrest(crewId: c['crew_id'] as String, name: crewName),
              const SizedBox(width: LevelSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c['name'] as String,
                      style: t.titleMedium!.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${inviteLine(l, c)} · ${modeName(l, c['mode'] as String)}',
                      style: t.bodySmall,
                    ),
                    Text(
                      dateRange(
                        context,
                        c['start_date'] as String,
                        c['end_date'] as String,
                      ),
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: LevelSpace.s8),
          // Wrap so the two actions stack at large text instead of overflowing (AX5 +143 px, Phase 5 sweep).
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 52),
            child: Wrap(
              spacing: LevelSpace.s8,
              runSpacing: LevelSpace.s4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                LvButton.tonal(
                  key: Key('invite-${c['id']}'),
                  label: l.inviteJoin,
                  onPressed: () => context.push('/arena/join/${c['id']}'),
                ),
                LvButton.text(
                  label: l.actionNotNow,
                  compact: true,
                  onPressed: () async {
                    await ref
                        .read(apiProvider)
                        .post(
                          '/arena/challenges/${c['id']}/invitation/decline',
                        );
                    ref.invalidate(arenaHomeProvider);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// LvChallengeRow: crest 40, title 16/700, meta mode · days left; trailing % + mini bar + rank.
/// Crew Goal shows the crew % instead of a rank. Finished outcomes are in ink, never red.
class ChallengeRow extends StatelessWidget {
  const ChallengeRow({required this.c, this.board, super.key});
  final Map<String, dynamic> c;
  final Map<String, dynamic>? board;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final cl = LevelColors.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final state = c['state'] as String;
    final me = c['me'] as Map?;
    final crewGoal = c['mode'] == 'CREW_GOAL';
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.35;
    String meta;
    Widget? trailing;
    if (_upcoming.contains(state)) {
      meta = l.arenaStartsOn(
        appDigits(DateFormat.MMMd(loc))
            .format(DateTime.parse(c['start_date'] as String)),
      );
      if (me != null && me['state'] == 'JOINED') {
        trailing = InkWell(
          onTap: () => context.push('/arena/join/${c['id']}'),
          child: LvMarkerChip(label: l.arenaSetupNeeded, tone: MarkerTone.you),
        );
      }
    } else if (_finished.contains(state)) {
      meta = modeName(l, c['mode'] as String);
      // Stacked (large text): full width, start-aligned, so words never break mid-word.
      trailing = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: stacked ? double.infinity : 150),
        child: Text(
          outcomeText(l, loc, c, board),
          textAlign: stacked ? TextAlign.start : TextAlign.end,
          style: t.bodySmall!.copyWith(color: cl.inkPrimary),
        ),
      );
    } else {
      meta =
          '${modeName(l, c['mode'] as String)} · ${l.challengeDaysLeft(daysLeft(c))}';
      final e = myEntry(board);
      final frac = crewGoal
          ? ((board?['crew_progress'] ?? 0) as num).toDouble()
          : ((e?['completion'] ?? 0) as num).toDouble();
      trailing = SizedBox(
        width: stacked ? double.infinity : 92,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              bidi(context, pct(loc, frac)),
              maxLines: 1,
              style: n.score.copyWith(fontSize: 20),
            ),
            crewGoal
                ? LvCrewGoalMeter(fraction: frac)
                : LvBoardBar(fraction: frac, me: true, height: 6),
            if (!crewGoal && e?['rank_group'] != null)
              Text(
                bidi(
                  context,
                  l.arenaRank(e!['rank_group'] as int, rankableCount(board)),
                ),
                style: n.label,
              ),
          ],
        ),
      );
    }
    return InkWell(
      onTap: () => context.push('/arena/challenge/${c['id']}'),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: LevelSpace.s12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  LvCrewCrest(
                    crewId: c['crew_id'] as String,
                    name: (c['crew_name'] ?? '') as String,
                  ),
                  const SizedBox(width: LevelSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c['name'] as String,
                          style: t.titleMedium!.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(meta, style: t.bodySmall),
                      ],
                    ),
                  ),
                  if (trailing != null && !stacked) ...[
                    const SizedBox(width: LevelSpace.s8),
                    trailing,
                  ],
                ],
              ),
              // Above 1.35× text the trailing block moves under the title (as the stat strip does).
              if (trailing != null && stacked) ...[
                const SizedBox(height: LevelSpace.s8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: trailing,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Outcome line: `resultOnPar` / `resultPercent` / Crew Goal reached / not reached / no result.
String outcomeText(AppLocalizations l, String loc, Map c, Map? board) {
  if (c['mode'] == 'CREW_GOAL') {
    if (board?['outcome'] == 'REACHED') return l.crewGoalReachedShort;
    if (board?['outcome'] == 'NO_RESULT') return l.resultNoResult;
    return l.crewGoalNotReached(
      pct(loc, (board?['crew_progress'] ?? 0) as num),
    );
  }
  if (board?['outcome'] == 'NO_RESULT') return l.resultNoResult;
  final f = ((myEntry(board)?['completion'] ?? 0) as num).toDouble();
  return f >= 1 ? l.resultOnPar : l.resultPercent(pct(loc, f));
}

// ------------------------------------------------------------------ create (S-230 → S-234)

const templatesByMode = {
  'PERSONAL_GOAL_RACE': ['pgr.move_your_way', 'pgr.minutes_only'],
  'CONSISTENCY': ['cons.active_days'],
  'CREW_GOAL': ['crew.active_days_together', 'crew.minutes_together'],
};

String templateName(AppLocalizations l, String id) => switch (id) {
  'pgr.move_your_way' => l.tplMoveYourWay,
  'pgr.minutes_only' => l.tplMinutesOnly,
  'crew.minutes_together' => l.tplMinutesTogether,
  _ => l.tplActiveDays,
};

class CreateChallengeScreen extends ConsumerStatefulWidget {
  const CreateChallengeScreen({this.crewId, super.key});
  final String? crewId;
  @override
  ConsumerState<CreateChallengeScreen> createState() => _CreateState();
}

class _CreateState extends ConsumerState<CreateChallengeScreen> {
  int step = 1;
  String mode = 'PERSONAL_GOAL_RACE';
  String? crewId;
  String template = 'pgr.move_your_way';
  int? duration;
  late DateTime start;
  bool lateJoin = true;
  num pledgeDays = 3;
  num pledgeMinutes = 150;
  final name = TextEditingController();
  bool nameTouched = false;
  bool busy = false;
  String? error;
  Map<String, dynamic>? published;

  @override
  void initState() {
    super.initState();
    crewId = widget.crewId;
    final now = DateTime.now();
    start = DateTime(now.year, now.month, now.day + 1);
    name.addListener(() => nameTouched = true);
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Map<String, dynamic>? _tpl(List templates) {
    for (final t in templates) {
      if (t['template_id'] == template) return t as Map<String, dynamic>;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final crews = ref.watch(myCrewsProvider);
    final templates = ref.watch(templatesProvider);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: LvIconButton(
          icon: step == 1 || published != null
              ? Icons.close_rounded
              : Icons.chevron_left_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => step == 1 || published != null
              ? context.pop()
              : setState(() => step--),
        ),
      ),
      body: SafeArea(
        top: false,
        child: crews.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l.errorBody)),
          data: (cs) => templates.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(child: Text(l.errorBody)),
            data: (ts) {
              crewId ??= cs.isEmpty ? null : cs.first['id'] as String;
              final tpl = _tpl(ts);
              duration ??= (tpl?['defaults']?['duration_days'] ?? 14) as int;
              if (!nameTouched) {
                name.text = modeName(l, mode);
                nameTouched = false;
              }
              if (published != null) return _published(context);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: LevelSpace.gutter,
                      ),
                      children: [
                        LvStepHeader(step: step, total: 4),
                        const SizedBox(height: LevelSpace.s16),
                        ...switch (step) {
                          1 => _modeStep(context),
                          2 => _crewStep(context, cs),
                          3 => _scheduleStep(context, tpl),
                          _ => _reviewStep(context, cs),
                        },
                        if (error != null) ...[
                          const SizedBox(height: LevelSpace.s12),
                          LvBanner.info(message: error!),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
                    child: LvButton.primary(
                      key: const Key('createNext'),
                      label: step == 4 ? l.createPublish : l.actionContinue,
                      fullWidth: true,
                      loading: busy,
                      onPressed: busy
                          ? null
                          : () => step == 4
                                ? _publish(l)
                                : setState(() => step++),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _title(String s) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: LevelSpace.s16),
    child: Semantics(
      header: true,
      // LvFitTitle: words never split at large text ("mücadele?" broke mid-word at AX5, Phase 5 sweep).
      child: LvFitTitle(
        s,
        style: Theme.of(context).textTheme.headlineSmall!,
        maxScale: 2.5,
      ),
    ),
  );

  List<Widget> _modeStep(BuildContext context) {
    final l = AppLocalizations.of(context);
    return [
      _title(l.createModeTitle),
      LvListGroup(
        children: [
          for (final id in const [
            'PERSONAL_GOAL_RACE',
            'CONSISTENCY',
            'CREW_GOAL',
          ])
            RadioRow(
              key: Key('mode-$id'),
              leading: LvIconTile(icon: modeIcon(id)),
              title: modeName(l, id),
              subtitle: modeDesc(l, id),
              selected: mode == id,
              onTap: () => setState(() {
                mode = id;
                template = templatesByMode[id]!.first;
                duration = null;
              }),
            ),
        ],
      ),
      const SizedBox(height: LevelSpace.s16),
      Text(l.createLimitsNote, style: Theme.of(context).textTheme.bodySmall),
    ];
  }

  List<Widget> _crewStep(BuildContext context, List cs) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final crewDays = template == 'crew.active_days_together';
    return [
      _title(l.createCrewTitle),
      LvListGroup(
        children: [
          for (final c in cs)
            RadioRow(
              leading: LvCrewCrest(
                crewId: c['id'] as String,
                name: c['name'] as String,
              ),
              title: c['name'] as String,
              subtitle: l.crewMembers(c['member_count'] as int),
              selected: crewId == c['id'],
              onTap: () => setState(() => crewId = c['id'] as String),
            ),
        ],
      ),
      const SizedBox(height: LevelSpace.s24),
      Text(l.createTemplate, style: LevelNumerics.of(context).label),
      const SizedBox(height: LevelSpace.s8),
      Wrap(
        spacing: LevelSpace.s8,
        runSpacing: LevelSpace.s8,
        children: [
          for (final id in templatesByMode[mode]!)
            ChoiceChip(
              label: Text(templateName(l, id)),
              selected: template == id,
              onSelected: (_) => setState(() {
                template = id;
                duration = null;
              }),
            ),
        ],
      ),
      if (mode == 'CREW_GOAL') ...[
        const SizedBox(height: LevelSpace.s24),
        Text(l.createPledge, style: LevelNumerics.of(context).label),
        const SizedBox(height: LevelSpace.s8),
        _Stepper(
          value: crewDays
              ? l.createPledgeDays(pledgeDays.toInt())
              : metricValue(l, loc, 'min', pledgeMinutes),
          onMinus: () => setState(() {
            if (crewDays) {
              pledgeDays = math.max(1, pledgeDays - 1);
            } else {
              pledgeMinutes = math.max(30, pledgeMinutes - 30);
            }
          }),
          onPlus: () => setState(() {
            if (crewDays) {
              pledgeDays = math.min(6, pledgeDays + 1);
            } else {
              pledgeMinutes = math.min(420, pledgeMinutes + 30);
            }
          }),
        ),
      ],
      const SizedBox(height: LevelSpace.s24),
      TextField(
        key: const Key('createName'),
        controller: name,
        maxLength: 40,
        decoration: InputDecoration(
          labelText: l.createName,
          helperText: l.createNameHelp,
        ),
      ),
    ];
  }

  List<Widget> _scheduleStep(BuildContext context, Map? tpl) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final durations = ((tpl?['durations'] as List?) ?? const [7, 14, 21, 28])
        .cast<int>();
    final cutoff = (0.25 * (duration ?? 14)).ceil();
    return [
      _title(l.createScheduleTitle),
      Text(l.createDuration, style: LevelNumerics.of(context).label),
      const SizedBox(height: LevelSpace.s8),
      Wrap(
        spacing: LevelSpace.s8,
        runSpacing: LevelSpace.s8,
        children: [
          for (final d in durations)
            ChoiceChip(
              label: Text(l.createDays(d)),
              selected: duration == d,
              onSelected: (_) => setState(() => duration = d),
            ),
        ],
      ),
      const SizedBox(height: LevelSpace.s24),
      LvListGroup(
        children: [
          LvListRow(
            title: l.createStart,
            subtitle: l.createStartHelp,
            trailing: Text(
              appDigits(DateFormat.yMMMd(loc)).format(start),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            onTap: () async {
              final now = DateTime.now();
              final first = DateTime(now.year, now.month, now.day + 1);
              final picked = await showDatePicker(
                context: context,
                initialDate: start,
                firstDate: first,
                lastDate: first.add(const Duration(days: 29)),
              );
              if (picked != null) setState(() => start = picked);
            },
          ),
          LvToggleRow(
            title: l.createLateJoin,
            subtitle: l.createLateJoinHelp(cutoff),
            value: lateJoin,
            onChanged: (v) => setState(() => lateJoin = v),
          ),
        ],
      ),
    ];
  }

  List<Widget> _reviewStep(BuildContext context, List cs) {
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    Map? crew;
    for (final c in cs) {
      if (c['id'] == crewId) crew = c as Map;
    }
    final end = start.add(Duration(days: (duration ?? 14) - 1));
    final f = appDigits(DateFormat.MMMd(loc));
    return [
      _title(l.createReviewTitle),
      LvListGroup(
        children: [
          LvListRow(
            leading: LvIconTile(icon: modeIcon(mode)),
            title: name.text,
            subtitle: '${modeName(l, mode)} · ${templateName(l, template)}',
            showChevron: false,
          ),
          if (crew != null)
            LvListRow(
              leading: LvCrewCrest(
                crewId: crew['id'] as String,
                name: crew['name'] as String,
              ),
              title: crew['name'] as String,
              subtitle: l.crewMembers(crew['member_count'] as int),
              showChevron: false,
            ),
          LvListRow(
            leading: const LvIconTile(icon: Icons.calendar_month_rounded),
            title: bidi(context, '${f.format(start)} – ${f.format(end)}'),
            subtitle: l.createDays(duration ?? 14),
            showChevron: false,
          ),
          if (mode == 'CREW_GOAL')
            LvListRow(
              leading: const LvIconTile(icon: Icons.groups_rounded),
              title: l.crewGoalPledge(
                template == 'crew.active_days_together'
                    ? l.createPledgeDays(pledgeDays.toInt())
                    : metricValue(l, loc, 'min', pledgeMinutes),
              ),
              showChevron: false,
            ),
        ],
      ),
      const SizedBox(height: LevelSpace.s16),
      Text(l.createInviteNote, style: Theme.of(context).textTheme.bodySmall),
    ];
  }

  Future<void> _publish(AppLocalizations l) async {
    setState(() {
      busy = true;
      error = null;
    });
    final api = ref.read(apiProvider);
    try {
      final created = await api.post('/crews/$crewId/challenges', {
        'template_id': template,
        'name': name.text.trim(),
        'start_date': isoDate(start),
        'duration_days': duration ?? 14,
        'late_join_allowed': lateJoin,
        if (mode == 'CREW_GOAL')
          'pledge_per_week': template == 'crew.active_days_together'
              ? pledgeDays
              : pledgeMinutes,
      }) as Map<String, dynamic>;
      final pub = await api.post(
        '/arena/challenges/${created['id']}/publish',
      ) as Map<String, dynamic>;
      ref.invalidate(arenaHomeProvider);
      setState(() => published = pub);
    } on ApiError catch (e) {
      setState(() {
        error = switch (e.code) {
          'crew_challenge_limit' => l.arenaLimitCrew,
          'concurrent_challenge_limit' => l.arenaLimitUser,
          'validation_failed' || 'name_invalid' => l.createNameError,
          'minor_create_not_allowed' => l.createBlockedMinor,
          _ => l.errorBody,
        };
      });
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _published(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
        child: LvEmptyState(
          icon: Icons.check_rounded,
          title: published!['name'] as String,
          body: l.createPublished,
          actionLabel: l.createGoToChallenge,
          onAction: () =>
              context.pushReplacement('/arena/join/${published!['id']}'),
        ),
      ),
    );
  }
}

/// Radio list row (selected = volt dot: an action, not a score).
class RadioRow extends StatelessWidget {
  const RadioRow({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
    super.key,
  });
  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: LvListRow(
        leading: leading,
        title: title,
        subtitle: subtitle,
        onTap: onTap,
        trailing: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_unchecked_rounded,
          color: selected ? c.brandPrimary : c.inkTertiary,
          size: 24 * iconScale(context),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });
  final String value;
  final VoidCallback onMinus, onPlus;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        LvIconButton(
          icon: Icons.remove_rounded,
          tooltip: l.createPledge,
          onPressed: onMinus,
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: LevelNumerics.of(context).row,
          ),
        ),
        LvIconButton(
          icon: Icons.add_rounded,
          tooltip: l.createPledge,
          onPressed: onPlus,
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ join (S-210 → S-245)

const starterLevels = [
  'GETTING_STARTED',
  'SOMETIMES_ACTIVE',
  'REGULARLY_ACTIVE',
];
const _anyUnit = [
  'ACTIVE_MINUTES',
  'SESSIONS',
  'STEPS',
  'DISTANCE_WALK_RUN',
  'DISTANCE_CYCLE',
  'DISTANCE_SWIM',
];

class JoinChallengeScreen extends ConsumerStatefulWidget {
  const JoinChallengeScreen({required this.id, super.key});
  final String id;
  @override
  ConsumerState<JoinChallengeScreen> createState() => _JoinState();
}

class _JoinState extends ConsumerState<JoinChallengeScreen> {
  Map<String, dynamic>? ch;
  List<String> metrics = [];
  int step = 0;
  String metric = 'ACTIVE_MINUTES';
  int planned = 4;
  bool comeback = false;
  String? starter;
  Map<String, dynamic>? preview;
  final Map<String, num?> starterValues = {};
  bool shareActivities = false, shareContribution = false;
  bool isMinor = false;
  bool busy = false;
  String? error;

  /// Set with [error] when joining needs a data permission: the banner offers to open privacy choices.
  bool consentNeeded = false;
  final _scroll = ScrollController();
  String? stepSource;

  bool get crewMinutes =>
      ch?['mode'] == 'CREW_GOAL' && ch?['crew_metric'] == 'ACTIVE_MINUTES';
  List<String> get _steps => crewMinutes
      ? const ['tz', 'par', 'share']
      : const ['tz', 'unit', 'par', 'plan', 'share'];
  String get _kind => step == 0 ? 'invite' : _steps[step - 1];
  String? get _ptz => (ch?['me']?['ptz'] ?? ch?['reference_tz']) as String?;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _reviewConsents() async {
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => const ConsentsSettingsScreen()),
    );
    if (mounted) {
      setState(() {
        error = null;
        consentNeeded = false;
      });
    }
  }

  Future<void> _load() async {
    final api = ref.read(apiProvider);
    final c =
        await api.get('/arena/challenges/${widget.id}') as Map<String, dynamic>;
    final ts = await api.get('/arena/templates') as List;
    final me = await api.get('/me') as Map;
    Map? tpl;
    for (final t in ts) {
      if (t['template_id'] == c['template_id']) tpl = t as Map;
    }
    var ms = ((tpl?['allowed_metrics'] as List?) ?? const ['ACTIVE_MINUTES'])
        .cast<String>();
    if (c['mode'] == 'CONSISTENCY' || c['crew_metric'] == 'QUALIFYING_DAYS') {
      ms = _anyUnit;
    }
    try {
      final now = DateTime.now();
      final days = await api.get('/track/daily-steps', {
        'from_date': isoDate(now.subtract(const Duration(days: 30))),
        'to_date': isoDate(now),
      }) as List;
      if (days.isNotEmpty) {
        stepSource = days.last['source_device_key'] as String;
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      ch = c;
      metrics = ms;
      final current = c['me']?['qualifying_metric'] ?? c['me']?['metric'];
      metric = (current is String && current != 'QUALIFYING_DAYS')
          ? current
          : (ms.contains('ACTIVE_MINUTES') ? 'ACTIVE_MINUTES' : ms.first);
      isMinor = me['is_minor'] == true;
      step = c['me'] == null ? 0 : 1;
    });
  }

  Map<String, dynamic> _q(String? lvl) => {
    'metric': metric,
    'planned_active_days': planned,
    'comeback': comeback,
    'starter_level': ?lvl,
    if (metric == 'STEPS')
      'declared_step_source': stepSource ?? 'healthkit:default',
  };

  Future<void> _preview() async {
    if (crewMinutes) return;
    final api = ref.read(apiProvider);
    Future<Map<String, dynamic>> one(String? lvl) async =>
        await api.get('/arena/challenges/${widget.id}/me/par-preview', _q(lvl))
            as Map<String, dynamic>;
    try {
      var p = await one(starter);
      if (p['par'] == null || p['par_kind'] == 'STARTER') {
        final levels = (p['starter_levels'] as List).cast<String>();
        for (final lv in starterLevels) {
          starterValues[lv] = levels.contains(lv)
              ? (await one(lv))['par'] as num?
              : null;
        }
        starter ??= levels.contains('SOMETIMES_ACTIVE')
            ? 'SOMETIMES_ACTIVE'
            : levels.first;
        p = await one(starter);
      }
      if (mounted) setState(() => preview = p);
    } on ApiError catch (_) {
      if (mounted) setState(() => preview = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (ch == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final total = _steps.length;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: LvIconButton(
          icon: step <= 1 ? Icons.close_rounded : Icons.chevron_left_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => step <= 1 ? context.pop() : setState(() => step--),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: LevelSpace.gutter,
                ),
                children: [
                  if (step > 0) ...[
                    LvStepHeader(step: step, total: total),
                    const SizedBox(height: LevelSpace.s16),
                  ],
                  // Brand S-245: the error sits at the top of the step and is scrolled to, so at AX5 it
                  // never lands below the fold (LvBanner is a live region, so VoiceOver reads it).
                  if (error != null) ...[
                    LvBanner.info(message: error!),
                    if (consentNeeded) ...[
                      const SizedBox(height: LevelSpace.s8),
                      LvButton.outline(
                        key: const Key('joinReviewConsents'),
                        label: l.joinErrorConsentAction,
                        fullWidth: true,
                        onPressed: _reviewConsents,
                      ),
                    ],
                    const SizedBox(height: LevelSpace.s16),
                  ],
                  ..._stepBody(context),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LvButton.primary(
                    key: const Key('joinNext'),
                    label: step == 0
                        ? l.inviteJoin
                        : (step == total ? l.joinConfirm : l.actionContinue),
                    fullWidth: true,
                    loading: busy,
                    onPressed: busy ? null : () => _next(l),
                  ),
                  if (step == 0)
                    LvButton.text(
                      label: l.actionNotNow,
                      fullWidth: true,
                      onPressed: () async {
                        await ref
                            .read(apiProvider)
                            .post(
                              '/arena/challenges/${widget.id}/invitation/decline',
                            );
                        ref.invalidate(arenaHomeProvider);
                        if (context.mounted) context.pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _next(AppLocalizations l) async {
    final api = ref.read(apiProvider);
    setState(() {
      busy = true;
      error = null;
      consentNeeded = false;
    });
    try {
      switch (_kind) {
        case 'invite':
          await api.post('/arena/challenges/${widget.id}/invitation/accept');
          ch = await api.get(
            '/arena/challenges/${widget.id}',
          ) as Map<String, dynamic>;
          ref.invalidate(arenaHomeProvider);
        case 'unit':
          preview = null;
          starter = null;
          starterValues.clear();
          await _preview();
        case 'tz':
          if (!_steps.contains('unit')) await _preview();
        case 'share':
          await api.put('/arena/challenges/${widget.id}/me', {
            'metric': crewMinutes ? 'ACTIVE_MINUTES' : metric,
            if (!crewMinutes) 'planned_active_days': planned,
            'comeback': comeback,
            if (preview?['par_kind'] == 'STARTER') 'starter_level': ?starter,
            if (metric == 'STEPS')
              'declared_step_source': stepSource ?? 'healthkit:default',
            'ptz': ?_ptz,
          });
          await api.post('/arena/challenges/${widget.id}/me/complete-setup', {
            'rules_ack_version': ch!['rule_version'],
            'sharing_consent_ack': true,
            'ptz': _ptz,
          });
          if (!isMinor && (shareActivities || shareContribution)) {
            await api.put('/arena/challenges/${widget.id}/me/sharing', {
              'share_activity_list': shareActivities,
              'share_crew_contribution': shareContribution,
            });
          }
          ref.invalidate(arenaHomeProvider);
          if (mounted) context.pushReplacement('/arena/challenge/${widget.id}');
          return;
      }
      if (mounted) setState(() => step++);
    } on ApiError catch (e) {
      if (mounted) {
        // D-072: the server no longer asks for the Fuel consent to join; this mapping stays for any future
        // purpose a challenge may require (not_eligible / consent_required).
        final consent =
            e.code == 'not_eligible' || e.code == 'consent_required';
        setState(() {
          consentNeeded = consent;
          error = consent
              ? l.joinErrorConsentRequired
              : switch (e.code) {
                  'concurrent_challenge_limit' => l.arenaLimitUser,
                  'challenge_full' => l.joinErrorFull(
                    (ch?['max_participants'] as num?)?.toInt() ?? 10,
                  ),
                  'not_joinable' => l.crewCodeExpired,
                  _ => l.errorBody,
                };
        });
        if (_scroll.hasClients) {
          _scroll.animateTo(
            0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Full metric names; the three distances name their sport (no emoji, Brand R1).
  String _unitLabel(AppLocalizations l, String m) => switch (m) {
    'DISTANCE_WALK_RUN' => '${l.logDistance} · ${l.sportRunning}',
    'DISTANCE_CYCLE' => '${l.logDistance} · ${l.sportCycling}',
    'DISTANCE_SWIM' => '${l.logDistance} · ${l.sportSwimming}',
    _ => unitWord(l, m),
  };

  IconData _unitIcon(String m) => switch (m) {
    'STEPS' => Icons.directions_walk_rounded,
    'SESSIONS' => Icons.fitness_center_rounded,
    'DISTANCE_WALK_RUN' => Icons.directions_run_rounded,
    'DISTANCE_CYCLE' => Icons.directions_bike_rounded,
    'DISTANCE_SWIM' => Icons.pool_rounded,
    _ => Icons.timer_outlined,
  };

  List<Widget> _stepBody(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final n = LevelNumerics.of(context);
    final c = ch!;
    final loc = Localizations.localeOf(context).toLanguageTag();
    Widget title(String s) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: LevelSpace.s12),
      // LvFitTitle: words never split at large text ("sayacaksın?" broke mid-word at AX5, Phase 5 sweep).
      child: Semantics(
        header: true,
        child: LvFitTitle(s, style: t.headlineSmall!, maxScale: 2.5),
      ),
    );
    final unit = unitOfMetric(metric);
    switch (_kind) {
      case 'invite':
        final rules = switch (c['mode']) {
          'CONSISTENCY' => [l.rulesCons1, l.rulesCons2, l.rulesCons3],
          'CREW_GOAL' => [l.rulesCrew1, l.rulesCrew2, l.rulesCrew3],
          _ => [l.rulesPar1, l.rulesPar2, l.rulesPar3],
        };
        final crewName = (c['crew_name'] ?? '') as String;
        return [
          const SizedBox(height: LevelSpace.s8),
          Row(
            children: [
              LvCrewCrest(
                crewId: c['crew_id'] as String,
                name: crewName,
                size: 56,
              ),
              const SizedBox(width: LevelSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Challenge names are user text: fit so words never split at AX5 (Phase 5 sweep).
                    LvFitTitle(
                      c['name'] as String,
                      style: t.headlineSmall!,
                      maxScale: 2.5,
                    ),
                    Text(inviteLine(l, c), style: t.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: LevelSpace.s16),
          if (c['state'] == 'ACTIVE') ...[
            LvBanner.info(message: l.joinLateBanner),
            const SizedBox(height: LevelSpace.s12),
          ],
          LvListGroup(
            children: [
              LvListRow(
                leading: LvIconTile(icon: modeIcon(c['mode'] as String)),
                title: modeName(l, c['mode'] as String),
                subtitle: modeDesc(l, c['mode'] as String),
                showChevron: false,
              ),
              LvListRow(
                leading: const LvIconTile(icon: Icons.calendar_month_rounded),
                title: dateRange(
                  context,
                  c['start_date'] as String,
                  c['end_date'] as String,
                ),
                subtitle: l.createDays(c['duration_days'] as int),
                showChevron: false,
              ),
            ],
          ),
          LvSection(
            title: l.rulesTitle(modeName(l, c['mode'] as String)),
            children: [
              for (final (i, r) in rules.indexed)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: LevelSpace.s8,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          appDecimal(loc).format(i + 1),
                          style: n.label,
                        ),
                      ),
                      Expanded(child: Text(r, style: t.bodyMedium)),
                    ],
                  ),
                ),
            ],
          ),
        ];
      case 'tz':
        return [
          title(l.joinTzTitle),
          LvListGroup(
            children: [
              LvListRow(
                leading: const LvIconTile(icon: Icons.public_rounded),
                title: bidi(context, _ptz ?? ''),
                subtitle: l.joinTzHelp,
                showChevron: false,
              ),
            ],
          ),
        ];
      case 'unit':
        return [
          title(l.joinUnitTitle),
          Text(l.joinUnitHelp, style: t.bodyMedium),
          const SizedBox(height: LevelSpace.s16),
          Wrap(
            spacing: LevelSpace.s8,
            runSpacing: LevelSpace.s8,
            children: [
              for (final m in metrics)
                ChoiceChip(
                  // The check replaces the unit icon when selected; both at once overlapped (Brand sweep).
                  avatar: metric == m ? null : Icon(_unitIcon(m), size: 18),
                  label: Text(_unitLabel(l, m)),
                  selected: metric == m,
                  onSelected: (_) => setState(() => metric = m),
                ),
            ],
          ),
        ];
      case 'par':
        if (crewMinutes) {
          return [
            title(l.joinParTitle),
            Text(
              l.crewGoalPledge(
                metricValue(l, loc, 'min', c['pledge_per_week'] as num?),
              ),
              style: n.display,
            ),
            const SizedBox(height: LevelSpace.s12),
            Text(l.crewGoalCapNote, style: t.bodyMedium),
          ];
        }
        final p = preview;
        final starterMode = p == null || p['par_kind'] == 'STARTER';
        return [
          title(starterMode ? l.joinStarterTitle : l.joinParTitle),
          if (p != null && p['par'] != null) ...[
            Text(
              l.joinParValue(
                bidi(context, metricValue(l, loc, unit, p['par'] as num)),
              ),
              style: n.hero.copyWith(fontSize: 32),
            ),
            const SizedBox(height: LevelSpace.s8),
            const LvBoardBar(fraction: 0, me: true),
            const SizedBox(height: LevelSpace.s8),
            Text(l.joinParLocked, style: t.bodySmall),
          ],
          if (c['mode'] != 'PERSONAL_GOAL_RACE') ...[
            const SizedBox(height: LevelSpace.s12),
            Text(l.joinDaysParHelp, style: t.bodyMedium),
          ],
          if (starterMode) ...[
            const SizedBox(height: LevelSpace.s16),
            LvListGroup(
              children: [
                for (final (lv, label) in [
                  ('GETTING_STARTED', l.joinStarterLight),
                  ('SOMETIMES_ACTIVE', l.joinStarterMedium),
                  ('REGULARLY_ACTIVE', l.joinStarterStrong),
                ])
                  RadioRow(
                    key: Key('starter-$lv'),
                    title: label,
                    subtitle: starterValues[lv] == null
                        ? l.lockedNotAvailable
                        : l.joinParValue(
                            bidi(
                              context,
                              metricValue(l, loc, unit, starterValues[lv]),
                            ),
                          ),
                    selected: starter == lv,
                    onTap: () {
                      if (starterValues[lv] == null) return;
                      setState(() => starter = lv);
                      _preview();
                    },
                  ),
              ],
            ),
          ] else if (p['comeback_available'] == true || comeback) ...[
            const SizedBox(height: LevelSpace.s16),
            LvToggleRow(
              title: l.joinComeback,
              subtitle: l.joinComebackHelp,
              value: comeback,
              onChanged: (v) {
                setState(() => comeback = v);
                _preview();
              },
            ),
          ],
        ];
      case 'plan':
        final cap = preview?['cap_day'];
        return [
          title(l.joinPlanTitle),
          Text(l.joinPlanHelp, style: t.bodyMedium),
          const SizedBox(height: LevelSpace.s16),
          Wrap(
            spacing: LevelSpace.s8,
            runSpacing: LevelSpace.s8,
            children: [
              for (var d = 2; d <= 7; d++)
                ChoiceChip(
                  label: Text(appDecimal(loc).format(d)),
                  selected: planned == d,
                  onSelected: (_) {
                    setState(() => planned = d);
                    _preview();
                  },
                ),
            ],
          ),
          if (cap != null && c['mode'] == 'PERSONAL_GOAL_RACE') ...[
            const SizedBox(height: LevelSpace.s16),
            LvListRow(
              leading: const LvIconTile(icon: Icons.speed_rounded),
              title: l.breakdownDailyCap,
              trailing: Text(
                bidi(context, metricValue(l, loc, unit, cap as num)),
                style: n.row,
              ),
              showChevron: false,
            ),
          ],
        ];
      default: // share
        final crewGoal = c['mode'] == 'CREW_GOAL';
        return [
          title(l.joinSharingTitle),
          Text(l.joinCrewSees, style: n.label),
          const SizedBox(height: LevelSpace.s4),
          Text(
            isMinor ? l.joinCrewSeesListMinor : l.joinCrewSeesList,
            style: t.bodyMedium,
          ),
          const SizedBox(height: LevelSpace.s16),
          Text(l.joinOnlyYou, style: n.label),
          const SizedBox(height: LevelSpace.s4),
          Text(l.joinOnlyYouList, style: t.bodyMedium),
          const SizedBox(height: LevelSpace.s16),
          LvListGroup(
            children: [
              if (isMinor)
                LvLockedRow(title: l.joinShareActivities)
              else
                LvToggleRow(
                  title: l.joinShareActivities,
                  value: shareActivities,
                  onChanged: (v) => setState(() => shareActivities = v),
                ),
              if (crewGoal && isMinor)
                LvLockedRow(title: l.joinShareContribution)
              else if (crewGoal)
                LvToggleRow(
                  title: l.joinShareContribution,
                  value: shareContribution,
                  onChanged: (v) => setState(() => shareContribution = v),
                ),
            ],
          ),
          const SizedBox(height: LevelSpace.s16),
          Text(
            l.rulesVersion(ruleVersionLabel(c['rule_version'])),
            style: t.bodySmall,
          ),
        ];
    }
  }
}
