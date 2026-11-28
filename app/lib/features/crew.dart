// Crews (S-251 → S-263): detail, invite sheet, join with a code, create, report/block/remove.
// Brand ARENA_CREWS_V1_2 §6. No compose field anywhere (R-022); no public discovery (R-MIN-1).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:share_plus/share_plus.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../design_system/arena_components.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'arena.dart';

final crewDetailProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, id) async {
      final api = ref.watch(apiProvider);
      final r = await Future.wait([
        api.get('/crews/$id'),
        api.get('/crews/$id/members'),
        api.get('/crews/$id/challenges'),
        api.get('/crews/$id/feed'),
      ]);
      final boards = <String, Map<String, dynamic>>{};
      for (final c in r[2] as List) {
        if (c['me'] != null && const {'ACTIVE', 'GRACE'}.contains(c['state'])) {
          try {
            boards[c['id'] as String] = await api.get(
              '/arena/challenges/${c['id']}/board',
            ) as Map<String, dynamic>;
          } catch (_) {}
        }
      }
      return {
        'crew': r[0],
        'members': r[1],
        'challenges': r[2],
        'feed': r[3],
        'boards': boards,
      };
    });

class CrewDetailScreen extends ConsumerWidget {
  const CrewDetailScreen({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final data = ref.watch(crewDetailProvider(id));
    return Scaffold(
      appBar: LvAppBar(
        leading: LvIconButton(
          icon: LvIcons.back,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/arena'),
        ),
      ),
      body: data.when(
        loading: () => const SingleChildScrollView(child: LvSkeleton()),
        error: (_, _) => Padding(
          padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
          child: LvBanner.error(
            message: l.errorBody,
            actionLabel: l.actionRetry,
            onAction: () => ref.invalidate(crewDetailProvider(id)),
          ),
        ),
        data: (d) {
          final crew = d['crew'] as Map<String, dynamic>;
          final members = (d['members'] as List).cast<Map<String, dynamic>>();
          final challenges = (d['challenges'] as List)
              .cast<Map<String, dynamic>>();
          final feed = (d['feed'] as List).cast<Map<String, dynamic>>();
          final owner = crew['role'] == 'OWNER';
          final full =
              (crew['member_count'] as int) >= (crew['max_members'] as int);
          final running = challenges
              .where(
                (c) =>
                    const {'ACTIVE', 'GRACE', 'SCHEDULED'}.contains(c['state']),
              )
              .toList();
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(crewDetailProvider(id)),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                LevelSpace.gutter,
                0,
                LevelSpace.gutter,
                LevelSpace.s48,
              ),
              children: [
                Row(
                  children: [
                    LvCrewCrest(
                      crewId: id,
                      name: crew['name'] as String,
                      size: 56,
                    ),
                    const SizedBox(width: LevelSpace.s16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.6,
                            child: Semantics(
                              header: true,
                              child: LvPageTitle(
                                crew['name'] as String,
                                asTyped: [
                                  crew['name'] as String,
                                ], // user-entered
                              ),
                            ),
                          ),
                          Text(
                            l.crewMembers(crew['member_count'] as int),
                            style: t.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // Pist §4.4: members as a row of 24 pt runner dots; yours is volt. The list below names them.
                const SizedBox(height: LevelSpace.s12),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in members)
                        LvAvatar(
                          name: m['display_name'] as String?,
                          me: m['is_me'] == true,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: LevelSpace.s20),
                Builder(
                  builder: (context) {
                    final invite = LvButton.primary(
                      key: const Key('crewInvite'),
                      label: l.crewInvite,
                      fullWidth: true,
                      disabledReason: l.crewFull,
                      onPressed: full
                          ? null
                          : () => showInviteSheet(context, ref, crew),
                    );
                    final create = LvButton.tonal(
                      label: l.createChallenge,
                      fullWidth: true,
                      onPressed: () => context.push('/arena/create?crew=$id'),
                    );
                    // Large text: the two pills stack instead of breaking words.
                    if (MediaQuery.textScalerOf(context).scale(1) > 1.35) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          invite,
                          const SizedBox(height: LevelSpace.s8),
                          create,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: invite),
                        const SizedBox(width: LevelSpace.s8),
                        Expanded(child: create),
                      ],
                    );
                  },
                ),
                if (members.length <= 1) ...[
                  const SizedBox(height: LevelSpace.s24),
                  LvEmptyState(
                    icon: LvIcons.invite,
                    title: l.crewEmptyTitle,
                    body: l.crewInviteNote,
                  ),
                ],
                if (running.isNotEmpty)
                  LvSection(
                    title: l.arenaActive,
                    children: [
                      LvListGroup(
                        children: [
                          for (final c in running)
                            ChallengeRow(
                              c: c,
                              board:
                                  (d['boards'] as Map?)?[c['id']]
                                      as Map<String, dynamic>?,
                            ),
                        ],
                      ),
                    ],
                  ),
                LvSection(
                  title: l
                      .crewMembers(members.length)
                      .replaceAll(RegExp(r'/\d+'), ''),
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
                            subtitle: m['role'] == 'OWNER'
                                ? l.crewFounder
                                : null,
                            trailing: m['is_me'] == true
                                ? LvMarkerChip(
                                    label: l.boardYou,
                                    tone: MarkerTone.you,
                                  )
                                : _MemberMenu(
                                    crew: crew,
                                    member: m,
                                    owner: owner,
                                    midChallenge: running.isNotEmpty,
                                  ),
                          ),
                      ],
                    ),
                  ],
                ),
                if (feed.isNotEmpty)
                  LvSection(
                    title: l.crewFeed,
                    children: [
                      LvListGroup(
                        indent: 0,
                        children: [
                          for (final f in feed) _FeedRow(crewId: id, f: f),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: LevelSpace.s32),
                LvButton.text(
                  label: l.crewLeave,
                  fullWidth: true,
                  onPressed: () => _leave(context, ref),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showLvDialog<bool>(
      context: context,
      builder: (ctx) => LvDialog(
        scrollable:
            true, // AX5: long body scrolls, buttons stay pinned (Phase 5 sweep)
        title: Text(l.crewLeave),
        content: Text(l.crewLeaveBody),
        actionsPadding: const EdgeInsetsDirectional.all(24),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LvButton.destructive(
                label: l.crewLeave,
                fullWidth: true,
                onPressed: () => Navigator.pop(ctx, true),
              ),
              const SizedBox(height: LevelSpace.s4),
              LvButton.text(
                label: l.actionCancel,
                fullWidth: true,
                onPressed: () => Navigator.pop(ctx, false),
              ),
            ],
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(apiProvider).post('/crews/$id/leave');
    ref.invalidate(arenaHomeProvider);
    ref.invalidate(myCrewsProvider);
    if (context.mounted) context.go('/arena');
  }
}

class _FeedRow extends ConsumerStatefulWidget {
  const _FeedRow({required this.crewId, required this.f});
  final String crewId;
  final Map<String, dynamic> f;
  @override
  ConsumerState<_FeedRow> createState() => _FeedRowState();
}

class _FeedRowState extends ConsumerState<_FeedRow> {
  late Map<String, int> counts = (widget.f['reactions'] as Map).map(
    (k, v) => MapEntry(k as String, v as int),
  );
  late Set<String> mine = ((widget.f['my_reactions'] as List?) ?? const [])
      .cast<String>()
      .toSet();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toLanguageTag();
    final f = widget.f;
    final name = (f['name'] as String?) ?? '';
    final ch = (f['challenge_name'] as String?) ?? '';
    final text = switch (f['kind']) {
      'JOINED' => l.feedJoined(name),
      'CHALLENGE_STARTED' => l.feedChallengeStarted(ch),
      'CHALLENGE_ENDED' => l.feedChallengeEnded(ch),
      'REACHED_PAR' => l.feedReachedPar(name),
      _ => l.feedCrewGoalReached,
    };
    final at = DateTime.parse(f['at'] as String).toLocal();
    // Pist §4.4: system events use the activity-row grammar with a 20 pt icon.
    final icon = switch (f['kind']) {
      'JOINED' => LvIcons.person,
      'CHALLENGE_STARTED' || 'CHALLENGE_ENDED' => LvIcons.challenge,
      _ => LvIcons.checkCircle,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: LevelSpace.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              top: 2,
              end: LevelSpace.s12,
            ),
            child: LvIcon(
              icon,
              size: 20,
              color: LevelColors.of(context).inkSecondary,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: t.bodyLarge),
                Text(
                  appDigits(DateFormat.MMMd(loc)).format(at),
                  style: t.bodySmall,
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final k in reactionGlyphs.keys)
                      LvReactionPill(
                        kind: k,
                        count: counts[k] ?? 0,
                        mine: mine.contains(k),
                        onTap: f['is_me'] == true || mine.contains(k)
                            ? null
                            : () async {
                                setState(() {
                                  mine.add(k);
                                  counts[k] = (counts[k] ?? 0) + 1;
                                });
                                await ref.read(apiProvider).post(
                                  '/crews/${widget.crewId}/reactions',
                                  {
                                    'target_type': 'FEED_EVENT',
                                    'target_id': f['id'],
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
        ],
      ),
    );
  }
}

class _MemberMenu extends ConsumerWidget {
  const _MemberMenu({
    required this.crew,
    required this.member,
    required this.owner,
    required this.midChallenge,
  });
  final Map<String, dynamic> crew, member;
  final bool owner, midChallenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      icon: const LvIcon(LvIcons.more),
      onSelected: (v) async {
        final api = ref.read(apiProvider);
        switch (v) {
          case 'report':
            await showReportSheet(
              context,
              ref,
              'PROFILE',
              member['user_id'] as String,
            );
          case 'block':
            await _block(context, ref);
          case 'remove':
            await api.delete(
              '/crews/${crew['id']}/members/${member['user_id']}',
            );
            ref.invalidate(crewDetailProvider(crew['id'] as String));
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(value: 'report', child: Text(l.reportAction)),
        PopupMenuItem(value: 'block', child: Text(l.blockAction)),
        if (owner)
          PopupMenuItem(
            value: 'remove',
            enabled: !midChallenge,
            child: Text(
              midChallenge ? l.removeNotDuringChallenge : l.removeAction,
            ),
          ),
      ],
    );
  }

  Future<void> _block(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    var alsoLeave = false;
    final ok = await showLvDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => LvDialog(
          scrollable: true, // AX5: long body scrolls, buttons stay pinned (Phase 5 sweep)
          title: Text(l.blockTitle((member['display_name'] as String?) ?? '')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.blockBody),
              LvCheckRow(
                contentPadding: EdgeInsets.zero,
                value: alsoLeave,
                title: Text(l.blockAlsoLeave),
                onChanged: (v) => set(() => alsoLeave = v ?? false),
              ),
            ],
          ),
          actionsPadding: const EdgeInsetsDirectional.all(24),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LvButton.destructive(
                  label: l.blockConfirm,
                  fullWidth: true,
                  onPressed: () => Navigator.pop(ctx, true),
                ),
                const SizedBox(height: LevelSpace.s4),
                LvButton.text(
                  label: l.actionCancel,
                  fullWidth: true,
                  onPressed: () => Navigator.pop(ctx, false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final api = ref.read(apiProvider);
    await api.post('/blocks', {'user_id': member['user_id']});
    if (alsoLeave) {
      await api.post('/crews/${crew['id']}/leave');
      ref.invalidate(arenaHomeProvider);
      if (context.mounted) context.go('/arena');
      return;
    }
    ref.invalidate(crewDetailProvider(crew['id'] as String));
  }
}

/// Report: fixed reasons, optional private note (moderation only), anonymous to the reported person.
Future<void> showReportSheet(
  BuildContext context,
  WidgetRef ref,
  String targetType,
  String targetId,
) async {
  final l = AppLocalizations.of(context);
  final reasons = [
    ('HARASSMENT', l.reportReasonHarassment),
    ('SPAM', l.reportReasonSpam),
    ('INAPPROPRIATE', l.reportReasonInappropriate),
    ('CHEATING', l.reportReasonCheating),
    ('OTHER', l.reportReasonOther),
  ];
  String? reason;
  final note = TextEditingController();
  var sent = false;
  await showLvSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          LevelSpace.gutter,
          0,
          LevelSpace.gutter,
          LevelSpace.s32 + MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: sent
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LvEmptyState(
                    icon: LvIcons.check,
                    title: l.reportSentTitle,
                    body: l.reportSentBody,
                    actionLabel: l.actionDone,
                    onAction: () => Navigator.pop(ctx),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.reportTitle,
                    style: Theme.of(ctx).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: LevelSpace.s8),
                  LvListGroup(
                    indent: 0,
                    children: [
                      for (final (id, label) in reasons)
                        RadioRow(
                          title: label,
                          selected: reason == id,
                          onTap: () => set(() => reason = id),
                        ),
                    ],
                  ),
                  LvTextField(
                    controller: note,
                    maxLength: 500,
                    maxLines: 3,
                    decoration: InputDecoration(helperText: l.reportNoteHelp),
                  ),
                  Text(
                    l.reportAnonymous,
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: LevelSpace.s16),
                  LvButton.primary(
                    label: l.reportSend,
                    fullWidth: true,
                    disabledReason: l.reportTitle,
                    onPressed: reason == null
                        ? null
                        : () async {
                            await ref.read(apiProvider).post('/reports', {
                              'target_type': targetType,
                              'target_id': targetId,
                              'reason': reason,
                              if (note.text.trim().isNotEmpty)
                                'note': note.text.trim(),
                              'anonymous': true,
                            });
                            set(() => sent = true);
                          },
                  ),
                ],
              ),
      ),
    ),
  );
  note.dispose();
}

/// Invite sheet: code in display size, LTR and grouped "KD7Q-29XM"; share link; copy code.
Future<void> showInviteSheet(
  BuildContext context,
  WidgetRef ref,
  Map crew,
) async {
  final l = AppLocalizations.of(context);
  final loc = Localizations.localeOf(context).toLanguageTag();
  final inv =
      await ref.read(apiProvider).post('/crews/${crew['id']}/invitations', {})
          as Map;
  if (!context.mounted) return;
  final code = inv['code'] as String;
  final grouped = '${code.substring(0, 4)}-${code.substring(4)}';
  final expires = appDigits(DateFormat.yMMMd(loc))
      .format(DateTime.parse(inv['expires_at'] as String).toLocal());
  await showLvSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (ctx) => SingleChildScrollView(
      // Scrolls at large text (AX5) instead of overflowing.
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
          Text(
            l.crewInviteTitle(crew['name'] as String),
            style: Theme.of(ctx).textTheme.headlineSmall,
          ),
          const SizedBox(height: LevelSpace.s24),
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SelectableText(
                grouped,
                key: const Key('inviteCode'),
                textAlign: TextAlign.center,
                style: pistCode(28, color: LevelColors.of(ctx).inkPrimary),
              ),
            ),
          ),
          Text(
            l.crewInviteExpires(expires),
            textAlign: TextAlign.center,
            style: Theme.of(ctx).textTheme.bodySmall,
          ),
          const SizedBox(height: LevelSpace.s24),
          Builder(
            builder: (bctx) => LvButton.primary(
              label: l.crewShareLink,
              fullWidth: true,
              // System share sheet (share_plus, BSD-3); the clipboard copy is the fallback.
              onPressed: () async {
                final message = l.crewShareMessage(
                  crew['name'] as String,
                  inv['url'] as String,
                );
                final box = bctx.findRenderObject() as RenderBox?;
                try {
                  await SharePlus.instance.share(
                    ShareParams(
                      text: message,
                      sharePositionOrigin: box == null
                          ? null
                          : box.localToGlobal(Offset.zero) & box.size,
                    ),
                  );
                } catch (_) {
                  await Clipboard.setData(ClipboardData(text: message));
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(
                      ctx,
                    ).showSnackBar(LvSnackBar(content: Text(l.crewLinkCopied)));
                  }
                }
              },
            ),
          ),
          const SizedBox(height: LevelSpace.s8),
          LvButton.text(
            label: l.crewCopyCode,
            fullWidth: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx)
                    .showSnackBar(LvSnackBar(content: Text(l.crewCodeCopied)));
              }
            },
          ),
          const SizedBox(height: LevelSpace.s8),
          Text(
            l.crewInviteNote,
            textAlign: TextAlign.center,
            style: Theme.of(ctx).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

/// Join with a code: 8 characters (uppercase, paste); preview shows crest, name, count — no member list.
class CrewJoinScreen extends ConsumerStatefulWidget {
  const CrewJoinScreen({this.code, super.key});
  final String? code;
  @override
  ConsumerState<CrewJoinScreen> createState() => _CrewJoinState();
}

class _CrewJoinState extends ConsumerState<CrewJoinScreen> {
  late final controller = TextEditingController(text: widget.code ?? '');
  Map<String, dynamic>? preview;
  String? error;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    if ((widget.code ?? '').length >= 8) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _look());
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  String get _code =>
      controller.text.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();

  Future<void> _look() async {
    final l = AppLocalizations.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    try {
      preview =
          await ref.read(apiProvider).get('/invitations/$_code')
              as Map<String, dynamic>;
    } on ApiError catch (e) {
      error = e.code == 'not_joinable' ? l.crewCodeExpired : l.crewCodeInvalid;
      preview = null;
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _join() async {
    final l = AppLocalizations.of(context);
    setState(() => busy = true);
    try {
      final crew =
          await ref.read(apiProvider).post('/invitations/$_code/accept') as Map;
      ref.invalidate(arenaHomeProvider);
      ref.invalidate(myCrewsProvider);
      if (mounted) context.pushReplacement('/crew/${crew['id']}');
    } on ApiError catch (e) {
      setState(
        () => error = switch (e.code) {
          'crew_full' => l.crewFull,
          'not_joinable' => l.crewCodeExpired,
          _ => l.crewCodeInvalid,
        },
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final p = preview;
    return Scaffold(
      appBar: LvAppBar(
        automaticallyImplyLeading: false,
        leading: LvIconButton(
          icon: LvIcons.close,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
          children: [
            Semantics(
              header: true,
              child: Text(l.crewJoinTitle, style: t.headlineSmall),
            ),
            const SizedBox(height: LevelSpace.s16),
            Directionality(
              textDirection: TextDirection.ltr,
              child: LvTextField(
                key: const Key('crewCode'),
                controller: controller,
                textCapitalization: TextCapitalization.characters,
                maxLength: 9,
                style: pistCode(22, color: LevelColors.of(context).inkPrimary),
                onChanged: (_) {
                  if (_code.length == 8) _look();
                },
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: LevelSpace.s8),
              LvBanner.error(message: error!),
            ],
            if (p != null) ...[
              const SizedBox(height: LevelSpace.s16),
              LvListGroup(
                children: [
                  LvListRow(
                    leading: LvCrewCrest(
                      crewId: p['crew_id'] as String,
                      name: p['crew_name'] as String,
                    ),
                    title: p['crew_name'] as String,
                    subtitle: l.crewMembers(p['member_count'] as int),
                    showChevron: false,
                  ),
                ],
              ),
              const SizedBox(height: LevelSpace.s24),
              LvButton.primary(
                key: const Key('crewJoinConfirm'),
                label: l.crewJoinConfirm,
                fullWidth: true,
                loading: busy,
                onPressed: busy ? null : _join,
              ),
            ] else
              Padding(
                padding: const EdgeInsetsDirectional.only(top: LevelSpace.s16),
                child: LvButton.primary(
                  label: l.actionContinue,
                  fullWidth: true,
                  loading: busy,
                  disabledReason: l.crewJoinTitle,
                  onPressed: _code.length == 8 && !busy ? _look : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Create a Crew: name (3–40). The crest colour comes from the KIT palette.
class CrewCreateScreen extends ConsumerStatefulWidget {
  const CrewCreateScreen({super.key});
  @override
  ConsumerState<CrewCreateScreen> createState() => _CrewCreateState();
}

class _CrewCreateState extends ConsumerState<CrewCreateScreen> {
  final name = TextEditingController();
  String? error;
  bool busy = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: LvAppBar(
        automaticallyImplyLeading: false,
        leading: LvIconButton(
          icon: LvIcons.close,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
          children: [
            Semantics(
              header: true,
              child: Text(l.crewCreate, style: t.headlineSmall),
            ),
            const SizedBox(height: LevelSpace.s16),
            LvTextField(
              key: const Key('crewName'),
              controller: name,
              maxLength: 40,
              decoration: InputDecoration(
                labelText: l.crewNameLabel,
                helperText: l.createNameHelp,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (error != null) LvBanner.error(message: error!),
            const SizedBox(height: LevelSpace.s16),
            LvButton.primary(
              label: l.crewCreate,
              fullWidth: true,
              loading: busy,
              disabledReason: l.createNameHelp,
              onPressed: name.text.trim().length < 3 || busy
                  ? null
                  : () async {
                      setState(() => busy = true);
                      try {
                        final c = await ref.read(apiProvider).post('/crews', {
                          'name': name.text.trim(),
                        }) as Map;
                        ref.invalidate(arenaHomeProvider);
                        ref.invalidate(myCrewsProvider);
                        if (context.mounted) {
                          context.pushReplacement('/crew/${c['id']}');
                        }
                      } on ApiError catch (_) {
                        setState(() => error = l.createNameError);
                      } finally {
                        if (mounted) setState(() => busy = false);
                      }
                    },
            ),
            if (initialsOf(name.text).isNotEmpty) ...[
              const SizedBox(height: LevelSpace.s24),
              Center(
                child: LvCrewCrest(
                  crewId: name.text,
                  name: name.text,
                  size: 56,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
