import 'package:material_ui/material_ui.dart';

import 'picker_action.dart';
import '../../foundations/colors.dart';
import '../../foundations/theme_settings.dart';
import '../../foundations/app_radius.dart';

TimePickerThemeData timePickerTheme(AppColors palette, TextTheme text) {
  final colors = palette.scheme;
  final controlSurface = palette.style == SurfaceStyle.soft
      ? colors.surface
      : colors.surfaceContainerLow;
  final selectionInk = WidgetStateColor.resolveWith(
    (states) => states.contains(WidgetState.selected)
        ? palette.selectionInk
        : colors.onSurface,
  );
  final fill = WidgetStateColor.resolveWith(
    (states) => states.contains(WidgetState.selected)
        ? palette.pickerSelection
        : controlSurface,
  );
  final dialInk = WidgetStateColor.resolveWith(
    (states) => states.contains(WidgetState.selected)
        ? colors.onPrimary
        : colors.onSurface,
  );
  return TimePickerThemeData(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    backgroundColor: palette.overlaySurface,
    elevation: 0,
    shape: AppRadius.r24Shape,
    helpTextStyle: text.titleSmall,
    hourMinuteColor: fill,
    hourMinuteTextColor: selectionInk,
    hourMinuteShape: RoundedRectangleBorder(borderRadius: AppRadius.r16),
    dayPeriodColor: fill,
    dayPeriodTextColor: selectionInk,
    dayPeriodBorderSide: BorderSide.none,
    dayPeriodShape: RoundedRectangleBorder(borderRadius: AppRadius.r16),
    dialBackgroundColor: controlSurface,
    dialHandColor: colors.primary,
    dialTextColor: dialInk,
    dialTextStyle: text.titleMedium,
    entryModeIconColor: colors.onSurfaceVariant,
    cancelButtonStyle: pickerAction(colors, confirm: false),
    confirmButtonStyle: pickerAction(colors, confirm: true),
  );
}

TimePickerThemeData timePickerRadius(
  ThemeData theme,
  RoundedRectangleBorder shape,
  BorderRadius corners,
) {
  final time = theme.timePickerTheme;
  final stateShape = WidgetStatePropertyAll<OutlinedBorder>(shape);
  return time.copyWith(
    shape: shape,
    hourMinuteShape: shape,
    dayPeriodShape: shape,
    inputDecorationTheme: _timeInputTheme(theme, corners),
    cancelButtonStyle: time.cancelButtonStyle?.copyWith(shape: stateShape),
    confirmButtonStyle: time.confirmButtonStyle?.copyWith(shape: stateShape),
  );
}

// The picker uses private Material defaults for numeric entry. Supplying an
// ordinary field theme would change its zero inset and selected fill.
InputDecorationTheme _timeInputTheme(ThemeData theme, BorderRadius corners) {
  final colors = theme.colorScheme;
  final base = OutlineInputBorder(
    borderRadius: corners,
    borderSide: const BorderSide(color: Colors.transparent),
  );
  final error = base.copyWith(
    borderSide: BorderSide(color: colors.error, width: 2),
  );
  return InputDecorationTheme(
    filled: true,
    contentPadding: EdgeInsets.zero,
    focusColor: colors.primaryContainer,
    hintStyle: theme.textTheme.displayMedium?.copyWith(
      color: colors.onSurface.withValues(alpha: .36),
    ),
    border: base,
    enabledBorder: base,
    disabledBorder: base,
    focusedBorder: base.copyWith(
      borderSide: BorderSide(color: colors.primary, width: 2),
    ),
    errorBorder: error,
    focusedErrorBorder: error,
  );
}
