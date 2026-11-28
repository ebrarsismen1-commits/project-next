import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';

import '../l10n/gen/app_localizations.dart';
import 'icons.dart';
import 'level_components.dart';
import 'tokens.g.dart';
import 'level_theme.dart';

export 'chrome.dart';
export 'icons.dart';
export 'level_components.dart';
export 'pist_components.dart';
export 'record_components.dart';

enum LvButtonKind { primary, neutral, tonal, outline, text, destructive }

/// Pill, 52 high (REDESIGN_V1_2 §4). A disabled button shows a visible reason (spec §3.2).
/// Inside Fuel use `LvButton.neutral` (volt never appears there; FuelScope also enforces it).
class LvButton extends StatelessWidget {
  const LvButton._(
    this.kind, {
    required this.label,
    this.onPressed,
    this.disabledReason,
    this.loading = false,
    this.fullWidth = false,
    this.compact = false,
    this.tall = false,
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
    bool compact = false,

    /// 64 pt: the one primary action of a full-screen moment (S-320 Start, GPS_RECORDING §1).
    bool tall = false,
    LvIconData? icon,
    Key? key,
  }) : this._(
         LvButtonKind.primary,
         label: label,
         onPressed: onPressed,
         disabledReason: disabledReason,
         loading: loading,
         fullWidth: fullWidth,
         compact: compact,
         tall: tall,
         icon: icon,
         key: key,
       );
  const LvButton.neutral({
    required String label,
    VoidCallback? onPressed,
    String? disabledReason,
    bool loading = false,
    bool fullWidth = false,
    bool compact = false,
    LvIconData? icon,
    Key? key,
  }) : this._(
         LvButtonKind.neutral,
         label: label,
         onPressed: onPressed,
         disabledReason: disabledReason,
         loading: loading,
         fullWidth: fullWidth,
         compact: compact,
         icon: icon,
         key: key,
       );
  const LvButton.tonal({
    required String label,
    VoidCallback? onPressed,
    String? disabledReason,
    bool fullWidth = false,
    LvIconData? icon,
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
    LvIconData? icon,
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
    bool compact = false,
    LvIconData? icon,
    Key? key,
  }) : this._(
         LvButtonKind.text,
         label: label,
         onPressed: onPressed,
         disabledReason: '',
         fullWidth: fullWidth,
         compact: compact,
         icon: icon,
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
  final bool loading, fullWidth, compact, tall;
  final LvIconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final enabled = onPressed != null && !loading;
    // D-075 Pist §3.1: every button is a pill. Secondary is an ink outline, tertiary an underlined ink
    // link, destructive an error outline (never filled red). Primary is volt; FuelScope makes it ink.
    final (Color bg, Color fg, BorderSide? side) = switch (kind) {
      LvButtonKind.primary => (c.brandPrimary, c.onBrandPrimary, null),
      LvButtonKind.neutral => (c.actionNeutral, c.onActionNeutral, null),
      LvButtonKind.tonal => (c.actionTonal, c.onActionTonal, null),
      LvButtonKind.outline => (
        Colors.transparent,
        c.inkPrimary,
        BorderSide(color: c.inkPrimary, width: 1.5),
      ),
      LvButtonKind.text => (Colors.transparent, c.inkPrimary, null),
      LvButtonKind.destructive => (
        Colors.transparent,
        c.error,
        BorderSide(color: c.error, width: 1.5),
      ),
    };
    final small = compact || kind == LvButtonKind.text;
    final height = small ? 44.0 : (tall ? 64.0 : 52.0);
    final labelStyle = t.labelLarge!.copyWith(
      fontSize: small ? 15 : 17,
      fontWeight: FontWeight.w600,
      color: fg,
      decoration: kind == LvButtonKind.text ? TextDecoration.underline : null,
      decorationColor: fg,
      decorationThickness: 1.5,
    );
    final child = loading
        ? _LoadingSquares(color: fg)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                LvIcon(icon!, size: 20, color: fg),
                const SizedBox(width: LevelSpace.s8),
              ],
              // AX5: the label wraps; the pill grows (min 52) and stays a pill.
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: labelStyle,
                ),
              ),
            ],
          );
    final button = Opacity(
      opacity: enabled || loading ? 1 : 0.38,
      child: _Pressable(
        enabled: enabled,
        child: TextButton(
          onPressed: enabled ? onPressed : null,
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(bg),
            foregroundColor: WidgetStatePropertyAll(fg),
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            minimumSize: WidgetStatePropertyAll(Size(small ? 64 : 88, height)),
            tapTargetSize: small
                ? MaterialTapTargetSize.padded
                : MaterialTapTargetSize.shrinkWrap,
            padding: WidgetStatePropertyAll(
              EdgeInsetsDirectional.symmetric(
                horizontal: kind == LvButtonKind.text ? 8 : 24,
                vertical: 10,
              ),
            ),
            // Focus: 2 px focus ring (keyboard / switch control).
            shape: WidgetStateProperty.resolveWith(
              (states) => StadiumBorder(
                side: states.contains(WidgetState.focused)
                    ? BorderSide(color: c.focus, width: 2)
                    : side ?? BorderSide.none,
              ),
            ),
            textStyle: WidgetStatePropertyAll(labelStyle),
          ),
          child: child,
        ),
      ),
    );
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
                style: t.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

/// Pist §3.1 pressed state: opacity 0.85 and scale 0.98 over motion.duration.fast.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.enabled, required this.child});
  final bool enabled;
  final Widget child;
  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (widget.enabled && v != _down) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedOpacity(
        opacity: _down ? 0.85 : 1,
        duration: LevelMotion.fast,
        child: AnimatedScale(
          scale: _down && !reduce ? 0.98 : 1,
          duration: LevelMotion.fast,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Pist §3.1 loading: three 4 px squares pulsing in sequence; static under Reduce Motion.
class _LoadingSquares extends StatefulWidget {
  const _LoadingSquares({required this.color});
  final Color color;
  @override
  State<_LoadingSquares> createState() => _LoadingSquaresState();
}

class _LoadingSquaresState extends State<_LoadingSquares>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Opacity(
                opacity: _c.isAnimating
                    ? 0.35 +
                          0.65 * (1 - ((_c.value * 3 - i) % 3).clamp(0.0, 1.0))
                    : 1,
                child: SizedBox.square(
                  dimension: 4,
                  child: ColoredBox(color: widget.color),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Raised unit for things that are interactive as a whole (previews, notices).
/// v1.2 has no content cards: screens group with `LvSection` + `LvListGroup` instead.
class LvCard extends StatelessWidget {
  const LvCard({
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsetsDirectional.all(LevelSpace.s16),
    super.key,
  });
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final inner = Padding(padding: padding, child: child);
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: Material(
        color: c.isDark ? c.surfaceRaised : c.surfaceSunken,
        borderRadius: BorderRadius.circular(LevelRadius.md),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? inner : InkWell(onTap: onTap, child: inner),
      ),
    );
  }
}

/// Section: sentence-case `label` + optional trailing link, 32 above, 12 below. No card (v1.2 §4).
class LvSection extends StatelessWidget {
  const LvSection({
    required this.title,
    required this.children,
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.top = LevelSpace.s32,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: top),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 24),
            child: Row(
              children: [
                // Pist P-3: painted kicker — uppercase (locale-aware), +0.14em, ink.tertiary.
                Expanded(
                  child: Semantics(
                    header: true,
                    label: title,
                    child: ExcludeSemantics(
                      child: Text(
                        upperFor(Localizations.localeOf(context), title),
                        style: pistStyle(
                          LevelTypePist.label,
                          color: LevelColors.of(context).inkTertiary,
                        ),
                      ),
                    ),
                  ),
                ),
                if (trailing != null) Flexible(child: trailing!),
                if (actionLabel != null)
                  LvButton.text(
                    label: actionLabel!,
                    compact: true,
                    onPressed: onAction,
                  ),
              ],
            ),
          ),
          const SizedBox(height: LevelSpace.s12),
          ...children,
        ],
      ),
    );
  }
}

/// Rows on `bg` separated by hairlines; no outer border, no fill (v1.2 §4).
class LvListGroup extends StatelessWidget {
  const LvListGroup({required this.children, this.indent = 44, super.key});
  final List<Widget> children;

  /// Divider start inset: 52 aligns with the text after a 40 px tile.
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Divider(height: 1, indent: indent),
          children[i],
        ],
      ],
    );
  }
}

/// List row: 56 min, 12 vertical padding, optional leading tile and chevron (v1.2 §4).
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
    // AX5 (Phase 5 sweep): a text value beside the title squeezed it to one word per line. Above 1.35×
    // a Text trailing moves under the title; interactive trailings (switches, buttons) stay beside it.
    final stackTrailing =
        trailing is Text && MediaQuery.textScalerOf(context).scale(1) > 1.35;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: LevelSpace.s12,
          ),
          child: Row(
            crossAxisAlignment: leadAlign(context),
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
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: destructiveText ? c.error : c.inkPrimary,
                      ),
                    ),
                    if (subtitle != null) Text(subtitle!, style: t.bodySmall),
                    if (stackTrailing) trailing!,
                  ],
                ),
              ),
              if (!stackTrailing) ?trailing,
              if (onTap != null && trailing == null && showChevron)
                LvIcon(
                  LvIcons.forward,
                  size: 24 * iconScale(context),
                  color: c.inkTertiary,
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
          // AX5 (Brand A11Y sweep): beside a switch, long words ("Antrenmanlar") broke mid-word. Above
          // 1.35× the switch moves under the text so the label gets the full width.
          child: Builder(
            builder: (context) {
              final text = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodyLarge),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              );
              final toggle = Switch(value: value, onChanged: onChanged);
              if (MediaQuery.textScalerOf(context).scale(1) > 1.35) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [text, toggle],
                );
              }
              return Row(
                children: [
                  Expanded(child: text),
                  toggle,
                ],
              );
            },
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
    // P2-6 / v1.2 LvTextField: the label sits above the field (sentence-case `label`), not in the notch.
    const deco = InputDecoration();
    Widget labelled(String label, Widget field) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: LevelNumerics.of(context).label),
        const SizedBox(height: LevelSpace.s8),
        field,
      ],
    );
    final monthField = labelled(
      l.ageGateMonth,
      DropdownButtonFormField<int>(
        key: const Key('month'),
        initialValue: month,
        isExpanded: true,
        decoration: deco,
        items: [
          for (var m = 1; m <= 12; m++)
            DropdownMenuItem(value: m, child: Text(widget.monthNames[m - 1])),
        ],
        onChanged: (v) => setState(() {
          month = v;
          _emit();
        }),
      ),
    );
    final yearField = labelled(
      l.ageGateYear,
      DropdownButtonFormField<int>(
        key: const Key('year'),
        initialValue: year,
        isExpanded: true,
        decoration: deco,
        items: [
          for (final y in years) DropdownMenuItem(value: y, child: Text('$y')),
        ],
        onChanged: (v) => setState(() {
          year = v;
          _emit();
        }),
      ),
    );
    // AX5 (Brand A11Y sweep): side by side, month names broke mid-word in the half-width menu. Above 1.35×
    // the two pickers stack at full width.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.35) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          monthField,
          const SizedBox(height: LevelSpace.s16),
          yearField,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: monthField),
        const SizedBox(width: LevelSpace.s12),
        Expanded(child: yearField),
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
      crossAxisAlignment: leadAlign(context),
      children: [
        LvIcon(
          LvIcons.private,
          size: 16 * iconScale(context),
          color: c.inkSecondary,
        ),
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

/// Segments by grams, 3 px gaps, radius 4 at the ends, no end line (DD-030; v1.2 §4: 12 px).
/// Excluded from semantics: the legend carries the values.
class LvMacroSplitBar extends StatelessWidget {
  const LvMacroSplitBar({
    required this.protein,
    required this.carbs,
    required this.fat,
    this.height =
        8, // Pist §4.1: one full-width categorical bar, 8 tall, no end mark
    super.key,
  });
  final double protein, carbs, fat;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final total = protein + carbs + fat;
    final segs = [
      for (final (v, color) in [
        (protein, c.macroProtein),
        (carbs, c.macroCarbs),
        (fat, c.macroFat),
      ])
        if (v > 0) (v, color),
    ];
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(LevelRadius.sm),
        child: SizedBox(
          height: height,
          child: total <= 0
              ? ColoredBox(
                  color: c.surfaceSunken,
                  child: const SizedBox.expand(),
                )
              : Row(
                  children: [
                    for (var i = 0; i < segs.length; i++)
                      Expanded(
                        flex: (segs[i].$1 * 1000).round(),
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: i < segs.length - 1 ? 3 : 0,
                          ),
                          child: ColoredBox(
                            color: segs[i].$2,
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

/// 3-column legend: colour square + macro name, then grams + "g" (§4.3). Stacks above 1.35× text.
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
    final n = LevelNumerics.of(context);
    final nf = appDecimal(Localizations.localeOf(context).toLanguageTag());
    final stack = MediaQuery.textScalerOf(context).scale(10) > 13.5;
    Widget item(Color color, String Function(String) template, double v) {
      final g = nf.format(v.round());
      return Semantics(
        container: true,
        label: template(g),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(LevelRadius.xs),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(templateLabel(template), style: n.label),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: g,
                      style: n.row.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: '\u2009${templateUnit(template)}',
                      style: n.unit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final items = [
      item(c.macroProtein, (v) => l.macroProtein(v), protein),
      item(c.macroCarbs, (v) => l.macroCarbs(v), carbs),
      item(c.macroFat, (v) => l.macroFat(v), fat),
    ];
    if (stack) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final i in items)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 8),
              child: i,
            ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final i in items) Expanded(child: i)],
    );
  }
}

/// 64 px icon circle, title 20/700, body 15 `ink.secondary`, one button; max width 300 (v1.2 §4).
class LvEmptyState extends StatelessWidget {
  const LvEmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.neutralAction = false,
    this.tonalAction = false,
    super.key,
  });
  final LvIconData icon;
  final String title, body;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Secondary empty state next to a primary elsewhere on screen: one volt pill per view (R5-1).
  final bool tonalAction;

  /// Fuel uses the neutral action (volt never appears there).
  final bool neutralAction;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: LevelSpace.s24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pist §4.5: one bare 48 pt icon in ink.tertiary; no tile, no illustration.
              LvIcon(icon, size: 48, color: c.inkTertiary),
              const SizedBox(height: LevelSpace.s16),
              Text(
                title,
                style: t.titleLarge!.copyWith(fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: LevelSpace.s8),
              Text(
                body,
                style: t.bodyMedium!.copyWith(
                  color: c.inkSecondary,
                  fontSize: 15,
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null) ...[
                const SizedBox(height: LevelSpace.s20),
                neutralAction
                    ? LvButton.neutral(label: actionLabel!, onPressed: onAction)
                    : tonalAction
                    ? LvButton.tonal(label: actionLabel!, onPressed: onAction)
                    : LvButton.primary(
                        label: actionLabel!,
                        onPressed: onAction,
                      ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Neutral full-screen notice; optional legal slot shows the approved text verbatim.
class LvNeutralNotice extends StatelessWidget {
  const LvNeutralNotice({
    required this.title,
    required this.body,
    this.icon = LvIcons.info,
    this.primary,
    this.secondary,
    super.key,
  });
  final String title, body;
  final LvIconData icon;
  final Widget? primary, secondary;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    // AX5 (Brand A11Y sweep): centred while it fits, scrolls when it doesn't; buttons stay pinned below.
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(LevelSpace.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LvIcon(icon, size: 48, color: c.inkSecondary),
                        const SizedBox(height: LevelSpace.s16),
                        Semantics(
                          header: true,
                          child: LvFitTitle(
                            title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(height: LevelSpace.s8),
                        // Body clamps at the title's 1.6× cap so the title is never smaller (Brand sweep, AX5).
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.6,
                          child: Text(
                            body,
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(color: c.inkSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: LevelSpace.s12),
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
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 10,
                  child: Column(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsetsDirectional.only(top: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.inkSecondary,
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(width: 1, color: c.lineDefault),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: LevelSpace.s16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: LevelSpace.s20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].title,
                          style: t.titleMedium!.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          steps[i].body,
                          style: t.bodyMedium!.copyWith(color: c.inkSecondary),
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

enum LvBannerKind { info, error, sync, success }

/// Pist §3.5 banner: a strip, not a box — 3 px leading edge bar, 20 pt icon, Plex 15 text, lane lines above
/// and below. Never amber (par only), never volt (not "you"). Announced (live region); errors stay until fixed.
class LvBanner extends StatelessWidget {
  const LvBanner.info({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : kind = LvBannerKind.info;
  const LvBanner.error({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : kind = LvBannerKind.error;
  const LvBanner.sync({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : kind = LvBannerKind.sync;
  const LvBanner.success({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : kind = LvBannerKind.success;
  final LvBannerKind kind;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    final (Color edge, LvIconData icon) = switch (kind) {
      LvBannerKind.info => (c.inkSecondary, LvIcons.info),
      LvBannerKind.error => (c.error, LvIcons.errorOutline),
      LvBannerKind.sync => (c.inkSecondary, LvIcons.syncOff),
      LvBannerKind.success => (c.inkPrimary, LvIcons.checkCircle),
    };
    final big = MediaQuery.textScalerOf(context).scale(1) > 1.35;
    final text = Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium!
          .copyWith(fontSize: 15, color: c.inkPrimary),
    );
    final action = actionLabel == null
        ? null
        : LvButton.text(label: actionLabel!, onPressed: onAction);
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bg,
          border: Border.symmetric(horizontal: BorderSide(color: p.laneLine)),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 3, child: ColoredBox(color: edge)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LvIcon(icon, size: 20, color: edge),
                          const SizedBox(width: LevelSpace.s8),
                          Expanded(child: text),
                          if (action != null && !big) action,
                        ],
                      ),
                      // AX3+: the action moves below the text.
                      if (action != null && big)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 28),
                          child: action,
                        ),
                    ],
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

/// A screen title that follows Dynamic Type up to [maxScale] but never splits a word: the scale drops just
/// enough for the longest word to fit the width (Brand A11Y sweep: "Antrenmanla/rın" at AX5).
class LvFitTitle extends StatelessWidget {
  const LvFitTitle(
    this.text, {
    required this.style,
    this.maxScale = 1.6,
    super.key,
  });
  final String text;
  final TextStyle? style;
  final double maxScale;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        var scale = math.min(
          MediaQuery.textScalerOf(context).scale(1),
          maxScale,
        );
        final direction = Directionality.of(context);
        var longest = 0.0;
        for (final word in text.split(RegExp(r'\s+'))) {
          final tp = TextPainter(
            text: TextSpan(text: word, style: style),
            textDirection: direction,
            textScaler: TextScaler.noScaling,
          )..layout();
          longest = math.max(longest, tp.width);
        }
        if (longest > 0 && box.maxWidth.isFinite) {
          scale = math.min(
            scale,
            box.maxWidth * 0.95 / longest,
          ); // 5 % margin: glyph metrics vs layout
        }
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(math.max(scale, 0.8))),
          child: Text(text, style: style),
        );
      },
    );
  }
}
