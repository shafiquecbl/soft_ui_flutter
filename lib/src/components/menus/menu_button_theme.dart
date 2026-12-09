import 'package:material_ui/material_ui.dart';

import '../../foundations/colors.dart';
import '../../foundations/theme_settings.dart';

MenuButtonThemeData menuButtonTheme(AppColors palette, TextStyle label) {
  final colors = palette.scheme;
  return MenuButtonThemeData(
    style: ButtonStyle(
      textStyle: WidgetStatePropertyAll(label),
      minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      backgroundColor: WidgetStateProperty.fromMap({
        WidgetState.selected: colors.secondaryContainer,
        WidgetState.focused: colors.secondaryContainer,
        WidgetState.hovered: colors.surfaceContainerHighest,
      }),
      foregroundColor: !palette.usesPresetAccent
          ? WidgetStateProperty.fromMap({
              WidgetState.disabled: null,
              WidgetState.selected: colors.onSecondaryContainer,
              WidgetState.focused: colors.onSecondaryContainer,
            })
          : null,
      side: palette.style == SurfaceStyle.soft
          ? const WidgetStatePropertyAll(BorderSide.none)
          : WidgetStateProperty.fromMap({
              WidgetState.disabled: BorderSide.none,
              WidgetState.focused: BorderSide(
                color: palette.fieldFocus,
                width: 1.5,
              ),
              WidgetState.any: BorderSide.none,
            }),
    ),
  );
}
