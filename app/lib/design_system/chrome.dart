import 'package:flutter/material.dart';

import 'level_theme.dart';

/// Stock Material chrome behind design-system names (D-074 prep). Each class is today's Material widget
/// with the same parameters, so screens look identical; when the Founder picks a direction, the restyle
/// replaces these definitions only. Screens must not use the Material widgets directly (guard test).

class LvAppBar extends AppBar {
  LvAppBar({
    super.key,
    super.leading,
    super.automaticallyImplyLeading,
    super.title,
    super.actions,
    super.bottom,
    super.centerTitle,
  });
}

class LvTextField extends TextField {
  const LvTextField({
    super.key,
    super.controller,
    super.focusNode,
    super.decoration,
    super.keyboardType,
    super.textInputAction,
    super.textCapitalization,
    super.style,
    super.textAlign,
    super.autofocus,
    super.maxLines,
    super.minLines,
    super.maxLength,
    super.onChanged,
    super.onSubmitted,
    super.inputFormatters,
    super.enabled,
  });
}

class LvChoiceChip extends ChoiceChip {
  const LvChoiceChip({
    super.key,
    super.avatar,
    required super.label,
    super.labelStyle,
    super.onSelected,
    required super.selected,
    super.showCheckmark,
    super.tooltip,
  });
}

class LvFilterChip extends FilterChip {
  const LvFilterChip({
    super.key,
    super.avatar,
    required super.label,
    super.labelStyle,
    super.padding,
    super.selected,
    required super.onSelected,
    super.side,
    super.backgroundColor,
    super.selectedColor,
    super.checkmarkColor,
    super.showCheckmark,
    super.materialTapTargetSize,
  });
}

/// A tappable card or row area (ink ripple).
class LvTapArea extends InkWell {
  const LvTapArea({
    super.key,
    super.child,
    super.onTap,
    super.onLongPress,
    super.borderRadius,
  });
}

class LvDialog extends AlertDialog {
  const LvDialog({
    super.key,
    super.title,
    super.content,
    super.contentPadding,
    super.actions,
    super.actionsPadding,
    super.insetPadding,
    super.scrollable,
  });
}

class LvSnackBar extends SnackBar {
  const LvSnackBar({
    super.key,
    required super.content,
    super.action,
    super.duration,
  });
}

class LvCheckRow extends CheckboxListTile {
  const LvCheckRow({
    super.key,
    required super.value,
    required super.onChanged,
    super.title,
    super.subtitle,
    super.contentPadding,
  });
}

/// The −/+ buttons of a stepper.
class LvStepButton extends IconButton {
  const LvStepButton({
    super.key,
    required super.icon,
    required super.onPressed,
    super.tooltip,
  });
}

/// A plain text action (e.g. the account delete row).
class LvTextAction extends TextButton {
  const LvTextAction({
    super.key,
    required super.onPressed,
    super.style,
    required super.child,
  });
}

/// D-075 Pist tab bar: five lane cells divided by lane lines, each with a painted lane number. The active
/// lane gets a 3 px top edge and full-ink label. The edge is volt, except on the Fuel lane (index 3), where
/// volt is never used (FuelScope); there it is ink.
class LvNavBar extends StatelessWidget {
  const LvNavBar({
    super.key,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    required this.destinations,
  });
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final List<LvNavDestination> destinations;

  static const _fuelIndex = 3;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final cs = t.colorScheme;
    final line = t.dividerTheme.color ?? cs.outlineVariant;
    final muted = cs.onSurfaceVariant;
    return Material(
      color: t.scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: _Lane(
                    number: i + 1,
                    d: destinations[i],
                    on: i == selectedIndex,
                    edge: i == _fuelIndex ? cs.onSurface : cs.primary,
                    line: line,
                    muted: muted,
                    ink: cs.onSurface,
                    first: i == 0,
                    onTap: () => onDestinationSelected?.call(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Lane extends StatelessWidget {
  const _Lane({
    required this.number,
    required this.d,
    required this.on,
    required this.edge,
    required this.line,
    required this.muted,
    required this.ink,
    required this.first,
    required this.onTap,
  });
  final int number;
  final LvNavDestination d;
  final bool on, first;
  final Color edge, line, muted, ink;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = on ? ink : muted;
    final label = Theme.of(context).textTheme.labelMedium!.copyWith(
      color: fg,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
    );
    return Semantics(
      button: true,
      selected: on,
      label: d.label,
      child: InkResponse(
        onTap: onTap,
        highlightShape: BoxShape.rectangle,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: first ? BorderSide.none : BorderSide(color: line),
              top: BorderSide(color: on ? edge : line, width: on ? 3 : 1),
            ),
          ),
          child: ExcludeSemantics(
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 6,
                  top: 4,
                  child: Text(
                    '$number',
                    style: TextStyle(
                      fontFamily: 'BigShouldersDisplay',
                      fontVariations: const [FontVariation('wght', 800)],
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      height: 1,
                      // Governance: AA even for decorative text, so idle lanes use inkTertiary (6.04:1); this
                      // overrides Brand's laneNumberIdle (#666D68, 3.67:1).
                      color: on ? edge : LevelColors.of(context).inkTertiary,
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconTheme(
                          data: IconThemeData(color: fg, size: 22),
                          child: on ? (d.selectedIcon ?? d.icon) : d.icon,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          d.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: label,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One tab of [LvNavBar].
class LvNavDestination {
  const LvNavDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });
  final Widget icon;
  final Widget? selectedIcon;
  final String label;
}

class LvDivider extends Divider {
  const LvDivider({super.key, super.height, super.thickness, super.color});
}

class LvProgressBar extends LinearProgressIndicator {
  const LvProgressBar({
    super.key,
    super.value,
    super.backgroundColor,
    super.color,
    super.minHeight,
  });
}

class LvSpinner extends CircularProgressIndicator {
  const LvSpinner({super.key});
}

/// A bottom sheet (S-310 and the other sheets).
Future<T?> showLvSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool useSafeArea = false,
}) => showModalBottomSheet<T>(
  context: context,
  builder: builder,
  isScrollControlled: isScrollControlled,
  useSafeArea: useSafeArea,
  // Pist review R1 P2-2: on the root navigator, so the scrim covers the tab bar too.
  useRootNavigator: true,
  // Pist §3.2: slides up normally; under Reduce Motion it appears without the slide.
  sheetAnimationStyle: MediaQuery.of(context).disableAnimations
      ? AnimationStyle.noAnimation
      : null,
);

Future<T?> showLvDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showDialog<T>(context: context, builder: builder);
