import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const themeFontFamily = 'packages/soft_ui_flutter/Poppins';

/// Compact controls use the action label face at the small-title size.
TextStyle compactControlLabel(TextTheme text) =>
    text.labelLarge!.copyWith(fontSize: text.titleSmall!.fontSize);

TextTheme textTheme(
  ColorScheme colors,
  String fontFamily,
  TextTheme? overrides,
) {
  final Typography typography = Typography.material2021(
    platform: defaultTargetPlatform,
  );
  TextTheme base = colors.brightness == Brightness.dark
      ? typography.white
      : typography.black;

  base = base.apply(
    displayColor: colors.onSurface,
    bodyColor: colors.onSurface,
    fontFamily: fontFamily,
  );
  return base
      .copyWith(
        displayLarge: base.displayLarge?.copyWith(fontSize: 57),
        displayMedium: base.displayMedium?.copyWith(fontSize: 45),
        displaySmall: base.displaySmall?.copyWith(fontSize: 36),
        headlineLarge: base.headlineLarge?.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w400,
          height: 1.14,
          letterSpacing: -1.1,
        ),
        headlineMedium: base.headlineMedium?.copyWith(fontSize: 28),
        headlineSmall: base.headlineSmall?.copyWith(fontSize: 24),
        titleLarge: base.titleLarge?.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          height: 1.24,
          letterSpacing: -0.4,
        ),
        titleMedium: base.titleMedium?.copyWith(fontSize: 16, height: 1.45),
        titleSmall: base.titleSmall?.copyWith(fontSize: 14),
        bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
        bodyMedium: base.bodyMedium?.copyWith(fontSize: 14),
        bodySmall: base.bodySmall?.copyWith(fontSize: 12),
        labelLarge: base.labelLarge?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.35,
          letterSpacing: 0,
        ),
        labelMedium: base.labelMedium?.copyWith(fontSize: 12),
        labelSmall: base.labelSmall?.copyWith(fontSize: 11),
      )
      .merge(overrides);
}
