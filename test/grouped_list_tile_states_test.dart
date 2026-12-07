import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  const customInk = Color(0xFF21425D);
  const customShape = StadiumBorder(side: BorderSide(color: customInk));
  for (final preset in SurfaceStyle.values) {
    for (final dark in [false, true]) {
      testWidgets(
        'Row surfaces retain their owner and explicit variants in ${preset.name} dark=$dark',
        (tester) async {
          final settings = ThemeSettings(surfaceStyle: preset);
          final theme = dark
              ? SoftSurfaceTheme.dark(settings: settings)
              : SoftSurfaceTheme.light(settings: settings);
          final owner = preset == SurfaceStyle.outlined;
          final inside = owner
              ? const RoundedRectangleBorder()
              : theme.listTileTheme.shape;
          final innerFill = owner
              ? Colors.transparent
              : theme.listTileTheme.tileColor;
          ShapeDecoration inkFor(String label) {
            final ancestors = find.ancestor(
              of: find.text(label),
              matching: find.byType(Ink),
            );
            return tester
                .widgetList<Ink>(ancestors)
                .map((ink) => ink.decoration)
                .whereType<ShapeDecoration>()
                .first;
          }

          Future<void> mount(Widget body) => tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Center(child: SizedBox(width: 320, child: body)),
              ),
            ),
          );
          const list = ListTile(title: Text('Grouped row'));
          for (final (index, card) in [
            const Card(child: list),
            const Card.filled(child: list),
            const Card.outlined(child: list),
          ].indexed) {
            await mount(
              ListView(
                children: [
                  const ListTile(title: Text('Standalone')),
                  card,
                  const Card(
                    child: ListTile(
                      title: Text('Override'),
                      shape: customShape,
                      tileColor: customInk,
                    ),
                  ),
                  ListTileTheme(
                    data: theme.listTileTheme.copyWith(
                      shape: customShape,
                      tileColor: customInk,
                    ),
                    child: const Card(
                      child: ListTile(title: Text('Local theme')),
                    ),
                  ),
                ],
              ),
            );
            final explicit = index != 0;
            expect(
              inkFor('Grouped row').shape,
              explicit ? const RoundedRectangleBorder() : inside,
              reason: 'Card variant index $index',
            );
            expect(
              inkFor('Grouped row').color,
              explicit ? Colors.transparent : innerFill,
            );
            expect(inkFor('Standalone').shape, theme.listTileTheme.shape);
            expect(inkFor('Standalone').color, theme.listTileTheme.tileColor);
            for (final label in ['Override', 'Local theme']) {
              expect(inkFor(label).shape, customShape);
              expect(inkFor(label).color, customInk);
            }
          }
          for (final drawer in [
            const Drawer(child: list),
            const NavigationDrawer(
              children: [
                list,
                NavigationDrawerDestination(
                  icon: Icon(Icons.folder),
                  label: Text('Files'),
                ),
              ],
            ),
          ]) {
            await mount(drawer);
            expect(inkFor('Grouped row').shape, inside);
            expect(inkFor('Grouped row').color, innerFill);
          }
          final controller = ExpansibleController();
          addTearDown(controller.dispose);
          await mount(
            ExpansionTile(
              controller: controller,
              title: const Text('Expand'),
              children: const [list],
            ),
          );
          expect(inkFor('Expand').shape, inside);
          await tester.tap(find.text('Expand'));
          await tester.pumpAndSettle();
          expect(controller.isExpanded, isTrue);
          expect(inkFor('Grouped row').shape, inside);
          expect(inkFor('Grouped row').color, innerFill);
          controller.collapse();
          await tester.pumpAndSettle();
          expect(find.text('Grouped row'), findsNothing);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }
}
