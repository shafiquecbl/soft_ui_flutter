import 'package:material_ui/material_ui.dart';

import '../../foundations/colors.dart';

SnackBarThemeData snackBarTheme(
  AppColors colors,
  TextTheme typography,
  CardThemeData card,
) => SnackBarThemeData(
  behavior: SnackBarBehavior.floating,
  elevation: 0,
  shape: card.shape,
  backgroundColor: colors.snackBar,
  contentTextStyle: typography.bodyMedium?.copyWith(color: colors.onOverlay),
  actionTextColor: colors.overlayAction,
);
