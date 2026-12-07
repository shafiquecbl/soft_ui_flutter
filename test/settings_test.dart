import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('rejects invalid radius and mismatched explicit schemes', () {
    for (final radius in [-1.0, double.infinity, double.nan]) {
      expect(() => ThemeSettings(radius: radius), throwsArgumentError);
    }
    final dark = ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark);
    expect(() => ThemeSettings(lightScheme: dark), throwsArgumentError);
  });

  test('outlined surfaces preserve the card stroke and selected chip across radius settings', () {
    for (final radius in [null, 8.0]) {
      final settings = ThemeSettings(surfaceStyle: SurfaceStyle.outlined, radius: radius);
      for (final theme in [
        SoftSurfaceTheme.light(settings: settings),
        SoftSurfaceTheme.dark(settings: settings),
      ]) {
        final card = theme.cardTheme;
        expect(card.color, theme.scaffoldBackgroundColor);
        expect((card.shape! as OutlinedBorder).side.color, theme.colorScheme.outlineVariant);
        expect((card.shape! as OutlinedBorder).side.style, BorderStyle.solid);
        final chips = theme.chipTheme.color!;
        if (theme.brightness == Brightness.light) {
          expect(chips.resolve({}), const Color(0xFFF4F4F4));
        }
        expect(chips.resolve({WidgetState.selected}), isNot(chips.resolve({})));
      }
    }
  });

  test('press feedback is opt-in and preserves the selected shape', () {
    final base = AppMaterialTheme.light();
    final themed = AppMaterialTheme.light(settings: ThemeSettings(radius: 4, pressFeedback: true));
    const pressed = {WidgetState.pressed};
    expect(base.filledButtonTheme.style!.overlayColor!.resolve(pressed), Colors.transparent);
    final style = themed.filledButtonTheme.style!;
    expect(style.overlayColor!.resolve(pressed), isNot(Colors.transparent));
    expect(style.overlayColor!.resolve({WidgetState.disabled, WidgetState.pressed}), isNull);
    expect((style.shape!.resolve(pressed)! as RoundedRectangleBorder).borderRadius, BorderRadius.circular(4));
  });
  for (final brightness in Brightness.values) {
    final factory = brightness == Brightness.light ? AppMaterialTheme.light : AppMaterialTheme.dark;
    test('density and radius compose in ${brightness.name}', () {
      final standard = factory();
      final compact = factory(settings: ThemeSettings(radius: 4, density: ThemeDensity.compact));
      expect(ThemeGeometry.ofTheme(compact).radius, 4);
      expect(ThemeGeometry.ofTheme(compact).sectionGap, lessThan(ThemeGeometry.ofTheme(standard).sectionGap));
      expect(
        compact.inputDecorationTheme.contentPadding,
        isNot(standard.inputDecorationTheme.contentPadding),
      );
      expect(compact.filledButtonTheme.style!.minimumSize!.resolve({})!.height, greaterThanOrEqualTo(48));
      expect(
        (compact.inputDecorationTheme.errorBorder! as OutlineInputBorder).borderRadius,
        BorderRadius.circular(4),
      );
      expect(ThemeGeometry.ofTheme(standard).radius, isNull);
    });
  }
}
