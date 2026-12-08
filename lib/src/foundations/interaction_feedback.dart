import 'package:material_ui/material_ui.dart';

/// Opt-in state layers for controls whose preset suppresses pressed ink.
ThemeData withInteractionFeedback(ThemeData theme) {
  final ink = theme.colorScheme.onSurface;
  final overlay = WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.disabled)) return null;
    if (states.contains(WidgetState.pressed)) return ink.withValues(alpha: .12);
    if (states.contains(WidgetState.focused)) return ink.withValues(alpha: .12);
    if (states.contains(WidgetState.hovered)) return ink.withValues(alpha: .08);
    return null;
  });
  ButtonStyle withOverlay(ButtonStyle? style) =>
      (style ?? const ButtonStyle()).copyWith(overlayColor: overlay);
  return theme.copyWith(
    splashFactory: InkRipple.splashFactory,
    splashColor: ink.withValues(alpha: .12),
    highlightColor: ink.withValues(alpha: .08),
    focusColor: ink.withValues(alpha: .12),
    hoverColor: ink.withValues(alpha: .08),
    menuButtonTheme: MenuButtonThemeData(
      style: withOverlay(theme.menuButtonTheme.style),
    ),
    segmentedButtonTheme: theme.segmentedButtonTheme.copyWith(
      style: withOverlay(theme.segmentedButtonTheme.style),
    ),
    checkboxTheme: theme.checkboxTheme.copyWith(overlayColor: overlay),
    switchTheme: theme.switchTheme.copyWith(overlayColor: overlay),
    searchBarTheme: theme.searchBarTheme.copyWith(overlayColor: overlay),
    filledButtonTheme: FilledButtonThemeData(
      style: withOverlay(theme.filledButtonTheme.style),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: withOverlay(theme.elevatedButtonTheme.style),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: withOverlay(theme.outlinedButtonTheme.style),
    ),
    textButtonTheme: TextButtonThemeData(
      style: withOverlay(theme.textButtonTheme.style),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: withOverlay(theme.iconButtonTheme.style),
    ),
  );
}
