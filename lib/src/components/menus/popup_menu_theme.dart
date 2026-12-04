import 'package:material_ui/material_ui.dart';

import '../../foundations/spacing.dart';

PopupMenuThemeData popupThemeForCard(CardThemeData card) => PopupMenuThemeData(
  color: card.color,
  menuPadding: menuContentInset,
  position: PopupMenuPosition.under,
  shape: card.shape,
  elevation: 0,
  shadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
);

// PopupMenuItem takes its height on the constructor. Share MenuItemButton's
// themed minimum, falling back to the framework touch target in other themes.
double popupItemHeight(BuildContext context) =>
    MenuButtonTheme.of(context).style?.minimumSize?.resolve({})?.height ??
    kMinInteractiveDimension;
