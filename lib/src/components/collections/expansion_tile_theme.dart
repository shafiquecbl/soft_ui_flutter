import 'package:material_ui/material_ui.dart';

import '../../foundations/spacing.dart';

import '../../foundations/colors.dart';

ExpansionTileThemeData expansionTileTheme(
  AppColors palette,
  CardThemeData card,
) => ExpansionTileThemeData(
  backgroundColor: palette.card,
  collapsedBackgroundColor: palette.card,
  shape: card.shape,
  collapsedShape: card.shape,
  iconColor: palette.text,
  collapsedIconColor: palette.icon,
  textColor: palette.text,
  collapsedTextColor: palette.text,
  tilePadding: pageContentInset,
);
