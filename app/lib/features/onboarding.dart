import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/api.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';

/// S-001 Welcome. No logo and no app name in the title (D-032).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = LevelColors.of(context);
    Widget card(String title, String body, IconData icon) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: LevelSpace.s12),
      child: LvCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: c.brandPrimary),
            const SizedBox(width: LevelSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleMedium),
                  const SizedBox(height: LevelSpace.s4),
                  Text(
                    body,
                    style: t.bodyMedium!.copyWith(color: c.inkSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
          children: [
            const SizedBox(height: LevelSpace.s32),
            Semantics(
              header: true,
              child: Text(l.welcomeTitle, style: t.headlineMedium),
            ),
            const SizedBox(height: LevelSpace.s24),
            card(l.welcomeCard1Title, l.welcomeCard1Body, Icons.directions_run),
            card(l.welcomeCard2Title, l.welcomeCard2Body, Icons.flag_outlined),
            card(l.welcomeCard3Title, l.welcomeCard3Body, Icons.lock_outline),
            const SizedBox(height: LevelSpace.s24),
            LvButton.primary(
              label: l.welcomeStart,
              fullWidth: true,
              onPressed: () => context.push('/sign-in'),
            ),
            const SizedBox(height: LevelSpace.s8),
            LvButton.text(
              label: l.welcomeSignIn,
              fullWidth: true,
              onPressed: () => context.push('/sign-in'),
            ),
          ],
        ),
      ),
    );
  }
}

/// S-002 Sign-in. Apple/Google stay disabled with a visible reason until ADR-0006 and the
/// provider setup; the DEV stub button exists only in local builds (DEV_AUTH).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  bool busy = false;
  String? error;

  Future<void> _devSignIn() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = await ref.read(apiProvider).post('/auth/dev', {
        'subject': devSubject,
      });
      await ref
          .read(sessionProvider.notifier)
          .setToken(r['access_token'] as String, newAccount: false);
      if (mounted) context.go('/home');
    } on ApiError catch (e) {
      if (!mounted) return;
      if (e.code == 'age_gate_required') {
        context.push(
          '/region',
        ); // new account: region → age gate → account creation
      } else {
        setState(() => error = AppLocalizations.of(context).signInFailed);
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const pending = 'ADR-0006 / provider setup pending';
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
          children: [
            Semantics(
              header: true,
              child: Text(
                l.signInTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: LevelSpace.s24),
            if (error != null) ...[
              LvBanner.error(message: error!),
              const SizedBox(height: LevelSpace.s12),
            ],
            LvButton.outline(
              label: l.signInApple,
              icon: Icons.apple,
              fullWidth: true,
              disabledReason: pending,
            ),
            const SizedBox(height: LevelSpace.s12),
            LvButton.outline(
              label: l.signInGoogle,
              icon: Icons.g_mobiledata,
              fullWidth: true,
              disabledReason: pending,
            ),
            if (devAuthEnabled) ...[
              const SizedBox(height: LevelSpace.s24),
              LvButton.primary(
                key: const Key('devSignIn'),
                label: l.devSignIn,
                fullWidth: true,
                loading: busy,
                onPressed: _devSignIn,
              ),
            ],
            const SizedBox(height: LevelSpace.s24),
            Text(l.signInLegal, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// S-010 Region.
class RegionScreen extends ConsumerWidget {
  const RegionScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final regions = {
      'TR': l.regionTurkey,
      'EU': l.regionEurope,
      'AMERICAS': l.regionAmericas,
      'ARAB': l.regionArab,
    };
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
          children: [
            Text(l.stepOf(1, 3), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: LevelSpace.s8),
            Semantics(
              header: true,
              child: Text(
                l.regionTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: LevelSpace.s8),
            Text(l.regionBody, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: LevelSpace.s16),
            for (final e in regions.entries)
              LvListRow(
                key: Key('region-${e.key}'),
                title: e.value,
                onTap: () {
                  ref.read(sessionProvider.notifier).setRegion(e.key);
                  context.push('/age');
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// S-011 Age gate: no default value; Continue disabled with a visible reason until both are set.
class AgeGateScreen extends ConsumerStatefulWidget {
  const AgeGateScreen({super.key});
  @override
  ConsumerState<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends ConsumerState<AgeGateScreen> {
  YearMonth? value;
  bool busy = false;

  Future<void> _submit() async {
    setState(() => busy = true);
    final region = ref.read(sessionProvider).region ?? 'TR';
    final locale = Localizations.localeOf(context).languageCode;
    try {
      final r = await ref.read(apiProvider).post('/auth/dev', {
        'subject': devSubject,
        'birth_year_month': value!.iso,
        'region': region,
        'locale': locale,
        'timezone': 'Europe/Istanbul',
      });
      await ref
          .read(sessionProvider.notifier)
          .setToken(r['access_token'] as String, newAccount: true);
      if (mounted) context.go('/consents');
    } on ApiError catch (e) {
      if (mounted && e.code == 'age_gate_failed') context.go('/under16');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final months = [
      for (var m = 1; m <= 12; m++)
        DateFormat.MMMM(locale).format(DateTime(2000, m)),
    ];
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.stepOf(2, 3),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: LevelSpace.s8),
              Semantics(
                header: true,
                child: Text(
                  l.ageGateTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: LevelSpace.s8),
              Text(
                l.ageGateBody,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: LevelSpace.s24),
              LvMonthYearPicker(
                monthNames: months,
                onChanged: (v) => setState(() => value = v),
              ),
              const Spacer(),
              LvButton.primary(
                key: const Key('ageContinue'),
                label: l.actionContinue,
                fullWidth: true,
                loading: busy,
                onPressed: value == null ? null : _submit,
                disabledReason: l.ageGateChooseBoth,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// S-012 Under 16: nothing stored; Back returns to Welcome.
class Under16Screen extends StatelessWidget {
  const Under16Screen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: LvNeutralNotice(
        title: l.under16Title,
        body: l.under16Body,
        primary: LvButton.outline(
          label: l.actionBack,
          fullWidth: true,
          onPressed: () => context.go('/welcome'),
        ),
      ),
    );
  }
}

const consentPurposes = [
  'SENSITIVE_DATA_PROCESSING',
  'HEALTH_STEPS',
  'HEALTH_WORKOUTS',
  'HEALTH_DISTANCE',
  'ANALYTICS',
];

String consentLabel(AppLocalizations l, String p) => switch (p) {
  'SENSITIVE_DATA_PROCESSING' => l.consentPurposeSensitive,
  'HEALTH_STEPS' => l.consentPurposeHealthSteps,
  'HEALTH_WORKOUTS' => l.consentPurposeHealthWorkouts,
  'HEALTH_DISTANCE' => l.consentPurposeHealthDistance,
  _ => l.consentPurposeAnalytics,
};

/// S-014 Consents: all toggles off; the legal body is the approved document (placeholder until supplied).
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});
  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  final values = {for (final p in consentPurposes) p: false};
  bool busy = false;

  Future<void> _continue() async {
    setState(() => busy = true);
    final api = ref.read(apiProvider);
    for (final e in values.entries) {
      await api.post('/me/consents', {
        'purpose': e.key,
        'granted': e.value,
        'notice_version': 'pending-legal-v0',
      });
    }
    ref.read(sessionProvider.notifier).consentsCompleted();
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
          children: [
            Text(l.stepOf(3, 3), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: LevelSpace.s8),
            Semantics(
              header: true,
              child: Text(
                l.consentTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: LevelSpace.s8),
            Text(l.consentIntro, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: LevelSpace.s16),
            const LvLegalSlot(),
            LvButton.text(label: l.consentReadFull, onPressed: () {}),
            for (final p in consentPurposes)
              LvToggleRow(
                title: consentLabel(l, p),
                value: values[p]!,
                onChanged: (v) => setState(() => values[p] = v),
              ),
            const SizedBox(height: LevelSpace.s16),
            Text(l.consentFooter, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: LevelSpace.s16),
            LvButton.primary(
              key: const Key('consentContinue'),
              label: l.actionContinue,
              fullWidth: true,
              loading: busy,
              onPressed: _continue,
            ),
          ],
        ),
      ),
    );
  }
}
