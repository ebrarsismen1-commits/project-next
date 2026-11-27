import 'package:flutter/material.dart';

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

class LvNavBar extends NavigationBar {
  LvNavBar({
    super.key,
    super.selectedIndex,
    super.onDestinationSelected,
    required super.destinations,
  });
}

class LvNavDestination extends NavigationDestination {
  const LvNavDestination({
    super.key,
    required super.icon,
    super.selectedIcon,
    required super.label,
  });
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
);

Future<T?> showLvDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showDialog<T>(context: context, builder: builder);
