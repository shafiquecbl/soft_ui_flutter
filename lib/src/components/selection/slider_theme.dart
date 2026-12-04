import 'package:material_ui/material_ui.dart';

SliderThemeData sliderTheme(
  ColorScheme colors,
  TextStyle label, {
  required bool usePresetAccent,
}) {
  final dark = colors.brightness == Brightness.dark;
  final fill = dark ? colors.surface : colors.surfaceContainerLow;
  final accent = usePresetAccent
      ? HSLColor.fromColor(colors.primary)
            .withLightness(dark ? .64 : .54)
            .toColor()
      : colors.primary;
  return SliderThemeData(
    rangeValueIndicatorShape: const RoundedRectRangeSliderValueIndicatorShape(),
    valueIndicatorColor: colors.surfaceContainerLow,
    valueIndicatorTextStyle: label.copyWith(color: colors.secondary),
    valueIndicatorStrokeColor: colors.outlineVariant,
    overlappingShapeStrokeColor: colors.secondary,
    trackHeight: 8,
    trackShape: const _SliderTrack(),
    rangeTrackShape: const _RangeTrack(),
    activeTrackColor: accent,
    inactiveTrackColor: Color.alphaBlend(
      colors.onSurfaceVariant.withValues(alpha: .12),
      colors.outlineVariant,
    ),
    disabledInactiveTrackColor: colors.outlineVariant,
    disabledActiveTrackColor: colors.onSurfaceVariant.withValues(alpha: .52),
    thumbColor: dark ? accent : colors.secondary,
    disabledThumbColor: colors.onSurfaceVariant.withValues(alpha: .6),
    overlayColor: colors.secondary.withValues(alpha: .12),
    thumbShape: _RingThumb(fill),
    rangeThumbShape: _RangeRingThumb(fill),
    tickMarkShape: const _StepDot(),
    rangeTickMarkShape: const RoundRangeSliderTickMarkShape(tickMarkRadius: 0),
    activeTickMarkColor: colors.onSurfaceVariant,
    inactiveTickMarkColor: colors.onSurfaceVariant,
  );
}

// Use the same bounds for painting and pointer-to-value mapping. Leave the
// native overlay and render-box height intact for focus and touch feedback.
mixin _FullWidthTrack {
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final height = sliderTheme.trackHeight!;
    return Rect.fromLTWH(
      offset.dx,
      offset.dy + (parentBox.size.height - height) / 2,
      parentBox.size.width,
      height,
    );
  }
}

class _SliderTrack extends RoundedRectSliderTrackShape with _FullWidthTrack {
  const _SliderTrack();
}

class _RangeTrack extends RoundedRectRangeSliderTrackShape
    with _FullWidthTrack {
  const _RangeTrack();
}

const _thumbRadius = 11.5;

void _paintRing(
  Canvas canvas,
  Offset center,
  Color fill,
  SliderThemeData theme,
  Animation<double> enabled,
) {
  final rim = Color.lerp(
    theme.disabledThumbColor,
    theme.thumbColor,
    enabled.value,
  )!;
  canvas.drawCircle(center, _thumbRadius, Paint()..color = rim);
  canvas.drawCircle(center, _thumbRadius - 2, Paint()..color = fill);
}

class _RingThumb extends RoundSliderThumbShape {
  const _RingThumb(this.fill) : super(enabledThumbRadius: _thumbRadius);
  final Color fill;

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) => _paintRing(context.canvas, center, fill, sliderTheme, enableAnimation);
}

class _RangeRingThumb extends RoundRangeSliderThumbShape {
  const _RangeRingThumb(this.fill) : super(enabledThumbRadius: _thumbRadius);
  final Color fill;

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    required SliderThemeData sliderTheme,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) => _paintRing(context.canvas, center, fill, sliderTheme, enableAnimation);
}

class _StepDot extends RoundSliderTickMarkShape {
  const _StepDot() : super(tickMarkRadius: 2);
  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    required bool isEnabled,
  }) => super.paint(
    context,
    center + const Offset(0, 18),
    parentBox: parentBox,
    sliderTheme: sliderTheme,
    enableAnimation: enableAnimation,
    textDirection: textDirection,
    thumbCenter: thumbCenter,
    isEnabled: isEnabled,
  );
}
