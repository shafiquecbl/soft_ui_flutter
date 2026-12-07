import 'package:material_ui/material_ui.dart' as m;

import '../../foundations/theme_geometry.dart';

/// A native segmented control with a card track and inset selection pills.
class SegmentedButton<T> extends m.SegmentedButton<T> {
  const SegmentedButton({
    super.key,
    required super.segments,
    required super.selected,
    super.onSelectionChanged,
    super.multiSelectionEnabled,
    super.emptySelectionAllowed,
    super.expandedInsets,
    super.style,
    super.showSelectedIcon = false,
    super.selectedIcon,
    super.direction,
  });

  static const styleFrom = m.SegmentedButton.styleFrom;

  @override
  m.State<m.SegmentedButton<T>> createState() => _SegmentedState<T>();
}

class _SegmentedState<T> extends m.State<SegmentedButton<T>> {
  @override
  m.Widget build(m.BuildContext context) {
    final theme = m.Theme.of(context);
    final style = m.SegmentedButtonTheme.of(context).style;
    final shape =
        widget.style?.shape?.resolve({}) ??
        style?.shape?.resolve({}) ??
        ThemeGeometry.of(context).shapeOr(const m.StadiumBorder());
    final surface = widget.style?.backgroundColor ?? style?.backgroundColor;
    final duration = m.MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final count = widget.segments.length;
    final horizontal = widget.direction == m.Axis.horizontal;
    final index = widget.segments.indexWhere(
      (s) => widget.selected.contains(s.value),
    );

    m.Widget pill(int i) {
      final states = {
        m.WidgetState.selected,
        if (!widget.segments[i].enabled || widget.onSelectionChanged == null)
          m.WidgetState.disabled,
      };
      return m.Padding(
        padding: const m.EdgeInsets.all(3),
        child: m.DecoratedBox(
          decoration: m.ShapeDecoration(
            color:
                surface?.resolve(states) ??
                theme.colorScheme.secondaryContainer,
            shape: shape,
          ),
          child: const m.SizedBox.expand(),
        ),
      );
    }

    // The native segments retain keyboard traversal, semantics, hit testing,
    // state overlays and their caller-provided labels and icons.
    final control = m.SegmentedButton<T>(
      segments: widget.segments,
      selected: widget.selected,
      onSelectionChanged: widget.onSelectionChanged,
      multiSelectionEnabled: widget.multiSelectionEnabled,
      emptySelectionAllowed: widget.emptySelectionAllowed,
      expandedInsets: widget.expandedInsets == null ? null : m.EdgeInsets.zero,
      style: (widget.style ?? const m.ButtonStyle()).copyWith(
        backgroundColor: const m.WidgetStatePropertyAll(m.Colors.transparent),
      ),
      showSelectedIcon: widget.showSelectedIcon,
      selectedIcon: widget.selectedIcon,
      direction: widget.direction,
    );
    final offset = count == 1 || index < 0 ? 0.0 : 2 * index / (count - 1) - 1;
    return m.Padding(
      padding: widget.expandedInsets ?? m.EdgeInsets.zero,
      child: m.DecoratedBox(
        decoration: m.ShapeDecoration(
          shape: shape,
          color: surface?.resolve({}) ?? theme.cardColor,
        ),
        child: m.Stack(
          children: [
            m.Positioned.fill(
              child: widget.multiSelectionEnabled
                  ? m.Flex(
                      direction: widget.direction,
                      children: [
                        for (var i = 0; i < count; i++)
                          m.Expanded(
                            child: m.AnimatedOpacity(
                              opacity:
                                  widget.selected.contains(
                                    widget.segments[i].value,
                                  )
                                  ? 1
                                  : 0,
                              duration: duration,
                              child: pill(i),
                            ),
                          ),
                      ],
                    )
                  : m.AnimatedAlign(
                      duration: duration,
                      curve: m.Curves.easeOutCubic,
                      alignment: m.AlignmentDirectional(
                        horizontal ? offset : 0,
                        horizontal ? 0 : offset,
                      ),
                      child: m.FractionallySizedBox(
                        widthFactor: horizontal ? 1 / count : 1,
                        heightFactor: horizontal ? 1 : 1 / count,
                        child: index < 0
                            ? const m.SizedBox.shrink()
                            : pill(index),
                      ),
                    ),
            ),
            control,
          ],
        ),
      ),
    );
  }
}
