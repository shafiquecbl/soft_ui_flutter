import 'package:material_ui/material_ui.dart';

TextSelectionThemeData textSelectionTheme(ColorScheme colorScheme) =>
    TextSelectionThemeData(
      selectionColor: colorScheme.primary.withValues(
        alpha: colorScheme.brightness == Brightness.dark ? .30 : .52,
      ),
      selectionHandleColor: colorScheme.secondary,
    );
