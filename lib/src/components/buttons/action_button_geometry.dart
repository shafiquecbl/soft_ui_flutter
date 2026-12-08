import 'package:material_ui/material_ui.dart';

import '../../foundations/press_overlay.dart';

// M3 supplies the stadium shape, labelLarge and each variant's paired colors.
const actionButtonGeometry = ButtonStyle(
  minimumSize: WidgetStatePropertyAll(Size(64, 52)),
  padding: WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: 22, vertical: 12),
  ),
  overlayColor: noPressedOverlay,
);
