import 'package:material_ui/material_ui.dart';

/// The original gallery preset. Branded themes use their own complete scheme.
ColorScheme presetColorScheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  const lime = Color(0xFFCEF391);
  const onLime = Color(0xFF142011);
  final outline = dark ? const Color(0xFF444B46) : const Color(0xFFDADDD7);
  return ColorScheme.fromSeed(seedColor: lime, brightness: brightness).copyWith(
    primary: lime,
    onPrimary: onLime,
    primaryContainer: lime,
    onPrimaryContainer: onLime,
    secondary: dark ? lime : const Color(0xFF47682D),
    onSecondary: dark ? onLime : Colors.white,
    secondaryContainer: dark ? const Color(0xFF2D3826) : const Color(0xFFEAF8D6),
    onSecondaryContainer: dark ? const Color(0xFFE4F5D4) : const Color(0xFF273622),
    onSurfaceVariant: dark ? const Color(0xFFB7BEB8) : const Color(0xFF555D57),
    surface: dark ? const Color(0xFF151917) : const Color(0xFFF6F6F7),
    surfaceContainerLow: dark ? const Color(0xFF222724) : Colors.white,
    onSurface: dark ? Colors.white : const Color(0xFF141816),
    outline: outline,
    outlineVariant: outline,
  );
}
