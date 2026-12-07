import 'package:material_ui/material_ui.dart';

import '../../foundations/app_radius.dart';
import '../../foundations/colors.dart';
import '../../foundations/spacing.dart';

PopupMenuThemeData popupMenuTheme(AppColors palette, TextStyle label) =>
    PopupMenuThemeData(
      color: palette.overlaySurface,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => label.copyWith(
          color: states.contains(WidgetState.disabled)
              ? palette.scheme.onSurface.withValues(alpha: .38)
              : palette.scheme.onSurface,
        ),
      ),
      menuPadding: menuContentInset,
      position: PopupMenuPosition.under,
      shape: AppRadius.r16Shape.copyWith(side: palette.menuEdge),
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    );

// PopupMenuItem takes its height on the constructor. Share MenuItemButton's
// themed minimum, falling back to the framework touch target in other themes.
double popupItemHeight(BuildContext context) =>
    MenuButtonTheme.of(context).style?.minimumSize?.resolve({})?.height ??
    kMinInteractiveDimension;
