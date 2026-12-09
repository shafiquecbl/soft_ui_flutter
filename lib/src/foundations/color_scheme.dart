import 'package:material_ui/material_ui.dart';

import 'theme_settings.dart';

ColorScheme seededColorScheme(
  Brightness brightness,
  Color seed,
  SurfaceStyle style,
) {
  final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
  return presetColorScheme(brightness, style).copyWith(
    primary: scheme.primary,
    onPrimary: scheme.onPrimary,
    primaryContainer: scheme.primaryContainer,
    onPrimaryContainer: scheme.onPrimaryContainer,
    primaryFixed: scheme.primaryFixed,
    primaryFixedDim: scheme.primaryFixedDim,
    onPrimaryFixed: scheme.onPrimaryFixed,
    onPrimaryFixedVariant: scheme.onPrimaryFixedVariant,
    inversePrimary: scheme.inversePrimary,
    secondary: scheme.secondary,
    onSecondary: scheme.onSecondary,
    secondaryContainer: scheme.secondaryContainer,
    onSecondaryContainer: scheme.onSecondaryContainer,
    secondaryFixed: scheme.secondaryFixed,
    secondaryFixedDim: scheme.secondaryFixedDim,
    onSecondaryFixed: scheme.onSecondaryFixed,
    onSecondaryFixedVariant: scheme.onSecondaryFixedVariant,
    surfaceTint: scheme.surfaceTint,
  );
}

ColorScheme presetColorScheme(Brightness brightness, SurfaceStyle style) {
  final dark = brightness == Brightness.dark;
  const lime = Color(0xFFCEF391);
  const onLime = Color(0xFF142011);
  final outline = dark ? const Color(0xFF444B46) : const Color(0xFFDADDD7);
  final canvas = dark ? const Color(0xFF151917) : const Color(0xFFF6F6F7);
  final soft = style == SurfaceStyle.soft;
  final controls = switch (style) {
    SurfaceStyle.soft => dark ? const Color(0xFF222724) : Colors.white,
    SurfaceStyle.outlined =>
      dark ? const Color(0xFF222724) : const Color(0xFFF4F4F4),
    SurfaceStyle.tonal =>
      dark ? const Color(0xFF262B28) : const Color(0xFFF3F3F3),
  };
  return ColorScheme.fromSeed(seedColor: lime, brightness: brightness).copyWith(
    primary: lime,
    onPrimary: onLime,
    primaryContainer: lime,
    onPrimaryContainer: onLime,
    secondary: dark
        ? (soft ? lime : const Color(0xFF98BE80))
        : const Color(0xFF47682D),
    onSecondary: dark ? onLime : Colors.white,
    secondaryContainer: dark
        ? const Color(0xFF2D3826)
        : const Color(0xFFEAF8D6),
    onSecondaryContainer: dark
        ? const Color(0xFFE4F5D4)
        : const Color(0xFF273622),
    onSurfaceVariant: dark ? const Color(0xFFB7BEB8) : const Color(0xFF555D57),
    surface: !soft && !dark ? Colors.white : canvas,
    surfaceContainerLow: controls,
    surfaceContainerHigh: !soft && dark ? const Color(0xFF303632) : null,
    onSurface: dark ? Colors.white : const Color(0xFF141816),
    outline: outline,
    outlineVariant: outline,
  );
}
