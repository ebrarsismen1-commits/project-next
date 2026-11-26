import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api.dart';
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

/// S-331 LvPermissionPrimer for Health. "Continue" records the consents; only then may the OS prompt appear.
Future<bool> showHealthPrimer(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final c = LevelColors.of(context);
  // v1.2 §4: checks in brand.primary, minus signs in ink.tertiary.
  Widget row(IconData icon, String text) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: icon == Icons.check ? c.brandPrimary : c.inkTertiary,
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsetsDirectional.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.healthPrimerTitle, style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 16),
          Text(l.healthPrimerReads, style: Theme.of(ctx).textTheme.titleMedium),
          row(Icons.check, l.healthPrimerReadSteps),
          row(Icons.check, l.healthPrimerReadWorkouts),
          row(Icons.check, l.healthPrimerReadDistance),
          const SizedBox(height: 12),
          Text(l.healthPrimerNever, style: Theme.of(ctx).textTheme.titleMedium),
          row(Icons.remove, l.healthPrimerNeverAds),
          row(Icons.remove, l.healthPrimerNeverSell),
          row(Icons.remove, l.healthPrimerNeverShare),
          row(Icons.remove, l.healthPrimerNeverWrite),
          const SizedBox(height: 8),
          Text(l.primerChangeLater, style: Theme.of(ctx).textTheme.bodySmall),
          const SizedBox(height: 16),
          LvButton.primary(
            key: const Key('primerContinue'),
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
  );
  return ok == true;
}

/// Fuel consent before the first entry (Brand P0-3). Legal body = approved text (placeholder slot).
Future<bool> showFuelConsent(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final ok = await showModalBottomSheet<bool>(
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
            Text(l.fuelConsentTitle, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            const LvPrivacyLine(),
            const SizedBox(height: 12),
            const LvLegalSlot(),
            const SizedBox(height: 8),
            Text(l.primerChangeLater, style: Theme.of(ctx).textTheme.bodySmall),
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
