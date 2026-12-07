import 'package:material_ui/material_ui.dart' as m;

import '../../foundations/theme_geometry.dart';
import 'grouped_list_tiles.dart';

/// Applies the surface radius to exposed slice edges as gaps open or close.
class MergeableMaterial extends m.MergeableMaterial {
  const MergeableMaterial({
    super.key,
    super.mainAxis,
    super.elevation = 0,
    super.hasDividers,
    super.children,
    super.dividerColor,
  });
  @override
  m.State<m.MergeableMaterial> createState() => _SliceListState();
}

class _SliceListState extends m.State<MergeableMaterial> {
  @override
  m.Widget build(m.BuildContext context) {
    final theme = m.Theme.of(context);
    final custom = ThemeGeometry.of(context).radius;
    final radius = m.Radius.circular(custom ?? 16);
    final cardShape = m.CardTheme.of(context).shape;
    final edge = cardShape is m.OutlinedBorder
        ? cardShape.side
        : m.BorderSide.none;
    final items = widget.children;
    final rtl = m.Directionality.of(context) == m.TextDirection.rtl;
    m.MergeableMaterialItem surface(int i, m.MergeableMaterialItem item) {
      if (item is! m.MaterialSlice) return item;
      final start = i == 0 || items[i - 1] is m.MaterialGap;
      final end = i == items.length - 1 || items[i + 1] is m.MaterialGap;
      final first = start ? radius : m.Radius.zero;
      final last = end ? radius : m.Radius.zero;
      final corners = widget.mainAxis == m.Axis.vertical
          ? m.BorderRadius.vertical(top: first, bottom: last)
          : m.BorderRadius.horizontal(
              left: rtl ? last : first,
              right: rtl ? first : last,
            );
      return m.MaterialSlice(
        key: item.key,
        color: m.Colors.transparent,
        child: m.Material(
          animationDuration: m.MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : m.kThemeAnimationDuration,
          clipBehavior: m.Clip.antiAlias,
          color: item.color ?? m.CardTheme.of(context).color ?? theme.cardColor,
          shape: custom == null
              ? m.RoundedSuperellipseBorder(borderRadius: corners)
              : m.RoundedRectangleBorder(borderRadius: corners),
          child: m.DecoratedBox(
            position: m.DecorationPosition.foreground,
            decoration: m.BoxDecoration(
              borderRadius: corners,
              border: widget.mainAxis == m.Axis.vertical
                  ? m.Border(
                      left: edge,
                      right: edge,
                      top: start ? edge : m.BorderSide.none,
                      bottom: end ? edge : m.BorderSide.none,
                    )
                  : m.Border(
                      top: edge,
                      bottom: edge,
                      left: (rtl ? end : start) ? edge : m.BorderSide.none,
                      right: (rtl ? start : end) ? edge : m.BorderSide.none,
                    ),
            ),
            child: GroupedListTiles(child: item.child),
          ),
        ),
      );
    }

    return m.MergeableMaterial(
      mainAxis: widget.mainAxis,
      elevation: widget.elevation,
      hasDividers: widget.hasDividers,
      dividerColor: widget.dividerColor,
      children: [for (final (i, item) in items.indexed) surface(i, item)],
    );
  }
}
