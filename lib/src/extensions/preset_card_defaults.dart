import 'package:material_ui/material_ui.dart';

/// Identifies the preset-owned face so explicit theme overrides take precedence.
@immutable
final class PresetCardDefaults extends ThemeExtension<PresetCardDefaults> {
  const PresetCardDefaults(this.color, this.shape);
  final Color? color;
  final ShapeBorder? shape;

  @override
  PresetCardDefaults copyWith({Color? color, ShapeBorder? shape}) =>
      PresetCardDefaults(color ?? this.color, shape ?? this.shape);

  @override
  PresetCardDefaults lerp(PresetCardDefaults? other, double t) => other == null
      ? this
      : PresetCardDefaults(
          Color.lerp(color, other.color, t),
          ShapeBorder.lerp(shape, other.shape, t),
        );
}
