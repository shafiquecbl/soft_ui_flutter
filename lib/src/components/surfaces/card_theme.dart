import 'package:material_ui/material_ui.dart';

import '../../foundations/app_radius.dart';
import '../../foundations/colors.dart';

CardThemeData cardTheme(AppColors colors) => CardThemeData(
  clipBehavior: Clip.antiAlias,
  color: colors.card,
  shape: AppRadius.r16Shape,
  elevation: 0,
  margin: EdgeInsets.zero,
);
