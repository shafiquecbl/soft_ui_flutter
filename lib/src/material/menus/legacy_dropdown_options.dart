import 'package:flutter/rendering.dart' show OverflowBoxFit;

import 'package:material_ui/material_ui.dart';

import '../../foundations/app_radius.dart';
import '../../foundations/theme_geometry.dart';

// Material's legacy route painter accepts a fill and radius, but no side.
// Use the neighbouring surface tone when its panel would blend into the page.
Color? legacyDropdownColor(BuildContext context) {
  final popup = PopupMenuTheme.of(context);
  final scheme = Theme.of(context).colorScheme;
  final shape = popup.shape;
  if (shape is OutlinedBorder &&
      shape.side.style == BorderStyle.solid &&
      popup.color == scheme.surface) {
    return scheme.surfaceContainerLow;
  }
  return popup.color;
}

BorderRadius dropdownRadius(BuildContext context) =>
    switch (PopupMenuTheme.of(context).shape) {
      RoundedSuperellipseBorder(:final borderRadius) ||
      RoundedRectangleBorder(
        :final borderRadius,
      ) => borderRadius.resolve(Directionality.of(context)),
      _ => ThemeGeometry.of(context).borderRadiusOr(AppRadius.r16),
    };

// The SDK draws rectangular ink under every dropdown option. Capture a local
// theme in its route and draw the same interaction on the shaped face instead.
Widget dropdownInkTheme(BuildContext context, Widget child) => Theme(
  data: Theme.of(context).copyWith(
    focusColor: Colors.transparent,
    hoverColor: Colors.transparent,
    highlightColor: Colors.transparent,
    splashFactory: NoSplash.splashFactory,
  ),
  child: child,
);

List<DropdownMenuItem<T>>? dropdownOptions<T>(
  List<DropdownMenuItem<T>>? items,
  T? value,
) => items
    ?.map(
      (item) => DropdownMenuItem<T>(
        key: item.key,
        value: item.value,
        enabled: item.enabled,
        onTap: item.onTap,
        child: _DropdownOption(
          selected: item.value == value,
          enabled: item.enabled,
          alignment: item.alignment,
          child: item.child,
        ),
      ),
    )
    .toList();

DropdownButtonBuilder closedOptions<T>(List<DropdownMenuItem<T>>? items) =>
    (_) => [
      for (final item in items ?? <DropdownMenuItem<T>>[])
        Align(alignment: item.alignment, widthFactor: 1, child: item.child),
    ];

class _DropdownOption extends StatefulWidget {
  const _DropdownOption({
    required this.selected,
    required this.enabled,
    required this.alignment,
    required this.child,
  });

  final bool selected;
  final bool enabled;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  State<_DropdownOption> createState() => _DropdownOptionState();
}

class _DropdownOptionState extends State<_DropdownOption> {
  bool hovered = false;
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = MenuButtonTheme.of(context).style;
    final states = {
      if (!widget.enabled) WidgetState.disabled,
      if (widget.selected) WidgetState.selected,
      if (widget.enabled && hovered) WidgetState.hovered,
      if (widget.enabled && pressed) WidgetState.pressed,
      if (widget.enabled &&
          Focus.of(context).hasFocus &&
          FocusManager.instance.highlightMode == FocusHighlightMode.traditional)
        WidgetState.focused,
    };
    final shape = style?.shape?.resolve(states) ?? const StadiumBorder();
    final background =
        style?.backgroundColor?.resolve(states) ?? Colors.transparent;
    final ink =
        style?.foregroundColor?.resolve(states) ??
        (widget.enabled ? null : theme.disabledColor);
    // The SDK already supplies 16 logical pixels on both inline edges and
    // kMaterialListPadding above the first row. Match that outer inset on all sides.
    const rowGap = 3.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth + 2 * (16 - kMaterialListPadding.top - rowGap);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: rowGap),
          child: OverflowBox(
            minWidth: width,
            maxWidth: width,
            fit: OverflowBoxFit.deferToChild,
            child: MouseRegion(
              onEnter: (_) => setState(() => hovered = true),
              onExit: (_) => setState(() => hovered = false),
              child: Listener(
                onPointerDown: (_) => setState(() => pressed = true),
                onPointerUp: (_) => setState(() => pressed = false),
                onPointerCancel: (_) => setState(() => pressed = false),
                child: Semantics(
                  selected: widget.selected,
                  enabled: widget.enabled,
                  child: Material(
                    color: pressed
                        ? Color.alphaBlend(
                            style?.overlayColor?.resolve(states) ??
                                Colors.transparent,
                            background,
                          )
                        : background,
                    shape: shape.copyWith(side: style?.side?.resolve(states)),
                    textStyle: DefaultTextStyle.of(context).style
                        .copyWith(color: ink),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 42),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: widget.alignment,
                                child: widget.child,
                              ),
                            ),
                            if (widget.selected)
                              ExcludeSemantics(
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: ink ?? theme.colorScheme.secondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
