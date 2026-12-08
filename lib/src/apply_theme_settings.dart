import 'package:material_ui/material_ui.dart';

import 'components/apply_component_radius.dart';
import 'foundations/interaction_feedback.dart';
import 'foundations/spacing.dart';
import 'foundations/theme_geometry.dart';
import 'foundations/theme_settings.dart';

ThemeData applyThemeSettings(ThemeData base, ThemeSettings? settings) {
  final radius = settings?.radius;
  final shaped = radius == null ? base : applyComponentRadius(base, radius);
  final theme = settings?.pressFeedback == true
      ? withInteractionFeedback(shaped)
      : shaped;
  final compact = settings?.density == ThemeDensity.compact;
  final geometry = ThemeGeometry(
    radius: radius,
    sectionGap: compact ? 12 : 16,
    contentGap: compact ? 8 : 12,
  );
  final extensions = [
    ...theme.extensions.values.where((e) => e is! ThemeGeometry),
    geometry,
  ];
  if (!compact) return theme.copyWith(extensions: extensions);

  final field = theme.inputDecorationTheme.copyWith(
    contentPadding: compactFieldInset,
  );
  const actionPadding = WidgetStatePropertyAll(compactActionInset);
  ButtonStyle compactAction(ButtonStyle? style) =>
      (style ?? const ButtonStyle()).copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        padding: actionPadding,
      );
  const menuPadding = WidgetStatePropertyAll(compactMenuInset);
  return theme.copyWith(
    extensions: extensions,
    popupMenuTheme: theme.popupMenuTheme.copyWith(
      menuPadding: compactMenuInset,
    ),
    menuTheme: MenuThemeData(
      style: theme.menuTheme.style?.copyWith(padding: menuPadding),
    ),
    inputDecorationTheme: field,
    dropdownMenuTheme: theme.dropdownMenuTheme.copyWith(
      inputDecorationTheme: field,
      menuStyle: theme.dropdownMenuTheme.menuStyle?.copyWith(
        padding: menuPadding,
      ),
    ),
    listTileTheme: theme.listTileTheme.copyWith(
      minTileHeight: 48,
      minVerticalPadding: 4,
      horizontalTitleGap: geometry.contentGap,
      contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 8),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: compactAction(theme.filledButtonTheme.style),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: compactAction(theme.elevatedButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: compactAction(theme.outlinedButtonTheme.style),
    ),
    chipTheme: theme.chipTheme.copyWith(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    ),
    dataTableTheme: theme.dataTableTheme.copyWith(
      horizontalMargin: 8,
      columnSpacing: 8,
    ),
  );
}
