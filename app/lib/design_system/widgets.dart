import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
import 'level_theme.dart';

enum LvButtonKind { primary, tonal, outline, text, destructive }

/// Height 48, radius md. A disabled button must show a visible reason (spec §3.2).
class LvButton extends StatelessWidget {
  const LvButton._(
    this.kind, {
    required this.label,
    this.onPressed,
    this.disabledReason,
    this.loading = false,
    this.fullWidth = false,
    this.icon,
    super.key,
  }) : assert(
         onPressed != null || disabledReason != null || loading,
         'disabled buttons need a reason',
       );

  const LvButton.primary({
    required String label,
    VoidCallback? onPressed,
    String? disabledReason,
    bool loading = false,
    bool fullWidth = false,
    IconData? icon,
    Key? key,
  }) : this._(
         LvButtonKind.primary,
         label: label,
         onPressed: onPressed,
         disabledReason: disabledReason,
         loading: loading,
         fullWidth: fullWidth,
         icon: icon,
         key: key,
       );
  const LvButton.tonal({
    required String label,
    VoidCallback? onPressed,
    String? disabledReason,
    bool fullWidth = false,
    IconData? icon,
    Key? key,
  }) : this._(
         LvButtonKind.tonal,
         label: label,
         onPressed: onPressed,
         disabledReason: disabledReason,
         fullWidth: fullWidth,
         icon: icon,
         key: key,
       );
  const LvButton.outline({
    required String label,
    VoidCallback? onPressed,
    String? disabledReason,
    bool loading = false,
    bool fullWidth = false,
    IconData? icon,
    Key? key,
  }) : this._(
         LvButtonKind.outline,
         label: label,
         onPressed: onPressed,
         disabledReason: disabledReason,
         loading: loading,
         fullWidth: fullWidth,
         icon: icon,
         key: key,
       );
  const LvButton.text({
    required String label,
    VoidCallback? onPressed,
    bool fullWidth = false,
    Key? key,
  }) : this._(
         LvButtonKind.text,
         label: label,
         onPressed: onPressed,
         disabledReason: '',
         fullWidth: fullWidth,
         key: key,
       );
  const LvButton.destructive({
    required String label,
    VoidCallback? onPressed,
    bool loading = false,
    bool fullWidth = false,
    Key? key,
  }) : this._(
         LvButtonKind.destructive,
         label: label,
         onPressed: onPressed,
         disabledReason: '',
         loading: loading,
         fullWidth: fullWidth,
         key: key,
       );

  final LvButtonKind kind;
  final String label;
  final VoidCallback? onPressed;
  final String? disabledReason;
  final bool loading, fullWidth;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(LevelRadius.md),
    );
    const min = Size(88, 48);
    const pad = EdgeInsetsDirectional.symmetric(horizontal: LevelSpace.s16);
    final enabled = onPressed != null && !loading;
    final child = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: kind == LvButtonKind.primary
                  ? c.onBrandPrimary
                  : c.brandPrimary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: LevelSpace.s8),
              ],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );
    final Widget button = switch (kind) {
      LvButtonKind.primary => FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          minimumSize: min,
          padding: pad,
          shape: shape,
          backgroundColor: c.brandPrimary,
          foregroundColor: c.onBrandPrimary,
        ),
        child: child,
      ),
      LvButtonKind.tonal => FilledButton.tonal(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          minimumSize: min,
          padding: pad,
          shape: shape,
          backgroundColor: c.primaryContainer,
          foregroundColor: c.onPrimaryContainer,
        ),
        child: child,
      ),
      LvButtonKind.outline => OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          minimumSize: min,
          padding: pad,
          shape: shape,
          foregroundColor: c.inkPrimary,
          side: BorderSide(color: c.lineStrong),
        ),
        child: child,
      ),
      LvButtonKind.text => TextButton(
        onPressed: enabled ? onPressed : null,
        style: TextButton.styleFrom(
          minimumSize: min,
          padding: pad,
          shape: shape,
          foregroundColor: c.brandPrimary,
        ),
        child: child,
      ),
      LvButtonKind.destructive => FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          minimumSize: min,
          padding: pad,
          shape: shape,
          backgroundColor: c.error,
          foregroundColor: c.onError,
        ),
        child: child,
      ),
    };
    final showReason =
        onPressed == null && (disabledReason?.isNotEmpty ?? false) && !loading;
    return Semantics(
      label: loading ? '$label, ${AppLocalizations.of(context).loading}' : null,
      hint: showReason ? disabledReason : null,
      child: Column(
        crossAxisAlignment: fullWidth
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          button,
          if (showReason)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: LevelSpace.s4),
              child: Text(
                disabledReason!,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

class LvCard extends StatelessWidget {
  const LvCard({
    required this.child,
    this.onTap,
    this.semanticLabel,
    super.key,
  });
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final inner = Padding(
      padding: const EdgeInsetsDirectional.all(LevelSpace.s16),
      child: child,
    );
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LevelRadius.lg),
          side: BorderSide(color: c.lineDefault),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? inner
            : InkWell(
                onTap: onTap,
                child: Row(
                  children: [
                    Expanded(child: inner),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: LevelSpace.s12,
                      ),
                      child: Icon(
                        Icons.chevron_right,
                        color: c.inkTertiary,
                        textDirection: Directionality.of(context),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class LvSection extends StatelessWidget {
  const LvSection({
    required this.title,
    required this.children,
    this.actionLabel,
    this.onAction,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: LevelSpace.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              if (actionLabel != null)
                TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ),
          const SizedBox(height: LevelSpace.s8),
          ...children,
        ],
      ),
    );
  }
}

class LvListRow extends StatelessWidget {
  const LvListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.destructiveText = false,
    this.showChevron = true,
    super.key,
  });
  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final VoidCallback? onTap;
  final bool destructiveText, showChevron;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: LevelSpace.s12,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: LevelSpace.s12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.bodyLarge!.copyWith(
                        color: destructiveText ? c.error : c.inkPrimary,
                      ),
                    ),
                    if (subtitle != null) Text(subtitle!, style: t.bodySmall),
                  ],
                ),
              ),
              ?trailing,
              if (onTap != null && trailing == null && showChevron)
                Icon(
                  Icons.chevron_right,
                  color: c.inkTertiary,
                  textDirection: Directionality.of(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class LvToggleRow extends StatelessWidget {
  const LvToggleRow({
    required this.title,
    required this.value,
    this.subtitle,
    this.onChanged,
    super.key,
  });
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: LevelSpace.s8,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.bodyLarge),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}

class YearMonth {
  const YearMonth(this.year, this.month);
  final int year, month;
  String get iso =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
}

/// Two dropdowns with no initial value; the range never hints at 16 (spec §3.3).
class LvMonthYearPicker extends StatefulWidget {
  const LvMonthYearPicker({
    required this.onChanged,
    required this.monthNames,
    super.key,
  });
  final ValueChanged<YearMonth?> onChanged;
  final List<String> monthNames;

  @override
  State<LvMonthYearPicker> createState() => _LvMonthYearPickerState();
}

class _LvMonthYearPickerState extends State<LvMonthYearPicker> {
  int? month, year;

  void _emit() => widget.onChanged(
    month != null && year != null ? YearMonth(year!, month!) : null,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = DateTime.now();
    final years = [for (var y = now.year; y >= now.year - 120; y--) y];
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      floatingLabelBehavior: FloatingLabelBehavior.always,
    );
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            key: const Key('month'),
            initialValue: month,
            isExpanded: true,
            decoration: deco(l.ageGateMonth),
            items: [
              for (var m = 1; m <= 12; m++)
                DropdownMenuItem(
                  value: m,
                  child: Text(widget.monthNames[m - 1]),
                ),
            ],
            onChanged: (v) => setState(() {
              month = v;
              _emit();
            }),
          ),
        ),
        const SizedBox(width: LevelSpace.s12),
        Expanded(
          child: DropdownButtonFormField<int>(
            key: const Key('year'),
            initialValue: year,
            isExpanded: true,
            decoration: deco(l.ageGateYear),
            items: [
              for (final y in years)
                DropdownMenuItem(value: y, child: Text('$y')),
            ],
            onChanged: (v) => setState(() {
              year = v;
              _emit();
            }),
          ),
        ),
      ],
    );
  }
}

class LvPrivacyLine extends StatelessWidget {
  const LvPrivacyLine({super.key});
  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Row(
      children: [
        Icon(Icons.lock_outline, size: 16, color: c.inkSecondary),
        const SizedBox(width: LevelSpace.s8),
        Flexible(
          child: Text(
            AppLocalizations.of(context).fuelPrivacyLine,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

/// Segments by grams, 2 px gaps, no end line. Excluded from semantics: the legend carries values.
class LvMacroSplitBar extends StatelessWidget {
  const LvMacroSplitBar({
    required this.protein,
    required this.carbs,
    required this.fat,
    super.key,
  });
  final double protein, carbs, fat;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final total = protein + carbs + fat;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(LevelRadius.sm),
        child: SizedBox(
          height: 12,
          child: total <= 0
              ? ColoredBox(
                  color: c.surfaceSunken,
                  child: const SizedBox.expand(),
                )
              : Row(
                  children: [
                    for (final (v, color) in [
                      (protein, c.macroProtein),
                      (carbs, c.macroCarbs),
                      (fat, c.macroFat),
                    ])
                      if (v > 0)
                        Expanded(
                          flex: (v * 1000).round(),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 2),
                            child: ColoredBox(
                              color: color,
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                  ],
                ),
        ),
      ),
    );
  }
}

class LvMacroLegend extends StatelessWidget {
  const LvMacroLegend({
    required this.protein,
    required this.carbs,
    required this.fat,
    super.key,
  });
  final double protein, carbs, fat;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final l = AppLocalizations.of(context);
    Widget item(Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: LevelSpace.s4),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall!
              .copyWith(color: c.inkPrimary),
        ),
      ],
    );
    String g(double v) => v.round().toString();
    return Wrap(
      spacing: LevelSpace.s16,
      runSpacing: LevelSpace.s4,
      children: [
        item(c.macroProtein, l.macroProtein(g(protein))),
        item(c.macroCarbs, l.macroCarbs(g(carbs))),
        item(c.macroFat, l.macroFat(g(fat))),
      ],
    );
  }
}

class DayValue {
  const DayValue(this.label, this.semantic, this.value);
  final String label, semantic;
  final double value;
}

/// 7 neutral columns; never par or green. Zero days show a 2 px stub.
class LvWeekSummary extends StatelessWidget {
  const LvWeekSummary({
    required this.days,
    required this.totalLabel,
    this.compact = false,
    super.key,
  });
  final List<DayValue> days;
  final String totalLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final maxV = days.fold<double>(0, (m, d) => d.value > m ? d.value : m);
    final h = compact ? 56.0 : 96.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: h + 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final d in days)
                Expanded(
                  child: Semantics(
                    label: d.semantic,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          margin: const EdgeInsetsDirectional.symmetric(
                            horizontal: 4,
                          ),
                          height: maxV <= 0 || d.value <= 0
                              ? 2
                              : (d.value / maxV) * h,
                          decoration: BoxDecoration(
                            color: c.inkSecondary,
                            borderRadius: BorderRadius.circular(LevelRadius.xs),
                          ),
                        ),
                        const SizedBox(height: 4),
                        ExcludeSemantics(
                          child: Text(
                            d.label,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: LevelSpace.s8),
        Text(totalLabel, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class LvEmptyState extends StatelessWidget {
  const LvEmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    super.key,
  });
  final IconData icon;
  final String title, body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: c.inkSecondary),
          const SizedBox(height: LevelSpace.s12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: LevelSpace.s8),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: c.inkSecondary),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: LevelSpace.s16),
            LvButton.tonal(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

/// Neutral full-screen notice; optional legal slot shows the approved text verbatim.
class LvNeutralNotice extends StatelessWidget {
  const LvNeutralNotice({
    required this.title,
    required this.body,
    this.icon = Icons.info_outline,
    this.primary,
    this.secondary,
    super.key,
  });
  final String title, body;
  final IconData icon;
  final Widget? primary, secondary;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Icon(icon, size: 48, color: c.inkSecondary),
            const SizedBox(height: LevelSpace.s16),
            Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            const SizedBox(height: LevelSpace.s8),
            Text(
              body,
              style: Theme.of(context).textTheme.bodyLarge!
                  .copyWith(color: c.inkSecondary),
            ),
            const Spacer(),
            ?primary,
            if (secondary != null) ...[
              const SizedBox(height: LevelSpace.s8),
              secondary!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Visible stand-in for counsel-approved legal text (D-053/D-054). Never our own words.
class LvLegalSlot extends StatelessWidget {
  const LvLegalSlot({super.key});
  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.all(LevelSpace.s12),
      decoration: BoxDecoration(
        color: c.surfaceSunken,
        border: Border.all(color: c.lineStrong),
        borderRadius: BorderRadius.circular(LevelRadius.md),
      ),
      child: Text(
        AppLocalizations.of(context).legalTextPending,
        style: Theme.of(context).textTheme.bodyMedium!
            .copyWith(fontStyle: FontStyle.italic),
      ),
    );
  }
}

class LvTimelineStep {
  const LvTimelineStep(this.title, this.body);
  final String title, body;
}

class LvTimeline extends StatelessWidget {
  const LvTimeline({required this.steps, super.key});
  final List<LvTimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsetsDirectional.only(top: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.lineStrong, width: 2),
                      ),
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(width: 2, color: c.lineDefault),
                      ),
                  ],
                ),
                const SizedBox(width: LevelSpace.s12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: LevelSpace.s16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          steps[i].body,
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(color: c.inkSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class LvStatTile extends StatelessWidget {
  const LvStatTile({required this.label, required this.value, super.key});
  final String label, value;
  @override
  Widget build(BuildContext context) {
    return LvCard(
      semanticLabel: '$label, $value',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: LevelNumerics.of(context).row),
            const SizedBox(height: LevelSpace.s4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class LvBanner extends StatelessWidget {
  const LvBanner.error({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.all(LevelSpace.s12),
        decoration: BoxDecoration(
          color: c.errorContainer,
          borderRadius: BorderRadius.circular(LevelRadius.md),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(message, style: TextStyle(color: c.onErrorContainer)),
            ),
            if (actionLabel != null)
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
  }
}
