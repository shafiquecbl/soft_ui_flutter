import 'package:material_ui/material_ui.dart';

import 'inputs/input_decoration_theme.dart';
import 'pickers/date_picker_theme.dart';
import 'pickers/time_picker_theme.dart';
import 'selection/checkbox_theme.dart';

/// Applies the configured corner radius to the package's assembled preset.
/// Widget and subtree overrides still take precedence through Material.
ThemeData applyComponentRadius(ThemeData theme, double radius) {
  final corner = Radius.circular(radius);
  final corners = BorderRadius.all(corner);
  final shape = RoundedRectangleBorder(borderRadius: corners);
  final cardShape = shape.copyWith(
    side: (theme.cardTheme.shape! as OutlinedBorder).side,
  );
  final stateShape = WidgetStatePropertyAll<OutlinedBorder>(shape);

  ButtonStyle button(ButtonStyle? style) =>
      (style ?? const ButtonStyle()).copyWith(shape: stateShape);
  MenuStyle menu(MenuStyle? style) =>
      (style ?? const MenuStyle()).copyWith(shape: stateShape);

  final fields = fieldRadius(theme.inputDecorationTheme, corners);
  final tabs = theme.tabBarTheme;
  final tabIndicator = tabs.indicator! as ShapeDecoration;
  final table = theme.dataTableTheme;
  final tableDecoration = table.decoration! as ShapeDecoration;
  final tooltip = theme.tooltipTheme.decoration! as BoxDecoration;

  return theme.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: button(theme.filledButtonTheme.style),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: button(theme.elevatedButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button(theme.outlinedButtonTheme.style),
    ),
    textButtonTheme: TextButtonThemeData(
      style: button(theme.textButtonTheme.style),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: button(theme.iconButtonTheme.style),
    ),
    floatingActionButtonTheme: theme.floatingActionButtonTheme.copyWith(
      shape: shape,
    ),
    buttonTheme: theme.buttonTheme.copyWith(shape: shape),
    chipTheme: theme.chipTheme.copyWith(shape: shape),
    checkboxTheme: theme.checkboxTheme.copyWith(
      shape: roundedCheckboxFace(corners),
    ),
    segmentedButtonTheme: theme.segmentedButtonTheme.copyWith(
      style: button(theme.segmentedButtonTheme.style),
    ),
    toggleButtonsTheme: theme.toggleButtonsTheme.copyWith(
      borderRadius: corners,
    ),
    inputDecorationTheme: fields,
    searchBarTheme: theme.searchBarTheme.copyWith(shape: stateShape),
    searchViewTheme: theme.searchViewTheme.copyWith(shape: shape),
    dropdownMenuTheme: theme.dropdownMenuTheme.copyWith(
      inputDecorationTheme: fields,
      menuStyle: menu(theme.dropdownMenuTheme.menuStyle),
    ),
    menuTheme: MenuThemeData(style: menu(theme.menuTheme.style)),
    menuBarTheme: MenuBarThemeData(style: menu(theme.menuBarTheme.style)),
    menuButtonTheme: MenuButtonThemeData(
      style: button(theme.menuButtonTheme.style),
    ),
    popupMenuTheme: theme.popupMenuTheme.copyWith(
      shape: shape.copyWith(
        side: (theme.popupMenuTheme.shape! as OutlinedBorder).side,
      ),
    ),
    cardTheme: theme.cardTheme.copyWith(shape: cardShape),
    dialogTheme: theme.dialogTheme.copyWith(
      shape: shape,
      clipBehavior: Clip.antiAlias,
    ),
    bottomSheetTheme: theme.bottomSheetTheme.copyWith(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: corner),
      ),
    ),
    snackBarTheme: theme.snackBarTheme.copyWith(
      shape: shape.copyWith(
        side: (theme.snackBarTheme.shape! as OutlinedBorder).side,
      ),
    ),
    tooltipTheme: theme.tooltipTheme.copyWith(
      decoration: tooltip.copyWith(borderRadius: corners),
    ),
    carouselViewTheme: theme.carouselViewTheme.copyWith(shape: cardShape),
    dataTableTheme: table.copyWith(
      decoration: ShapeDecoration(
        color: tableDecoration.color,
        shape: cardShape,
      ),
    ),
    listTileTheme: theme.listTileTheme.copyWith(shape: cardShape),
    expansionTileTheme: theme.expansionTileTheme.copyWith(
      shape: cardShape,
      collapsedShape: cardShape,
      clipBehavior: Clip.antiAlias,
    ),
    appBarTheme: theme.appBarTheme.copyWith(shape: shape),
    drawerTheme: theme.drawerTheme.copyWith(
      shape: shape,
      endShape: shape,
      clipBehavior: Clip.antiAlias,
    ),
    navigationBarTheme: theme.navigationBarTheme.copyWith(
      indicatorShape: shape,
    ),
    navigationRailTheme: theme.navigationRailTheme.copyWith(
      indicatorShape: shape,
    ),
    navigationDrawerTheme: theme.navigationDrawerTheme.copyWith(
      indicatorShape: shape,
    ),
    tabBarTheme: tabs.copyWith(
      indicator: ShapeDecoration(color: tabIndicator.color, shape: shape),
      splashBorderRadius: corners,
    ),
    datePickerTheme: datePickerRadius(theme.datePickerTheme, shape),
    timePickerTheme: timePickerRadius(theme, shape, corners),
    scrollbarTheme: theme.scrollbarTheme.copyWith(radius: corner),
    progressIndicatorTheme: theme.progressIndicatorTheme.copyWith(
      borderRadius: corners,
    ),
  );
}
