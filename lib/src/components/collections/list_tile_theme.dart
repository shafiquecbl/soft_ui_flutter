import 'package:material_ui/material_ui.dart';

import '../../foundations/colors.dart';

ListTileThemeData listTileTheme(CardThemeData card, AppColors palette) =>
    ListTileThemeData(
      shape: card.shape,
      tileColor: card.color,
      selectedTileColor: palette.scheme.secondaryContainer,
      selectedColor: palette.scheme.onSecondaryContainer,
      controlAffinity: ListTileControlAffinity.trailing,
      contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 8),
    );
