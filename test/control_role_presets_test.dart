import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  for (final dark in [false, true]) {
    for (final preset in ThemePreset.values) {
      testWidgets(
        '${preset.name} action roles and expanded search, dark=$dark',
        (tester) async {
          final settings = ThemeSettings(preset: preset);
          final theme = dark
              ? SoftSurfaceTheme.dark(settings: settings)
              : SoftSurfaceTheme.light(settings: settings);
          final outlined = preset == ThemePreset.outlined;
          final controller = SearchController();
          addTearDown(controller.dispose);
          for (final manual in [false, true]) {
            final effective = manual
                ? ControlFinish.outlined.applyTo(theme)
                : theme;
            await tester.pumpWidget(
              MaterialApp(
                theme: effective,
                home: Scaffold(
                  body: Column(
                    children: [
                      FilledButton(
                        onPressed: () {},
                        child: const Text('Confirm'),
                      ),
                      FilledButton.tonal(
                        onPressed: () {},
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        child: const Text('Elevated'),
                      ),
                      IconButton(
                        tooltip: 'Plain',
                        onPressed: () {},
                        icon: const Icon(Icons.close),
                      ),
                      SearchAnchor.bar(
                        searchController: controller,
                        suggestionsBuilder: (_, _) => [],
                      ),
                    ],
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            Material buttonFace(Finder trigger) => tester.widget<Material>(
              find
                  .descendant(of: trigger, matching: find.byType(Material))
                  .first,
            );
            final primary = buttonFace(
              find.widgetWithText(FilledButton, 'Confirm'),
            );
            final secondary = buttonFace(
              find.widgetWithText(FilledButton, 'Cancel'),
            );
            expect(primary.color, theme.colorScheme.primary);
            expect(secondary.color, isNot(primary.color));
            expect(buttonFace(find.byType(ElevatedButton)).color?.a, 1);
            expect(buttonFace(find.byType(IconButton)).color?.a, 0);
            controller.openView();
            await tester.pumpAndSettle();
            final back = find.byWidgetPredicate(
              (w) => w is IconButton && w.tooltip == 'Back',
            );
            final face = buttonFace(back);
            expect(
              face.color,
              manual || outlined
                  ? Colors.transparent
                  : theme.colorScheme.surfaceContainerLow,
            );
            expect(
              (face.shape as OutlinedBorder).side.style,
              manual || outlined ? BorderStyle.solid : BorderStyle.none,
            );
            controller.closeView(null);
            await tester.pumpAndSettle();
          }
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }
}
