import 'package:material_ui/material_ui.dart' as m;

import '../surfaces/grouped_list_tiles.dart';

/// Groups list rows on the drawer surface.
class Drawer extends m.Drawer {
  const Drawer({
    super.key,
    super.backgroundColor,
    super.elevation,
    super.shadowColor,
    super.surfaceTintColor,
    super.shape,
    super.width,
    super.child,
    super.semanticLabel,
    super.clipBehavior,
  });

  @override
  m.Widget build(m.BuildContext context) => GroupedListTiles(
    outlinedOnly: true,
    child: m.Drawer(
      backgroundColor: backgroundColor,
      elevation: elevation,
      shadowColor: shadowColor,
      surfaceTintColor: surfaceTintColor,
      shape: shape,
      width: width,
      child: child,
      semanticLabel: semanticLabel,
      clipBehavior: clipBehavior,
    ),
  );
}
