import 'package:material_ui/material_ui.dart' as m;

import 'menu_anchor.dart';

/// Top-level submenu triggers use the field-sized face. Nested entries retain
/// Material's directional submenu indicator and native hover/keyboard behavior.
class SubmenuButton extends m.SubmenuButton {
  const SubmenuButton({
    super.key,
    super.onHover,
    super.onFocusChange,
    super.onOpen,
    super.onClose,
    super.controller,
    super.style,
    super.menuStyle,
    super.alignmentOffset,
    super.clipBehavior,
    super.focusNode,
    super.statesController,
    super.leadingIcon,
    super.trailingIcon,
    super.submenuIcon,
    super.useRootOverlay,
    super.hoverOpenDelay,
    super.animated,
    super.onAnimationStatusChanged,
    required super.menuChildren,
    required super.child,
  });

  static final styleFrom = m.SubmenuButton.styleFrom;

  @override
  m.State<m.SubmenuButton> createState() => _SubmenuButtonState();
}

class _SubmenuButtonState extends m.State<SubmenuButton> {
  @override
  m.Widget build(m.BuildContext context) {
    final topLevel =
        context.findAncestorWidgetOfExactType<m.SubmenuButton>() == null &&
        context.findAncestorWidgetOfExactType<m.MenuAnchor>() == null &&
        context.findAncestorWidgetOfExactType<MenuAnchor>() == null;
    final trigger = menuTriggerStyle(context);
    return m.SubmenuButton(
      onHover: widget.onHover,
      onFocusChange: widget.onFocusChange,
      onOpen: widget.onOpen,
      onClose: widget.onClose,
      controller: widget.controller,
      style: topLevel
          ? (widget.style?.merge(trigger) ?? trigger)
          : widget.style,
      menuStyle: widget.menuStyle,
      alignmentOffset: widget.alignmentOffset,
      clipBehavior: widget.clipBehavior,
      focusNode: widget.focusNode,
      statesController: widget.statesController,
      leadingIcon: widget.leadingIcon,
      trailingIcon:
          widget.trailingIcon ??
          (topLevel ? const m.Icon(m.Icons.expand_more_rounded) : null),
      submenuIcon: widget.submenuIcon,
      useRootOverlay: widget.useRootOverlay,
      hoverOpenDelay: widget.hoverOpenDelay,
      animated: widget.animated,
      onAnimationStatusChanged: widget.onAnimationStatusChanged,
      menuChildren: widget.menuChildren,
      child: widget.child,
    );
  }
}
