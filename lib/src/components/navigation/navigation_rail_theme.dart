import 'package:material_ui/material_ui.dart';

NavigationRailThemeData navigationRailTheme(
  ColorScheme colorScheme,
  TextTheme typography,
  Color indicatorInk,
) => NavigationRailThemeData(
  minWidth: 80,
  elevation: 0,
  backgroundColor: colorScheme.surfaceContainerLow,
  labelType: NavigationRailLabelType.all,
  useIndicator: true,
  indicatorColor: colorScheme.secondaryContainer,
  indicatorShape: const StadiumBorder(),
  selectedIconTheme: IconThemeData(color: indicatorInk),
  unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
  selectedLabelTextStyle: typography.labelMedium?.copyWith(
    color: colorScheme.onSurface,
    fontWeight: FontWeight.w600,
  ),
  unselectedLabelTextStyle: typography.labelMedium?.copyWith(
    color: colorScheme.onSurfaceVariant,
  ),
);
