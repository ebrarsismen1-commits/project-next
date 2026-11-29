import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';

import '../core/api.dart';
import '../core/auth_providers.dart';
import '../core/crash_log.dart';
import '../core/pending_logs.dart' show pendingLogsProvider;
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'fuel.dart' show fuelProvider;
import 'home.dart' show activeDaysBetween, homeProvider, xpBetween;
import 'track.dart' show trackProvider;
import 'onboarding.dart' show consentLabel, settingsConsentPurposes;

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
  // Pist §4.2 "your par": the current weekly step par (null while calibrating).
  final home = await api.get('/home/summary', {'day': isoDate(today)}) as Map;
  return {'me': me, 'xp': xp, 'month': month, 'par': home['steps_par_week']};
});

/// S-500 Profile (REDESIGN_V1_1 §4.4).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(profileProvider);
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
              onAction: () => ref.invalidate(profileProvider),
            ),
          ),
          data: (d) => _ProfileBody(d: d),
        ),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.d});
  final Map<String, dynamic> d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toLanguageTag();
    final nf = appDecimal(loc);
    final me = d['me'] as Map;
    final xp = d['xp'] as Map;
    final month = d['month'] as List;
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final workouts = month.fold<num>(0, (s, x) => s + (x['sessions'] as num));
    final since = me['member_since'] as String?;
    final name = (me['display_name'] as String?)?.trim();
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        LevelSpace.gutter,
        16,
        LevelSpace.gutter,
        32,
      ),
      children: [
        // Identity header, no card (§4.4 item 1). Profile edit (S-015) is not built, so no edit button yet.
        LvProfileHeader(
          initials: me['initials'] as String?,
          name: (name == null || name.isEmpty) ? l.profileTitle : name,
          memberSince: since == null
              ? null
              : l.profileMemberSince(
                  appDigits(DateFormat.yMMMM(loc))
                      .format(DateTime.parse(since)),
                ),
        ),
        if (d['par'] != null) ...[
          const SizedBox(height: LevelSpace.s24),
          LvParBlock(
            label: l.profileYourPar,
            number: bidi(context, nf.format(d['par'] as num)),
            unit: l.unitSteps(0).replaceFirst(nf.format(0), '').trim(),
          ),
        ],
        const SizedBox(height: LevelSpace.s24),
        // Stats this month (§4.4 item 2): activity only.
        LvSection(
          title: l.profileStatsThisMonth,
          top: 0,
          children: [
            LvStatStrip(
              stats: [
                LvStat(
                  value: nf.format(activeDaysBetween(xp, monthStart, now)),
                  label: l.profileStatsActiveDays,
                ),
                LvStat(
                  value: nf.format(workouts),
                  label: l.profileStatsWorkouts,
                ),
                LvStat(
                  value: nf.format(xpBetween(xp, monthStart, now)),
                  label: l.profileStatsXp,
                ),
              ],
            ),
          ],
        ),
        // Badges (§4.4 item 3): none are awarded in this slice, so the empty line shows.
        LvSection(
          title: l.profileBadges,
          children: [
            Row(
              children: [
                // Pist §4.2: a locked badge is ink.tertiary.
                LvIconTile(icon: LvIcons.badge, color: c.inkTertiary),
                const SizedBox(width: LevelSpace.s12),
                Expanded(
                  child: Text(
                    l.badgesEmpty,
                    style: t.bodyMedium!.copyWith(color: c.inkSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
        // Settings, grouped (§4.4 item 4). Rows not built in this slice are hidden, not disabled.
        LvSection(
          title: l.settingsSectionAccount,
          children: [
            LvListGroup(
              children: [
                LvListRow(
                  leading: const LvIconTile(icon: LvIcons.consents, size: 24),
                  title: l.settingsConsents,
                  onTap: () => context.push('/profile/consents'),
                ),
                LvListRow(
                  key: const Key('exportRow'),
                  leading: const LvIconTile(icon: LvIcons.download, size: 24),
                  title: l.accountExport,
                  onTap: () => context.push('/profile/export'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: LevelSpace.s32),
        LvButton.outline(
          key: const Key('signOut'),
          label: l.accountSignOut,
          fullWidth: true,
          onPressed: () async {
            // The phone's unsynced logs belong to this account; drop them before anyone else signs in.
            await ref.read(pendingLogsProvider.notifier).clearForSignOut();
            await ref.read(sessionProvider.notifier).signOut();
            if (context.mounted) context.go('/welcome');
          },
        ),
        const SizedBox(height: LevelSpace.s16),
        Center(
          child: LvTextAction(
            key: const Key('deleteRow'),
            onPressed: () => context.push('/delete'),
            style: TextButton.styleFrom(
              foregroundColor: c.error,
              minimumSize: const Size(88, 48),
              textStyle: t.actionLabel,
            ),
            child: Text(l.accountDelete),
          ),
        ),
      ],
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
  bool crashReports = false;

  @override
  void initState() {
    super.initState();
    crashLog.optedIn().then((v) {
      if (mounted) setState(() => crashReports = v);
    });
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
      appBar: LvAppBar(title: Text(l.settingsConsents)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
        children: [
          const LvLegalSlot(),
          const SizedBox(height: 8),
          // D-084: the photo consent is listed once answered, so it can be turned off again.
          for (final p in [
            ...settingsConsentPurposes,
            if (values.containsKey('MEAL_PHOTO_ANALYSIS'))
              'MEAL_PHOTO_ANALYSIS',
          ])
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
                // Consent gates what Home, Track and Fuel may read: refetch them.
                ref
                  ..invalidate(homeProvider)
                  ..invalidate(trackProvider)
                  ..invalidate(fuelProvider);
              },
            ),
          // T-6: crash reports stay on the phone unless this is on (default off). A device preference, not
          // a server consent purpose; turning it off deletes the kept reports.
          LvToggleRow(
            key: const Key('crashReports'),
            title: l.settingsCrashReports,
            subtitle: l.settingsCrashReportsBody,
            value: crashReports,
            onChanged: (v) async {
              setState(() => crashReports = v);
              await crashLog.setOptIn(v);
              if (v) {
                crashLog
                    .sendIfOptedIn(ref.read(apiProvider))
                    .catchError((_) => false);
              }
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
    final until = appDigits(
      appDigits(
        DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()),
      ),
    ).format(DateTime.now().add(const Duration(days: 7)));
    return Scaffold(
      appBar: LvAppBar(title: Text(l.exportTitle)),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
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
                style: LevelNumerics.of(context).inlineSmall,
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

  String _fmt(DateTime d) => appDigits(
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()),
  ).format(d);

  Future<void> _confirm() async {
    final l = AppLocalizations.of(context);
    final until = _fmt(DateTime.now().add(const Duration(days: 30)));
    final ok = await showLvDialog<bool>(
      context: context,
      // LvDialog (v1.2 §4): stacked full-width buttons, destructive pill on top, Cancel below.
      builder: (ctx) => LvDialog(
        scrollable:
            true, // AX5: long body scrolls, buttons stay pinned (Phase 5 sweep)
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        contentPadding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 0),
        actionsPadding: const EdgeInsetsDirectional.all(24),
        title: Text(l.deleteConfirmTitle),
        content: Text(l.deleteConfirmBody(until)),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LvButton.destructive(
                key: const Key('deleteConfirm'),
                label: l.deleteConfirmAction,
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
    setState(() => busy = true);
    // ADR-0006 §5: re-authentication is a fresh provider sign-in. DEV builds use the stub subject (the server
    // accepts it only when its own DEV stub is on).
    final Map<String, Object?> reauth;
    if (devAuthEnabled) {
      reauth = {'reauth_subject': devSubject};
    } else {
      final provider = await lastSignInProvider() ?? 'apple';
      try {
        reauth = await providerCredential(
          ref.read(apiProvider),
          const AuthChannel(),
          provider,
        );
      } on ProviderSignInCancelled {
        if (mounted) setState(() => busy = false);
        return;
      }
    }
    final r = await ref.read(apiProvider).post('/me/deletion', reauth);
    if (!mounted) return;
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
        padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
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
          LvBanner.info(message: l.deleteWhatHealthNote(healthPlatformName(l))),
          const SizedBox(height: LevelSpace.s8),
          LvButton.text(
            label: l.deleteWhatExportFirst,
            onPressed: () => context.push('/profile/export'),
          ),
          const SizedBox(height: 16),
          LvButton.tonal(
            key: const Key('deleteNext'),
            label: l.actionContinue,
            fullWidth: true,
            onPressed: () => setState(() => step = 1),
          ),
        ],
      ),
      1 => ListView(
        padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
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
            // The phone's unsynced logs belong to this account; drop them before anyone else signs in.
            await ref.read(pendingLogsProvider.notifier).clearForSignOut();
            await ref.read(sessionProvider.notifier).signOut();
            if (context.mounted) context.go('/welcome');
          },
        ),
      ),
    };
    return Scaffold(
      appBar: step < 2 ? LvAppBar(title: Text(l.accountDelete)) : null,
      body: body,
    );
  }
}

/// S-004 Restore (D-066): an account inside its deletion window, after a fresh sign-in.
class RestoreScreen extends ConsumerStatefulWidget {
  const RestoreScreen({super.key});
  @override
  ConsumerState<RestoreScreen> createState() => _RestoreScreenState();
}

class _RestoreScreenState extends ConsumerState<RestoreScreen> {
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final purge = ref.watch(sessionProvider).pendingPurge;
    final date = purge == null
        ? ''
        : appDigits(
            DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()),
          ).format(purge);
    return Scaffold(
      body: LvNeutralNotice(
        icon: LvIcons.restore,
        title: l.restoreTitle,
        body: l.restoreBody(date),
        primary: LvButton.primary(
          key: const Key('restoreConfirm'),
          label: l.restoreConfirm,
          fullWidth: true,
          loading: busy,
          onPressed: () async {
            setState(() => busy = true);
            await ref.read(apiProvider).delete('/me/deletion');
            ref.read(sessionProvider.notifier).deletionCancelled();
            if (context.mounted) context.go('/home');
          },
        ),
        secondary: LvButton.text(
          key: const Key('restoreContinueDeletion'),
          label: l.restoreContinueDeletion,
          fullWidth: true,
          onPressed: () async {
            // The phone's unsynced logs belong to this account; drop them before anyone else signs in.
            await ref.read(pendingLogsProvider.notifier).clearForSignOut();
            await ref.read(sessionProvider.notifier).signOut();
            if (context.mounted) context.go('/welcome');
          },
        ),
      ),
    );
  }
}
