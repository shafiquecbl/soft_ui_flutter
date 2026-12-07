import 'package:material_ui/material_ui.dart';

import '../../foundations/spacing.dart';

import '../../foundations/app_radius.dart';
import '../../foundations/colors.dart';

DropdownMenuThemeData dropdownMenuTheme(
  AppColors colors,
  TextStyle? fieldText,
  InputDecorationTheme field,
) => DropdownMenuThemeData(
  inputDecorationTheme: field,
  textStyle: fieldText,
  menuStyle: MenuStyle(
    padding: const WidgetStatePropertyAll(menuContentInset),
    minimumSize: const WidgetStatePropertyAll(Size(208, 0)),
    backgroundColor: WidgetStatePropertyAll(colors.overlaySurface),
    shape: WidgetStateProperty.all(AppRadius.r16Shape),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    elevation: const WidgetStatePropertyAll(0),
    side: WidgetStatePropertyAll(colors.menuEdge),
  ),
);
