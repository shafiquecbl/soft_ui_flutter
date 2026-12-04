import 'package:material_ui/material_ui.dart';

ProgressIndicatorThemeData progressIndicatorTheme(
  ColorScheme colorScheme,
  SliderThemeData sliders,
) => ProgressIndicatorThemeData(
  // Flutter 3.50 still requires this opt-in to paint the track gap.
  // ignore: deprecated_member_use
  year2023: false,
  color: sliders.activeTrackColor,
  linearTrackColor: sliders.inactiveTrackColor,
  circularTrackColor: sliders.inactiveTrackColor,
  refreshBackgroundColor: colorScheme.surfaceContainerLow,
  linearMinHeight: 6,
  trackGap: 2,
  stopIndicatorRadius: 0,
  circularTrackPadding: EdgeInsets.zero,
  borderRadius: BorderRadius.circular(100),
  strokeWidth: 5,
  strokeCap: StrokeCap.round,
);
