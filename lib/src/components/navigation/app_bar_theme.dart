import 'package:material_ui/material_ui.dart';

import '../../foundations/colors.dart';

AppBarTheme appBarTheme(AppColors colors, TextTheme typography) => AppBarTheme(
  elevation: 0,
  scrolledUnderElevation: 0,
  titleSpacing: 0,
  toolbarHeight: 56,
  actionsPadding: const EdgeInsetsDirectional.only(end: 8),
  backgroundColor: colors.background,
  surfaceTintColor: Colors.transparent,
  titleTextStyle: typography.titleLarge?.copyWith(fontWeight: FontWeight.w600),
  centerTitle: false,
  iconTheme: IconThemeData(color: colors.text),
);
