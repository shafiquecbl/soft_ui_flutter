import 'package:material_ui/material_ui.dart';

WidgetStateColor selectionSurface(ColorScheme colors) =>
    WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.secondaryContainer
          : colors.surfaceContainerLow,
    );
