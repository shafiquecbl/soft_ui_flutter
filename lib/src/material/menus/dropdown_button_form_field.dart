import 'package:material_ui/material_ui.dart' as m;

import 'legacy_dropdown_options.dart';

/// Retains Material's form state, validation, reset and dropdown route.
class DropdownButtonFormField<T> extends m.DropdownButtonFormField<T> {
  DropdownButtonFormField({
    super.key,
    required List<m.DropdownMenuItem<T>>? items,
    m.DropdownButtonBuilder? selectedItemBuilder,
    @Deprecated('Use initialValue instead.') T? value,
    T? initialValue,
    m.Widget? hint,
    m.Widget? disabledHint,
    super.onChanged,
    m.VoidCallback? onTap,
    int? elevation,
    m.TextStyle? style,
    m.Widget? icon,
    m.Color? iconDisabledColor,
    m.Color? iconEnabledColor,
    double iconSize = 24,
    bool isDense = true,
    bool isExpanded = false,
    double? itemHeight,
    m.Color? focusColor,
    m.FocusNode? focusNode,
    bool autofocus = false,
    m.Color? dropdownColor,
    m.InputDecoration? decoration,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    bool? enabled,
    super.autovalidateMode,
    double? menuMaxHeight,
    bool? enableFeedback,
    m.AlignmentGeometry alignment = m.AlignmentDirectional.centerStart,
    m.BorderRadius? borderRadius,
    m.EdgeInsetsGeometry? padding,
    super.barrierDismissible,
    super.mouseCursor,
    super.dropdownMenuItemMouseCursor,
    bool isVerticallyExpanded = false,
  }) : _fieldBuilder = ((field) {
         final context = field.context;
         final menu = m.PopupMenuTheme.of(context);
         final control = m.DropdownButtonFormField<T>(
           items: dropdownOptions(items, field.value),
           initialValue: field.value,
           selectedItemBuilder: selectedItemBuilder ?? closedOptions(items),
           hint: hint,
           disabledHint: disabledHint,
           onChanged: onChanged,
           onTap: onTap,
           elevation: elevation ?? menu.elevation?.round() ?? 0,
           style: style ?? m.DropdownMenuTheme.of(context).textStyle,
           icon: icon ?? const m.Icon(m.Icons.expand_more_rounded),
           iconEnabledColor:
               iconEnabledColor ??
               m.Theme.of(context).colorScheme.onSurfaceVariant,
           iconDisabledColor: iconDisabledColor,
           iconSize: iconSize,
           isDense: isDense,
           isExpanded: isExpanded,
           itemHeight: itemHeight,
           focusColor: focusColor,
           focusNode: focusNode,
           autofocus: autofocus,
           dropdownColor: dropdownColor ?? legacyDropdownColor(context),
           decoration: decoration,
           enabled: enabled,
           errorBuilder: errorBuilder,
           menuMaxHeight: menuMaxHeight,
           enableFeedback: enableFeedback,
           alignment: alignment,
           borderRadius: borderRadius ?? dropdownRadius(context),
           padding: padding,
           barrierDismissible: barrierDismissible,
           mouseCursor: mouseCursor,
           dropdownMenuItemMouseCursor: dropdownMenuItemMouseCursor,
           isVerticallyExpanded: isVerticallyExpanded,
         );
         return dropdownInkTheme(context, control.builder(field));
       }),
       super(
         items: items,
         initialValue: initialValue ?? value,
         decoration: decoration,
         enabled: enabled,
       );

  // Reuse the SDK builder with this field's actual FormFieldState. In
  // particular, this registers one form field, including for GlobalKey users.
  final m.FormFieldBuilder<T> _fieldBuilder;

  @override
  m.FormFieldBuilder<T> get builder => _fieldBuilder;
}
