import 'package:material_ui/material_ui.dart' as m;

import '../surfaces/grouped_list_tiles.dart';

/// Groups list rows on the drawer surface.
class NavigationDrawer extends m.NavigationDrawer {
  const NavigationDrawer({
    super.key,
    required super.children,
    super.header,
    super.footer,
    super.backgroundColor,
    super.shadowColor,
    super.surfaceTintColor,
    super.elevation,
    super.indicatorColor,
    super.indicatorShape,
    super.onDestinationSelected,
    super.selectedIndex,
    super.tilePadding,
  });

  @override
  m.Widget build(m.BuildContext context) =>
      GroupedListTiles(outlinedOnly: true, child: super.build(context));
}
