import 'package:material_ui/material_ui.dart' as material;

import '../../components/buttons/icon_button_theme.dart';
import '../../extensions/neutral_icon_theme.dart';

/// Material icon actions with a compact plain glyph, card fill, or outlined card.
class IconButton extends material.IconButton {
  const IconButton({
    super.key,
    super.iconSize,
    super.visualDensity,
    super.padding,
    super.alignment,
    super.splashRadius,
    super.color,
    super.focusColor,
    super.hoverColor,
    super.highlightColor,
    super.splashColor,
    super.disabledColor,
    required super.onPressed,
    super.onHover,
    super.onLongPress,
    super.mouseCursor,
    super.focusNode,
    super.autofocus,
    super.tooltip,
    super.enableFeedback,
    super.constraints,
    super.style,
    super.isSelected,
    super.selectedIcon,
    super.statesController,
    required super.icon,
  }) : _kind = _IconKind.plain;

  const IconButton.filled({
    super.key,
    super.iconSize,
    super.visualDensity,
    super.padding,
    super.alignment,
    super.splashRadius,
    super.color,
    super.focusColor,
    super.hoverColor,
    super.highlightColor,
    super.splashColor,
    super.disabledColor,
    required super.onPressed,
    super.onHover,
    super.onLongPress,
    super.mouseCursor,
    super.focusNode,
    super.autofocus,
    super.tooltip,
    super.enableFeedback,
    super.constraints,
    super.style,
    super.isSelected,
    super.selectedIcon,
    super.statesController,
    required super.icon,
  }) : _kind = _IconKind.filled,
       super.filled();

  const IconButton.filledTonal({
    super.key,
    super.iconSize,
    super.visualDensity,
    super.padding,
    super.alignment,
    super.splashRadius,
    super.color,
    super.focusColor,
    super.hoverColor,
    super.highlightColor,
    super.splashColor,
    super.disabledColor,
    required super.onPressed,
    super.onHover,
    super.onLongPress,
    super.mouseCursor,
    super.focusNode,
    super.autofocus,
    super.tooltip,
    super.enableFeedback,
    super.constraints,
    super.style,
    super.isSelected,
    super.selectedIcon,
    super.statesController,
    required super.icon,
  }) : _kind = _IconKind.tonal,
       super.filledTonal();

  const IconButton.outlined({
    super.key,
    super.iconSize,
    super.visualDensity,
    super.padding,
    super.alignment,
    super.splashRadius,
    super.color,
    super.focusColor,
    super.hoverColor,
    super.highlightColor,
    super.splashColor,
    super.disabledColor,
    required super.onPressed,
    super.onHover,
    super.onLongPress,
    super.mouseCursor,
    super.focusNode,
    super.autofocus,
    super.tooltip,
    super.enableFeedback,
    super.constraints,
    super.style,
    super.isSelected,
    super.selectedIcon,
    super.statesController,
    required super.icon,
  }) : _kind = _IconKind.outlined,
       super.outlined();

  static const styleFrom = material.IconButton.styleFrom;
  final _IconKind _kind;

  @override
  material.Widget build(material.BuildContext context) {
    final colors = material.Theme.of(context).colorScheme;
    final inherited = material.IconButtonTheme.of(context);
    final neutral = material.Theme.of(context)
        .extension<NeutralIconTheme>()
        ?.style;
    final defaults = switch (_kind) {
      _IconKind.plain => plainIconStyle(
        material.AlignmentDirectional.centerStart,
      ),
      _IconKind.filled =>
        neutral?.merge(cardIconStyle(colors)) ?? cardIconStyle(colors),
      _IconKind.tonal => const material.ButtonStyle(),
      _IconKind.outlined => cardIconStyle(colors).copyWith(
        backgroundColor: neutral?.backgroundColor,
        side: material.WidgetStateProperty.resolveWith(
          (states) => material.BorderSide(
            color: states.contains(material.WidgetState.selected)
                ? colors.secondary
                : colors.outline,
          ),
        ),
      ),
    };
    final local = inherited.style;
    final effective = local == null
        ? defaults
        : local
              .merge(defaults)
              .copyWith(
                backgroundColor: _withFallback(
                  local.backgroundColor,
                  defaults.backgroundColor,
                ),
                foregroundColor: _withFallback(
                  local.foregroundColor,
                  defaults.foregroundColor,
                ),
                side: _withFallback(local.side, defaults.side),
              );
    return material.IconButtonTheme(
      data: material.IconButtonThemeData(
        variant: inherited.variant,
        style: effective,
      ),
      child: super.build(context),
    );
  }
}

// State-specific overrides fall back independently for the other states.
material.WidgetStateProperty<T?>? _withFallback<T>(
  material.WidgetStateProperty<T?>? local,
  material.WidgetStateProperty<T?>? fallback,
) {
  if (local == null) return fallback;
  if (fallback == null) return local;
  return material.WidgetStateProperty.resolveWith(
    (states) => local.resolve(states) ?? fallback.resolve(states),
  );
}

enum _IconKind { plain, filled, tonal, outlined }
