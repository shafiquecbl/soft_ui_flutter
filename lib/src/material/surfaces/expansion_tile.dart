import 'package:material_ui/material_ui.dart' as m;

import 'grouped_list_tiles.dart';

/// Scopes the expandable surface around its native header and body.
class ExpansionTile extends m.ExpansionTile {
  const ExpansionTile({
    super.key,
    super.leading,
    required super.title,
    super.subtitle,
    super.onExpansionChanged,
    super.children,
    super.trailing,
    super.showTrailingIcon,
    super.initiallyExpanded,
    super.maintainState,
    super.tilePadding,
    super.expandedCrossAxisAlignment,
    super.expandedAlignment,
    super.childrenPadding,
    super.backgroundColor,
    super.collapsedBackgroundColor,
    super.textColor,
    super.collapsedTextColor,
    super.iconColor,
    super.collapsedIconColor,
    super.shape,
    super.collapsedShape,
    super.clipBehavior,
    super.controlAffinity,
    super.controller,
    super.dense,
    super.splashColor,
    super.visualDensity,
    super.minTileHeight,
    super.enableFeedback,
    super.enabled,
    super.expansionAnimationStyle,
    super.internalAddSemanticForOnTap,
    super.statesController,
  });

  @override
  m.State<m.ExpansionTile> createState() => _ExpansionState();
}

class _ExpansionState extends m.State<ExpansionTile> {
  @override
  m.Widget build(m.BuildContext context) => GroupedListTiles(
    outlinedOnly: true,
    child: m.ExpansionTile(
      leading: widget.leading,
      title: widget.title,
      subtitle: widget.subtitle,
      onExpansionChanged: widget.onExpansionChanged,
      children: widget.children,
      trailing: widget.trailing,
      showTrailingIcon: widget.showTrailingIcon,
      initiallyExpanded: widget.initiallyExpanded,
      maintainState: widget.maintainState,
      tilePadding: widget.tilePadding,
      expandedCrossAxisAlignment: widget.expandedCrossAxisAlignment,
      expandedAlignment: widget.expandedAlignment,
      childrenPadding: widget.childrenPadding,
      backgroundColor: widget.backgroundColor,
      collapsedBackgroundColor: widget.collapsedBackgroundColor,
      textColor: widget.textColor,
      collapsedTextColor: widget.collapsedTextColor,
      iconColor: widget.iconColor,
      collapsedIconColor: widget.collapsedIconColor,
      shape: widget.shape,
      collapsedShape: widget.collapsedShape,
      clipBehavior: widget.clipBehavior,
      controlAffinity: widget.controlAffinity,
      controller: widget.controller,
      dense: widget.dense,
      splashColor: widget.splashColor,
      visualDensity: widget.visualDensity,
      minTileHeight: widget.minTileHeight,
      enableFeedback: widget.enableFeedback,
      enabled: widget.enabled,
      expansionAnimationStyle: widget.expansionAnimationStyle,
      internalAddSemanticForOnTap: widget.internalAddSemanticForOnTap,
      statesController: widget.statesController,
    ),
  );
}
