import 'package:material_ui/material_ui.dart';

import '../../foundations/colors.dart';

ChipThemeData chipTheme(AppColors palette, TextStyle label) {
  final colors = palette.scheme;
  final foreground = WidgetStateColor.resolveWith(
    (states) => states.contains(WidgetState.disabled)
        ? colors.onSurfaceVariant
        : states.contains(WidgetState.selected)
        ? palette.selectionInk
        : colors.onSurface,
  );
  return ChipThemeData(
    shape: const StadiumBorder(),
    side: BorderSide.none,
    elevation: 0,
    pressElevation: 0,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    labelStyle: label.copyWith(color: foreground),
    iconTheme: IconThemeData(color: colors.onSurface, size: 18),
    deleteIconColor: foreground,
    checkmarkColor: palette.selectionInk,
    color: WidgetStateProperty.resolveWith((states) {
      final base = states.contains(WidgetState.selected)
          ? palette.chipSelected
          : colors.surfaceContainerLow;
      final opacity = switch (states) {
        _ when states.contains(WidgetState.disabled) => .06,
        _ when states.contains(WidgetState.pressed) => .16,
        _ when states.contains(WidgetState.focused) => .12,
        _ when states.contains(WidgetState.hovered) => .08,
        _ => 0.0,
      };
      return Color.alphaBlend(
        colors.onSurface.withValues(alpha: opacity),
        states.contains(WidgetState.disabled) ? colors.surface : base,
      );
    }),
  );
}
