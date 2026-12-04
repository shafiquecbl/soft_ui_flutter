import 'package:material_ui/material_ui.dart';

NavigationBarThemeData navigationBarTheme(
  ColorScheme colorScheme,
  TextTheme typography,
  Color indicatorInk,
) => NavigationBarThemeData(
  height: 72,
  elevation: 0,
  backgroundColor: colorScheme.surfaceContainerLow,
  indicatorShape: const StadiumBorder(),
  indicatorColor: colorScheme.secondaryContainer,
  iconTheme: WidgetStateProperty.resolveWith(
    (states) => IconThemeData(
      color: states.contains(WidgetState.selected)
          ? indicatorInk
          : colorScheme.onSurfaceVariant,
    ),
  ),
  labelTextStyle: WidgetStateProperty.resolveWith((states) {
    final selected = states.contains(WidgetState.selected);
    return typography.labelMedium?.copyWith(
      color: selected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
    );
  }),
);
