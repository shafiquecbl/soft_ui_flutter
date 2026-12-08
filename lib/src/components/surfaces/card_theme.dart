import 'package:material_ui/material_ui.dart';

import '../../foundations/app_radius.dart';
import '../../foundations/colors.dart';

CardThemeData cardTheme(AppColors colors) => CardThemeData(
  clipBehavior: Clip.antiAlias,
  color: colors.card,
  shape: colors.cardEdge
      ? AppRadius.r16Shape.copyWith(
          side: BorderSide(color: colors.scheme.outlineVariant),
        )
      : AppRadius.r16Shape,
  elevation: 0,
  margin: EdgeInsets.zero,
);
