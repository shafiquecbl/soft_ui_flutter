import 'package:material_ui/material_ui.dart';

import '../../foundations/press_overlay.dart';

ButtonStyle cardIconStyle(ColorScheme colors) => IconButton.styleFrom(
  backgroundColor: colors.surfaceContainerLow,
  foregroundColor: colors.onSurface,
  disabledBackgroundColor: colors.surfaceContainerLow,
  disabledForegroundColor: colors.onSurface.withValues(alpha: .38),
);

IconButtonThemeData iconButtonTheme(ColorScheme colors) => IconButtonThemeData(
  style: IconButton.styleFrom(
    minimumSize: const Size.square(48),
    iconSize: 21,
    shape: const CircleBorder(),
    elevation: 0,
  ).merge(cardIconStyle(colors)).withoutPressedOverlay,
);

/// Position the glyph independently of the shared 48 dp touch target.
ButtonStyle plainIconStyle([AlignmentDirectional alignment = AlignmentDirectional.center]) =>
    IconButton.styleFrom(
      alignment: alignment,
      padding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      disabledBackgroundColor: Colors.transparent,
    );
