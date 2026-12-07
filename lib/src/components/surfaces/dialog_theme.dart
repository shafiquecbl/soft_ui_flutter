import 'package:material_ui/material_ui.dart';

import '../../foundations/colors.dart';

DialogThemeData dialogTheme(AppColors colors) => DialogThemeData(
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
  backgroundColor: colors.overlaySurface,
  insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
  elevation: 0,
  surfaceTintColor: Colors.transparent,
);
