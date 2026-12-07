import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

Future<void> openPanel(
  WidgetTester tester, {
  bool reduced = false,
  double textScale = 1,
  String title = 'Items',
  String? expandTooltip,
  String? collapseTooltip,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 320,
          height: 410,
          child: MediaQuery(
            data: MediaQueryData(
              disableAnimations: reduced,
              textScaler: TextScaler.linear(textScale),
            ),
            child: SoftDragPanel(
              header: const SizedBox(height: 180, child: Text('Field notes')),
              title: Text(title),
              expandTooltip: expandTooltip,
              collapseTooltip: collapseTooltip,
              bodyBuilder: (context, controller) => ListView.builder(
                controller: controller,
                itemExtent: 50,
                itemCount: 80,
                itemBuilder: (_, index) => Text('Observation $index'),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'handle follows and reverses under the finger, then snaps to either endpoint',
    (tester) async {
      await openPanel(tester);
      final handle = find.text('Items');
      final start = tester.getCenter(handle);
      final drag = await tester.startGesture(start);
      await drag.moveBy(const Offset(0, -24));
      await drag.moveBy(const Offset(0, -110));
      await tester.pump();
      final half = tester.getCenter(handle).dy;
      expect(half, lessThan(start.dy - 90));
      await drag.moveBy(const Offset(0, 70));
      await tester.pump();
      expect(tester.getCenter(handle).dy, closeTo(half + 70, 1));
      await drag.up();
      await tester.pumpAndSettle();
      expect(tester.getCenter(handle).dy, closeTo(start.dy, 1));
      await tester.drag(handle, const Offset(0, -160));
      await tester.pumpAndSettle();
      expect(tester.getCenter(handle).dy, closeTo(start.dy - 180, 1));
      expect(find.byTooltip('Collapse'), findsOneWidget);
    },
  );

  testWidgets(
    'a short flick expands and a canceled drag returns to the expanded endpoint',
    (tester) async {
      await openPanel(tester);
      final handle = find.text('Items');
      final collapsedY = tester.getCenter(handle).dy;
      await tester.fling(handle, const Offset(0, -55), 1200);
      await tester.pumpAndSettle();
      final expandedY = tester.getCenter(handle).dy;
      expect(expandedY, closeTo(collapsedY - 180, 1));
      final drag = await tester.startGesture(tester.getCenter(handle));
      await drag.moveBy(const Offset(0, 25));
      await drag.moveBy(const Offset(0, 110));
      await tester.pump();
      expect(tester.getCenter(handle).dy, greaterThan(expandedY + 90));
      await drag.cancel();
      await tester.pumpAndSettle();
      expect(tester.getCenter(handle).dy, closeTo(expandedY, 1));
    },
  );

  testWidgets(
    'reduced motion switched on during settling reaches the target immediately',
    (tester) async {
      await openPanel(tester);
      final handle = find.text('Items');
      final start = tester.getCenter(handle).dy;
      await tester.tap(find.byTooltip('Expand'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getCenter(handle).dy, inExclusiveRange(start - 180, start));
      await openPanel(tester, reduced: true);
      expect(tester.getCenter(handle).dy, closeTo(start - 180, 1));
    },
  );

  testWidgets(
    'expanded content scrolls independently and retains its offset after reopening',
    (tester) async {
      await openPanel(tester);
      await tester.tap(find.byTooltip('Expand'));
      await tester.pumpAndSettle();
      final list = find.byType(ListView);
      final controller = tester.widget<ListView>(list).controller!;
      final y = tester.getCenter(find.text('Items')).dy;
      await tester.drag(list, const Offset(0, -250));
      await tester.pumpAndSettle();
      final offset = controller.offset;
      expect(offset, greaterThan(100));
      expect(tester.getCenter(find.text('Items')).dy, y);
      await tester.tap(find.byTooltip('Collapse'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Expand'));
      await tester.pumpAndSettle();
      expect(tester.widget<ListView>(list).controller, same(controller));
      expect(controller.offset, closeTo(offset, 1));
    },
  );

  testWidgets(
    'keyboard toggles and reports the expanded state with localized controls',
    (tester) async {
      await openPanel(
        tester,
        reduced: true,
        expandTooltip: 'Open notes',
        collapseTooltip: 'Close notes',
      );
      final handle = find.text('Items');
      final start = tester.getCenter(handle).dy;
      expect(
        tester
            .getSemantics(find.byTooltip('Open notes'))
            .flagsCollection
            .isExpanded,
        Tristate.isFalse,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(tester.getCenter(handle).dy, closeTo(start - 180, 1));
      expect(
        tester
            .getSemantics(find.byTooltip('Close notes'))
            .flagsCollection
            .isExpanded,
        Tristate.isTrue,
      );
      expect(find.semantics.byLabel('Field notes'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(tester.getCenter(handle).dy, start);
      expect(find.semantics.byLabel('Field notes'), findsOneWidget);
    },
  );

  testWidgets(
    'large text on a compact panel leaves the toggle and list reachable',
    (tester) async {
      await openPanel(
        tester,
        textScale: 2,
        title: 'Equipment checklist for the long coastal walk around the peninsula',
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Expand'));
      await tester.pumpAndSettle();
      expect(find.text('Observation 0').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
