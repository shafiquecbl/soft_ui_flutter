import 'package:material_ui/material_ui.dart' as m;

import 'grouped_list_tiles.dart';

/// Native expansion behavior inside the same clipped surface as a themed card.
class ExpansionPanelList extends m.ExpansionPanelList {
  const ExpansionPanelList({
    super.key,
    super.children,
    super.expansionCallback,
    super.animationDuration,
    super.expandedHeaderPadding = m.EdgeInsets.zero,
    super.dividerColor,
    super.elevation = 0,
    super.expandIconColor,
    super.materialGapSize,
  }) : _radio = false;
  const ExpansionPanelList.radio({
    super.key,
    super.children,
    super.expansionCallback,
    super.animationDuration,
    super.initialOpenPanelValue,
    super.expandedHeaderPadding = m.EdgeInsets.zero,
    super.dividerColor,
    super.elevation = 0,
    super.expandIconColor,
    super.materialGapSize,
  }) : _radio = true,
       super.radio();
  final bool _radio;

  @override
  m.State<m.ExpansionPanelList> createState() => _PanelListState();
}

class _PanelListState extends m.State<ExpansionPanelList> {
  @override
  m.Widget build(m.BuildContext context) {
    final panels = widget._radio
        ? m.ExpansionPanelList.radio(
            children: widget.children,
            initialOpenPanelValue: widget.initialOpenPanelValue,
            expansionCallback: widget.expansionCallback,
            animationDuration: widget.animationDuration,
            expandedHeaderPadding: widget.expandedHeaderPadding,
            dividerColor: widget.dividerColor,
            elevation: widget.elevation,
            expandIconColor: widget.expandIconColor,
            materialGapSize: widget.materialGapSize,
          )
        : m.ExpansionPanelList(
            children: widget.children,
            expansionCallback: widget.expansionCallback,
            animationDuration: widget.animationDuration,
            expandedHeaderPadding: widget.expandedHeaderPadding,
            dividerColor: widget.dividerColor,
            elevation: widget.elevation,
            expandIconColor: widget.expandIconColor,
            materialGapSize: widget.materialGapSize,
          );
    final theme = m.Theme.of(context);
    final face = m.CardTheme.of(context).color;
    // The native expansion slices paint their default fill using cardColor.
    final body = face == null || face == theme.cardColor
        ? panels
        : m.Theme(
            data: theme.copyWith(cardColor: face),
            child: panels,
          );
    return m.Card(
      clipBehavior: m.Clip.antiAlias,
      margin: m.EdgeInsets.zero,
      child: GroupedListTiles(child: body),
    );
  }
}
