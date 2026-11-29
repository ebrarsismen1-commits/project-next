import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';

import '../core/api.dart';
import '../core/meal_photo.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'consent_sheets.dart';
import 'fuel_photo.dart';

/// One Fuel day, keyed by ISO date.
final fuelProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, day) async {
      final api = ref.watch(apiProvider);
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
      final results = await Future.wait([
        api.get('/fuel/logs', {'date': day}),
        api.get('/fuel/foods'),
        api.get('/me'),
        mealPhotoAvailable(api),
      ]);
      final foods = (results[1] as Map)['items'] as List;
      return {
        'summary': (summaryList as List).first,
        'logs': results[0],
        'foods': {for (final f in foods) f['id']: f},
        // DD-016 / R-MIN: minors get no calorie emphasis (the total stays a plain row).
        'minor': (results[2] as Map)['is_minor'] == true,
        // D-084: "Add from photo" only when the server has a provider and the account is not a minor.
        'photo': results[3] == true && (results[2] as Map)['is_minor'] != true,
      };
    });

const _meals = ['BREAKFAST', 'LUNCH', 'DINNER', 'SNACK'];

String mealLabel(AppLocalizations l, String m) => switch (m) {
  'BREAKFAST' => l.mealBreakfast,
  'LUNCH' => l.mealLunch,
  'DINNER' => l.mealDinner,
  _ => l.mealSnacks,
};

/// A log's name: the catalogue food's, or the confirmed name of a photo estimate with no catalogue match.
String logName(BuildContext context, Map log, Map foods) {
  final f = foods[log['food_id']];
  if (log['name'] is String && (log['name'] as String).isNotEmpty) {
    return log['name'] as String;
  }
  return f is Map ? foodName(context, f) : '';
}

String foodName(BuildContext context, Map f) =>
    Localizations.localeOf(context).languageCode == 'tr'
    ? f['name_tr'] as String
    : f['name_en'] as String;

/// S-400 Fuel day (v1.1 §4.3 layout, v1.2 look). Volt-free zone: the whole screen and its sheets sit
/// in `FuelScope`. Owner-only; no rings, goals, "remaining", par amber, brand colour as data or error
/// (D-017, D-049, D-064).
class FuelScreen extends ConsumerStatefulWidget {
  const FuelScreen({super.key});
  @override
  ConsumerState<FuelScreen> createState() => _FuelScreenState();
}

class _FuelScreenState extends ConsumerState<FuelScreen> {
  DateTime day = DateTime.now();

  bool get _isToday => isoDate(day) == isoDate(DateTime.now());

  Future<void> _add(String meal) async {
    if (!await hasConsent(ref, 'SENSITIVE_DATA_PROCESSING')) {
      if (!mounted || !await showFuelConsent(context)) return;
      await grantConsents(ref, ['SENSITIVE_DATA_PROCESSING']);
    }
    if (!mounted) return;
    final added = await showLvSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FuelScope(
        child: FoodSearchSheet(meal: meal, day: day),
      ),
    );
    if (added == true) ref.invalidate(fuelProvider);
  }

  Future<void> _addFromPhoto() async {
    final added = await startPhotoAdd(
      context,
      ref,
      meal: _defaultMeal(),
      day: day,
    );
    if (added) ref.invalidate(fuelProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(fuelProvider(isoDate(day)));
    return FuelScope(
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(fuelProvider),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                LevelSpace.gutter,
                8,
                LevelSpace.gutter,
                32,
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.6,
                        child: Semantics(
                          header: true,
                          child: LvPageTitle(l.fuelTitle),
                        ),
                      ),
                    ),
                    LvIconButton(
                      key: const Key('fuelQuickAdd'),
                      icon: LvIcons.add,
                      tooltip: l.fuelAdd,
                      onPressed: () => _add(_defaultMeal()),
                    ),
                  ],
                ),
                const SizedBox(height: LevelSpace.s8),
                const LvPrivacyLine(),
                ...data.when(
                  loading: () => [
                    const LvSkeleton(
                      rows: 4,
                      padding: EdgeInsetsDirectional.symmetric(
                        vertical: LevelSpace.s16,
                      ),
                    ),
                  ],
                  error: (e, _) => [
                    const SizedBox(height: LevelSpace.s16),
                    LvBanner.error(
                      message: l.errorBody,
                      actionLabel: l.actionRetry,
                      onAction: () => ref.invalidate(fuelProvider),
                    ),
                  ],
                  data: (d) {
                    if (d['consentOff'] == true) {
                      // Neutral "turn on to log" state: links to consent settings, never an error.
                      return [
                        const SizedBox(height: LevelSpace.s32),
                        LvEmptyState(
                          icon: LvIcons.private,
                          // R2-1: approved gate copy; the sheet shows the purpose text and Continue turns it on.
                          title: l.fuelConsentTitle,
                          body: l.fuelConsentBody,
                          actionLabel: l.fuelConsentAction,
                          neutralAction: true,
                          onAction: () async {
                            if (!await showFuelConsent(context)) return;
                            await grantConsents(ref, [
                              'SENSITIVE_DATA_PROCESSING',
                            ]);
                            ref.invalidate(fuelProvider);
                          },
                        ),
                      ];
                    }
                    final logs = d['logs'] as List;
                    final foods = d['foods'] as Map;
                    return [
                      if (d['photo'] == true) ...[
                        const SizedBox(height: LevelSpace.s12),
                        LvButton.outline(
                          key: const Key('fuelAddFromPhoto'),
                          label: l.fuelAddFromPhoto,
                          icon: LvIcons.camera,
                          fullWidth: true,
                          onPressed: _addFromPhoto,
                        ),
                      ],
                      _FuelDay(
                        summary: d['summary'] as Map,
                        minor: d['minor'] == true,
                        empty: logs.isEmpty,
                        day: day,
                        onSelect: (picked) => setState(() => day = picked),
                        dayLabel: _dayLabel(context),
                        canGoForward: !_isToday,
                        onBack: () => setState(
                          () => day = day.subtract(const Duration(days: 1)),
                        ),
                        onForward: () => setState(
                          () => day = day.add(const Duration(days: 1)),
                        ),
                      ),
                      for (final m in _meals) ...[
                        const SizedBox(height: LevelSpace.s24),
                        _MealGroup(
                          meal: m,
                          entries: [
                            for (final e in logs)
                              if (e['meal'] == m) e as Map,
                          ],
                          foods: foods,
                          onAdd: () => _add(m),
                        ),
                      ],
                    ];
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _defaultMeal() {
    final h = DateTime.now().hour;
    if (h < 11) return 'BREAKFAST';
    if (h < 16) return 'LUNCH';
    if (h < 22) return 'DINNER';
    return 'SNACK';
  }

  String _dayLabel(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    if (_isToday) return l.fuelToday;
    if (isoDate(day) == isoDate(now.subtract(const Duration(days: 1)))) {
      return l.fuelYesterday;
    }
    return appDigits(
      DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag()),
    ).format(day);
  }
}

/// LvFuelDay (v1.2 §4, no card): date switcher → energy `numeric.hero` + unit → 12 px split →
/// caption → 3-column legend.
class _FuelDay extends StatelessWidget {
  const _FuelDay({
    required this.summary,
    required this.empty,
    required this.day,
    this.minor = false,
    required this.onSelect,
    required this.dayLabel,
    required this.canGoForward,
    required this.onBack,
    required this.onForward,
  });
  final Map summary;
  final bool empty, canGoForward, minor;
  final DateTime day;
  final ValueChanged<DateTime> onSelect;
  final String dayLabel;
  final VoidCallback onBack, onForward;

  /// The 7 days up to the selected one (or a few after it), never past today.
  Widget _strip() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sel = DateTime(day.year, day.month, day.day);
    var end = sel.add(const Duration(days: 3));
    if (end.isAfter(today)) end = today;
    return LvDayStrip(
      days: [for (var i = 6; i >= 0; i--) end.subtract(Duration(days: i))],
      selected: sel,
      today: today,
      onSelect: onSelect,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final nf = appDecimal(Localizations.localeOf(context).toLanguageTag());
    final kcal = bidi(context, nf.format((summary['kcal'] as num).round()));
    final p = (summary['protein'] as num).toDouble();
    final cb = (summary['carb'] as num).toDouble();
    final f = (summary['fat'] as num).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: LevelSpace.s12),
        Row(
          children: [
            LvIconButton(
              icon: LvIcons.back,
              tooltip: l.fuelYesterday,
              color: c.inkSecondary,
              onPressed: onBack,
            ),
            // Pist §4.1: the date strip (7 cells, Track grammar); today outlined in ink, never volt.
            Expanded(child: _strip()),
            LvIconButton(
              icon: LvIcons.forward,
              tooltip: l.fuelToday,
              color: c.inkSecondary,
              onPressed: canGoForward ? onForward : null,
            ),
          ],
        ),
        const SizedBox(height: LevelSpace.s8),
        if (empty) ...[
          LvEmptyState(
            icon: LvIcons.fuel,
            // Brand (Pist R3): "Bugün kayıt yok" only for today; any other day is day-neutral.
            title: isoDate(day) == isoDate(DateTime.now())
                ? l.fuelEmptyTitle
                : l.fuelEmptyTitleOtherDay,
            body: l.fuelEmptyBody,
          ),
        ] else ...[
          // Pist R2-P1-1 (D-017, P-2 amended): Fuel never has a hero numeral. The day total is data size
          // (pist.stat, 34) under a pist.label kicker; minors get a plain Plex row with no emphasis.
          if (minor)
            Text(
              '$dayLabel · ${l.unitKcal(kcal)}',
              style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
            )
          else
            LvDayTotal(
              label: dayLabel,
              number: kcal,
              unit: l.unitKcal('').trim(),
            ),
          const SizedBox(height: LevelSpace.s20),
          LvMacroSplitBar(protein: p, carbs: cb, fat: f),
          const SizedBox(height: LevelSpace.s8),
          Text(
            l.fuelSplitNote,
            style: n.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: LevelSpace.s20),
          LvMacroLegend(protein: p, carbs: cb, fat: f),
        ],
        const SizedBox(height: LevelSpace.s8),
        LvDivider(height: 1, color: c.lineDefault),
      ],
    );
  }
}

/// LvMealGroup (v1.2 §4): header (name 18/700, total, ink "Ekle"), entries as a list group with the
/// macro caption, or a muted empty line. No card.
class _MealGroup extends StatelessWidget {
  const _MealGroup({
    required this.meal,
    required this.entries,
    required this.foods,
    required this.onAdd,
  });
  final String meal;
  final List<Map> entries;
  final Map foods;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final n = LevelNumerics.of(context);
    final t = Theme.of(context).textTheme;
    final nf = appDecimal(Localizations.localeOf(context).toLanguageTag());
    final total = entries.fold<num>(0, (s, e) => s + (e['kcal'] as num));
    String abbr(String Function(String) tpl) =>
        templateLabel(tpl).characters.first.toUpperCase();
    Widget sq(Color color) => Container(
      width: 6,
      height: 6,
      margin: const EdgeInsetsDirectional.only(end: 3),
      color: color,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pist §4.1: meal kicker ("KAHVALTI") + dashed rule; total and add trail.
        LvKicker(
          mealLabel(l, meal),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (entries.isNotEmpty)
                Text(
                  l.unitKcal(nf.format(total.round())),
                  style: n.inline.copyWith(color: c.inkSecondary),
                ),
              const SizedBox(width: 4),
              LvButton.text(
                key: Key('add_$meal'),
                compact: true,
                label: l.fuelAdd,
                icon: LvIcons.add,
                onPressed: onAdd,
              ),
            ],
          ),
        ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 4),
            child: Text(
              l.mealEmpty,
              style: t.bodyMedium!.copyWith(color: c.inkTertiary),
            ),
          )
        else
          LvListGroup(
            indent: 0,
            children: [
              for (final e in entries)
                MergeSemantics(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                logName(context, e, foods),
                                style: t.rowName,
                              ),
                              const SizedBox(height: 2),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (e['source'] == 'PHOTO_ESTIMATE')
                                    Text(
                                      '${l.fuelEstimateTag} · ',
                                      style: t.bodySmall,
                                    ),
                                  Text(
                                    '${nf.format((e['grams'] as num).round())} g · ',
                                    style: t.bodySmall,
                                  ),
                                  sq(c.macroProtein),
                                  Text(
                                    '${abbr((v) => l.macroProtein(v))} ${nf.format((e['protein'] as num).round())} · ',
                                    style: t.bodySmall,
                                  ),
                                  sq(c.macroCarbs),
                                  Text(
                                    '${abbr((v) => l.macroCarbs(v))} ${nf.format((e['carb'] as num).round())} · ',
                                    style: t.bodySmall,
                                  ),
                                  sq(c.macroFat),
                                  Text(
                                    '${abbr((v) => l.macroFat(v))} ${nf.format((e['fat'] as num).round())}',
                                    style: t.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Energy as the row's painted value, unit underneath (Pist §4.1).
                        LvRowValue(
                          number: bidi(
                            context,
                            nf.format((e['kcal'] as num).round()),
                          ),
                          unit: l.unitKcal('').trim(),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// S-410 search + S-412 portion, in one sheet.
class FoodSearchSheet extends ConsumerStatefulWidget {
  const FoodSearchSheet({required this.meal, required this.day, super.key});
  final String meal;
  final DateTime day;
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
      'local_date': isoDate(widget.day),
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
      final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.35;
      final servingLabel = Text(
        '${l.portionServing}: ${tr ? serving['label_tr'] : serving['label_en']}',
      );
      final servingControls = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LvStepButton(
            tooltip: '−',
            onPressed: () => setState(() => qty = (qty - 0.5).clamp(0.5, 20)),
            icon: const LvIcon(LvIcons.stepDown),
          ),
          Text(qty.toString(), style: LevelNumerics.of(context).row),
          LvStepButton(
            tooltip: '+',
            onPressed: () => setState(() => qty = (qty + 0.5).clamp(0.5, 20)),
            icon: const LvIcon(LvIcons.stepUp),
          ),
        ],
      );
      // Scrolls at large text sizes (AX5 overflowed by 590 px, Phase 5 sweep).
      return SingleChildScrollView(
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
            // Large text (>1.35×): serving label above the −/qty/+ controls so words never split (Phase 5 AX5).
            if (largeText) ...[
              servingLabel,
              servingControls,
            ] else
              Row(
                children: [
                  Expanded(child: servingLabel),
                  servingControls,
                ],
              ),
            const SizedBox(height: 8),
            Text(
              // LTR isolate: "94 kcal" must not reorder in RTL (DD-032, Phase 5 sweep).
              bidi(
                context,
                l.unitKcal(
                  ((picked!['kcal_100'] as num) * k).round().toString(),
                ),
              ),
              style: LevelNumerics.of(context).row,
            ),
            const SizedBox(height: 8),
            LvMacroLegend(
              protein: (picked!['protein_100'] as num) * k,
              carbs: (picked!['carb_100'] as num) * k,
              fat: (picked!['fat_100'] as num) * k,
            ),
            const SizedBox(height: 16),
            LvButton.neutral(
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
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
      child: Column(
        children: [
          LvTextField(
            key: const Key('foodSearch'),
            decoration: InputDecoration(
              prefixIcon: const LvIcon(LvIcons.search),
              hintText: l.foodSearchHint,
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
