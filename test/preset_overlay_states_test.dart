import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as sdk;
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

const items = [
  DropdownMenuItem(value: 'Week', child: Text('Week')),
  DropdownMenuItem(value: 'Month', child: Text('Month')),
];
const entries = [
  DropdownMenuEntry(value: 'Week', label: 'Week'),
  DropdownMenuEntry(value: 'Month', label: 'Month'),
];

void main() {
  for (final preset in [SurfaceStyle.outlined, SurfaceStyle.tonal]) {
    for (final dark in [false, true]) {
      final settings = ThemeSettings(surfaceStyle: preset, radius: 12);
      final theme = dark
          ? SoftSurfaceTheme.dark(settings: settings)
          : SoftSurfaceTheme.light(settings: settings);
      final description = '${preset.name} ${theme.brightness.name}';

      Future<void> mount(WidgetTester tester, Widget child) =>
          tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Center(child: SizedBox(width: 300, child: child)),
              ),
            ),
          );

      void checkPanel(WidgetTester tester, Finder inside) {
        final expected = theme.popupMenuTheme.color;
        final matches = tester
            .widgetList<Material>(
              find.ancestor(of: inside, matching: find.byType(Material)),
            )
            .where((panel) {
              final shape = panel.shape;
              return panel.color == expected &&
                  shape is OutlinedBorder &&
                  shape.side.style == BorderStyle.solid;
            });
        expect(
          matches,
          isNotEmpty,
          reason: 'An opaque themed panel encloses the options',
        );
        expect(expected!.a, 1);
      }

      void checkSelection(WidgetTester tester) {
        final check = find.byIcon(Icons.check_rounded).hitTestable();
        expect(check, findsOneWidget);
        final faces = tester.widgetList<Material>(
          find.ancestor(of: check, matching: find.byType(Material)),
        );
        expect(
          faces.any((m) => m.color == theme.colorScheme.secondaryContainer),
          isTrue,
        );
      }

      testWidgets('Popup and modern dropdown routes · $description', (
        tester,
      ) async {
        String? selected;
        await mount(
          tester,
          PopupMenuButton<String>(
            child: const Text('This week'),
            initialValue: 'Week',
            onSelected: (v) => selected = v,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Week', child: Text('Week')),
              PopupMenuItem(value: 'Month', child: Text('Month')),
            ],
          ),
        );
        await tester.tap(find.text('This week'));
        await tester.pumpAndSettle();
        checkPanel(tester, find.text('Month'));
        checkSelection(tester);
        await tester.tap(find.text('Month'));
        await tester.pumpAndSettle();
        expect(selected, 'Month');

        for (final form in [false, true]) {
          selected = null;
          await mount(
            tester,
            form
                ? DropdownMenuFormField<String>(
                    initialSelection: 'Week',
                    dropdownMenuEntries: entries,
                    onSelected: (v) => selected = v,
                  )
                : DropdownMenu<String>(
                    initialSelection: 'Week',
                    dropdownMenuEntries: entries,
                    onSelected: (v) => selected = v,
                  ),
          );
          await tester.tap(find.byType(sdk.IconButton).first);
          await tester.pumpAndSettle();
          final next = find.text('Month').hitTestable().last;
          checkPanel(tester, next);
          checkSelection(tester);
          await tester.tap(next);
          await tester.pumpAndSettle();
          expect(selected, 'Month');
        }
      });

      testWidgets(
        'Legacy dropdown route fill, selection and explicit override · $description',
        (tester) async {
          for (final form in [false, true]) {
            for (final override in [null, const Color(0xFF657B91)]) {
              String? selected;
              await mount(
                tester,
                form
                    ? DropdownButtonFormField<String>(
                        initialValue: 'Week',
                        items: items,
                        dropdownColor: override,
                        onChanged: (v) => selected = v,
                      )
                    : DropdownButton<String>(
                        value: 'Week',
                        items: items,
                        dropdownColor: override,
                        onChanged: (v) => selected = v,
                      ),
              );
              final field = tester.widget<sdk.DropdownButton<String>>(
                find.byWidgetPredicate(
                  (w) =>
                      w is sdk.DropdownButton<String> &&
                      w is! DropdownButton<String>,
                ),
              );
              final expected =
                  override ??
                  (!dark
                      ? theme.colorScheme.surfaceContainerLow
                      : theme.popupMenuTheme.color);
              expect(field.dropdownColor, expected);
              expect(field.dropdownColor, isNot(theme.scaffoldBackgroundColor));
              await tester.tap(find.byIcon(Icons.expand_more_rounded));
              await tester.pumpAndSettle();
              expect(find.byType(ListView), findsOneWidget);
              checkSelection(tester);
              await tester.tap(find.text('Month').last);
              await tester.pumpAndSettle();
              expect(selected, 'Month');
            }
          }
        },
      );

      testWidgets(
        'Autocomplete, nested menu and search groups · $description',
        (tester) async {
          await mount(
            tester,
            Autocomplete<String>(optionsBuilder: (_) => ['North', 'South']),
          );
          await tester.enterText(find.byType(EditableText), 'n');
          await tester.pumpAndSettle();
          checkPanel(tester, find.text('North'));
          await tester.tap(find.text('North'));
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<EditableText>(find.byType(EditableText))
                .controller
                .text,
            'North',
          );

          var invoked = false;
          await mount(
            tester,
            MenuAnchor(
              builder: (_, controller, _) => TextButton(
                onPressed: controller.open,
                child: const Text('Tools'),
              ),
              menuChildren: [
                SubmenuButton(
                  menuChildren: [
                    MenuItemButton(
                      onPressed: () => invoked = true,
                      child: const Text('Copy link'),
                    ),
                  ],
                  child: const Text('Share'),
                ),
              ],
            ),
          );
          await tester.tap(find.text('Tools'));
          await tester.pumpAndSettle();
          checkPanel(tester, find.text('Share'));
          await tester.tap(find.text('Share'));
          await tester.pumpAndSettle();
          checkPanel(tester, find.text('Copy link'));
          await tester.tap(find.text('Copy link'));
          await tester.pumpAndSettle();
          expect(invoked, isTrue);

          final controller = SearchController();
          addTearDown(controller.dispose);
          await mount(
            tester,
            SearchAnchor.bar(
              searchController: controller,
              suggestionsLabel: 'Suggested',
              resultsLabel: (count) => 'Results ($count)',
              suggestionsBuilder: (_, c) => [
                for (final name in ['Ada', 'Ana'])
                  if (name.contains(c.text))
                    ListTile(title: Text(name), onTap: () => c.closeView(name)),
              ],
            ),
          );
          controller.openView();
          await tester.pumpAndSettle();
          expect(find.text('Suggested'), findsOneWidget);
          final rowContext = tester.element(find.text('Ada'));
          expect(
            ListTileTheme.of(rowContext).shape,
            const RoundedRectangleBorder(),
          );
          expect(ListTileTheme.of(rowContext).tileColor, Colors.transparent);
          await tester.enterText(find.byType(EditableText).last, 'Ad');
          await tester.pumpAndSettle();
          expect(find.text('Results (1)'), findsOneWidget);
          await tester.tap(find.text('Ada'));
          await tester.pumpAndSettle();
          expect(controller.isOpen, isFalse);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );

      testWidgets('Grouped surfaces and editing toolbar · $description', (
        tester,
      ) async {
        const gridLabel = Text('Cover');
        const slices = [
          MaterialSlice(
            key: ValueKey('one'),
            child: ListTile(title: Text('One')),
          ),
          MaterialSlice(
            key: ValueKey('two'),
            child: ListTile(title: Text('Two')),
          ),
          MaterialGap(key: ValueKey('gap')),
          MaterialSlice(
            key: ValueKey('three'),
            child: ListTile(title: Text('Three')),
          ),
        ];
        await mount(
          tester,
          ListView(
            children: [
              const SizedBox(height: 48, child: GridTile(child: gridLabel)),
              ExpansionPanelList.radio(
                initialOpenPanelValue: 1,
                children: [
                  ExpansionPanelRadio(
                    value: 1,
                    headerBuilder: (_, _) =>
                        const ListTile(title: Text('Section')),
                    body: const Text('Expanded'),
                  ),
                ],
              ),
              const MergeableMaterial(children: slices),
            ],
          ),
        );
        final gridSurface = tester
            .widgetList<Material>(
              find.ancestor(
                of: find.text('Cover'),
                matching: find.byType(Material),
              ),
            )
            .first;
        expect(gridSurface.shape, theme.cardTheme.shape);
        expect(gridSurface.color, theme.cardTheme.color);
        final header = tester.element(find.text('Section'));
        expect(ListTileTheme.of(header).tileColor, Colors.transparent);
        expect(ListTileTheme.of(header).shape, const RoundedRectangleBorder());
        Border edgeAt(String label) => tester
            .widgetList<DecoratedBox>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(DecoratedBox),
              ),
            )
            .where((box) => box.position == DecorationPosition.foreground)
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.border)
            .whereType<Border>()
            .first;
        final style = preset == SurfaceStyle.outlined
            ? BorderStyle.solid
            : BorderStyle.none;
        expect(edgeAt('One').top.style, style);
        expect(edgeAt('One').bottom.style, BorderStyle.none);
        expect(edgeAt('Two').top.style, BorderStyle.none);
        expect(edgeAt('Two').bottom.style, style);
        expect(edgeAt('Three').top.style, style);
        expect(edgeAt('Three').bottom.style, style);
        expect(tester.takeException(), isNull);
        await mount(
          tester,
          TextSelectionToolbar(
            anchorAbove: Offset(150, 180),
            anchorBelow: Offset(150, 240),
            children: [
              TextSelectionToolbarTextButton(
                padding: EdgeInsets.all(8),
                child: Text('Select word'),
              ),
            ],
          ),
        );
        checkPanel(tester, find.text('Select word'));
      });

      testWidgets('Confirmation and dismissal · $description', (tester) async {
        bool? result;
        await mount(
          tester,
          Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                result = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Move to review?'),
                    actions: [
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Confirm'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Move'),
            ),
          ),
        );
        for (final confirm in [false, true]) {
          await tester.tap(find.text('Move'));
          await tester.pumpAndSettle();
          final surfaces = tester.widgetList<Material>(
            find.ancestor(
              of: find.text('Move to review?'),
              matching: find.byType(Material),
            ),
          );
          expect(
            surfaces.any(
              (m) =>
                  m.color == theme.dialogTheme.backgroundColor &&
                  m.shape == theme.dialogTheme.shape,
            ),
            isTrue,
          );
          expect(
            tester.getSize(find.byType(OutlinedButton)),
            tester.getSize(find.byType(FilledButton).last),
          );
          await tester.tap(find.text(confirm ? 'Confirm' : 'Cancel'));
          await tester.pumpAndSettle();
          expect(result, confirm);
        }
      });
    }
  }
}
