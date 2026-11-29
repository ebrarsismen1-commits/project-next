// D-084 photo meal analysis (T-14): source sheet → native picker (EXIF stripped, ≤1024 px JPEG) → review.
// Nothing is logged until the user confirms; Cancel logs nothing. Fuel only, volt-free (D-064), and every item is
// labelled as an estimate with its confidence (D-084 rule 6).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../core/meal_photo.dart';
import '../design_system/level_theme.dart';
import '../design_system/widgets.dart';
import '../l10n/gen/app_localizations.dart';
import 'consent_sheets.dart';
import 'fuel.dart' show mealLabel;

/// The whole flow from S-400. True when logs were added.
Future<bool> startPhotoAdd(
  BuildContext context,
  WidgetRef ref, {
  required String meal,
  required DateTime day,
}) async {
  final l = AppLocalizations.of(context);
  if (!await hasConsent(ref, 'SENSITIVE_DATA_PROCESSING')) {
    if (!context.mounted || !await showFuelConsent(context)) return false;
    await grantConsents(ref, ['SENSITIVE_DATA_PROCESSING']);
  }
  if (!await hasConsent(ref, 'MEAL_PHOTO_ANALYSIS')) {
    if (!context.mounted || !await showMealPhotoConsent(context)) return false;
    await grantConsents(ref, ['MEAL_PHOTO_ANALYSIS']);
  }
  if (!context.mounted) return false;
  final source = await showLvSheet<MealPhotoSource>(
    context: context,
    useSafeArea: true,
    builder: (ctx) => FuelScope(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
        child: LvListGroup(
          children: [
            LvListRow(
              key: const Key('photoCamera'),
              leading: const LvIcon(LvIcons.camera),
              title: l.photoSourceCamera,
              onTap: () => Navigator.pop(ctx, MealPhotoSource.camera),
            ),
            LvListRow(
              key: const Key('photoLibrary'),
              leading: const LvIcon(LvIcons.photoLibrary),
              title: l.photoSourceLibrary,
              onTap: () => Navigator.pop(ctx, MealPhotoSource.library),
            ),
          ],
        ),
      ),
    ),
  );
  if (source == null || !context.mounted) return false;
  final Uint8List? jpeg;
  try {
    jpeg = await ref.read(mealPhotoPickerProvider).pick(source);
  } on PlatformException catch (e) {
    if (context.mounted && e.code == 'camera_unavailable') {
      ScaffoldMessenger.of(context)
          .showSnackBar(LvSnackBar(content: Text(l.photoCameraUnavailable)));
    }
    return false;
  }
  if (jpeg == null || !context.mounted) return false;
  final photo = jpeg;
  final added = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => PhotoReviewScreen(jpeg: photo, meal: meal, day: day),
    ),
  );
  return added == true;
}

/// Review: editable name and grams, remove, one confirm. The photo is uploaded once, never kept.
class PhotoReviewScreen extends ConsumerStatefulWidget {
  const PhotoReviewScreen({
    required this.jpeg,
    required this.meal,
    required this.day,
    super.key,
  });
  final Uint8List jpeg;
  final String meal;
  final DateTime day;
  @override
  ConsumerState<PhotoReviewScreen> createState() => _PhotoReviewScreenState();
}

class _PhotoReviewScreenState extends ConsumerState<PhotoReviewScreen> {
  List<PhotoCandidate>? items;
  String? errorCode;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _analyze();
  }

  Future<void> _analyze() async {
    setState(() {
      items = null;
      errorCode = null;
    });
    try {
      final r = await analyzeMealPhoto(ref.read(apiProvider), widget.jpeg);
      if (mounted) setState(() => items = r);
    } on ApiError catch (e) {
      if (mounted) setState(() => errorCode = e.code);
    } catch (_) {
      if (mounted) setState(() => errorCode = 'network_error');
    }
  }

  Future<void> _confirm() async {
    setState(() => saving = true);
    final api = ref.read(apiProvider);
    try {
      for (final c in items!) {
        await api.post(
          '/fuel/logs',
          c.logBody(isoDate(widget.day), widget.meal),
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) setState(() => saving = false);
    }
  }

  void _cancel() => Navigator.of(context).pop(false);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final list = items;
    final limit = errorCode == 'daily_limit_reached';
    final canConfirm =
        !saving &&
        list != null &&
        list.isNotEmpty &&
        list.every((c) => c.valid);
    return FuelScope(
      child: Scaffold(
        appBar: LvAppBar(
          automaticallyImplyLeading: false,
          title: Text(l.photoReviewTitle),
          actions: [
            LvIconButton(
              icon: LvIcons.close,
              tooltip: l.actionCancel,
              onPressed: _cancel,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.all(LevelSpace.gutter),
                  children: [
                    if (errorCode != null)
                      LvBanner.error(
                        message: limit ? l.photoLimitReached : l.errorBody,
                        actionLabel: limit ? null : l.actionRetry,
                        onAction: limit ? null : _analyze,
                      )
                    else if (list == null) ...[
                      Text(l.photoAnalyzing, style: t.bodyLarge),
                      const SizedBox(height: LevelSpace.s12),
                      const LvSkeleton(rows: 3),
                    ] else ...[
                      Text(l.photoReviewBody, style: t.bodyMedium),
                      const SizedBox(height: LevelSpace.s16),
                      if (list.isEmpty)
                        Text(l.photoNothingFound, style: t.bodyLarge),
                      for (final c in list)
                        _CandidateRow(
                          key: ObjectKey(c),
                          c: c,
                          onChanged: () => setState(() {}),
                          onRemove: () => setState(() => list.remove(c)),
                        ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  LevelSpace.gutter,
                  LevelSpace.s8,
                  LevelSpace.gutter,
                  LevelSpace.s8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LvButton.neutral(
                      key: const Key('photoConfirm'),
                      label: l.photoConfirm(mealLabel(l, widget.meal)),
                      fullWidth: true,
                      loading: saving,
                      onPressed: canConfirm ? _confirm : null,
                      disabledReason: switch (list) {
                        null when errorCode == null => l.photoAnalyzing,
                        null => limit ? l.photoLimitReached : l.errorBody,
                        [] => l.photoNoItems,
                        _ => l.photoItemInvalid,
                      },
                    ),
                    const SizedBox(height: LevelSpace.s4),
                    LvButton.text(
                      key: const Key('photoCancel'),
                      label: l.actionCancel,
                      fullWidth: true,
                      onPressed: _cancel,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CandidateRow extends StatefulWidget {
  const _CandidateRow({
    required this.c,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });
  final PhotoCandidate c;
  final VoidCallback onChanged, onRemove;
  @override
  State<_CandidateRow> createState() => _CandidateRowState();
}

class _CandidateRowState extends State<_CandidateRow> {
  late final name = TextEditingController(text: widget.c.name);
  late final grams = TextEditingController(
    text: widget.c.grams.round().toString(),
  );
  late final label =
      widget.c.name; // the remove button keeps the suggested name

  @override
  void dispose() {
    name.dispose();
    grams.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final loc = Localizations.localeOf(context).toLanguageTag();
    final pct = appPercent(loc).format(widget.c.confidence);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: LevelSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.photoEstimateConfidence(bidi(context, pct)),
                  style: t.bodySmall!.copyWith(color: c.inkSecondary),
                ),
              ),
              LvIconButton(
                key: Key('photoRemove_$label'),
                icon: LvIcons.close,
                tooltip: l.photoRemoveItem(label),
                color: c.inkSecondary,
                onPressed: widget.onRemove,
              ),
            ],
          ),
          LvTextField(
            key: Key('photoName_$label'),
            controller: name,
            decoration: InputDecoration(labelText: l.photoItemName),
            maxLength: 80,
            onChanged: (v) {
              widget.c.name = v;
              widget.onChanged();
            },
          ),
          const SizedBox(height: LevelSpace.s8),
          LvTextField(
            key: Key('photoGrams_$label'),
            controller: grams,
            decoration: InputDecoration(labelText: l.photoItemGrams),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) {
              widget.c.grams = double.tryParse(v) ?? 0;
              widget.onChanged();
            },
          ),
        ],
      ),
    );
  }
}
