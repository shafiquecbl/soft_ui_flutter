import 'package:material_ui/material_ui.dart' as m;

/// Material's editable or select-only menu with the active choice marked.
class DropdownMenu<T> extends m.DropdownMenu<T> {
  const DropdownMenu({
    super.key,
    super.enabled,
    super.width,
    super.menuHeight,
    super.leadingIcon,
    super.trailingIcon,
    super.showTrailingIcon,
    super.trailingIconFocusNode,
    super.label,
    super.hintText,
    super.helperText,
    super.errorText,
    super.selectedTrailingIcon,
    super.enableFilter,
    super.enableSearch,
    super.keyboardType,
    super.textStyle,
    super.textAlign,
    super.inputDecorationTheme,
    super.decorationBuilder,
    super.menuStyle,
    super.controller,
    super.initialSelection,
    super.onSelected,
    super.focusNode,
    super.requestFocusOnTap,
    super.selectOnly,
    super.expandedInsets,
    super.filterCallback,
    super.searchCallback,
    super.alignmentOffset,
    required super.dropdownMenuEntries,
    super.inputFormatters,
    super.closeBehavior,
    super.maxLines,
    super.textInputAction,
    super.cursorHeight,
    super.restorationId,
    super.menuController,
    super.scrollPadding,
  });

  @override
  m.State<m.DropdownMenu<T>> createState() => _DropdownState<T>();
}

class _DropdownState<T> extends m.State<DropdownMenu<T>> {
  late T? selected = widget.initialSelection;
  @override
  void didUpdateWidget(DropdownMenu<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSelection != widget.initialSelection) {
      selected = widget.initialSelection;
    }
  }

  @override
  m.Widget build(m.BuildContext context) => DropdownEntries<T>(
    entries: widget.dropdownMenuEntries,
    selected: selected,
    width: widget.width,
    builder: (entries) => m.DropdownMenu<T>(
      enabled: widget.enabled,
      width: widget.width,
      menuHeight: widget.menuHeight,
      leadingIcon: widget.leadingIcon,
      trailingIcon:
          widget.trailingIcon ?? const m.Icon(m.Icons.expand_more_rounded),
      showTrailingIcon: widget.showTrailingIcon,
      trailingIconFocusNode: widget.trailingIconFocusNode,
      label: widget.label,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      selectedTrailingIcon:
          widget.selectedTrailingIcon ??
          const m.Icon(m.Icons.expand_less_rounded),
      enableFilter: widget.enableFilter,
      enableSearch: widget.enableSearch,
      keyboardType: widget.keyboardType,
      textStyle: widget.textStyle,
      textAlign: widget.textAlign,
      inputDecorationTheme: widget.inputDecorationTheme,
      decorationBuilder: widget.decorationBuilder,
      menuStyle: widget.menuStyle,
      controller: widget.controller,
      initialSelection: widget.initialSelection,
      onSelected: (value) {
        if (selected != value) {
          setState(() => selected = value);
        }
        widget.onSelected?.call(value);
      },
      focusNode: widget.focusNode,
      requestFocusOnTap: widget.requestFocusOnTap,
      selectOnly: widget.selectOnly,
      expandedInsets: widget.expandedInsets,
      filterCallback: adaptFilter(context, widget.filterCallback, selected),
      searchCallback: adaptSearch(widget.searchCallback),
      alignmentOffset: widget.alignmentOffset,
      dropdownMenuEntries: entries,
      inputFormatters: widget.inputFormatters,
      closeBehavior: widget.closeBehavior,
      maxLines: widget.maxLines,
      textInputAction: widget.textInputAction,
      cursorHeight: widget.cursorHeight,
      restorationId: widget.restorationId,
      menuController: widget.menuController,
      scrollPadding: widget.scrollPadding,
    ),
  );
}

/// Material resets the keyboard highlight when the entries list changes identity.
class DropdownEntries<T> extends m.StatefulWidget {
  const DropdownEntries({
    required this.entries,
    required this.selected,
    required this.width,
    required this.builder,
  });
  final List<m.DropdownMenuEntry<T>> entries;
  final T? selected;
  final double? width;
  final m.Widget Function(List<m.DropdownMenuEntry<T>>) builder;

  @override
  m.State<DropdownEntries<T>> createState() => _EntriesState<T>();
}

class _EntriesState<T> extends m.State<DropdownEntries<T>> {
  late List<m.DropdownMenuEntry<T>> styled;
  void refresh() =>
      styled = selectedEntries(context, widget.entries, widget.selected);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    refresh();
  }

  @override
  void didUpdateWidget(DropdownEntries<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.entries != oldWidget.entries ||
        widget.selected != oldWidget.selected) {
      refresh();
    }
  }

  @override
  m.Widget build(m.BuildContext context) {
    final field = widget.builder(styled);
    final minimum = m.DropdownMenuTheme.of(context).menuStyle?.minimumSize
        ?.resolve({})
        ?.width;
    if (widget.width != null || minimum == null) return field;
    return m.ConstrainedBox(
      constraints: m.BoxConstraints(minWidth: minimum),
      child: field,
    );
  }
}

class _SelectedEntry<T> extends m.DropdownMenuEntry<T> {
  _SelectedEntry(this.original, m.Color? fill, m.Color? ink)
    : super(
        value: original.value,
        label: original.label,
        labelWidget: m.Semantics(
          selected: true,
          child: original.labelWidget ?? m.Text(original.label),
        ),
        leadingIcon: original.leadingIcon,
        enabled: original.enabled,
        trailingIcon:
            original.trailingIcon ??
            m.ExcludeSemantics(
              child: m.Icon(m.Icons.check_rounded, size: 18, color: ink),
            ),
        style: (original.style ?? const m.ButtonStyle()).merge(
          m.ButtonStyle(
            backgroundColor: m.WidgetStatePropertyAll(fill),
            foregroundColor: ink == null ? null : m.WidgetStatePropertyAll(ink),
          ),
        ),
      );

  final m.DropdownMenuEntry<T> original;
}

List<m.DropdownMenuEntry<T>> selectedEntries<T>(
  m.BuildContext context,
  List<m.DropdownMenuEntry<T>> entries,
  T? selected,
) {
  final style = m.MenuButtonTheme.of(context).style;
  const states = {m.WidgetState.selected};
  return [
    for (final entry in entries)
      if (selected != null && entry.value == selected && entry.enabled)
        _SelectedEntry(
          entry,
          style?.backgroundColor?.resolve(states),
          style?.foregroundColor?.resolve(states),
        )
      else
        entry,
  ];
}

List<m.DropdownMenuEntry<T>> _originals<T>(
  List<m.DropdownMenuEntry<T>> entries,
) => [
  for (final entry in entries)
    if (entry is _SelectedEntry<T>) entry.original else entry,
];

m.FilterCallback<T>? adaptFilter<T>(
  m.BuildContext context,
  m.FilterCallback<T>? callback,
  T? selected,
) => callback == null
    ? null
    : (entries, query) => selectedEntries(
        context,
        callback(_originals(entries), query),
        selected,
      );

m.SearchCallback<T>? adaptSearch<T>(m.SearchCallback<T>? callback) =>
    callback == null
    ? null
    : (entries, query) => callback(_originals(entries), query);
