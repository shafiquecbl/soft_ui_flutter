import 'package:material_ui/material_ui.dart';

BottomAppBarThemeData bottomAppBarTheme(ColorScheme colorScheme) =>
    BottomAppBarThemeData(
      color: colorScheme.surfaceContainerLow,
      elevation: 0,
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
