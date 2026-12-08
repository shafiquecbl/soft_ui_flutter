import 'package:material_ui/material_ui.dart';

const WidgetStateProperty<Color?> noPressedOverlay =
    WidgetStateProperty<Color?>.fromMap({
      WidgetState.pressed: Colors.transparent,
      WidgetState.any: null,
    });

extension ButtonPressOverlay on ButtonStyle {
  // Material's styleFrom creates a pressed overlay whenever a foreground is set.
  ButtonStyle get withoutPressedOverlay => copyWith(
    overlayColor: WidgetStateProperty.resolveWith(
      (Set<WidgetState> states) =>
          noPressedOverlay.resolve(states) ?? overlayColor?.resolve(states),
    ),
  );
}
