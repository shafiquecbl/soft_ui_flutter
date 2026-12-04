import 'package:material_ui/material_ui.dart';

import '../../foundations/press_overlay.dart';

SwitchThemeData switchTheme(
  ColorScheme colors,
  Color unselectedThumb,
) => SwitchThemeData(
  // Material reserves a 24 dp thumb for its icon slot. Leave the glyph empty
  // so the plain thumb keeps its diameter when moving between off and on.
  thumbIcon: const WidgetStatePropertyAll(Icon(null)),
  padding: const EdgeInsets.symmetric(horizontal: 8),
  overlayColor: noPressedOverlay,
  trackColor: WidgetStateProperty.fromMap({
    WidgetState.disabled: null,
    WidgetState.selected: colors.primary,
    WidgetState.any: Color.alphaBlend(
      colors.onSurface.withValues(
        alpha: colors.brightness == Brightness.dark ? .20 : .10,
      ),
      colors.surface,
    ),
  }),
  thumbColor: WidgetStateProperty.fromMap({
    WidgetState.disabled: null,
    WidgetState.selected: colors.onPrimary,
    WidgetState.any: unselectedThumb,
  }),
  trackOutlineColor: WidgetStateProperty.fromMap({
    WidgetState.disabled: null,
    WidgetState.selected: Colors.transparent,
    WidgetState.any: colors.onSurfaceVariant.withValues(alpha: .68),
  }),
  trackOutlineWidth: WidgetStateProperty.fromMap({
    WidgetState.disabled: null,
    WidgetState.selected: 0,
    WidgetState.any: 1,
  }),
);
