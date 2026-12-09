import 'package:material_ui/material_ui.dart';

import 'theme_settings.dart';

/// Component roles that have a distinct treatment in the original preset.
final class AppColors {
  const AppColors(
    this.scheme, {
    required this.usesPresetSurfaces,
    required this.usesPresetAccent,
    required this.style,
    this.preset,
  });

  final ColorScheme scheme;
  final bool usesPresetSurfaces;
  final bool usesPresetAccent;
  final SurfaceStyle style;
  final ThemePreset? preset;
  bool get outlined => style == SurfaceStyle.outlined;
  bool get _dark => scheme.brightness == Brightness.dark;

  Color get background => scheme.surface;
  bool get cardEdge => outlined || preset == ThemePreset.layered;
  Color get card => outlined || preset == ThemePreset.flat
      ? scheme.surface
      : scheme.surfaceContainerLow;
  Color get fieldSurface =>
      preset == ThemePreset.flat ? scheme.surfaceContainerLow : card;

  Color get overlaySurface {
    if (preset == ThemePreset.layered) {
      return _dark
          ? scheme.surfaceContainerHigh
          : scheme.surfaceContainerLowest;
    }
    if (style == SurfaceStyle.soft) return card;
    return _dark ? scheme.surfaceContainerHigh : scheme.surface;
  }

  BorderSide get menuEdge =>
      style == SurfaceStyle.soft && preset != ThemePreset.layered
      ? BorderSide.none
      : BorderSide(color: scheme.outlineVariant);
  Color get divider => scheme.outline;
  Color get hint => scheme.onSurfaceVariant;
  Color get text => scheme.onSurface;
  Color get shadow => usesPresetSurfaces ? Colors.transparent : scheme.shadow;
  Color get disabled => usesPresetSurfaces
      ? (_dark ? const Color(0xFF959D97) : const Color(0xFF777E78))
      : scheme.onSurface.withValues(alpha: .38);
  Color get icon => usesPresetSurfaces
      ? (_dark ? const Color(0xFFE7ECE8) : const Color(0xFF242A25))
      : scheme.onSurface;

  Color get fieldError => usesPresetSurfaces
      ? (_dark ? const Color(0xFFFFB4AB) : const Color(0xFF9D3228))
      : scheme.error;
  Color get fieldFocus => usesPresetAccent ? scheme.secondary : scheme.primary;

  Color get radioSelectedFill => usesPresetAccent
      ? (_dark ? const Color(0xFFD3F6B5) : const Color(0xFFE6FBD6))
      : scheme.primaryContainer;
  Color get radioSelectedOutline =>
      usesPresetAccent ? const Color(0xFF128511) : scheme.primary;
  Color get radioOutline => usesPresetSurfaces
      ? (_dark ? const Color(0xFFDCDEE0) : const Color(0xFF85868C))
      : scheme.outline;
  Color get checkOutline =>
      usesPresetAccent ? scheme.onSecondaryContainer : scheme.primary;
  Color get switchThumb => usesPresetSurfaces ? Colors.white : scheme.outline;

  Color get snackBar => usesPresetSurfaces
      ? (_dark ? overlaySurface : const Color(0xFF292D2A))
      : scheme.inverseSurface;
  Color get tooltip =>
      usesPresetSurfaces ? const Color(0xFF373B39) : scheme.inverseSurface;
  Color get onOverlay =>
      usesPresetSurfaces ? Colors.white : scheme.onInverseSurface;
  Color get overlayAction => usesPresetAccent || (usesPresetSurfaces && _dark)
      ? scheme.primary
      : scheme.inversePrimary;
  Color get sheetBarrier =>
      usesPresetSurfaces ? Colors.black54 : scheme.scrim.withValues(alpha: .54);

  Color get navigationIndicatorInk =>
      usesPresetAccent ? scheme.secondary : scheme.onSecondaryContainer;
  Color get chipSelected =>
      usesPresetAccent && !_dark ? scheme.primary : scheme.secondaryContainer;
  Color get selectionInk =>
      usesPresetAccent ? scheme.onSurface : scheme.onSecondaryContainer;
  Color get pickerSelection => usesPresetAccent
      ? Color.alphaBlend(
          scheme.primary.withValues(alpha: .25),
          scheme.secondaryContainer,
        )
      : scheme.secondaryContainer;
}
