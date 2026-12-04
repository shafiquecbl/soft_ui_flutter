import 'package:material_ui/material_ui.dart';

NavigationDrawerThemeData navigationDrawerTheme(
  ColorScheme colorScheme,
  TextTheme typography,
  Color indicatorInk,
) => NavigationDrawerThemeData(
  elevation: 0,
  backgroundColor: colorScheme.surfaceContainerLow,
  surfaceTintColor: Colors.transparent,
  indicatorColor: colorScheme.secondaryContainer,
  indicatorShape: const StadiumBorder(),
  indicatorSize: const Size(336, 48),
  iconTheme: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return null;
    return IconThemeData(
      color: states.contains(WidgetState.selected)
          ? indicatorInk
          : colorScheme.onSurfaceVariant,
    );
  }),
  labelTextStyle: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return null;
    final selected = states.contains(WidgetState.selected);
    return typography.titleSmall?.copyWith(
      color: selected
          ? colorScheme.onSecondaryContainer
          : colorScheme.onSurface,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
    );
  }),
);
