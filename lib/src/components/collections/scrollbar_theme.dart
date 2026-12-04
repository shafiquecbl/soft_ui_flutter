import 'package:material_ui/material_ui.dart';

ScrollbarThemeData scrollbarTheme(ColorScheme colorScheme) =>
    ScrollbarThemeData(
      interactive: true,
      radius: const Radius.circular(100),
      thickness: WidgetStateProperty.fromMap(const {
        WidgetState.dragged: 8.0,
        WidgetState.any: 5.0,
      }),
      thumbColor: WidgetStateProperty.fromMap({
        WidgetState.dragged: colorScheme.onSurfaceVariant,
        WidgetState.any: colorScheme.onSurface.withValues(alpha: .46),
      }),
      trackColor: WidgetStatePropertyAll(
        colorScheme.onSurface.withValues(alpha: .08),
      ),
      trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
      crossAxisMargin: 4,
      mainAxisMargin: 10,
      minThumbLength: 28,
    );
