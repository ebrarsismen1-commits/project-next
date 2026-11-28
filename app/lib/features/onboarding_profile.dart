// Onboarding S-015 → S-018 (FLUTTER_COMPONENT_SPECS §4.1, REDESIGN_V1_2 §5.1).
// Flow: S-014 consents → S-015 about you → S-016 activities → S-017 Health → S-018 par → Home.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:health/health.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'consent_sheets.dart';
import 'track.dart' show sportIcon, sportLabel;

/// Real total: region, age, consents, about you, activities, Health, par (P1-9).
const onboardingSteps = 7;

/// Onboarding routes after consent; the router keeps an unfinished account inside them.
const onboardingProfileRoutes = {
  '/about',
  '/activities',
  '/health-intro',
  '/par-intro',
};

/// Sport shortcut (server value) → activity type used for the icon and label.
const sportShortcutTypes = <String, String>{
  'walking': 'walking',
  'running': 'running',
  'cycling': 'cycling',
  'swimming': 'swimming',
  'strength': 'traditional_strength_training',
  'pilates_yoga': 'yoga',
  'team': 'soccer',
  'other': 'other',
};

/// Shared step layout: step header, onboarding title, body, content, sticky primary at the bottom.
class _StepScaffold extends StatelessWidget {
  const _StepScaffold({
    required this.step,
    required this.title,
    required this.children,
    required this.primary,
    this.body,
    this.back,
  });

  /// Previous step's route (R7-1). Null on S-015, where back stays blocked like S-014.
  final String? back;
  final int step;
  final String title;
  final String? body;
  final List<Widget> children;
  final Widget primary;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && back != null) context.go(back!);
      },
      child: Scaffold(
        appBar: LvAppBar(
          automaticallyImplyLeading: false,
          leading: back == null
              ? null
              : LvIconButton(
                  icon: LvIcons.back,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => context.go(back!),
                ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: LevelSpace.gutter,
                  ),
                  children: [
                    LvStepHeader(step: step, total: onboardingSteps),
                    const SizedBox(height: LevelSpace.s16),
                    Semantics(
                      header: true,
                      child: LvFitTitle(title, style: t.displayLarge),
                    ),
                    if (body != null) ...[
                      const SizedBox(height: LevelSpace.s8),
                      Text(
                        body!,
                        style: t.bodyLarge!.copyWith(color: c.inkSecondary),
                      ),
                    ],
                    const SizedBox(height: LevelSpace.s24),
                    ...children,
                    const SizedBox(height: LevelSpace.s24),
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
                child: primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// LvChipSelect (v1.2 §4): selected = primaryContainer + check; wraps, never scrolls sideways.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final LvIconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    // AX5 (Brand A11Y sweep): a Material chip keeps one line and fades the rest ("Metrik (km, …"). Short
    // labels stay large but whole at 2.0×.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2.0,
      child: LvFilterChip(
        label: Text(label),
        avatar: !selected && icon != null
            ? LvIcon(icon!, size: 18, color: c.inkPrimary)
            : null,
        selected: selected,
        showCheckmark: true,
        onSelected: (_) => onTap(),
        // Pist §3.4 / §4.3: options are outline chips; selected is a 1.5 ink border with a check, never a
        // volt fill.
        backgroundColor: c.bg,
        selectedColor: c.bg,
        checkmarkColor: c.inkPrimary,
        labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: c.inkPrimary,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        side: BorderSide(
          color: selected ? c.inkPrimary : c.lineStrong,
          width: selected ? 1.5 : 1,
        ),
        materialTapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 6,
        ),
      ),
    );
  }
}

/// S-015 starting unit (governance B-3): a US account still in onboarding starts on imperial; otherwise the stored
/// choice. The server stores 'metric' by default, so "not chosen yet" is read as "onboarding not done".
String initialUnits(Map me) {
  if (me['data_region'] == 'US' && me['onboarding_done'] != true) {
    return 'imperial';
  }
  return (me['units'] as String?) ?? 'metric';
}

/// S-015 About you: display name, units, digits. No weight, height or body goal (spec §4.1).
class AboutScreen extends ConsumerStatefulWidget {
  const AboutScreen({super.key});
  @override
  ConsumerState<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends ConsumerState<AboutScreen> {
  final name = TextEditingController();
  String units = 'metric';
  String digits = 'western';
  bool busy = false;

  @override
  void initState() {
    super.initState();
    ref.read(apiProvider).get('/me').then((me) {
      if (!mounted) return;
      final m = me as Map;
      setState(() {
        name.text = (m['display_name'] as String?) ?? '';
        units = initialUnits(m);
        digits = (m['digit_style'] as String?) ?? 'western';
      });
    }, onError: (_) {});
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => busy = true);
    final body = <String, dynamic>{'units': units, 'digit_style': digits};
    if (name.text.trim().isNotEmpty) body['display_name'] = name.text.trim();
    try {
      applyPrefs(await ref.read(apiProvider).patch('/me', body) as Map);
      if (mounted) context.go('/activities');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final c = LevelColors.of(context);
    // Eastern Arabic digits only change Arabic text, so the choice is offered only there (R4-1).
    final showDigits = Localizations.localeOf(context).languageCode == 'ar';
    return _StepScaffold(
      step: 4,
      title: l.aboutTitle,
      primary: LvButton.primary(
        key: const Key('aboutContinue'),
        label: l.actionContinue,
        fullWidth: true,
        loading: busy,
        onPressed: _save,
      ),
      children: [
        Text(l.aboutName, style: n.label),
        const SizedBox(height: LevelSpace.s8),
        LvTextField(
          key: const Key('aboutName'),
          controller: name,
          maxLength: 30,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          style: t.bodyLarge,
          decoration: const InputDecoration(counterText: ''),
        ),
        const SizedBox(height: LevelSpace.s4),
        Text(
          l.aboutNameHelp,
          style: t.bodySmall!.copyWith(color: c.inkSecondary),
        ),
        const SizedBox(height: LevelSpace.s24),
        Text(l.aboutUnits, style: n.label),
        const SizedBox(height: LevelSpace.s8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Chip(
              label: l.aboutUnitsMetric,
              selected: units == 'metric',
              onTap: () => setState(() => units = 'metric'),
            ),
            _Chip(
              label: l.aboutUnitsImperial,
              selected: units == 'imperial',
              onTap: () => setState(() => units = 'imperial'),
            ),
          ],
        ),
        if (showDigits) ...[
          const SizedBox(height: LevelSpace.s24),
          Text(l.aboutDigits, style: n.label),
          const SizedBox(height: LevelSpace.s8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(
                label: l.aboutDigitsWestern,
                selected: digits == 'western',
                onTap: () => setState(() => digits = 'western'),
              ),
              _Chip(
                label: l.aboutDigitsEastern,
                selected: digits == 'eastern',
                onTap: () => setState(() => digits = 'eastern'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// S-016 Activities: multi-select shortcuts. Skippable (Continue works with none selected).
class ActivitiesScreen extends ConsumerStatefulWidget {
  const ActivitiesScreen({super.key});
  @override
  ConsumerState<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends ConsumerState<ActivitiesScreen> {
  late final Set<String> picked = {...sportShortcuts};
  bool busy = false;

  Future<void> _save() async {
    setState(() => busy = true);
    try {
      applyPrefs(
        await ref.read(apiProvider).patch('/me', {
          'sport_shortcuts': picked.toList(),
        }) as Map,
      );
      if (mounted) context.go('/health-intro');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _StepScaffold(
      step: 5,
      back: '/about',
      title: l.activitiesTitle,
      body: l.activitiesBody,
      primary: LvButton.primary(
        key: const Key('activitiesContinue'),
        label: l.actionContinue,
        fullWidth: true,
        loading: busy,
        onPressed: _save,
      ),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in sportShortcutTypes.entries)
              _Chip(
                label: sportLabel(l, e.value),
                icon: sportIcon(e.value),
                selected: picked.contains(e.key),
                onTap: () => setState(
                  () => picked.contains(e.key)
                      ? picked.remove(e.key)
                      : picked.add(e.key),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// S-017 Health primer as an onboarding step. "Not now" has equal weight; only Continue records
/// the HEALTH_* consents and then shows the OS prompt (P0-1/P0-2).
class HealthIntroScreen extends ConsumerWidget {
  const HealthIntroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HealthPrimerView(
      header: const LvStepHeader(step: 6, total: onboardingSteps),
      onBack: () => context.go('/activities'),
      onDone: (ok) async {
        if (ok) {
          await grantConsents(ref, [
            'HEALTH_STEPS',
            'HEALTH_WORKOUTS',
            'HEALTH_DISTANCE',
          ]);
          try {
            final health = Health();
            await health.configure();
            await health.requestAuthorization(
              [HealthDataType.STEPS, HealthDataType.WORKOUT],
              permissions: [HealthDataAccess.READ, HealthDataAccess.READ],
            );
          } catch (_) {
            // No HealthKit available: the consent stands and Track can sync later.
          }
        }
        if (context.mounted) context.go('/par-intro');
      },
    );
  }
}

/// S-018 How par works: example par bar (amber = par only) and the 3 numbered steps.
class ParIntroScreen extends ConsumerStatefulWidget {
  const ParIntroScreen({super.key});
  @override
  ConsumerState<ParIntroScreen> createState() => _ParIntroScreenState();
}

class _ParIntroScreenState extends ConsumerState<ParIntroScreen> {
  bool busy = false;

  Future<void> _finish() async {
    setState(() => busy = true);
    try {
      await ref.read(apiProvider).patch('/me', {'onboarding_done': true});
      ref.read(sessionProvider.notifier).onboardingCompleted();
      if (mounted) context.go('/home');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = pistHeroColors(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    Widget step(int i, String text) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: LevelSpace.s16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$i',
              // Pist review R2 P2-3: rule numerals are Big Shoulders in ink, never volt.
              style: n.score.copyWith(color: c.inkPrimary),
            ),
          ),
          const SizedBox(width: LevelSpace.s8),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(top: 4),
              child: Text(text, style: t.bodyLarge),
            ),
          ),
        ],
      ),
    );
    return _StepScaffold(
      step: 7,
      back: '/health-intro',
      title: l.parIntroTitle,
      body: l.parIntroBody,
      primary: LvButton.primary(
        key: const Key('parIntroDone'),
        label: l.welcomeStart,
        fullWidth: true,
        loading: busy,
        onPressed: _finish,
      ),
      children: [
        // Pist §4.3: the lap's first appearance, empty, with the amber finish line (par). The lane draws
        // itself once ("this is your lane"); static under Reduce Motion. Grain as on Home (P-6).
        Semantics(
          image: true,
          label: l.welcomeParIllustration,
          child: LvGrain(
            shape: const StadiumBorder(),
            child: LvLapTrack(
              fraction: 0,
              reveal: true,
              track: c.heroTrack,
              fill: c.heroFill,
              par: c.heroPar,
              child: const SizedBox.shrink(),
            ),
          ),
        ),
        const SizedBox(height: LevelSpace.s32),
        LvKicker(l.parHowTitle),
        const SizedBox(height: LevelSpace.s16),
        step(1, l.parHowStep1),
        step(2, l.parHowStep2),
        step(3, l.parHowStep3),
        const SizedBox(height: LevelSpace.s8),
        LvBanner.info(message: l.parHowWhyNotLow),
      ],
    );
  }
}
