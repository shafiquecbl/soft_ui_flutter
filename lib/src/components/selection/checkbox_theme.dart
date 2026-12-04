import 'package:material_ui/material_ui.dart';

import '../../foundations/press_overlay.dart';

CheckboxThemeData checkboxTheme(ColorScheme colors, Color selectedOutline) =>
    CheckboxThemeData(
      overlayColor: noPressedOverlay,
      shape: const _CheckboxCircle(),
      fillColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.disabled)) return null;
        return states.contains(WidgetState.selected)
            ? colors.primaryContainer
            : colors.surfaceContainerLow;
      }),
      checkColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.disabled)
            ? null
            : colors.onPrimaryContainer,
      ),
      side: WidgetStateBorderSide.resolveWith(
        (Set<WidgetState> states) => BorderSide(
          color: states.contains(WidgetState.disabled)
              ? colors.onSurface.withValues(alpha: .3)
              : states.contains(WidgetState.selected)
              ? selectedOutline
              : colors.outlineVariant,
          width: 1,
        ),
      ),
    );

/// Expand only the native checkbox face. The check and dash retain their
/// original size and animation, with more space between mark and border.
class _CheckboxCircle extends CircleBorder with _InflatedFace {
  const _CheckboxCircle({super.side});

  @override
  BorderRadiusGeometry get _corners =>
      const BorderRadius.all(Radius.circular(12));

  @override
  _CheckboxCircle copyWith({BorderSide? side, double? eccentricity}) =>
      _CheckboxCircle(side: side ?? this.side);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is _CheckboxCircle
      ? copyWith(side: BorderSide.lerp(a.side, side, t))
      : super.lerpFrom(a, t);
}

OutlinedBorder roundedCheckboxFace(BorderRadius corners) =>
    _CheckboxCorners(borderRadius: corners);

class _CheckboxCorners extends RoundedRectangleBorder with _InflatedFace {
  const _CheckboxCorners({required super.borderRadius, super.side});

  @override
  _CheckboxCorners copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => _CheckboxCorners(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  BorderRadiusGeometry get _corners => borderRadius;
}

mixin _InflatedFace on OutlinedBorder {
  static const _outset = (24 - Checkbox.width) / 2;
  BorderRadiusGeometry get _corners;

  // AnimatedTheme also interpolates between the circular preset and an override.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is _InflatedFace
      ? _CheckboxCorners(
          borderRadius: BorderRadiusGeometry.lerp(a._corners, _corners, t)!,
          side: BorderSide.lerp(a.side, side, t),
        )
      : super.lerpFrom(a, t);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      super.getOuterPath(rect.inflate(_outset), textDirection: textDirection);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      super.getInnerPath(rect.inflate(_outset), textDirection: textDirection);

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => super.paintInterior(
    canvas,
    rect.inflate(_outset),
    paint,
    textDirection: textDirection,
  );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      super.paint(canvas, rect.inflate(_outset), textDirection: textDirection);
}
