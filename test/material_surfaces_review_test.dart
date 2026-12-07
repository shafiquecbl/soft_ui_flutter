import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as native;
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  for (final dark in [false, true]) {
    final theme = dark ? SoftSurfaceTheme.dark() : SoftSurfaceTheme.light();
    Widget host(Widget child) => MaterialApp(
      theme: theme,
      home: Scaffold(body: child),
    );

    testWidgets(
      'Full-screen search header, filtering, clear and back (dark=$dark)',
      (tester) async {
        final controller = SearchController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          host(
            SearchAnchor.bar(
              searchController: controller,
              barHintText: 'Search lessons',
              suggestionsLabel: 'Suggested lessons',
              resultsLabel: (n) => 'Results · $n',
              emptyResultsLabel: 'No results',
              suggestionsBuilder: (_, c) => [
                for (final name in ['Algebra', 'Geometry'])
                  if (name.toLowerCase().contains(c.text.toLowerCase()))
                    native.ListTile(
                      title: Text(name),
                      onTap: () => c.closeView(name),
                    ),
              ],
            ),
          ),
        );
        controller.openView();
        await tester.pumpAndSettle();
        expect(find.text('Suggested lessons'), findsOneWidget);
        expect(find.byIcon(Icons.arrow_back_ios_new_rounded), findsOneWidget);
        await tester.enterText(find.byType(EditableText).last, 'alg');
        await tester.pumpAndSettle();
        expect(find.text('Results · 1'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(controller.text, isEmpty);
        await tester.enterText(find.byType(EditableText).last, 'zz');
        await tester.pumpAndSettle();
        expect(find.text('No results'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
        await tester.pumpAndSettle();
        expect(controller.isOpen, isFalse);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'Material navigation and surfaces inherit the active preset (dark=$dark)',
      (t) async {
        var visits = 0;
        await t.pumpWidget(
          host(
            DefaultTabController(
              length: 2,
              child: ListView(
                children: [
                  const TabBar(
                    tabs: [
                      Tab(text: 'Overview'),
                      Tab(text: 'Notes'),
                    ],
                  ),
                  const TabBar.secondary(
                    tabs: [
                      Tab(text: 'Week'),
                      Tab(text: 'Month'),
                    ],
                  ),
                  Stepper(
                    currentStep: 1,
                    onStepTapped: (_) => visits++,
                    onStepContinue: () => visits++,
                    steps: const [
                      Step(
                        title: Text('First'),
                        content: Text('One'),
                        state: StepState.complete,
                      ),
                      Step(title: Text('Second'), content: Text('Two')),
                    ],
                  ),
                  ExpansionPanelList.radio(
                    initialOpenPanelValue: 1,
                    children: [
                      ExpansionPanelRadio(
                        value: 1,
                        headerBuilder: (_, _) => const Text('Open'),
                        body: const Text('Expanded'),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 90,
                    child: GridTile(
                      footer: GridTileBar(title: Text('Photo')),
                      child: ColoredBox(color: Colors.black),
                    ),
                  ),
                  const Center(child: RefreshProgressIndicator(value: .65)),
                ],
              ),
            ),
          ),
        );
        final bars = t.widgetList<native.TabBar>(find.byType(native.TabBar));
        expect(bars.length, 2);
        expect(
          bars.every((b) => b.indicatorPadding == const EdgeInsets.all(4)),
          isTrue,
        );
        final nativeStepper = t.widget<native.Stepper>(
          find.byType(native.Stepper),
        );
        expect(nativeStepper.connectorThickness, 1);
        expect(
          nativeStepper.steps.first.stepStyle?.color,
          theme.colorScheme.primary,
        );
        await t.tap(find.text('First'));
        await t.pumpAndSettle();
        expect(visits, 1);
        expect(
          t
              .widget<native.ExpansionPanelList>(
                find.byType(native.ExpansionPanelList),
              )
              .elevation,
          0,
        );
        final indicator = find.byType(native.RefreshProgressIndicator);
        await t.ensureVisible(find.byType(RefreshProgressIndicator));
        await t.pumpAndSettle();
        expect(
          t.widget<native.RefreshProgressIndicator>(indicator).color,
          theme.colorScheme.secondary,
        );
      },
    );
  }
}
