import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

Widget _button(VoidCallback? onStep) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: SoftHoldToRepeat(
        icon: const Icon(Icons.add),
        tooltip: 'Increase',
        onStep: onStep,
      ),
    ),
  ),
);

void main() {
  final button = find.byTooltip('Increase');

  testWidgets('tap steps once and a hold repeats only until release', (
    tester,
  ) async {
    var steps = 0;
    await tester.pumpWidget(_button(() => steps++));
    await tester.tap(button);
    expect(steps, 1);

    final hold = await tester.startGesture(tester.getCenter(button));
    await tester.pump(kLongPressTimeout - const Duration(milliseconds: 1));
    expect(steps, 1);
    await tester.pump(const Duration(milliseconds: 1));
    expect(steps, 2);
    await tester.pump(const Duration(milliseconds: 360));
    expect(steps, 5);
    await hold.up();
    await tester.pump(const Duration(seconds: 1));
    expect(steps, 5);
  });

  testWidgets(
    'exit before recognition cancels the press even within tap slop',
    (tester) async {
      var steps = 0;
      await tester.pumpWidget(_button(() => steps++));
      final edge =
          tester.getTopLeft(find.byType(SoftHoldToRepeat)) +
          const Offset(1, 16);
      for (final duration in [Duration.zero, kLongPressTimeout]) {
        final hold = await tester.startGesture(edge);
        await hold.moveBy(const Offset(-3, 0));
        await hold.moveTo(edge);
        await tester.pump(duration);
        await hold.up();
        expect(steps, 0);
      }
      await tester.tap(button);
      expect(steps, 1);
    },
  );

  testWidgets('exit and pointer cancellation stop recognized holds', (
    tester,
  ) async {
    var steps = 0;
    await tester.pumpWidget(_button(() => steps++));
    final hold = await tester.startGesture(tester.getCenter(button));
    await tester.pump(kLongPressTimeout);
    expect(steps, 1);
    await hold.moveBy(const Offset(100, 0));
    await hold.moveTo(tester.getCenter(button));
    await tester.pump(const Duration(seconds: 1));
    await hold.up();
    expect(steps, 1);

    final next = await tester.startGesture(tester.getCenter(button));
    await tester.pump(kLongPressTimeout);
    await next.cancel();
    await tester.pump(const Duration(seconds: 1));
    expect(steps, 2);
  });

  testWidgets('disable, re-enable and removal retire the active hold', (
    tester,
  ) async {
    var steps = 0;
    void step() => steps++;
    await tester.pumpWidget(_button(step));
    final hold = await tester.startGesture(tester.getCenter(button));
    await tester.pump(kLongPressTimeout);
    await tester.pumpWidget(_button(null));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(_button(step));
    await hold.up();
    expect(steps, 1);
    final next = await tester.startGesture(tester.getCenter(button));
    await tester.pump(kLongPressTimeout);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await next.up();
    expect(steps, 2);
  });

  testWidgets('app interruption cancels pending and repeating presses', (
    tester,
  ) async {
    var steps = 0;
    await tester.pumpWidget(_button(() => steps++));
    for (final recognized in [false, true]) {
      final hold = await tester.startGesture(tester.getCenter(button));
      if (recognized) await tester.pump(kLongPressTimeout);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 1));
      await hold.up();
      expect(steps, recognized ? 1 : 0);
    }
  });

  testWidgets('opening a dialog from a step retires the held press', (
    tester,
  ) async {
    var steps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: SoftHoldToRepeat(
                icon: const Icon(Icons.add),
                tooltip: 'Increase',
                onStep: () {
                  steps++;
                  if (steps == 1) {
                    showDialog<void>(
                      context: context,
                      builder: (_) => const AlertDialog(title: Text('Limit')),
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
    final hold = await tester.startGesture(tester.getCenter(button));
    await tester.pump(kLongPressTimeout);
    await tester.pumpAndSettle();
    expect(find.text('Limit'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await hold.up();
    expect(steps, 1);
  });

  testWidgets('muting and restoring the subtree retires the press', (
    tester,
  ) async {
    var steps = 0;
    Widget surface(bool enabled) =>
        TickerMode(enabled: enabled, child: _button(() => steps++));
    await tester.pumpWidget(surface(true));
    final hold = await tester.startGesture(tester.getCenter(button));
    await tester.pump(kLongPressTimeout);
    expect(steps, 1);
    await tester.pumpWidget(surface(false));
    await tester.pumpWidget(surface(true));
    await tester.pump(const Duration(seconds: 1));
    await hold.up();
    expect(steps, 1);
  });

  testWidgets('keyboard and semantic activation each perform one step', (
    tester,
  ) async {
    var steps = 0;
    await tester.pumpWidget(_button(() => steps++));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(steps, 1);
    final node = tester.getSemantics(find.byType(IconButton));
    node.owner!.performAction(node.id, SemanticsAction.tap);
    await tester.pump(const Duration(seconds: 1));
    expect(steps, 2);
    node.owner!.performAction(node.id, SemanticsAction.longPress);
    await tester.pump(const Duration(seconds: 1));
    expect(steps, 3);
    await tester.pumpWidget(_button(null));
    expect(
      tester
          .getSemantics(find.byType(IconButton))
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isFalse,
    );
  });
}
