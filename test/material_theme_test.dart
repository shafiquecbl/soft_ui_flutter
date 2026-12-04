import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  for (final brightness in Brightness.values) {
    final theme = brightness == Brightness.light
        ? AppMaterialTheme.light()
        : AppMaterialTheme.dark();

    test('public theme contract in ${brightness.name}', () {
      expect(theme.brightness, brightness);
      expect(theme.cardTheme.color, theme.colorScheme.surfaceContainerLow);
      expect(theme.cardTheme.shape, AppRadius.r16Shape);
      expect(theme.cardTheme.elevation, 0);
      expect(
        theme.textTheme.bodyMedium?.fontFamily,
        'packages/soft_ui_flutter/Poppins',
      );
      expect(theme.extension<CountdownColors>(), isNotNull);
      expect(theme.extension<BadgePalette>(), isNotNull);
      expect(theme.extension<AppMediaColors>(), isNotNull);
      expect(
        theme.filledButtonTheme.style?.minimumSize?.resolve({}),
        const Size(64, 52),
      );
      expect(theme.filledButtonTheme.style?.backgroundColor, isNull);
    });

    test(
      'component overrides preserve other theme roles in ${brightness.name}',
      () {
        final custom = theme.copyWith(
          cardTheme: theme.cardTheme.copyWith(elevation: 2),
        );
        final reset = custom.copyWith(cardTheme: const CardThemeData());

        expect(custom.cardTheme.elevation, 2);
        expect(custom.cardTheme.shape, theme.cardTheme.shape);
        expect(reset.cardTheme, const CardThemeData());
        expect(reset.colorScheme, theme.colorScheme);
        expect(reset.textTheme, theme.textTheme);
        expect(reset.filledButtonTheme, theme.filledButtonTheme);
        expect(theme.cardTheme.elevation, 0);
      },
    );
  }
}
