import 'package:material_ui/material_ui.dart';

import '../../foundations/spacing.dart';

import '../../foundations/press_overlay.dart';

SearchBarThemeData searchBarTheme(ColorScheme colors) => SearchBarThemeData(
  overlayColor: noPressedOverlay,
  elevation: const WidgetStatePropertyAll(0),
  backgroundColor: WidgetStatePropertyAll(colors.surfaceContainerLow),
  surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
  ),
  constraints: const BoxConstraints(minHeight: 48),
  padding: const WidgetStatePropertyAll(pageContentInset),
  side: WidgetStateProperty.resolveWith(
    (Set<WidgetState> states) => states.contains(WidgetState.focused)
        ? BorderSide(color: colors.secondary, width: 1.5)
        : BorderSide.none,
  ),
);
