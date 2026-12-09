import 'package:material_ui/material_ui.dart';

/// How records are grouped against the page. Control selection keeps its own cue.
enum SurfaceStyle {
  /// Quiet page with flat, contrasting cards.
  soft,

  /// Page-coloured cards with a fine perimeter and neutral filled controls.
  outlined,

  /// Flat, lightly toned cards on a clean page; floating menus retain an edge.
  tonal,
}

/// A fixed composition of surface and component treatments.
enum ThemePreset {
  softSurface(SurfaceStyle.soft),
  studio(SurfaceStyle.outlined),
  outlined(SurfaceStyle.outlined),
  tonal(SurfaceStyle.tonal),
  flat(SurfaceStyle.tonal),
  layered(SurfaceStyle.soft);

  const ThemePreset(this.surfaceStyle);
  final SurfaceStyle surfaceStyle;
}

enum ThemeDensity { comfortable, compact }

/// Inputs shared by the light and dark factories. An explicit scheme takes
/// precedence over the seed for that brightness.
@immutable
final class ThemeSettings {
  ThemeSettings({
    this.radius,
    SurfaceStyle? surfaceStyle,
    ThemePreset? preset,
    this.pressFeedback = false,
    this.seedColor,
    this.lightScheme,
    this.darkScheme,
    this.fontFamily,
    this.textTheme,
    this.density = ThemeDensity.comfortable,
  }) : preset =
           preset ??
           switch (surfaceStyle) {
             SurfaceStyle.outlined => ThemePreset.studio,
             SurfaceStyle.tonal => ThemePreset.tonal,
             _ => ThemePreset.softSurface,
           } {
    if (surfaceStyle != null && surfaceStyle != this.preset.surfaceStyle) {
      throw ArgumentError('The surfaceStyle must match the selected preset.');
    }
    final value = radius;
    if (value != null && (!value.isFinite || value < 0)) {
      throw ArgumentError.value(
        value,
        'radius',
        'Must be finite and non-negative',
      );
    }
    if (lightScheme != null && lightScheme!.brightness != Brightness.light) {
      throw ArgumentError.value(
        lightScheme,
        'lightScheme',
        'Expected light brightness',
      );
    }
    if (darkScheme != null && darkScheme!.brightness != Brightness.dark) {
      throw ArgumentError.value(
        darkScheme,
        'darkScheme',
        'Expected dark brightness',
      );
    }
  }

  /// Logical pixels. Null retains each component's original shape.
  final double? radius;
  final ThemePreset preset;
  SurfaceStyle get surfaceStyle => preset.surfaceStyle;
  /// Recolors brand accents while preserving the preset’s surfaces and neutrals.
  final Color? seedColor;
  final ColorScheme? lightScheme;
  final ColorScheme? darkScheme;
  final String? fontFamily;
  final TextTheme? textTheme;
  final ThemeDensity density;

  /// Enables visible press ink on buttons and selection controls.
  final bool pressFeedback;
}
