import 'package:material_ui/material_ui.dart';

/// Component roles that have a distinct treatment in the original preset.
final class AppColors {
  const AppColors(this.scheme, {required this.isPreset});

  final ColorScheme scheme;
  final bool isPreset;
  bool get _dark => scheme.brightness == Brightness.dark;

  Color get background => scheme.surface;
  Color get card => scheme.surfaceContainerLow;
  Color get divider => scheme.outline;
  Color get hint => scheme.onSurfaceVariant;
  Color get text => scheme.onSurface;
  Color get shadow => isPreset ? Colors.transparent : scheme.shadow;
  Color get disabled => isPreset
      ? (_dark ? const Color(0xFF959D97) : const Color(0xFF777E78))
      : scheme.onSurface.withValues(alpha: .38);
  Color get icon => isPreset ? (_dark ? const Color(0xFFE7ECE8) : const Color(0xFF242A25)) : scheme.onSurface;

  Color get fieldError =>
      isPreset ? (_dark ? const Color(0xFFFFB4AB) : const Color(0xFF9D3228)) : scheme.error;
  Color get fieldFocus => isPreset ? scheme.secondary : scheme.primary;

  Color get radioSelectedFill =>
      isPreset ? (_dark ? const Color(0xFFD3F6B5) : const Color(0xFFE6FBD6)) : scheme.primaryContainer;
  Color get radioSelectedOutline => isPreset ? const Color(0xFF128511) : scheme.primary;
  Color get radioOutline =>
      isPreset ? (_dark ? const Color(0xFFDCDEE0) : const Color(0xFF85868C)) : scheme.outline;
  Color get checkOutline => isPreset ? scheme.onSecondaryContainer : scheme.primary;
  Color get switchThumb => isPreset ? Colors.white : scheme.outline;

  Color get snackBar => isPreset ? (_dark ? card : const Color(0xFF292D2A)) : scheme.inverseSurface;
  Color get tooltip => isPreset ? const Color(0xFF373B39) : scheme.inverseSurface;
  Color get onOverlay => isPreset ? Colors.white : scheme.onInverseSurface;
  Color get overlayAction => isPreset ? scheme.primary : scheme.inversePrimary;
  Color get sheetBarrier => isPreset ? Colors.black54 : scheme.scrim.withValues(alpha: .54);

  Color get navigationIndicatorInk => isPreset ? scheme.secondary : scheme.onSecondaryContainer;
  Color get chipSelected => isPreset && !_dark ? scheme.primary : scheme.secondaryContainer;
  Color get selectionInk => isPreset ? scheme.onSurface : scheme.onSecondaryContainer;
  Color get pickerSelection => isPreset
      ? Color.alphaBlend(scheme.primary.withValues(alpha: .25), scheme.secondaryContainer)
      : scheme.secondaryContainer;
}
