import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart' as m;

/// Uses the native Material route, callbacks, keyboard navigation and state.
class PopupMenuButton<T> extends m.PopupMenuButton<T> {
  const PopupMenuButton({
    super.key,
    required super.itemBuilder,
    super.initialValue,
    super.onOpened,
    super.onSelected,
    super.onCanceled,
    super.tooltip,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.padding = m.EdgeInsets.zero,
    super.menuPadding,
    super.child,
    super.borderRadius,
    super.splashRadius,
    m.Widget? icon,
    super.iconSize,
    super.offset = const m.Offset(0, 4),
    super.enabled,
    super.shape,
    super.color,
    super.iconColor,
    super.enableFeedback,
    super.constraints = const m.BoxConstraints(minWidth: 192, maxWidth: 280),
    super.position,
    super.clipBehavior = m.Clip.antiAlias,
    super.useRootNavigator,
    super.popUpAnimationStyle,
    super.routeSettings,
    super.style,
    super.requestFocus,
  }) : super(
         icon:
             icon ??
             (child == null ? const m.Icon(m.Icons.more_horiz_rounded) : null),
       );

  @override
  m.PopupMenuItemBuilder<T> get itemBuilder => (context) {
    final entries = super.itemBuilder(context);
    if (initialValue == null) return entries;
    return [
      for (final item in entries)
        if (item.represents(initialValue) &&
            (item is PopupMenuItem<T> || item is CheckedPopupMenuItem<T>))
          _SelectedPopupEntry<T>(
            item,
            color ??
                m.PopupMenuTheme.of(context).color ??
                m.Theme.of(context).colorScheme.surfaceContainer,
          )
        else
          item,
    ];
  };
}

// Keep the native route's initial-value positioning while covering its
// rectangular highlight beneath the selected, rounded entry.
class _SelectedPopupEntry<T> extends m.PopupMenuEntry<T> {
  const _SelectedPopupEntry(this.entry, this.panelColor);
  final m.PopupMenuEntry<T> entry;
  final m.Color panelColor;

  @override
  double get height => entry.height;

  @override
  bool represents(T? value) => entry.represents(value);

  @override
  m.State<_SelectedPopupEntry<T>> createState() =>
      _SelectedPopupEntryState<T>();
}

class _SelectedPopupEntryState<T> extends m.State<_SelectedPopupEntry<T>> {
  @override
  m.Widget build(m.BuildContext context) =>
      m.ColoredBox(color: widget.panelColor, child: widget.entry);
}

class PopupMenuItem<T> extends m.PopupMenuItem<T> {
  const PopupMenuItem({
    super.key,
    super.value,
    super.onTap,
    super.enabled,
    super.height = 44,
    super.padding = const m.EdgeInsets.symmetric(horizontal: 12),
    super.textStyle,
    super.labelTextStyle,
    super.mouseCursor,
    required super.child,
  });

  @override
  m.PopupMenuItemState<T, m.PopupMenuItem<T>> createState() =>
      _PopupItemState<T>();
}

class CheckedPopupMenuItem<T> extends m.CheckedPopupMenuItem<T> {
  const CheckedPopupMenuItem({
    super.key,
    super.value,
    super.checked,
    super.enabled,
    super.padding = const m.EdgeInsets.symmetric(horizontal: 12),
    super.height = 44,
    super.labelTextStyle,
    super.mouseCursor,
    super.child,
    super.onTap,
  });

  @override
  m.PopupMenuItemState<T, m.CheckedPopupMenuItem<T>> createState() =>
      _CheckedPopupItemState<T>();
}

m.Widget _popupFace(
  m.BuildContext context,
  bool selected,
  bool enabled,
  m.Widget child,
) {
  final style = m.MenuButtonTheme.of(context).style;
  final states = {
    if (selected) m.WidgetState.selected,
    if (!enabled) m.WidgetState.disabled,
  };
  final shape = style?.shape?.resolve(states) ?? const m.StadiumBorder();
  return m.Material(
    shape: shape.copyWith(side: style?.side?.resolve(states)),
    color: style?.backgroundColor?.resolve(states) ?? m.Colors.transparent,
    clipBehavior: m.Clip.antiAlias,
    child: child,
  );
}

m.Widget _popupLabel(
  m.BuildContext context,
  m.Widget? label,
  bool selected,
  bool enabled,
) {
  if (!selected) return label ?? const m.SizedBox.shrink();
  final style = m.MenuButtonTheme.of(context).style;
  final color = enabled
      ? style?.foregroundColor?.resolve({m.WidgetState.selected})
      : m.Theme.of(context).disabledColor;
  return m.DefaultTextStyle.merge(
    style: m.TextStyle(color: color),
    child: m.Row(
      children: [
        m.Expanded(child: label ?? const m.SizedBox.shrink()),
        m.ExcludeSemantics(
          child: m.Icon(
            m.Icons.check_rounded,
            size: 18,
            color: color ?? m.Theme.of(context).colorScheme.secondary,
          ),
        ),
      ],
    ),
  );
}

class _PopupItemState<T> extends m.PopupMenuItemState<T, m.PopupMenuItem<T>> {
  bool get selected =>
      context.findAncestorWidgetOfExactType<_SelectedPopupEntry<T>>() != null;

  @override
  m.Widget buildChild() =>
      _popupLabel(context, widget.child, selected, widget.enabled);

  @override
  m.Widget build(m.BuildContext context) =>
      _popupFace(context, selected, widget.enabled, super.build(context));

  @override
  m.Widget buildSemantics({required m.Widget child}) => m.Semantics(
    selected: selected,
    child: super.buildSemantics(child: child),
  );
}

class _CheckedPopupItemState<T>
    extends m.PopupMenuItemState<T, m.CheckedPopupMenuItem<T>> {
  @override
  m.Widget buildChild() =>
      _popupLabel(context, widget.child, widget.checked, widget.enabled);

  @override
  m.Widget build(m.BuildContext context) =>
      _popupFace(context, widget.checked, widget.enabled, super.build(context));

  @override
  m.Widget buildSemantics({required m.Widget child}) => m.Semantics(
    role: SemanticsRole.menuItemCheckbox,
    checked: widget.checked,
    enabled: widget.enabled,
    button: true,
    child: child,
  );
}
