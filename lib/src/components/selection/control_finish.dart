import 'package:material_ui/material_ui.dart';

import '../../extensions/neutral_icon_theme.dart';

/// Finishing for filter chips and neutral icon actions. Other action and selection roles
/// retain their native variant, emphasis and state treatment.
enum ControlFinish {
  outlined,
  tonal;

  ThemeData applyTo(ThemeData base) {
    final outlined = this == ControlFinish.outlined;
    final colors = base.colorScheme;
    final edge = BorderSide(color: colors.outline);
    final tone = Color.alphaBlend(
      colors.onSurface.withValues(
        alpha: base.brightness == Brightness.light ? .065 : .13,
      ),
      colors.surface,
    );
    final stateSide = WidgetStateProperty.resolveWith<BorderSide>((states) {
      if (!outlined) return BorderSide.none;
      if (states.contains(WidgetState.disabled)) {
        return BorderSide(color: colors.outlineVariant);
      }
      return states.contains(WidgetState.selected)
          ? BorderSide(color: colors.secondary)
          : edge;
    });
    final face = WidgetStateProperty.resolveWith<Color>((states) {
      if (states.contains(WidgetState.disabled)) {
        return colors.surfaceContainer;
      }
      if (states.contains(WidgetState.selected)) {
        return colors.secondaryContainer;
      }
      return outlined ? Colors.transparent : tone;
    });
    final ink = WidgetStateProperty.resolveWith<Color>(
      (states) => states.contains(WidgetState.disabled)
          ? colors.onSurface.withValues(alpha: .38)
          : states.contains(WidgetState.selected)
          ? colors.onSecondaryContainer
          : colors.onSurface,
    );
    final chips = base.chipTheme;
    // Material lays the chip border inside its padding. Preserve the total
    // inset when switching finishes, including when an override is reapplied.
    final oldEdge = WidgetStateProperty.resolveAs<BorderSide?>(chips.side, {});
    final insetChange =
        (oldEdge?.strokeInset ?? 0) - stateSide.resolve({}).strokeInset;
    final padding = chips.padding;
    final chipInk = WidgetStateColor.resolveWith(ink.resolve);
    return base.copyWith(
      chipTheme: chips.copyWith(
        padding: padding == null
            ? null
            : padding
                  .add(EdgeInsets.all(insetChange))
                  .clamp(
                    EdgeInsets.zero,
                    const EdgeInsets.all(double.infinity),
                  ),
        side: WidgetStateBorderSide.resolveWith(stateSide.resolve),
        color: face,
        labelStyle: chips.labelStyle?.copyWith(color: chipInk),
        checkmarkColor: colors.onSecondaryContainer,
      ),
      extensions: [
        ...base.extensions.values.where(
          (extension) => extension is! NeutralIconTheme,
        ),
        NeutralIconTheme(
          ButtonStyle(
            side: stateSide,
            backgroundColor: face,
            foregroundColor: ink,
          ),
        ),
      ],
    );
  }
}
