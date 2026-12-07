import 'package:material_ui/material_ui.dart';

import 'selection_surface.dart';

SegmentedButtonThemeData segmentedButtonTheme(ColorScheme colors, TextStyle label) =>
    SegmentedButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(label),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        side: const WidgetStatePropertyAll(BorderSide.none),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        visualDensity: VisualDensity.standard,
        alignment: Alignment.center,
        backgroundColor: selectionSurface(colors),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return null;
          return states.contains(WidgetState.selected)
              ? colors.onSecondaryContainer
              : colors.onSurface;
        }),
      ),
    );
