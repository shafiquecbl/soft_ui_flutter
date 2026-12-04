import 'package:material_ui/material_ui.dart';

MaterialBannerThemeData bannerTheme(
  ColorScheme colorScheme,
  TextTheme typography,
) => MaterialBannerThemeData(
  backgroundColor: colorScheme.secondaryContainer,
  dividerColor: Colors.transparent,
  elevation: 0,
  contentTextStyle: typography.bodyMedium?.copyWith(
    color: colorScheme.onSecondaryContainer,
  ),
  leadingPadding: const EdgeInsetsDirectional.only(end: 8),
  // MaterialBanner already adds 8 dp around its action bar.
  padding: const EdgeInsetsDirectional.only(
    start: 16,
    end: 9,
    top: 2,
    bottom: 2,
  ),
);
