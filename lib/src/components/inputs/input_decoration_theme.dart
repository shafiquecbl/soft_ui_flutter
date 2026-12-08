import 'package:material_ui/material_ui.dart';

import '../../foundations/spacing.dart';

import '../../foundations/colors.dart';

InputDecorationTheme inputDecorationTheme(
  AppColors colors,
  TextTheme? overrides,
  String? fontFamily,
) {
  final error = colors.fieldError;
  final label = TextStyle(
    fontSize: 14,
    fontFamily: fontFamily,
  ).merge(overrides?.bodyMedium).copyWith(color: colors.hint);
  final errorStyle = TextStyle(
    fontSize: 12,
    fontFamily: fontFamily,
  ).merge(overrides?.bodySmall).copyWith(color: error);
  final field = OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(32)),
    borderSide: colors.outlined
        ? BorderSide(color: colors.scheme.outlineVariant)
        : BorderSide.none,
  );
  final OutlineInputBorder invalid = field.copyWith(
    borderSide: BorderSide(color: error, width: 1.5),
  );

  return InputDecorationTheme(
    floatingLabelBehavior: FloatingLabelBehavior.auto,
    filled: true,
    fillColor: colors.fieldSurface,
    contentPadding: fieldContentInset,
    border: field,
    enabledBorder: field,
    disabledBorder: field,
    focusedBorder: field.copyWith(
      borderSide: BorderSide(color: colors.fieldFocus, width: 1.5),
    ),
    errorBorder: invalid,
    focusedErrorBorder: invalid,
    errorStyle: errorStyle,
    hintStyle: label,
    labelStyle: label,
  );
}

InputDecorationThemeData fieldRadius(
  InputDecorationThemeData fields,
  BorderRadius corners,
) {
  InputBorder? border(InputBorder? original) => original is OutlineInputBorder
      ? original.copyWith(borderRadius: corners)
      : original;

  return fields.copyWith(
    border: border(fields.border),
    enabledBorder: border(fields.enabledBorder),
    disabledBorder: border(fields.disabledBorder),
    focusedBorder: border(fields.focusedBorder),
    errorBorder: border(fields.errorBorder),
    focusedErrorBorder: border(fields.focusedErrorBorder),
  );
}
