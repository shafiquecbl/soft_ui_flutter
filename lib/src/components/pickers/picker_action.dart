import 'package:material_ui/material_ui.dart';

import '../../foundations/spacing.dart';

ButtonStyle pickerAction(ColorScheme colors, {required bool confirm}) =>
    TextButton.styleFrom(
      alignment: Alignment.center,
      minimumSize: const Size(96, 36),
      fixedSize: const Size.fromWidth(96),
      padding: pageContentInset,
      shape: const StadiumBorder(),
      foregroundColor: confirm ? colors.onPrimary : colors.onSurface,
      backgroundColor: confirm ? colors.primary : null,
      disabledBackgroundColor: confirm ? colors.surface : null,
      disabledForegroundColor: colors.onSurface.withValues(alpha: .38),
    );
