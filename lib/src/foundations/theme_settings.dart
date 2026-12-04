import 'package:material_ui/material_ui.dart';

enum ThemeDensity { comfortable, compact }

/// Inputs shared by the light and dark factories. An explicit scheme takes
/// precedence over the seed for that brightness.
@immutable
final class ThemeSettings {
  ThemeSettings({
    this.radius,
    this.pressFeedback = false,
    this.seedColor,
    this.lightScheme,
    this.darkScheme,
    this.fontFamily,
    this.textTheme,
    this.density = ThemeDensity.comfortable,
  }) {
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
  final Color? seedColor;
  final ColorScheme? lightScheme;
  final ColorScheme? darkScheme;
  final String? fontFamily;
  final TextTheme? textTheme;
  final ThemeDensity density;

  /// Enables visible press ink on buttons and selection controls.
  final bool pressFeedback;
}
