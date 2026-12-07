import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  testWidgets(
    'changing the card group preserves named cards and ordinary button colors',
    (tester) async {
      final base = SoftSurfaceTheme.light();
      const color = Color(0xFFE4EEED);
      const shape = StadiumBorder(side: BorderSide(width: 2));
      final theme = SoftSurfaceTheme.withCardSurface(
        base,
        color: color,
        shape: shape,
      );
      expect(theme.cardColor, base.cardColor);
      expect(theme.filledButtonTheme, base.filledButtonTheme);
      expect(theme.listTileTheme.tileColor, color);
      expect(theme.expansionTileTheme.shape, shape);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Column(
            children: [
              Card(child: Text('record')),
              Card.filled(child: Text('filled')),
              Card.outlined(child: Text('outlined')),
            ],
          ),
        ),
      );
      Material face(String label) => tester.widget<Material>(
        find
            .ancestor(of: find.text(label), matching: find.byType(Material))
            .first,
      );
      expect(face('record').shape, shape);
      expect(face('record').color, color);
      expect((face('filled').shape as OutlinedBorder).side, BorderSide.none);
      expect(
        (face('outlined').shape as OutlinedBorder).side.style,
        BorderStyle.solid,
      );
      expect(face('outlined').color, theme.colorScheme.surface);
    },
  );

  for (final preset in ThemePreset.values) {
    for (final dark in [false, true]) {
      testWidgets(
        '${preset.name} card faces and developer overrides, dark=$dark',
        (tester) async {
          final settings = ThemeSettings(preset: preset, radius: 8);
          final theme = dark
              ? SoftSurfaceTheme.dark(settings: settings)
              : SoftSurfaceTheme.light(settings: settings);
          const edge = StadiumBorder(side: BorderSide(width: 3));
          const swatch = Color(0xFF825820);
          for (final custom in [false, true]) {
            final data = custom
                ? theme.copyWith(
                    cardTheme: theme.cardTheme.copyWith(
                      color: swatch,
                      shape: edge,
                    ),
                  )
                : theme;
            await tester.pumpWidget(
              MaterialApp(
                theme: data,
                home: const Column(
                  children: [
                    Card(child: Text('default')),
                    Card.filled(child: Text('filled')),
                    Card.outlined(child: Text('outlined')),
                  ],
                ),
              ),
            );
            await tester.pumpAndSettle();
            Material face(String name) => tester.widget<Material>(
              find
                  .ancestor(
                    of: find.text(name),
                    matching: find.byType(Material),
                  )
                  .first,
            );
            expect(face('default').color, data.cardTheme.color);
            for (final name in ['filled', 'outlined']) {
              final surface = face(name);
              if (custom) {
                expect(surface.shape, edge);
                expect(surface.color, swatch);
              } else {
                final shape = surface.shape! as RoundedRectangleBorder;
                expect(shape.borderRadius, BorderRadius.circular(8));
                expect(
                  shape.side.style,
                  name == 'outlined' ? BorderStyle.solid : BorderStyle.none,
                );
                expect(
                  surface.color,
                  name == 'filled'
                      ? data.colorScheme.surfaceContainerHighest
                      : data.colorScheme.surface,
                );
              }
            }
            if (!custom && preset == ThemePreset.flat) {
              expect(face('default').color, data.scaffoldBackgroundColor);
              expect(
                data.inputDecorationTheme.fillColor,
                isNot(data.scaffoldBackgroundColor),
              );
            }
            if (!custom && preset == ThemePreset.layered) {
              expect(
                face('default').color,
                isNot(data.scaffoldBackgroundColor),
              );
              expect(
                (face('default').shape! as OutlinedBorder).side.style,
                BorderStyle.solid,
              );
            }
          }
        },
      );
    }
  }
}
