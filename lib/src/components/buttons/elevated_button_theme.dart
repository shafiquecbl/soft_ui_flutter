import 'package:material_ui/material_ui.dart';

import 'action_button_geometry.dart';

ElevatedButtonThemeData elevatedButtonThemeData(ColorScheme scheme) =>
    ElevatedButtonThemeData(
      style: actionButtonGeometry.copyWith(
        // A neutral label keeps the light raised surface readable with a lime brand.
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.disabled) ? null : scheme.onSurface,
        ),
        elevation: WidgetStateProperty.fromMap(const {
          WidgetState.disabled: 0.0,
          WidgetState.pressed: 1.0,
          WidgetState.hovered: 1.0,
          WidgetState.any: 0.5,
        }),
      ),
    );
