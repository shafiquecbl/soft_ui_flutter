import 'package:material_ui/material_ui.dart';

import '../../foundations/colors.dart';

TooltipThemeData tooltipTheme(AppColors colors, TextTheme typography) =>
    TooltipThemeData(
      decoration: BoxDecoration(
        color: colors.tooltip,
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: typography.titleSmall?.copyWith(color: colors.onOverlay),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
