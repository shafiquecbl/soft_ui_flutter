import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';
import 'package:soft_ui_flutter/src/motion/soft_page_indicator.dart'
    show buildCarouselIndicator;

Future<void> _show(
  WidgetTester tester,
  PageController controller, {
  int count = 3,
  SoftDotStyle style = SoftDotStyle.stretch,
  bool reduced = false,
  bool attachPager = true,
  bool loop = false,
  double width = 300,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (attachPager)
                  SizedBox(
                    width: 300,
                    height: 100,
                    child: PageView.builder(
                      controller: controller,
                      itemCount: count + (loop ? 2 : 0),
                      itemBuilder: (_, _) => const SizedBox.expand(),
                    ),
                  ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
                  child: loop
                      ? buildCarouselIndicator(
                          controller: controller,
                          itemCount: count,
                          style: style,
                          loop: true,
                        )
                      : SoftPageIndicator(
                          controller: controller,
                          itemCount: count,
                          style: style,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Size _dot(WidgetTester tester, int index) =>
    tester.getSize(find.byKey(ValueKey(index)));

void main() {
  testWidgets('reads an unattached initial page and switches controllers', (
    tester,
  ) async {
    final first = PageController(initialPage: 1);
    final second = PageController(initialPage: 2);
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    await _show(tester, first, attachPager: false);
    expect(_dot(tester, 1), const Size(28, 8));
    await _show(tester, second);
    expect(_dot(tester, 2), const Size(28, 8));
    second.jumpToPage(0);
    await tester.pump();
    expect(_dot(tester, 0), const Size(28, 8));
    expect(_dot(tester, 2), const Size(8, 8));
  });

  testWidgets('reflects a page restored from PageStorage on first layout', (
    tester,
  ) async {
    final bucket = PageStorageBucket();
    final controller = PageController();
    addTearDown(controller.dispose);
    Widget show() => MaterialApp(
      home: PageStorage(
        bucket: bucket,
        child: Column(
          children: [
            SoftPageIndicator(controller: controller, itemCount: 3),
            Expanded(
              child: PageView.builder(
                key: const PageStorageKey<String>('records'),
                controller: controller,
                itemCount: 3,
                itemBuilder: (_, _) => const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(show());
    controller.jumpToPage(2);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(show());
    await tester.pump();
    expect(controller.page, 2);
    expect(_dot(tester, 2), const Size(28, 8));
  });

  for (final style in SoftDotStyle.values) {
    testWidgets('${style.name} follows drag and reverses immediately', (
      tester,
    ) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      await _show(tester, controller, style: style);
      final initial = _dot(tester, 0);
      expect(
        initial,
        style == SoftDotStyle.stretch ? const Size(28, 8) : const Size(12, 12),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PageView)),
      );
      await gesture.moveBy(const Offset(-24, 0));
      await gesture.moveBy(const Offset(-85, 0));
      await tester.pump();
      final dragged = _dot(tester, 0);
      final next = _dot(tester, 1);
      expect(dragged.width, lessThan(initial.width));
      expect(next.width, greaterThan(style == SoftDotStyle.stretch ? 8 : 7));
      await gesture.moveBy(const Offset(45, 0));
      await tester.pump();
      expect(
        _dot(tester, 0).width,
        inExclusiveRange(dragged.width, initial.width),
      );
      expect(_dot(tester, 1).width, lessThan(next.width));
      await gesture.up();
      await tester.pumpAndSettle();
    });
  }

  testWidgets(
    'reduced motion snaps at midpoint and exposes one localized position',
    (tester) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      await _show(tester, controller, reduced: true);
      controller.jumpTo(110);
      await tester.pump();
      expect(_dot(tester, 0), const Size(28, 8));
      expect(_dot(tester, 1), const Size(8, 8));
      expect(find.bySemanticsLabel('Tab 1 of 3'), findsOneWidget);
      controller.jumpTo(190);
      await tester.pump();
      expect(_dot(tester, 0), const Size(8, 8));
      expect(_dot(tester, 1), const Size(28, 8));
      expect(find.bySemanticsLabel('Tab 2 of 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Tab 1 of 3'), findsNothing);
    },
  );

  testWidgets('empty, single and long counts fit a narrow layout', (
    tester,
  ) async {
    final controller = PageController(initialPage: 498);
    addTearDown(controller.dispose);
    await _show(tester, controller, count: 0, attachPager: false);
    expect(
      find.descendant(
        of: find.byType(SoftPageIndicator),
        matching: find.byType(Container),
      ),
      findsNothing,
    );
    await _show(tester, controller, count: 1, attachPager: false);
    expect(_dot(tester, 0), const Size(28, 8));
    await _show(tester, controller, count: 1000, width: 42);
    expect(
      find.descendant(
        of: find.byType(SoftPageIndicator),
        matching: find.byType(Container),
      ),
      findsNWidgets(9),
    );
    expect(
      tester.getSize(find.byType(SoftPageIndicator)).width,
      lessThanOrEqualTo(42),
    );
    expect(find.byKey(const ValueKey(498)), findsOneWidget);
    controller.jumpToPage(999);
    await tester.pump();
    expect(find.byKey(const ValueKey(999)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sentinel and canonical pages agree across a loop boundary', (
    tester,
  ) async {
    final controller = PageController(initialPage: 1);
    addTearDown(controller.dispose);
    await _show(tester, controller, loop: true);
    expect(_dot(tester, 0), const Size(28, 8));
    controller.jumpTo(150);
    await tester.pump();
    expect(_dot(tester, 0), const Size(18, 8));
    expect(_dot(tester, 2), const Size(18, 8));
    for (final page in [0, 3]) {
      controller.jumpToPage(page);
      await tester.pump();
      expect(_dot(tester, 2), const Size(28, 8));
    }
    for (final page in [4, 1]) {
      controller.jumpToPage(page);
      await tester.pump();
      expect(_dot(tester, 0), const Size(28, 8));
    }
  });
}
