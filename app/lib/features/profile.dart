import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/api.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'onboarding.dart' show consentLabel, consentPurposes;

final profileProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final api = ref.watch(apiProvider);
  final me = await api.get('/me') as Map<String, dynamic>;
  final xp = await api.get('/progression/xp') as Map<String, dynamic>;
  final today = DateTime.now();
  final month = await api.get('/track/daily-summary', {
    'from_date': isoDate(DateTime(today.year, today.month)),
    'to_date': isoDate(today),
  }) as List;
  return {'me': me, 'xp': xp, 'month': month};
});

/// S-500 Profile.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.profileTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: LvBanner.error(
            message: l.errorBody,
            actionLabel: l.actionRetry,
            onAction: () => ref.invalidate(profileProvider),
          ),
        ),
        data: (d) {
          final month = d['month'] as List;
          final activeDays = month
              .where(
                (x) =>
                    (x['active_minutes'] as num) >= 10 ||
                    ((x['steps'] as num?) ?? 0) >= 2000,
              )
              .length;
          final workouts = month.fold<num>(
            0,
            (s, x) => s + (x['sessions'] as num),
          );
          final xp = d['xp'] as Map;
          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
            children: [
              Text(
                l.profileStatsThisMonth,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: LevelSpace.s8),
              Row(
                children: [
                  Expanded(
                    child: LvStatTile(
                      label: l.profileStatsActiveDays,
                      value: '$activeDays',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LvStatTile(
                      label: l.profileStatsWorkouts,
                      value: '$workouts',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LvStatTile(
                      label: l.profileStatsXp,
                      value: '${xp['total']}',
                    ),
                  ),
                ],
              ),
              LvSection(
                title: l.profileSettings,
                children: [
                  LvCard(
                    child: Column(
                      children: [
                        LvListRow(
                          title: l.settingsConsents,
                          onTap: () => context.push('/profile/consents'),
                        ),
                        const Divider(),
                        LvListRow(
                          key: const Key('exportRow'),
                          title: l.accountExport,
                          onTap: () => context.push('/profile/export'),
                        ),
                        const Divider(),
                        LvListRow(
                          title: l.accountSignOut,
                          showChevron: false,
                          onTap: () async {
                            await ref.read(sessionProvider.notifier).signOut();
                            if (context.mounted) context.go('/welcome');
                          },
                        ),
                        const Divider(),
                        LvListRow(
                          key: const Key('deleteRow'),
                          title: l.accountDelete,
                          destructiveText: true,
                          onTap: () => context.push('/profile/delete'),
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

/// S-522 Consents.
class ConsentsSettingsScreen extends ConsumerStatefulWidget {
  const ConsentsSettingsScreen({super.key});
  @override
  ConsumerState<ConsentsSettingsScreen> createState() =>
      _ConsentsSettingsScreenState();
}

class _ConsentsSettingsScreenState
    extends ConsumerState<ConsentsSettingsScreen> {
  Map<String, bool> values = {};

  @override
  void initState() {
    super.initState();
    ref.read(apiProvider).get('/me/consents').then((r) {
      if (mounted) {
        setState(
          () => values = {
            for (final c in r as List)
              c['purpose'] as String: c['granted'] as bool,
          },
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsConsents)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          const LvLegalSlot(),
          const SizedBox(height: 8),
          for (final p in consentPurposes)
            LvToggleRow(
              title: consentLabel(l, p),
              subtitle: (values[p] ?? false) ? l.consentsOn : l.consentsOff,
              value: values[p] ?? false,
              onChanged: (v) async {
                setState(() => values[p] = v);
                await ref.read(apiProvider).post('/me/consents', {
                  'purpose': p,
                  'granted': v,
                  'notice_version': 'pending-legal-v0',
                });
              },
            ),
        ],
      ),
    );
  }
}

/// S-535 Export.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});
  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  String? preview;
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final until = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(DateTime.now().add(const Duration(days: 7)));
    return Scaffold(
      appBar: AppBar(title: Text(l.exportTitle)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          Text(l.exportBody, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          LvButton.primary(
            key: const Key('exportRequest'),
            label: l.exportRequest,
            loading: busy,
            fullWidth: true,
            onPressed: () async {
              setState(() => busy = true);
              final r = await ref.read(apiProvider).post('/me/exports');
              setState(() {
                busy = false;
                preview = const JsonEncoder.withIndent('  ')
                    .convert(r)
                    .substring(0, 600);
              });
            },
          ),
          if (preview != null) ...[
            const SizedBox(height: 16),
            Text(
              l.exportReady(until),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            LvCard(
              child: Text(
                '$preview…',
                style: LevelNumerics.of(context).inline.copyWith(fontSize: 11),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// S-531 → S-533 → S-534 → S-536 deletion flow (≤ 3 taps from Profile).
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});
  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  int step = 0; // 0 what happens, 1 re-auth, 2 done
  bool busy = false;
  String? purgeDate;

  String _fmt(DateTime d) =>
      DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
          .format(d);

  Future<void> _confirm() async {
    final l = AppLocalizations.of(context);
    final until = _fmt(DateTime.now().add(const Duration(days: 30)));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteConfirmTitle),
        content: Text(l.deleteConfirmBody(until)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.actionCancel),
          ),
          LvButton.destructive(
            key: const Key('deleteConfirm'),
            label: l.deleteConfirmAction,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => busy = true);
    final r = await ref.read(apiProvider).post('/me/deletion', {
      'reauth_subject': devSubject,
    });
    setState(() {
      busy = false;
      purgeDate = _fmt(DateTime.parse(r['purge_after'] as String).toLocal());
      step = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final now = DateTime.now();
    final body = switch (step) {
      0 => ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          Text(
            l.deleteWhatTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          LvTimeline(
            steps: [
              LvTimelineStep(l.deleteWhatToday, l.deleteWhatTodayBody),
              LvTimelineStep(
                l.deleteWhatWindow(_fmt(now.add(const Duration(days: 30)))),
                l.deleteWhatWindowBody,
              ),
              LvTimelineStep(
                l.deleteWhatPurge(_fmt(now.add(const Duration(days: 30)))),
                l.deleteWhatPurgeBody,
              ),
            ],
          ),
          LvButton.text(
            label: l.deleteWhatExportFirst,
            onPressed: () => context.push('/profile/export'),
          ),
          const SizedBox(height: 16),
          LvButton.outline(
            key: const Key('deleteNext'),
            label: l.actionContinue,
            fullWidth: true,
            onPressed: () => setState(() => step = 1),
          ),
        ],
      ),
      1 => ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          Text(
            l.deleteReauthTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            l.deleteReauthBody,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: c.inkSecondary),
          ),
          const SizedBox(height: 16),
          // Re-auth = fresh provider sign-in (ADR-0006 §5). DEV stub stands in for Apple/Google.
          LvButton.outline(
            key: const Key('deleteReauth'),
            label: l.devSignIn,
            fullWidth: true,
            loading: busy,
            onPressed: _confirm,
          ),
        ],
      ),
      _ => LvNeutralNotice(
        title: l.signedOutTitle,
        body: l.deleteDone(purgeDate ?? ''),
        primary: LvButton.primary(
          label: l.actionDone,
          fullWidth: true,
          onPressed: () async {
            await ref.read(sessionProvider.notifier).signOut();
            if (context.mounted) context.go('/welcome');
          },
        ),
      ),
    };
    return Scaffold(
      appBar: step < 2 ? AppBar(title: Text(l.accountDelete)) : null,
      body: body,
    );
  }
}
