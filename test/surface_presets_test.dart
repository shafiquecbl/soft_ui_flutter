import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  for (final brightness in Brightness.values) {
    final light = brightness == Brightness.light;
    final build = light ? SoftSurfaceTheme.light : SoftSurfaceTheme.dark;
    for (final preset in ThemePreset.values) {
      test('${preset.name} keeps its surfaces with a brand seed in ${brightness.name}', () {
        final base = build(settings: ThemeSettings(preset: preset));
        final branded = build(settings: ThemeSettings(preset: preset, seedColor: Colors.teal));
        expect(branded.colorScheme.primary, isNot(base.colorScheme.primary));
        expect(branded.scaffoldBackgroundColor, base.scaffoldBackgroundColor);
        expect(branded.cardTheme.color, base.cardTheme.color);
        expect(branded.cardTheme.shape, base.cardTheme.shape);
        expect(branded.inputDecorationTheme.fillColor, base.inputDecorationTheme.fillColor);
        expect(branded.popupMenuTheme.color, base.popupMenuTheme.color);
        expect(branded.shadowColor, base.shadowColor);
        expect(branded.colorScheme.outline, base.colorScheme.outline);
        expect(branded.colorScheme.onSurface, base.colorScheme.onSurface);
        expect(branded.colorScheme.error, base.colorScheme.error);
      });
    }
    for (final style in [SurfaceStyle.outlined, SurfaceStyle.tonal]) {
      final outlined = style == SurfaceStyle.outlined;
      group('${style.name} ${brightness.name}', () {
        final theme = build(settings: ThemeSettings(surfaceStyle: style));
        final scheme = theme.colorScheme;
        final field = theme.inputDecorationTheme;

        test('records, controls and selections have separate roles', () {
          expect(
            theme.cardTheme.color,
            outlined ? scheme.surface : scheme.surfaceContainerLow,
          );
          if (light) {
            expect(scheme.surface, Colors.white);
            if (!outlined) expect(theme.cardColor, const Color(0xFFF3F3F3));
          }
          final recordShape = theme.cardTheme.shape! as OutlinedBorder;
          expect(
            recordShape.side.style,
            outlined ? BorderStyle.solid : BorderStyle.none,
          );
          expect(theme.expansionTileTheme.collapsedShape, recordShape);
          expect(theme.carouselViewTheme.shape, recordShape);
          final table = theme.dataTableTheme;
          expect((table.decoration! as ShapeDecoration).shape, recordShape);
          expect(
            table.dataRowColor!.resolve({WidgetState.selected}),
            scheme.secondaryContainer,
          );
          expect(theme.listTileTheme.tileColor, theme.cardColor);
          expect(
            theme.listTileTheme.selectedTileColor,
            scheme.secondaryContainer,
          );
          expect(theme.chipTheme.side, BorderSide.none);
          expect(
            theme.chipTheme.color!.resolve({}),
            scheme.surfaceContainerLow,
          );
          expect(
            theme.chipTheme.color!.resolve({WidgetState.selected}),
            isNot(theme.chipTheme.color!.resolve({})),
          );
          expect(field.fillColor, theme.cardColor);
          expect(field.enabledBorder!.borderSide.style, recordShape.side.style);
          expect(field.focusedBorder!.borderSide.color, scheme.secondary);
          expect(field.errorBorder!.borderSide.color, isNot(scheme.secondary));
        });

        test(
          'open surfaces stay opaque with one menu perimeter at each radius',
          () {
            for (final radius in [null, 8.0, 0.0]) {
              final t = build(
                settings: ThemeSettings(surfaceStyle: style, radius: radius),
              );
              final popup = t.popupMenuTheme;
              final panel = popup.color!;
              expect(
                panel,
                light ? scheme.surface : scheme.surfaceContainerHigh,
              );
              expect(panel.a, 1);
              final edge = (popup.shape! as OutlinedBorder).side;
              expect(edge, BorderSide(color: scheme.outlineVariant));
              for (final menu in [
                t.menuTheme.style!,
                t.dropdownMenuTheme.menuStyle!,
              ]) {
                expect(menu.backgroundColor!.resolve({}), panel);
                expect(menu.side!.resolve({}), edge);
                expect(menu.elevation!.resolve({}), 0);
              }
              final command = t.menuButtonTheme.style!;
              expect(command.side!.resolve({}), BorderSide.none);
              expect(
                command.side!.resolve({WidgetState.focused})!.color,
                scheme.secondary,
              );
              expect(
                command.backgroundColor!.resolve({WidgetState.selected}),
                scheme.secondaryContainer,
              );
              expect(t.dialogTheme.backgroundColor, panel);
              expect(t.bottomSheetTheme.modalBackgroundColor, panel);
              expect(t.datePickerTheme.backgroundColor, panel);
              expect(t.datePickerTheme.rangePickerBackgroundColor, panel);
              expect(t.timePickerTheme.backgroundColor, panel);
              expect(t.timePickerTheme.dialBackgroundColor, isNot(panel));
            }
          },
        );

        test('compact and comfortable controls keep their colour and focus roles for a custom seed', () {
          for (final density in ThemeDensity.values) {
            final custom = build(
              settings: ThemeSettings(
                surfaceStyle: style,
                radius: 4,
                pressFeedback: true,
                density: density,
                seedColor: const Color(0xFF8F437B),
              ),
            );
            final branded = custom.colorScheme;
            final compact = density == ThemeDensity.compact;
            final chip = custom.chipTheme;
            const selected = {WidgetState.selected};
            const disabledSelected = {
              WidgetState.disabled,
              WidgetState.selected,
            };
            final selectedFill = chip.color!.resolve(selected)!;
            final ink = WidgetStateProperty.resolveAs(
              chip.labelStyle!.color!,
              selected,
            );
            expect(selectedFill, branded.secondaryContainer);
            expect(ink, branded.onSecondaryContainer);
            expect(chip.checkmarkColor, ink);
            expect(
              WidgetStateProperty.resolveAs(chip.deleteIconColor, selected),
              ink,
            );
            expect(
              WidgetStateProperty.resolveAs(
                chip.labelStyle!.color,
                disabledSelected,
              ),
              branded.onSurfaceVariant,
            );
            expect(
              custom.menuButtonTheme.style!.overlayColor!.resolve({
                WidgetState.pressed,
              }),
              isNot(Colors.transparent),
            );
            expect(
              custom.menuButtonTheme.style!.side!.resolve({
                WidgetState.focused,
              })!.color,
              branded.primary,
            );
            expect(
              custom.popupMenuTheme.menuPadding,
              compact ? const EdgeInsets.all(4) : const EdgeInsets.all(6),
            );
            expect(
              custom.dropdownMenuTheme.menuStyle!.padding!.resolve({}),
              custom.popupMenuTheme.menuPadding,
            );
            expect(
              custom.listTileTheme.selectedColor,
              branded.onSecondaryContainer,
            );
            expect(
              custom.listTileTheme.selectedTileColor,
              branded.secondaryContainer,
            );
          }
        });
        test(
          'menu text, active labels and focus remain legible on their surfaces',
          () {
            double contrast(Color a, Color b) {
              final lighter = a.computeLuminance();
              final darker = b.computeLuminance();
              return lighter >= darker
                  ? (lighter + .05) / (darker + .05)
                  : (darker + .05) / (lighter + .05);
            }

            final popup = theme.popupMenuTheme;
            expect(
              contrast(popup.labelTextStyle!.resolve({})!.color!, popup.color!),
              greaterThanOrEqualTo(4.5),
            );
            const selected = {WidgetState.selected};
            final ink = WidgetStateProperty.resolveAs(
              theme.chipTheme.labelStyle!.color!,
              selected,
            );
            expect(
              contrast(ink, theme.chipTheme.color!.resolve(selected)!),
              greaterThanOrEqualTo(4.5),
            );
            expect(
              contrast(field.focusedBorder!.borderSide.color, field.fillColor!),
              greaterThanOrEqualTo(3),
            );
            final checkEdge = WidgetStateProperty.resolveAs<BorderSide?>(
              theme.checkboxTheme.side,
              {},
            )!;
            expect(
              contrast(
                checkEdge.color,
                theme.checkboxTheme.fillColor!.resolve({})!,
              ),
              greaterThanOrEqualTo(3),
            );
          },
        );
      });
    }
    test(
      'tonal seeded surfaces and explicit scheme precedence in ${brightness.name}',
      () {
        const seed = Color(0xFF4A588A);
        final source = ColorScheme.fromSeed(
          seedColor: seed,
          brightness: brightness,
        );
        final generated = build(
          settings: ThemeSettings(
            surfaceStyle: SurfaceStyle.tonal,
            seedColor: seed,
          ),
        );
        final original = build(settings: ThemeSettings(surfaceStyle: SurfaceStyle.tonal));
        expect(generated.cardColor, original.cardColor);
        expect(
          generated.scaffoldBackgroundColor,
          original.scaffoldBackgroundColor,
        );
        final exact = build(
          settings: ThemeSettings(
            surfaceStyle: SurfaceStyle.tonal,
            seedColor: seed,
            lightScheme: light ? source : null,
            darkScheme: light ? null : source,
          ),
        );
        expect(exact.colorScheme, source);
        expect(exact.cardColor, source.surfaceContainerLow);
      },
    );
  }
}
