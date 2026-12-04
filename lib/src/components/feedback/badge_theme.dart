import 'package:material_ui/material_ui.dart';

BadgeThemeData badgeTheme(ColorScheme colorScheme) => BadgeThemeData(
  backgroundColor: colorScheme.primary,
  textColor: colorScheme.onPrimary,
);
