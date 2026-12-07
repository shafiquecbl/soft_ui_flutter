import 'package:material_ui/material_ui.dart';

MenuButtonThemeData menuButtonTheme(
  ColorScheme colors, {
  required bool usePairedInk,
}) => MenuButtonThemeData(
  style: ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(64, 44)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    backgroundColor: WidgetStateProperty.fromMap({
      WidgetState.selected: colors.secondaryContainer,
      WidgetState.focused: colors.secondaryContainer,
      WidgetState.hovered: colors.surfaceContainerHighest,
    }),
    foregroundColor: usePairedInk
        ? WidgetStateProperty.fromMap({
            WidgetState.disabled: null,
            WidgetState.selected: colors.onSecondaryContainer,
            WidgetState.focused: colors.onSecondaryContainer,
          })
        : null,
    side: const WidgetStatePropertyAll(BorderSide.none),
  ),
);
