import 'package:material_ui/material_ui.dart' as m;

import '../../foundations/app_radius.dart';
import '../../foundations/theme_geometry.dart';

/// Clips a grid image and both overlays to the shared surface shape.
class GridTile extends m.GridTile {
  const GridTile({super.key, super.header, super.footer, required super.child});
  @override
  m.Widget build(m.BuildContext context) => m.Material(
    color: m.CardTheme.of(context).color,
    shape:
        m.CardTheme.of(context).shape ??
        ThemeGeometry.of(context).shapeOr(AppRadius.r16Shape),
    clipBehavior: m.Clip.antiAlias,
    child: super.build(context),
  );
}
