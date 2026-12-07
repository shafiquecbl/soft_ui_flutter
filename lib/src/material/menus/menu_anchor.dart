import 'package:material_ui/material_ui.dart' as m;

/// Shared defaults for the root menu trigger. All overlay entries continue to
/// read the ordinary MenuButtonTheme.
m.ButtonStyle menuTriggerStyle(m.BuildContext context) {
  final row = m.MenuButtonTheme.of(context).style;
  final fill = m.Theme.of(context).colorScheme.surfaceContainerLow;
  return m.ButtonStyle(
    backgroundColor: m.WidgetStateProperty.resolveWith(
      (states) => row?.backgroundColor?.resolve(states) ?? fill,
    ),
    minimumSize: const m.WidgetStatePropertyAll(m.Size(208, 48)),
    padding: const m.WidgetStatePropertyAll(
      m.EdgeInsets.symmetric(horizontal: 20),
    ),
  ).merge(row);
}

/// A native menu anchor with field-sized MenuItemButton triggers.
class MenuAnchor extends m.MenuAnchor {
  const MenuAnchor({
    super.key,
    super.controller,
    super.childFocusNode,
    super.style,
    super.alignmentOffset,
    super.reservedPadding,
    super.layerLink,
    super.clipBehavior,
    @Deprecated('Use consumeOutsideTap instead.') super.anchorTapClosesMenu,
    super.consumeOutsideTap,
    super.onOpen,
    super.onClose,
    super.crossAxisUnconstrained,
    super.useRootOverlay,
    super.animated,
    super.onAnimationStatusChanged,
    required super.menuChildren,
    super.builder,
    super.semanticLabel,
    super.child,
  });

  @override
  m.MenuAnchorChildBuilder? get builder {
    final buildAnchor = super.builder;
    if (buildAnchor == null && child == null) return null;
    return (context, controller, child) => m.MenuButtonTheme(
      data: m.MenuButtonThemeData(style: menuTriggerStyle(context)),
      child: buildAnchor?.call(context, controller, child) ?? child!,
    );
  }
}
