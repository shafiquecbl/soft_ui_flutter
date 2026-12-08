import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('Changing chip finishes preserves geometry (dark: $dark)', (
      tester,
    ) async {
      for (final density in ThemeDensity.values) {
        ThemeData themeFor(ThemePreset preset) {
          final settings = ThemeSettings(
            preset: preset,
            density: density,
            radius: 8,
          );
          return dark
              ? SoftSurfaceTheme.dark(settings: settings)
              : SoftSurfaceTheme.light(settings: settings);
        }

        final soft = themeFor(ThemePreset.softSurface);
        final outline = themeFor(ThemePreset.outlined);
        List<Size>? original;
        for (final theme in [
          soft,
          outline,
          ControlFinish.outlined.applyTo(outline),
          ControlFinish.tonal.applyTo(outline),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Column(
                  children: [
                    ChoiceChip(
                      label: const Text('Active'),
                      selected: true,
                      onSelected: (_) {},
                    ),
                    FilterChip(
                      label: const Text('Review'),
                      selected: false,
                      onSelected: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final sizes = [
            tester.getSize(find.byType(ChoiceChip)),
            tester.getSize(find.byType(FilterChip)),
          ];
          original ??= sizes;
          expect(sizes, original);
        }
      }
    });
  }
}
