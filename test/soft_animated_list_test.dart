import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

Widget _list(
  List<String> items, {
  bool reduced = false,
  ReorderCallback? reorder,
}) => MaterialApp(
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: SoftAnimatedList<String>(
        items: items,
        itemId: (item) => item,
        onReorder: reorder,
        itemBuilder: (_, item, index) => SizedBox(
          height: item == 'A' ? 80 : 60,
          child: TextField(
            key: ValueKey(item),
            decoration: InputDecoration(labelText: item),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a removed row can return mid-exit with its local state', (
    tester,
  ) async {
    // Mutating the same list also works because the widget retains its own ID order.
    final items = ['A', 'B'];
    await tester.pumpWidget(_list(items));
    final a = find.byKey(const ValueKey('A'));
    await tester.enterText(a, 'draft');
    items.remove('A');
    await tester.pumpWidget(_list(items));
    await tester.pump(const Duration(milliseconds: 100));
    final b = find.byKey(const ValueKey('B'));
    expect(tester.getTopLeft(b).dy, inExclusiveRange(0, 80));
    items.add('A');
    await tester.pumpWidget(_list(items));
    await tester.pumpAndSettle();
    expect(a, findsOneWidget);
    expect(find.text('draft'), findsOneWidget);
    expect(tester.getTopLeft(a).dy, 60);
    items.remove('A');
    await tester.pumpWidget(_list(items));
    await tester.pumpAndSettle();
    expect(a, findsNothing);
  });

  testWidgets(
    'programmatic moves retarget and reduced motion settles immediately',
    (tester) async {
      final a = find.byKey(const ValueKey('A'));
      await tester.pumpWidget(_list(['A', 'B', 'C']));
      await tester.enterText(a, 'saved');
      await tester.pumpWidget(_list(['B', 'C', 'A']));
      expect(tester.getTopLeft(a).dy, closeTo(0, .1));
      await tester.pump(const Duration(milliseconds: 100));
      final underway = tester.getTopLeft(a).dy;
      expect(underway, inExclusiveRange(0, 120));
      await tester.pumpWidget(_list(['B', 'A', 'C']));
      expect(tester.getTopLeft(a).dy, closeTo(underway, .1));
      await tester.pumpWidget(_list(['D', 'A'], reduced: true));
      expect(tester.getTopLeft(a).dy, 60);
      expect(find.text('B'), findsNothing);
      expect(find.text('C'), findsNothing);
      expect(find.text('saved'), findsOneWidget);
    },
  );

  testWidgets('drag destinations exclude rows currently leaving the list', (
    tester,
  ) async {
    final moves = <(int, int)>[];
    void reorder(int from, int to) => moves.add((from, to));
    await tester.pumpWidget(_list(['A', 'B', 'C', 'D'], reorder: reorder));
    await tester.pumpWidget(_list(['B', 'D'], reorder: reorder));
    final list = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );
    list.onReorderItem!(3, 0);
    list.onReorderItem!(1, 3);
    list.onReorderItem!(2, 0);
    expect(moves, [(1, 0), (0, 1)]);
    await tester.pumpAndSettle();
  });
  testWidgets(
    'a drag finishes while another row collapses; model replacement cancels a stale drag',
    (tester) async {
      final moves = <(int, int)>[];
      Widget list(List<String> items) => MaterialApp(
        home: Scaffold(
          body: SoftAnimatedList<String>(
            items: items,
            itemId: (item) => item,
            onReorder: (from, to) => moves.add((from, to)),
            buildDefaultDragHandles: false,
            itemBuilder: (_, item, index) => ReorderableDragStartListener(
              index: index,
              child: SizedBox(height: 60, child: Text(item)),
            ),
          ),
        ),
      );
      await tester.pumpWidget(list(['A', 'B', 'C', 'D']));
      await tester.pumpWidget(list(['B', 'C', 'D']));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('D')),
      );
      await tester.pump();
      await gesture.moveBy(const Offset(0, -25));
      await tester.pump(const Duration(milliseconds: 280));
      await gesture.moveBy(const Offset(0, -150));
      await tester.pump(const Duration(milliseconds: 280));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'after completed drop');
      expect(moves, [(2, 0)]);
      expect(find.text('A'), findsNothing);

      final interrupted = await tester.startGesture(
        tester.getCenter(find.text('B')),
      );
      await interrupted.moveBy(const Offset(0, 80));
      await tester.pump();
      await tester.pumpWidget(list(['D', 'B', 'C']));
      expect(tester.takeException(), isNull, reason: 'while updating model');
      await interrupted.up();
      await tester.pumpAndSettle();
      expect(moves, [(2, 0)]);
      expect(tester.takeException(), isNull);
    },
  );
}
