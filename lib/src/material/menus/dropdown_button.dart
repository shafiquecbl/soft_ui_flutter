import 'package:material_ui/material_ui.dart' as m;

import '../../foundations/spacing.dart';
import 'legacy_dropdown_options.dart';

/// A Material dropdown with a Soft Surface field face and inset menu options.
class DropdownButton<T> extends m.DropdownButton<T> {
  DropdownButton({
    super.key,
    required super.items,
    super.selectedItemBuilder,
    super.value,
    super.hint,
    super.disabledHint,
    required super.onChanged,
    super.onTap,
    int? elevation,
    super.style,
    super.underline,
    super.icon,
    super.iconDisabledColor,
    super.iconEnabledColor,
    super.iconSize,
    super.isDense = true,
    super.isExpanded,
    super.itemHeight,
    super.menuWidth,
    super.focusColor,
    super.focusNode,
    super.autofocus,
    super.dropdownColor,
    super.menuMaxHeight,
    super.enableFeedback,
    super.alignment,
    super.borderRadius,
    super.padding,
    super.barrierDismissible,
    super.mouseCursor,
    super.dropdownMenuItemMouseCursor,
  }) : _elevation = elevation,
       super(elevation: elevation ?? 0);

  final int? _elevation;

  @override
  m.State<m.DropdownButton<T>> createState() => _DropdownButtonState<T>();
}

class _DropdownButtonState<T> extends m.State<DropdownButton<T>> {
  @override
  m.Widget build(m.BuildContext context) {
    final popup = m.PopupMenuTheme.of(context);
    final field = m.InputDecorationTheme.of(context);
    final enabled =
        widget.onChanged != null && (widget.items?.isNotEmpty ?? false);
    final direction = m.Directionality.of(context);
    final inset = (field.contentPadding ?? fieldContentInset).resolve(
      direction,
    );
    // An aligned SDK button already adds 16 dp at the start and 4 at the
    // end. Match the filled input's extra 4 dp text gap and 12 dp suffix
    // margin while anchoring its menu flush to the field.
    final contentPadding = m.EdgeInsetsDirectional.fromSTEB(
      ((direction == m.TextDirection.ltr ? inset.left : inset.right) + 4 - 16)
          .clamp(0, double.infinity),
      inset.top,
      8,
      inset.bottom,
    );
    final button = m.DropdownButton<T>(
      items: dropdownOptions(widget.items, widget.value),
      selectedItemBuilder:
          widget.selectedItemBuilder ?? closedOptions(widget.items),
      value: widget.value,
      hint: widget.hint,
      disabledHint: widget.disabledHint,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      elevation: widget._elevation ?? popup.elevation?.round() ?? 0,
      style: widget.style ?? m.DropdownMenuTheme.of(context).textStyle,
      underline: widget.underline ?? const m.SizedBox.shrink(),
      icon: widget.icon ?? const m.Icon(m.Icons.expand_more_rounded),
      iconEnabledColor:
          widget.iconEnabledColor ??
          m.Theme.of(context).colorScheme.onSurfaceVariant,
      iconDisabledColor: widget.iconDisabledColor,
      iconSize: widget.iconSize,
      isDense: widget.isDense,
      isExpanded: true,
      itemHeight: widget.itemHeight,
      menuWidth: widget.menuWidth,
      focusColor: widget.focusColor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      dropdownColor: widget.dropdownColor ?? legacyDropdownColor(context),
      menuMaxHeight: widget.menuMaxHeight,
      enableFeedback: widget.enableFeedback,
      alignment: widget.alignment,
      borderRadius: widget.borderRadius ?? dropdownRadius(context),
      padding: widget.padding ?? contentPadding,
      barrierDismissible: widget.barrierDismissible,
      mouseCursor: widget.mouseCursor,
      dropdownMenuItemMouseCursor: widget.dropdownMenuItemMouseCursor,
    );
    return m.Focus(
      canRequestFocus: false,
      skipTraversal: true,
      child: m.Builder(
        builder: (context) => m.Stack(
          fit: m.StackFit.passthrough,
          children: [
            m.Positioned.fill(
              child: m.ExcludeSemantics(
                child: m.InputDecorator(
                  decoration: m.InputDecoration(enabled: enabled),
                  isFocused: m.Focus.of(context).hasFocus,
                  child: const m.SizedBox.shrink(),
                ),
              ),
            ),
            dropdownInkTheme(
              context,
              m.ButtonTheme.fromButtonThemeData(
                data: m.ButtonTheme.of(context).copyWith(alignedDropdown: true),
                child: m.ConstrainedBox(
                  constraints: m.BoxConstraints(
                    minWidth: m.ButtonTheme.of(context).minWidth,
                  ),
                  child: widget.isExpanded
                      ? button
                      : m.IntrinsicWidth(child: button),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
