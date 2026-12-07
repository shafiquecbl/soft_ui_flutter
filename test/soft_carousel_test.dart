import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

Future<void> showCarousel(
  WidgetTester tester, {
  int count = 3,
  bool loop = false,
  bool reduced = false,
  SoftCarouselLayout layout = SoftCarouselLayout.page,
  ValueChanged<int>? onIndexChanged,
  IndexedWidgetBuilder? itemBuilder,
  IndexedWidgetBuilder? thumbnailBuilder,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Center(
            child: SizedBox(
              width: 320,
              child: SoftCarousel(
                itemCount: count,
                itemBuilder:
                    itemBuilder ??
                    (_, index) => Center(child: Text('Card $index')),
                itemLabel: (index) => 'Photo $index',
                thumbnailBuilder: thumbnailBuilder,
                layout: layout,
                loop: loop,
                indicator: SoftDotStyle.stretch,
                onIndexChanged: onIndexChanged,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder arrow(WidgetTester tester, {required bool next}) {
  final strings = MaterialLocalizations.of(
    tester.element(find.byType(SoftCarousel)),
  );
  return find.byTooltip(
    next ? strings.nextPageTooltip : strings.previousPageTooltip,
  );
}

Future<void> activateArrow(WidgetTester tester, {required bool next}) async {
  await tester.tap(arrow(tester, next: next));
  await tester.pumpAndSettle();
}

void main() {
  for (final layout in SoftCarouselLayout.values) {
    testWidgets('${layout.name} supports empty, single and growing item sets', (
      tester,
    ) async {
      final changes = <int>[];
      await showCarousel(
        tester,
        count: 0,
        loop: true,
        layout: layout,
        onIndexChanged: changes.add,
        itemBuilder: (_, index) => throw StateError('Unexpected item $index'),
      );
      expect(changes, isEmpty);
      await showCarousel(
        tester,
        count: 1,
        loop: true,
        layout: layout,
        onIndexChanged: changes.add,
      );
      final onlyCard = find.text('Card 0').hitTestable();
      expect(onlyCard, findsOneWidget);
      await tester.drag(onlyCard, const Offset(-240, 0));
      await tester.pumpAndSettle();
      expect(onlyCard, findsOneWidget);
      expect(changes, isEmpty);
      await showCarousel(
        tester,
        loop: true,
        layout: layout,
        onIndexChanged: changes.add,
      );
      await activateArrow(tester, next: true);
      expect(changes, [1]);
    });

    testWidgets('${layout.name} clamps finite drags at both ends', (
      tester,
    ) async {
      final changes = <int>[];
      await showCarousel(
        tester,
        count: 2,
        layout: layout,
        onIndexChanged: changes.add,
      );
      await tester.drag(
        find.text('Card 0').hitTestable(),
        const Offset(240, 0),
      );
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      await activateArrow(tester, next: true);
      await tester.drag(
        find.text('Card 1').hitTestable(),
        const Offset(-240, 0),
      );
      await tester.pumpAndSettle();
      expect(changes, [1]);
      await activateArrow(tester, next: false);
      expect(changes, [1, 0]);
    });

    testWidgets(
      '${layout.name} reports each real item once across both loop seams',
      (tester) async {
        final changes = <int>[];
        await showCarousel(
          tester,
          loop: true,
          layout: layout,
          onIndexChanged: changes.add,
        );
        await tester.drag(
          find.text('Card 0').hitTestable(),
          const Offset(240, 0),
        );
        await tester.pumpAndSettle();
        expect(changes, [2]);
        await tester.drag(
          find.text('Card 2').hitTestable(),
          const Offset(-240, 0),
        );
        await tester.pumpAndSettle();
        expect(changes, [2, 0]);
        await activateArrow(tester, next: false);
        await activateArrow(tester, next: true);
        expect(changes, [2, 0, 2, 0]);
      },
    );

    testWidgets(
      '${layout.name} exposes item labels and finishes reduced-motion steps immediately',
      (tester) async {
        final changes = <int>[];
        await showCarousel(
          tester,
          reduced: true,
          layout: layout,
          onIndexChanged: changes.add,
        );
        expect(find.bySemanticsLabel(RegExp('Photo 0')), findsWidgets);
        final next = tester.semantics.find(arrow(tester, next: true));
        tester.semantics.tap(
          find.semantics.byPredicate((node) => node.id == next.id),
        );
        await tester.pump();
        expect(changes, [1]);
        expect(find.text('Card 1').hitTestable(), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Photo 1')), findsWidgets);
      },
    );
  }

  for (final loop in [false, true]) {
    testWidgets(
      'shrinking the item count with loop=$loop clamps the selection and preserves navigation',
      (tester) async {
        final changes = <int>[];
        await showCarousel(
          tester,
          count: 4,
          loop: loop,
          onIndexChanged: changes.add,
        );
        for (var step = 0; step < 3; step++) {
          await activateArrow(tester, next: true);
        }
        expect(changes, [1, 2, 3]);
        await showCarousel(
          tester,
          count: 2,
          loop: loop,
          onIndexChanged: changes.add,
        );
        expect(find.text('Card 1').hitTestable(), findsOneWidget);
        await activateArrow(tester, next: false);
        expect(find.text('Card 0').hitTestable(), findsOneWidget);
        expect(changes.last, 0);
      },
    );
  }

  testWidgets(
    'deck thumbnails select the same foreground card that receives child taps',
    (tester) async {
      final changes = <int>[];
      final taps = <int>[];
      await showCarousel(
        tester,
        layout: SoftCarouselLayout.deck,
        onIndexChanged: changes.add,
        itemBuilder: (_, index) => Center(
          child: TextButton(
            onPressed: () => taps.add(index),
            child: Text('Open $index'),
          ),
        ),
        thumbnailBuilder: (_, index) => Text('T$index'),
      );
      expect(find.semantics.byLabel(RegExp('Open 0')), findsOne);
      expect(find.semantics.byLabel(RegExp('Open 1')), findsNothing);
      await tester.tap(find.text('Open 0').hitTestable());
      expect(taps, [0]);
      await tester.tap(find.text('T2'));
      await tester.pumpAndSettle();
      expect(changes.last, 2);
      await tester.tap(find.text('Open 2').hitTestable());
      expect(taps, [0, 2]);
    },
  );
}
