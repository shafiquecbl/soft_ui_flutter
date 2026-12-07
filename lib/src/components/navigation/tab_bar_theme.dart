import 'package:material_ui/material_ui.dart';

import '../../foundations/theme_geometry.dart';

/// Flutter uses the same tab theme for both TabBar constructors.
TabBarThemeData secondaryTabTheme(
  ThemeData theme, [
  TabBarThemeData? inherited,
]) {
  final colors = theme.colorScheme;
  final fill = theme.brightness == Brightness.dark
      ? Color.alphaBlend(
          colors.primary.withValues(alpha: .19),
          colors.secondaryContainer,
        )
      : colors.secondaryContainer;
  final tabs = inherited ?? theme.tabBarTheme;
  final presetShape = ThemeGeometry.ofTheme(theme)
      .shapeOr(const StadiumBorder());
  final presetIndicator = ShapeDecoration(
    color: colors.primaryContainer,
    shape: presetShape,
  );
  return tabs.copyWith(
    labelColor: tabs.labelColor == colors.onPrimaryContainer
        ? colors.onSecondaryContainer
        : tabs.labelColor,
    indicator: tabs.indicator == presetIndicator
        ? ShapeDecoration(color: fill, shape: presetShape)
        : tabs.indicator,
  );
}

TabBarThemeData tabBarTheme(ColorScheme colorScheme, TextTheme typography) =>
    TabBarThemeData(
      indicator: ShapeDecoration(
        color: colorScheme.primaryContainer,
        shape: const StadiumBorder(),
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorAnimation: TabIndicatorAnimation.linear,
      dividerHeight: 0,
      splashBorderRadius: BorderRadius.circular(100),
      labelColor: colorScheme.onPrimaryContainer,
      labelStyle: typography.titleSmall,
      unselectedLabelStyle: typography.titleSmall,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
    );
