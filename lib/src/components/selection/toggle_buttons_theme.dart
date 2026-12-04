import 'package:material_ui/material_ui.dart';

import 'selection_surface.dart';
import '../../foundations/app_radius.dart';

ToggleButtonsThemeData toggleButtonsTheme(ColorScheme colors) =>
    ToggleButtonsThemeData(
      borderRadius: AppRadius.r100,
      constraints: const BoxConstraints(minWidth: 68, minHeight: 48),
      borderWidth: 1,
      borderColor: colors.outline,
      selectedBorderColor: colors.outline,
      disabledBorderColor: colors.outlineVariant,
      color: colors.onSurface,
      selectedColor: colors.onSecondaryContainer,
      fillColor: selectionSurface(colors),
    );
