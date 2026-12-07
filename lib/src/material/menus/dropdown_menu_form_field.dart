import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:material_ui/material_ui.dart' as m;

import 'dropdown_menu.dart';

/// Applies the menu selection treatment while retaining the SDK form controller,
/// restoration bucket, validation, reset and selection callbacks.
class DropdownMenuFormField<T> extends m.DropdownMenuFormField<T> {
  DropdownMenuFormField({
    super.key,
    bool enabled = true,
    double? width,
    double? menuHeight,
    m.Widget? leadingIcon,
    m.Widget? trailingIcon,
    bool showTrailingIcon = true,
    m.FocusNode? trailingIconFocusNode,
    m.Widget? label,
    String? hintText,
    String? helperText,
    m.Widget? selectedTrailingIcon,
    bool enableFilter = false,
    bool enableSearch = true,
    m.TextInputType? keyboardType,
    m.EdgeInsets scrollPadding = const m.EdgeInsets.all(20),
    m.TextStyle? textStyle,
    m.TextAlign textAlign = m.TextAlign.start,
    Object? inputDecorationTheme,
    m.DropdownMenuDecorationBuilder? decorationBuilder,
    m.MenuStyle? menuStyle,
    super.controller,
    super.initialSelection,
    super.onSelected,
    m.FocusNode? focusNode,
    bool? requestFocusOnTap,
    bool selectOnly = false,
    m.EdgeInsetsGeometry? expandedInsets,
    m.Offset? alignmentOffset,
    m.FilterCallback<T>? filterCallback,
    m.SearchCallback<T>? searchCallback,
    required super.dropdownMenuEntries,
    List<TextInputFormatter>? inputFormatters,
    m.DropdownMenuCloseBehavior closeBehavior = m.DropdownMenuCloseBehavior.all,
    int maxLines = 1,
    m.TextInputAction? textInputAction,
    double? cursorHeight,
    m.MenuController? menuController,
    super.restorationId,
    super.onSaved,
    super.autovalidateMode,
    super.validator,
    super.forceErrorText,
    super.errorBuilder,
  }) : _fieldBuilder = ((field) => DropdownEntries<T>(
         entries: dropdownMenuEntries,
         selected: field.value,
         width: width,
         builder: (entries) {
           final control = m.DropdownMenuFormField<T>(
             enabled: enabled,
             width: width,
             menuHeight: menuHeight,
             leadingIcon: leadingIcon,
             trailingIcon:
                 trailingIcon ?? const m.Icon(m.Icons.expand_more_rounded),
             showTrailingIcon: showTrailingIcon,
             trailingIconFocusNode: trailingIconFocusNode,
             label: label,
             hintText: hintText,
             helperText: helperText,
             selectedTrailingIcon:
                 selectedTrailingIcon ??
                 const m.Icon(m.Icons.expand_less_rounded),
             enableFilter: enableFilter,
             enableSearch: enableSearch,
             keyboardType: keyboardType,
             scrollPadding: scrollPadding,
             textStyle: textStyle,
             textAlign: textAlign,
             inputDecorationTheme: inputDecorationTheme,
             decorationBuilder: decorationBuilder,
             menuStyle: menuStyle,
             controller: controller,
             initialSelection: field.value,
             onSelected: onSelected,
             focusNode: focusNode,
             requestFocusOnTap: requestFocusOnTap,
             selectOnly: selectOnly,
             expandedInsets: expandedInsets,
             alignmentOffset: alignmentOffset,
             filterCallback: adaptFilter(
               field.context,
               filterCallback,
               field.value,
             ),
             searchCallback: adaptSearch(searchCallback),
             dropdownMenuEntries: entries,
             inputFormatters: inputFormatters,
             closeBehavior: closeBehavior,
             maxLines: maxLines,
             textInputAction: textInputAction,
             cursorHeight: cursorHeight,
             menuController: menuController,
             restorationId: restorationId,
             errorBuilder: errorBuilder,
           );
           return control.builder(field);
         },
       )),
       super(enabled: enabled);

  final m.FormFieldBuilder<T> _fieldBuilder;

  @override
  m.FormFieldBuilder<T> get builder => _fieldBuilder;
}
