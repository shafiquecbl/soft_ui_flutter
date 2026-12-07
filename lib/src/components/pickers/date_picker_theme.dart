import 'package:material_ui/material_ui.dart';

import 'picker_action.dart';
import '../../foundations/app_radius.dart';
import '../../foundations/colors.dart';

DatePickerThemeData datePickerTheme(AppColors palette, TextTheme text) {
  final colors = palette.scheme;
  final header = Color.alphaBlend(
    colors.secondary.withValues(alpha: .10),
    palette.overlaySurface,
  );
  final foreground = WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.disabled)) {
      return colors.onSurface.withValues(alpha: .38);
    }
    return states.contains(WidgetState.selected)
        ? colors.onPrimary
        : colors.onSurface;
  });
  final selection = WidgetStateProperty.resolveWith<Color?>(
    (states) => states.contains(WidgetState.selected) ? colors.primary : null,
  );
  return DatePickerThemeData(
    backgroundColor: palette.overlaySurface,
    elevation: 0,
    shape: AppRadius.r24Shape,
    headerBackgroundColor: header,
    headerForegroundColor: colors.onSurface,
    headerHeadlineStyle: text.headlineMedium,
    headerHelpStyle: text.titleSmall,
    weekdayStyle: text.labelMedium,
    dayStyle: text.bodyMedium,
    dayForegroundColor: foreground,
    dayBackgroundColor: selection,
    todayForegroundColor: foreground,
    todayBackgroundColor: selection,
    todayBorder: BorderSide(color: colors.secondary),
    yearForegroundColor: foreground,
    yearBackgroundColor: selection,
    dividerColor: Colors.transparent,
    rangePickerBackgroundColor: palette.overlaySurface,
    rangePickerHeaderBackgroundColor: header,
    rangePickerHeaderForegroundColor: colors.onSurface,
    rangePickerHeaderHeadlineStyle: text.headlineSmall,
    rangePickerHeaderHelpStyle: text.titleSmall,
    rangeSelectionBackgroundColor: colors.secondaryContainer,
    cancelButtonStyle: pickerAction(colors, confirm: false),
    confirmButtonStyle: pickerAction(colors, confirm: true),
  );
}

/// Pass to showDatePicker to tighten the portrait calendar at standard text sizes.
Widget compactDatePicker(BuildContext context, Widget? child) {
  if (MediaQuery.orientationOf(context) != Orientation.portrait ||
      MediaQuery.textScalerOf(context).scale(16) > 16) {
    return child!;
  }
  final theme = DialogTheme.of(context);
  final constraints = theme.constraints ?? const BoxConstraints(minWidth: 280);
  return DialogTheme(
    data: theme.copyWith(
      // Leaves 44 dp per week row in the native six-week layout.
      constraints: constraints.enforce(const BoxConstraints(maxHeight: 532)),
    ),
    child: child!,
  );
}

DatePickerThemeData datePickerRadius(
  DatePickerThemeData date,
  RoundedRectangleBorder shape,
) {
  final stateShape = WidgetStatePropertyAll<OutlinedBorder>(shape);
  return date.copyWith(
    shape: shape,
    rangePickerShape: shape,
    dayShape: stateShape,
    yearShape: stateShape,
    cancelButtonStyle: date.cancelButtonStyle?.copyWith(shape: stateShape),
    confirmButtonStyle: date.confirmButtonStyle?.copyWith(shape: stateShape),
  );
}
