import 'package:material_ui/material_ui.dart';

DataTableThemeData dataTableTheme(
  ColorScheme colorScheme,
  TextTheme typography,
  CardThemeData card,
) => DataTableThemeData(
  decoration: ShapeDecoration(color: card.color!, shape: card.shape!),
  headingRowColor: WidgetStatePropertyAll(
    Color.alphaBlend(
      colorScheme.onSurface.withValues(alpha: .055),
      card.color!,
    ),
  ),
  dataRowColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected)
        ? colorScheme.secondaryContainer
        : null,
  ),
  headingTextStyle: typography.labelMedium?.copyWith(
    color: colorScheme.onSurfaceVariant,
    fontWeight: FontWeight.w600,
  ),
  dataTextStyle: typography.bodyMedium?.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  headingRowHeight: 42,
  dataRowMinHeight: 48,
  dataRowMaxHeight: double.infinity,
  horizontalMargin: 12,
  checkboxHorizontalMargin: 8,
  columnSpacing: 10,
  dividerThickness: .5,
);
