import 'package:material_ui/material_ui.dart';

import '../../foundations/colors.dart';

RadioThemeData radioTheme(AppColors palette) {
  final colors = palette.scheme;
  return RadioThemeData(
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return null;
      return states.contains(WidgetState.selected)
          ? palette.radioSelectedFill
          : colors.surfaceContainerLow;
    }),
    fillColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? null
          : colors.onPrimaryContainer,
    ),
    side: WidgetStateBorderSide.resolveWith(
      (states) => BorderSide(
        width: 1.5 / radioPaintScale,
        color: states.contains(WidgetState.disabled)
            ? colors.onSurface.withValues(alpha: .32)
            : states.contains(WidgetState.selected)
            ? palette.radioSelectedOutline
            : palette.radioOutline,
      ),
    ),
    innerRadius: const WidgetStatePropertyAll(4.5 / radioPaintScale),
  );
}

// The pinned Material Radio painter uses an 8 dp outer radius.
const double radioDiameter = 26;
const double radioPaintScale = radioDiameter / 16;
