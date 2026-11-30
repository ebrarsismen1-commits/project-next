import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';

import '../core/api.dart';
import '../core/auth_providers.dart';
import '../core/device_timezone.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';

/// S-001 Welcome (v1.2 §5.1). No logo and no app name in the title (D-032).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final c = LevelColors.of(context);
    Widget row(String title, String body, LvIconData icon) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: LevelSpace.s12),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LvIconTile(icon: icon),
            const SizedBox(width: LevelSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: t.titleMedium!.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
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
    // Mini par illustration: par content, so amber is allowed (D-036). Light: on an ink block.
    // R3-1: no caption (it repeated row 2); one semantics label instead.
    final illustration = Semantics(
      image: true,
      label: l.welcomeParIllustration,
      child: Container(
        color: c.heroSurface,
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: LevelSpace.gutter,
          vertical: c.isDark ? 0 : LevelSpace.s20,
        ),
        child: const LvParBar(fraction: 0.7, onHero: true),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.only(top: 48),
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: LevelSpace.gutter,
                    ),
                    // AX5: display-size titles clamp at 1.6× so words never split (Brand A11Y sweep).
                    child: Semantics(
                      header: true,
                      child: LvFitTitle(l.welcomeTitle, style: t.displayLarge),
                    ),
                  ),
                  const SizedBox(height: LevelSpace.s32),
                  illustration,
                  const SizedBox(height: LevelSpace.s24),
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: LevelSpace.gutter,
                    ),
                    child: LvListGroup(
                      children: [
                        row(
                          l.welcomeCard1Title,
                          l.welcomeCard1Body,
                          LvIcons.sportRun,
                        ),
                        row(
                          l.welcomeCard2Title,
                          l.welcomeCard2Body,
                          LvIcons.challenge,
                        ),
                        row(
                          l.welcomeCard3Title,
                          l.welcomeCard3Body,
                          LvIcons.private,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                LevelSpace.gutter,
                LevelSpace.s12,
                LevelSpace.gutter,
                LevelSpace.s8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LvButton.primary(
                    label: l.welcomeStart,
                    fullWidth: true,
                    onPressed: () => context.push('/sign-in'),
                  ),
                  const SizedBox(height: LevelSpace.s4),
                  LvButton.text(
                    label: l.welcomeSignIn,
                    fullWidth: true,
                    onPressed: () => context.push('/sign-in'),
                  ),
                ],
              ),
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

  Future<void> _devSignIn() => _signIn(() => devSignIn(ref.read(apiProvider)));

  /// ADR-0006 (T-3): Apple / Google, only in builds that turn them on (AUTH_APPLE / AUTH_GOOGLE).
  Future<void> _providerSignIn(String provider) => _signIn(
    () => providerSignIn(ref.read(apiProvider), const AuthChannel(), provider),
  );

  Future<void> _signIn(Future<Map<String, dynamic>> Function() attempt) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = await attempt();
      await ref
          .read(sessionProvider.notifier)
          .setToken(
            r['access_token'] as String,
            newAccount: false,
            refreshToken: r['refresh_token'] as String?,
          );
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
    } on ProviderSignInCancelled {
      // The user closed the Apple / Google sheet: stay here without an error.
    } catch (_) {
      if (mounted) {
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
      appBar: LvAppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
          children: [
            Semantics(
              header: true,
              child: LvFitTitle(
                l.signInTitle,
                style: Theme.of(context).textTheme.questionTitle,
              ),
            ),
            const SizedBox(height: LevelSpace.s24),
            if (error != null) ...[
              LvBanner.error(message: error!),
              const SizedBox(height: LevelSpace.s12),
            ],
            LvButton.outline(
              key: const Key('appleSignIn'),
              label: l.signInApple,
              icon: LvIcons.apple,
              fullWidth: true,
              disabledReason: authAppleEnabled ? null : pending,
              onPressed: authAppleEnabled && !busy
                  ? () => _providerSignIn('apple')
                  : null,
            ),
            const SizedBox(height: LevelSpace.s12),
            LvButton.outline(
              key: const Key('googleSignIn'),
              label: l.signInGoogle,
              icon: LvIcons.google,
              fullWidth: true,
              disabledReason: authGoogleEnabled ? null : pending,
              onPressed: authGoogleEnabled && !busy
                  ? () => _providerSignIn('google')
                  : null,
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
      'US': l.regionUnitedStates, // D-079 launch market (governance B-2)
      'EU': l.regionEurope,
      'AMERICAS': l.regionAmericas,
      'ARAB': l.regionArab,
    };
    final selected = ref.watch(sessionProvider).region;
    return Scaffold(
      appBar: LvAppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
          children: [
            const LvStepHeader(step: 1, total: 7),
            const SizedBox(height: LevelSpace.s8),
            Semantics(
              header: true,
              child: LvFitTitle(
                l.regionTitle,
                style: Theme.of(context).textTheme.questionTitle,
              ),
            ),
            const SizedBox(height: LevelSpace.s8),
            Text(l.regionBody, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: LevelSpace.s16),
            // Pist §4.3: pickers are settings rows; the chosen one shows radioOn (no volt fill).
            for (final e in regions.entries)
              Semantics(
                selected: e.key == selected,
                inMutuallyExclusiveGroup: true,
                child: LvListRow(
                  key: Key('region-${e.key}'),
                  title: e.value,
                  showChevron: false,
                  trailing: LvIcon(
                    e.key == selected ? LvIcons.radioOn : LvIcons.radioOff,
                    color: e.key == selected
                        ? LevelColors.of(context).inkPrimary
                        : LevelColors.of(context).inkTertiary,
                  ),
                  onTap: () {
                    ref.read(sessionProvider.notifier).setRegion(e.key);
                    context.push('/age');
                  },
                ),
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
    final tz = await deviceTimezone();
    final account = {
      'birth_year_month': value!.iso,
      'region': region,
      'locale': locale,
      'timezone': tz,
    };
    try {
      // A new account continues with the provider that asked for the age gate (ADR-0006 §3); DEV builds use
      // the stub.
      final provider = pendingSignInProvider;
      final r = provider != null
          ? await providerSignIn(
              ref.read(apiProvider),
              const AuthChannel(),
              provider,
              account,
            )
          : await devSignIn(ref.read(apiProvider), account);
      await ref
          .read(sessionProvider.notifier)
          .setToken(
            r['access_token'] as String,
            newAccount: true,
            refreshToken: r['refresh_token'] as String?,
          );
      if (mounted) context.go('/consents');
    } on ApiError catch (e) {
      if (mounted) {
        final to = ageGateRefusalRoute(e.code);
        if (to != null) context.go(to);
      }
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
        appDigits(DateFormat.MMMM(locale)).format(DateTime(2000, m)),
    ];
    return Scaffold(
      appBar: LvAppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // AX5: the copy and picker scroll; the button stays pinned (Brand A11Y sweep, no overflow).
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LvStepHeader(step: 2, total: 7),
                      const SizedBox(height: LevelSpace.s8),
                      Semantics(
                        header: true,
                        child: LvFitTitle(
                          l.ageGateTitle,
                          style: Theme.of(context).textTheme.questionTitle,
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: LevelSpace.s12),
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

/// Where a refused sign-up goes: under 16 anywhere → S-012; D-081 a US account under 18 → the US variant.
String? ageGateRefusalRoute(String code) => switch (code) {
  'age_gate_failed' => '/under16',
  'age_gate_failed_region' => '/under18-us',
  _ => null,
};

/// S-012 Under 16: nothing stored; Back returns to Welcome. [us] is the D-081 variant (US needs 18+); the
/// S-013 guardian step is never offered for it.
class Under16Screen extends StatelessWidget {
  const Under16Screen({super.key, this.us = false});
  final bool us;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: LvNeutralNotice(
        title: l.under16Title,
        body: us ? l.under18UsBody : l.under16Body,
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

/// D-076: asked in context by the recording primer (S-323), never during onboarding, so it is only in the
/// privacy choices. Default off; the legal text is pending counsel.
const settingsConsentPurposes = [...consentPurposes, 'LOCATION_RECORDING'];

String consentLabel(AppLocalizations l, String p) => switch (p) {
  'SENSITIVE_DATA_PROCESSING' => l.consentPurposeSensitive,
  'HEALTH_STEPS' => l.consentPurposeHealthSteps(healthPlatformName(l)),
  'HEALTH_WORKOUTS' => l.consentPurposeHealthWorkouts,
  'HEALTH_DISTANCE' => l.consentPurposeHealthDistance,
  'LOCATION_RECORDING' => l.consentPurposeLocation,
  'MEAL_PHOTO_ANALYSIS' => l.consentPurposeMealPhoto,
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
    if (mounted) context.go('/about'); // S-015 next
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // P1-8 (Brand round 2): the account exists at S-014, so no back arrow and no back gesture.
    // Continue always works with every toggle off, so the user is never trapped.
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: LvAppBar(automaticallyImplyLeading: false),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
            children: [
              const LvStepHeader(step: 3, total: 7),
              const SizedBox(height: LevelSpace.s8),
              Semantics(
                header: true,
                child: LvFitTitle(
                  l.consentTitle,
                  style: Theme.of(context).textTheme.questionTitle,
                ),
              ),
              const SizedBox(height: LevelSpace.s8),
              Text(
                l.consentIntro,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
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
              Text(
                l.consentFooter,
                style: Theme.of(context).textTheme.bodySmall,
              ),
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
      ),
    );
  }
}
