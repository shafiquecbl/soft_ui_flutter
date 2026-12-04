import 'package:material_ui/material_ui.dart';

import '../../foundations/press_overlay.dart';

TextButtonThemeData textButtonTheme(ColorScheme scheme) => TextButtonThemeData(
  style: TextButton.styleFrom(
    foregroundColor: scheme.secondary,
    minimumSize: const Size(48, 32),
    alignment: AlignmentDirectional.centerStart,
    padding: EdgeInsets.zero,
    tapTargetSize: MaterialTapTargetSize.padded,
  ).withoutPressedOverlay,
);
