import 'package:material_ui/material_ui.dart';

import '../../foundations/app_radius.dart';
import '../../foundations/colors.dart';

BottomSheetThemeData bottomSheetTheme(AppColors colors) => BottomSheetThemeData(
  shape: AppRadius.topShape(24),
  backgroundColor: colors.overlaySurface,
  modalBackgroundColor: colors.overlaySurface,
  modalBarrierColor: colors.sheetBarrier,
  elevation: 0,
  modalElevation: 0,
  surfaceTintColor: Colors.transparent,
  clipBehavior: Clip.antiAlias,
  showDragHandle: true,
  dragHandleSize: const Size(32, 4),
  dragHandleColor: colors.hint.withValues(alpha: .55),
);
