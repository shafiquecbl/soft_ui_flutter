import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// The resolved shape and spacing for app-owned compositions.
@immutable
final class ThemeGeometry extends ThemeExtension<ThemeGeometry> {
  const ThemeGeometry({
    this.radius,
    this.sectionGap = 16,
    this.contentGap = 12,
  });
  final double? radius;
  final double sectionGap;
  final double contentGap;

  static ThemeGeometry ofTheme(ThemeData theme) =>
      theme.extension<ThemeGeometry>() ?? const ThemeGeometry();
  static ThemeGeometry of(BuildContext context) => ofTheme(Theme.of(context));

  OutlinedBorder shapeOr(OutlinedBorder fallback) => radius == null
      ? fallback
      : RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius!),
          side: fallback.side,
        );

  BorderRadius borderRadiusOr(BorderRadius fallback) =>
      radius == null ? fallback : BorderRadius.circular(radius!);

  @override
  ThemeGeometry copyWith({
    double? radius,
    double? sectionGap,
    double? contentGap,
  }) => ThemeGeometry(
    radius: radius ?? this.radius,
    sectionGap: sectionGap ?? this.sectionGap,
    contentGap: contentGap ?? this.contentGap,
  );

  @override
  ThemeGeometry lerp(ThemeGeometry? other, double t) {
    if (other == null) return this;
    // The original preset may use circles, superellipses or rounded rectangles.
    // Component themes interpolate those actual shapes independently.
    final nextRadius = radius == null || other.radius == null
        ? (t < .5 ? radius : other.radius)
        : lerpDouble(radius, other.radius, t);
    return ThemeGeometry(
      radius: nextRadius,
      sectionGap: lerpDouble(sectionGap, other.sectionGap, t)!,
      contentGap: lerpDouble(contentGap, other.contentGap, t)!,
    );
  }
}
