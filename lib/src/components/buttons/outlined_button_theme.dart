import 'package:material_ui/material_ui.dart';

import '../../foundations/press_overlay.dart';
import '../../foundations/colors.dart';

OutlinedButtonThemeData outlinedButtonThemeData(AppColors palette) =>
    OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        backgroundColor: palette.card,
        foregroundColor: palette.scheme.onSurface,
        shape: const StadiumBorder(),
        side: BorderSide(color: palette.scheme.outline),
      ).withoutPressedOverlay,
    );
