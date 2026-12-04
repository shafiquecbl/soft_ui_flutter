import 'package:material_ui/material_ui.dart';

BottomNavigationBarThemeData bottomNavigationBarTheme(
  ColorScheme colorScheme,
  TextTheme typography,
) => BottomNavigationBarThemeData(
  type: BottomNavigationBarType.fixed,
  selectedLabelStyle: typography.labelMedium?.copyWith(
    fontWeight: FontWeight.w600,
  ),
  unselectedLabelStyle: typography.labelMedium,
  selectedItemColor: colorScheme.secondary,
  unselectedItemColor: colorScheme.onSurfaceVariant,
  backgroundColor: colorScheme.surfaceContainerLow,
  elevation: 0,
);
