import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as sdk;
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  for (final mode in Brightness.values) {
    final theme = mode == Brightness.light
        ? SoftSurfaceTheme.light()
        : SoftSurfaceTheme.dark();
    Widget host(Widget child) => MaterialApp(
      theme: theme,
      home: Scaffold(body: Center(child: child)),
    );

    testWidgets('Outlined and legacy surfaces in $mode', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              OutlinedButton(onPressed: () {}, child: const Text('Outline')),
              MaterialButton(onPressed: () {}, child: const Text('Legacy')),
              RawMaterialButton(onPressed: () {}, child: const Text('Raw')),
            ],
          ),
        ),
      );
      Material face(String label) => tester.widget<Material>(
        find
            .ancestor(of: find.text(label), matching: find.byType(Material))
            .first,
      );
      expect(face('Outline').color, theme.cardColor);
      expect(
        (face('Outline').shape as OutlinedBorder).side.width,
        greaterThan(0),
      );
      expect(face('Legacy').color, theme.colorScheme.primary);
      expect(face('Raw').color, theme.cardColor);
      expect(face('Raw').shape, theme.buttonTheme.shape);
      expect(face('Raw').elevation, 0);
    });

    testWidgets(
      'Prior dropdown width, trailing arrow and explicit popup width in $mode',
      (tester) async {
        DropdownButton<String> dropdown(double? menuWidth) => DropdownButton(
          value: 'Name',
          menuWidth: menuWidth,
          items: const [
            DropdownMenuItem(value: 'Name', child: Text('Name')),
            DropdownMenuItem(value: 'Date', child: Text('Date')),
          ],
          onChanged: (_) {},
        );
        for (final (width, menuWidth) in <(double?, double?)>[
          (null, null),
          (310, 260),
        ]) {
          await tester.pumpWidget(
            host(SizedBox(width: width, child: dropdown(menuWidth))),
          );
          final face = tester.getRect(find.byType(InputDecorator));
          final arrow = tester.getRect(find.byIcon(Icons.expand_more_rounded));
          expect(face.right - arrow.right, inInclusiveRange(4, 24));
          expect(face.width, width ?? theme.buttonTheme.minWidth);
          await tester.tap(find.text('Name'));
          await tester.pumpAndSettle();
          expect(
            tester.getSize(find.byType(ListView)).width,
            closeTo(menuWidth ?? face.width, 1),
          );
          await tester.tap(find.text('Date').last);
          await tester.pumpAndSettle();
        }
      },
    );

    for (final form in [false, true]) {
      testWidgets(
        'Modern menu preserves its field width when opening in $mode form=$form',
        (tester) async {
          const entries = [
            DropdownMenuEntry(value: 'A', label: 'A'),
            DropdownMenuEntry(value: 'B', label: 'Recently edited collections'),
          ];
          final menu = MenuController();
          String? selected;
          await tester.pumpWidget(
            host(
              form
                  ? DropdownMenuFormField<String>(
                      menuController: menu,
                      dropdownMenuEntries: entries,
                      onSelected: (v) => selected = v,
                    )
                  : DropdownMenu<String>(
                      menuController: menu,
                      dropdownMenuEntries: entries,
                      onSelected: (v) => selected = v,
                    ),
            ),
          );
          final field = find.byType(InputDecorator);
          final before = tester.getRect(field);
          expect(
            find.byIcon(Icons.expand_more_rounded).hitTestable(),
            findsOneWidget,
          );
          menu.open();
          await tester.pumpAndSettle();
          expect(tester.getRect(field), before);
          expect(find.byIcon(Icons.expand_less_rounded), findsWidgets);
          await tester.tap(
            find.text('Recently edited collections').hitTestable().last,
          );
          await tester.pumpAndSettle();
          expect(selected, 'B');
          expect(menu.isOpen, isFalse);
        },
      );
    }

    testWidgets('Track and inset pill follow native segment taps in $mode', (
      tester,
    ) async {
      final selection = ValueNotifier({1});
      addTearDown(selection.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 280,
            child: ValueListenableBuilder(
              valueListenable: selection,
              builder: (_, value, _) => SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 1, label: Text('Day')),
                  ButtonSegment(value: 2, label: Text('Week')),
                ],
                expandedInsets: EdgeInsets.zero,
                selected: value,
                onSelectionChanged: (s) => selection.value = s,
              ),
            ),
          ),
        ),
      );
      final group = find.byType(SegmentedButton<int>);
      final pill = find
          .descendant(
            of: group,
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is ShapeDecoration &&
                  (w.decoration as ShapeDecoration).color ==
                      theme.colorScheme.secondaryContainer,
            ),
          )
          .first;
      final before = tester.getRect(pill);
      final area = tester.getRect(group);
      expect(before.left - area.left, closeTo(3, .1));
      expect(area.width / 2 - before.width, closeTo(6, .1));
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(selection.value, {2});
      expect(area.right - tester.getRect(pill).right, closeTo(3, .1));
    });

    for (final bar in [false, true]) {
      testWidgets(
        'Focused search header has no outer stroke in $mode bar=$bar',
        (tester) async {
          final c = SearchController();
          addTearDown(c.dispose);
          await tester.pumpWidget(
            host(
              bar
                  ? SearchAnchor.bar(
                      searchController: c,
                      suggestionsBuilder: (_, _) => [],
                    )
                  : SearchAnchor(
                      isFullScreen: true,
                      searchController: c,
                      builder: (_, _) => const Text('Open'),
                      suggestionsBuilder: (_, _) => [],
                    ),
            ),
          );
          c.openView();
          await tester.pumpAndSettle();
          final header = find.byType(sdk.SearchBar).last;
          final material = tester.widget<Material>(
            find.descendant(of: header, matching: find.byType(Material)).first,
          );
          expect(
            (material.shape as OutlinedBorder).side.style,
            BorderStyle.none,
          );
          expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
          c.closeView(null);
          await tester.pumpAndSettle();
        },
      );
    }
  }
}
