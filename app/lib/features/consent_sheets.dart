import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';

Future<bool> hasConsent(WidgetRef ref, String purpose) async {
  final list = await ref.read(apiProvider).get('/me/consents') as List;
  return list.any((c) => c['purpose'] == purpose && c['granted'] == true);
}

Future<void> grantConsents(WidgetRef ref, List<String> purposes) async {
  for (final p in purposes) {
    await ref.read(apiProvider).post('/me/consents', {
      'purpose': p,
      'granted': true,
      'notice_version': 'pending-legal-v0',
    });
  }
}

/// S-331 LvPermissionPrimer for Health (v1.2 §4, Brand R4-2): a full-screen route on the root
/// navigator, so no tab bar. "Continue" records the consents; only then may the OS prompt appear.
/// The reads listed match what the import requests: HealthKit STEPS and WORKOUT (distance comes
/// from the workout summary).
Future<bool> showHealthPrimer(BuildContext context) async {
  final ok = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (ctx) =>
          HealthPrimerView(onDone: (ok) => Navigator.pop(ctx, ok)),
    ),
  );
  return ok == true;
}

/// LvPermissionPrimer content (S-331 route, S-017 onboarding step). [header] shows the step header.
class HealthPrimerView extends StatelessWidget {
  const HealthPrimerView({
    required this.onDone,
    this.header,
    this.onBack,
    super.key,
  });
  final ValueChanged<bool> onDone;
  final Widget? header;

  /// Onboarding (S-017, R7-2): a back chevron instead of the close X; "Not now" is the skip.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    Widget row(bool read, String text) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
      child: Row(
        children: [
          LvIcon(
            read ? LvIcons.check : LvIcons.minus,
            size: 22,
            // Pist review R2 P2-2: the read list is ink, never volt.
            color: read ? c.inkPrimary : c.inkTertiary,
          ),
          const SizedBox(width: LevelSpace.s12),
          Expanded(child: Text(text, style: t.bodyLarge)),
        ],
      ),
    );
    return Scaffold(
      appBar: LvAppBar(
        automaticallyImplyLeading: false,
        leading: onBack == null
            ? null
            : LvIconButton(
                icon: LvIcons.back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
              ),
        actions: [
          if (onBack == null) ...[
            LvIconButton(
              icon: LvIcons.close,
              tooltip: l.actionNotNow,
              onPressed: () => onDone(false),
            ),
            const SizedBox(width: 8),
          ],
        ],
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
                  if (header != null) ...[
                    header!,
                    const SizedBox(height: LevelSpace.s24),
                  ],
                  // Pist §4.3 / §3.6: the generic heart, bare at 48 pt, and the platform named in text only
                  // (no HealthKit badge, never an imitation of the Health app icon).
                  Row(
                    children: [
                      LvIcon(LvIcons.health, size: 48, color: c.inkPrimary),
                      const SizedBox(width: LevelSpace.s12),
                      Flexible(
                        child: Text(
                          healthPlatformName(l),
                          style: t.titleMedium!.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: LevelSpace.s20),
                  Semantics(
                    header: true,
                    child: LvFitTitle(
                      l.healthPrimerTitle,
                      style: t.questionTitle,
                    ),
                  ),
                  const SizedBox(height: LevelSpace.s24),
                  Text(
                    l.healthPrimerReads,
                    style: LevelNumerics.of(context).label,
                  ),
                  const SizedBox(height: LevelSpace.s4),
                  row(true, l.healthPrimerReadSteps),
                  row(true, l.healthPrimerReadWorkouts),
                  row(true, l.healthPrimerReadDistance),
                  const SizedBox(height: LevelSpace.s20),
                  Text(
                    l.healthPrimerNever,
                    style: LevelNumerics.of(context).label,
                  ),
                  const SizedBox(height: LevelSpace.s4),
                  row(false, l.healthPrimerNeverAds),
                  row(false, l.healthPrimerNeverSell),
                  row(false, l.healthPrimerNeverShare),
                  row(false, l.healthPrimerNeverWrite),
                  const SizedBox(height: LevelSpace.s16),
                  Text(l.primerChangeLater, style: t.bodySmall),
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
                    key: const Key('primerContinue'),
                    label: l.actionContinue,
                    fullWidth: true,
                    onPressed: () => onDone(true),
                  ),
                  const SizedBox(height: LevelSpace.s4),
                  LvButton.text(
                    label: l.actionNotNow,
                    fullWidth: true,
                    onPressed: () => onDone(false),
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

/// Fuel consent before the first entry (Brand P0-3). Legal body = approved text (placeholder slot).
Future<bool> showFuelConsent(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final ok = await showLvSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Fuel consent is part of Fuel: volt-free (D-064).
    builder: (ctx) => FuelScope(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Content scrolls, buttons stay pinned (AX5 overflowed by 345 px, Phase 5 sweep).
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.fuelConsentTitle,
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    const LvPrivacyLine(),
                    const SizedBox(height: 12),
                    const LvLegalSlot(),
                    const SizedBox(height: 8),
                    Text(
                      l.primerChangeLater,
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            LvButton.primary(
              key: const Key('fuelConsentContinue'),
              label: l.actionContinue,
              fullWidth: true,
              onPressed: () => Navigator.pop(ctx, true),
            ),
            const SizedBox(height: 8),
            LvButton.text(
              label: l.actionNotNow,
              fullWidth: true,
              onPressed: () => Navigator.pop(ctx, false),
            ),
          ],
        ),
      ),
    ),
  );
  return ok == true;
}

/// D-084 MEAL_PHOTO_ANALYSIS consent, asked before the first photo, on top of the Fuel consent. The legal body
/// is pending counsel (F-3) and names the provider once the Founder chooses one; LvLegalSlot keeps release gate
/// A-3 red until then.
Future<bool> showMealPhotoConsent(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final ok = await showLvSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => FuelScope(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.photoConsentTitle,
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.photoConsentBody,
                      style: Theme.of(ctx).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    const LvLegalSlot(),
                    const SizedBox(height: 8),
                    Text(
                      l.primerChangeLater,
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            LvButton.neutral(
              key: const Key('photoConsentContinue'),
              label: l.actionContinue,
              fullWidth: true,
              onPressed: () => Navigator.pop(ctx, true),
            ),
            const SizedBox(height: 8),
            LvButton.text(
              label: l.actionNotNow,
              fullWidth: true,
              onPressed: () => Navigator.pop(ctx, false),
            ),
          ],
        ),
      ),
    ),
  );
  return ok == true;
}
