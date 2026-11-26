import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../core/api.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'consent_sheets.dart';

final fuelProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final api = ref.watch(apiProvider);
  final day = isoDate(DateTime.now());
  final dynamic summaryList;
  try {
    summaryList = await api.get('/fuel/summary', {
      'from_date': day,
      'to_date': day,
    });
  } on ApiError catch (e) {
    if (e.code == 'consent_required') return {'consentOff': true};
    rethrow;
  }
  final summary = (summaryList as List).first;
  final logs = await api.get('/fuel/logs', {'date': day}) as List;
  final foods = (await api.get('/fuel/foods') as Map)['items'] as List;
  return {
    'summary': summary,
    'logs': logs,
    'foods': {for (final f in foods) f['id']: f},
  };
});

const _meals = ['BREAKFAST', 'LUNCH', 'DINNER', 'SNACK'];

String mealLabel(AppLocalizations l, String m) => switch (m) {
  'BREAKFAST' => l.mealBreakfast,
  'LUNCH' => l.mealLunch,
  'DINNER' => l.mealDinner,
  _ => l.mealSnacks,
};

String foodName(BuildContext context, Map f) =>
    Localizations.localeOf(context).languageCode == 'tr'
    ? f['name_tr'] as String
    : f['name_en'] as String;

/// S-400 Fuel day. Owner-only; no targets, no "remaining", no par/brand/error colour on data.
class FuelScreen extends ConsumerWidget {
  const FuelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final data = ref.watch(fuelProvider);
    final nf = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.fuelTitle,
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
            onAction: () => ref.invalidate(fuelProvider),
          ),
        ),
        data: (d) {
          if (d['consentOff'] == true) {
            // Neutral "turn on to log" state (Brand P0-3, governance): links to consent settings, never an error.
            return Center(
              child: LvEmptyState(
                icon: Icons.lock_outline,
                title: l.consentPurposeSensitive,
                body: l.consentIntro,
                actionLabel: l.settingsConsents,
                onAction: () => context.push('/profile/consents'),
              ),
            );
          }
          final s = d['summary'] as Map;
          final logs = d['logs'] as List;
          final foods = d['foods'] as Map;
          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 24),
            children: [
              const LvPrivacyLine(),
              const SizedBox(height: LevelSpace.s12),
              LvCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.fuelToday,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      l.unitKcal(nf.format((s['kcal'] as num).round())),
                      style: LevelNumerics.of(context).score,
                    ),
                    const SizedBox(height: LevelSpace.s12),
                    if (logs.isNotEmpty) ...[
                      LvMacroSplitBar(
                        protein: (s['protein'] as num).toDouble(),
                        carbs: (s['carb'] as num).toDouble(),
                        fat: (s['fat'] as num).toDouble(),
                      ),
                      const SizedBox(height: LevelSpace.s8),
                      Text(
                        l.fuelSplitNote,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: LevelSpace.s8),
                    ],
                    LvMacroLegend(
                      protein: (s['protein'] as num).toDouble(),
                      carbs: (s['carb'] as num).toDouble(),
                      fat: (s['fat'] as num).toDouble(),
                    ),
                  ],
                ),
              ),
              if (logs.isEmpty)
                LvEmptyState(
                  icon: Icons.restaurant_outlined,
                  title: l.fuelEmptyTitle,
                  body: l.fuelEmptyBody,
                ),
              for (final m in _meals)
                LvSection(
                  title: mealLabel(l, m),
                  actionLabel: l.fuelAdd,
                  onAction: () async {
                    if (!await hasConsent(ref, 'SENSITIVE_DATA_PROCESSING')) {
                      if (!context.mounted || !await showFuelConsent(context)) {
                        return;
                      }
                      await grantConsents(ref, ['SENSITIVE_DATA_PROCESSING']);
                    }
                    if (!context.mounted) return;
                    final added = await showModalBottomSheet<bool>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (_) => FoodSearchSheet(meal: m),
                    );
                    if (added == true) ref.invalidate(fuelProvider);
                  },
                  children: [
                    for (final e in logs.where((x) => x['meal'] == m))
                      LvListRow(
                        title: foodName(context, foods[e['food_id']] as Map),
                        subtitle: '${nf.format((e['grams'] as num).round())} g',
                        trailing: Text(
                          l.unitKcal(nf.format((e['kcal'] as num).round())),
                          style: LevelNumerics.of(context).inline
                              .copyWith(color: c.inkPrimary),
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

/// S-410 search + S-412 portion, in one sheet.
class FoodSearchSheet extends ConsumerStatefulWidget {
  const FoodSearchSheet({required this.meal, super.key});
  final String meal;
  @override
  ConsumerState<FoodSearchSheet> createState() => _FoodSearchSheetState();
}

class _FoodSearchSheetState extends ConsumerState<FoodSearchSheet> {
  List items = [];
  String q = '';
  Map? picked;
  double qty = 1;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  Future<void> _search(String v) async {
    q = v;
    final r = await ref.read(apiProvider).get('/fuel/foods', {'q': v}) as Map;
    if (mounted) setState(() => items = r['items'] as List);
  }

  Future<void> _add() async {
    final serving = (picked!['servings'] as List).first as Map;
    await ref.read(apiProvider).post('/fuel/logs', {
      'local_date': isoDate(DateTime.now()),
      'meal': widget.meal,
      'food_id': picked!['id'],
      'serving_id': serving['id'],
      'quantity': qty,
    });
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tr = Localizations.localeOf(context).languageCode == 'tr';
    if (picked != null) {
      final serving = (picked!['servings'] as List).first as Map;
      final grams = (serving['grams'] as num) * qty;
      final k = grams / 100;
      return Padding(
        padding: const EdgeInsetsDirectional.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.portionTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              foodName(context, picked!),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${l.portionServing}: ${tr ? serving['label_tr'] : serving['label_en']}',
                  ),
                ),
                IconButton(
                  tooltip: '−',
                  onPressed: () =>
                      setState(() => qty = (qty - 0.5).clamp(0.5, 20)),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(qty.toString(), style: LevelNumerics.of(context).row),
                IconButton(
                  tooltip: '+',
                  onPressed: () =>
                      setState(() => qty = (qty + 0.5).clamp(0.5, 20)),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l.unitKcal(((picked!['kcal_100'] as num) * k).round().toString()),
              style: LevelNumerics.of(context).row,
            ),
            const SizedBox(height: 8),
            LvMacroLegend(
              protein: (picked!['protein_100'] as num) * k,
              carbs: (picked!['carb_100'] as num) * k,
              fat: (picked!['fat_100'] as num) * k,
            ),
            const SizedBox(height: 16),
            LvButton.primary(
              key: const Key('addFood'),
              label: l.fuelAddTo(mealLabel(l, widget.meal)),
              fullWidth: true,
              onPressed: _add,
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 0),
      child: Column(
        children: [
          TextField(
            key: const Key('foodSearch'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l.foodSearchHint,
              border: const OutlineInputBorder(),
            ),
            textInputAction: TextInputAction.search,
            onChanged: _search,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: items.isEmpty
                ? Center(child: Text(l.foodSearchNoResults(q)))
                : ListView(
                    children: [
                      for (final f in items)
                        LvListRow(
                          title: foodName(context, f as Map),
                          subtitle:
                              '${l.foodSourceDatabase} · ${l.unitKcal((f['kcal_100'] as num).round().toString())} / 100 g',
                          onTap: () => setState(() => picked = f),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
