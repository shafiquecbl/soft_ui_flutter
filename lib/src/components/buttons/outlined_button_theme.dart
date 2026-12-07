import 'package:material_ui/material_ui.dart';

import '../../foundations/press_overlay.dart';

OutlinedButtonThemeData outlinedButtonThemeData(ColorScheme scheme) =>
    OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        backgroundColor: scheme.surfaceContainerLow,
        foregroundColor: scheme.onSurface,
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outline),
      ).withoutPressedOverlay,
    );
