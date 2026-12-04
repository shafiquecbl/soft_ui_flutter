import 'package:material_ui/material_ui.dart';

import '../../foundations/spacing.dart';

SearchViewThemeData searchViewTheme(
  ColorScheme colorScheme,
  TextTheme typography,
) => SearchViewThemeData(
  backgroundColor: colorScheme.surface,
  surfaceTintColor: Colors.transparent,
  elevation: 0,
  dividerColor: Colors.transparent,
  headerHeight: 68,
  barPadding: pageContentInset,
  headerTextStyle: typography.bodyLarge,
  headerHintStyle: typography.bodyLarge?.copyWith(
    color: colorScheme.onSurfaceVariant,
  ),
);
