import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

Widget _host({
  AxisDirection direction = AxisDirection.down,
  bool reduced = false,
  bool visible = true,
  Widget child = const Icon(Icons.expand_more),
}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: TickerMode(
      enabled: visible,
      child: Scaffold(
        body: Center(
          child: SoftShimmerHint(direction: direction, child: child),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('runs once on appearance and on each direction change', (
    tester,
  ) async {
    for (final direction in AxisDirection.values) {
      await tester.pumpWidget(_host(direction: direction));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(ShaderMask), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(ShaderMask), findsNothing);
      await tester.pumpWidget(
        _host(direction: direction, child: const Text('Hint')),
      );
      expect(find.byType(ShaderMask), findsNothing);
    }
  });

  testWidgets(
    'the leading half is highlighted first in each physical direction',
    (tester) async {
      final boundaryKey = GlobalKey();
      for (final direction in AxisDirection.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: SoftShimmerHint(
                  direction: direction,
                  child: const ColoredBox(
                    color: Colors.black,
                    child: SizedBox.square(dimension: 40),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 620));
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(boundaryKey),
        );
        final image = boundary.toImageSync();
        final bytes = await tester.runAsync(
          () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
        );
        image.dispose();
        int red(int x, int y) => bytes!.getUint8((y * 40 + x) * 4);
        final (start, end) = switch (direction) {
          AxisDirection.up => (red(20, 30), red(20, 10)),
          AxisDirection.right => (red(10, 20), red(30, 20)),
          AxisDirection.down => (red(20, 10), red(20, 30)),
          AxisDirection.left => (red(30, 20), red(10, 20)),
        };
        expect(start, greaterThan(end + 40), reason: direction.name);
      }
    },
  );

  testWidgets(
    'reduced motion cancels an active pass and skips new directions',
    (tester) async {
      await tester.pumpWidget(_host());
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(ShaderMask), findsOneWidget);
      await tester.pumpWidget(_host(reduced: true));
      expect(find.byType(ShaderMask), findsNothing);
      await tester.pumpWidget(
        _host(reduced: true, direction: AxisDirection.right),
      );
      expect(find.byType(ShaderMask), findsNothing);
      await tester.pumpWidget(_host(direction: AxisDirection.right));
      expect(find.byType(ShaderMask), findsNothing);
    },
  );

  testWidgets(
    'a hidden hint starts on first activation and stays settled on return',
    (tester) async {
      await tester.pumpWidget(_host(visible: false));
      expect(find.byType(ShaderMask), findsNothing);
      await tester.pumpWidget(_host());
      expect(find.byType(ShaderMask), findsOneWidget);
      await tester.pumpWidget(_host(visible: false));
      expect(find.byType(ShaderMask), findsNothing);
      await tester.pumpWidget(_host());
      expect(find.byType(ShaderMask), findsNothing);
    },
  );

  testWidgets(
    'a focused button keeps its action and in-flight tap as the pass ends',
    (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      int taps = 0;
      await tester.pumpWidget(
        _host(
          child: TextButton(
            focusNode: focus,
            onPressed: () => taps++,
            child: const Text('Open controls'),
          ),
        ),
      );
      final button = find.byType(TextButton);
      focus.requestFocus();
      await tester.pump();
      final state = tester.state(button);
      final node = tester.getSemantics(button);
      expect(node.label, 'Open controls');
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(ShaderMask), findsNothing);
      expect(tester.state(button), same(state));
      expect(focus.hasFocus, isTrue);
      expect(tester.getSemantics(button).label, 'Open controls');
      await gesture.up();
      await tester.pump();
      expect(taps, 1);
    },
  );
}
