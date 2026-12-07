import 'dart:ui'
    show SemanticsAction, ViewFocusDirection, ViewFocusEvent, ViewFocusState;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

const _interval = Duration(milliseconds: 820);

Future<void> _show(
  WidgetTester tester,
  VoidCallback? confirm, {
  bool reduced = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: SoftHoldToConfirm(
              label: 'Archive',
              holdingLabel: 'Keep holding',
              onConfirmed: confirm,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('a partial hold drains and retry takes a full interval, once', (
    tester,
  ) async {
    var count = 0;
    await _show(tester, () => count++);
    final center = tester.getCenter(find.text('Archive'));
    double progress() => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;

    final early = await tester.startGesture(center);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 460));
    expect(progress(), inExclusiveRange(.4, .8));
    final charged = progress();
    await early.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(progress(), inExclusiveRange(0, charged));
    final retry = await tester.startGesture(center);
    await tester.pump(const Duration(milliseconds: 819));
    expect(count, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(count, 1);
    await tester.pump(_interval);
    await retry.up();
    expect(count, 1);
  });

  testWidgets('moving outside or cancelling disarms the hold', (tester) async {
    var count = 0;
    await _show(tester, () => count++);
    final rect = tester.getRect(find.byType(FilledButton));
    final inside = rect.centerRight - const Offset(2, 0);
    final move = await tester.startGesture(inside);
    await move.moveBy(const Offset(5, 0));
    await move.moveTo(inside);
    await tester.pump(_interval);
    await move.up();
    final cancel = await tester.startGesture(rect.center);
    await cancel.cancel();
    await tester.pump(_interval);
    expect(count, 0);
  });

  testWidgets('reduced motion preserves the deadline with static progress', (
    tester,
  ) async {
    var count = 0;
    await _show(tester, () => count++, reduced: true);
    final hold = await tester.startGesture(
      tester.getCenter(find.text('Archive')),
    );
    await tester.pump(const Duration(milliseconds: 819));
    expect(find.text('Keep holding'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      0,
    );
    expect(count, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(count, 1);
    await hold.up();
  });

  testWidgets(
    'disable, remove and lifecycle interruption cancel pending confirmation',
    (tester) async {
      var count = 0;
      void confirm() => count++;
      await _show(tester, confirm);
      final center = tester.getCenter(find.text('Archive'));
      final disabled = await tester.startGesture(center);
      await _show(tester, null);
      await _show(tester, confirm);
      await tester.pump(_interval);
      await disabled.up();

      final inactive = await tester.startGesture(center);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(_interval);
      await inactive.up();

      final focusLost = await tester.startGesture(center);
      tester.binding.handleViewFocusChanged(
        ViewFocusEvent(
          viewId: tester.view.viewId,
          state: ViewFocusState.unfocused,
          direction: ViewFocusDirection.undefined,
        ),
      );
      await tester.pump(_interval);
      await focusLost.up();

      final removed = await tester.startGesture(center);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(_interval);
      await removed.up();
      expect(count, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('button and progress share the stretched hold target', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: SoftHoldToConfirm(label: 'Remove', onConfirmed: null),
          ),
        ),
      ),
    );
    final button = tester.getRect(find.byType(FilledButton));
    final progress = tester.getRect(find.byType(LinearProgressIndicator));
    expect(button.width, 320);
    expect(button.contains(progress.topLeft), isTrue);
    expect(button.contains(progress.bottomRight), isTrue);
  });

  testWidgets('a scroll that wins the gesture cannot confirm', (tester) async {
    var count = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              SoftHoldToConfirm(label: 'Archive', onConfirmed: () => count++),
              const SizedBox(height: 1600),
            ],
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Archive')),
    );
    await gesture.moveBy(const Offset(0, -40));
    await tester.pump(_interval);
    await gesture.up();
    expect(count, 0);
  });

  testWidgets('keyboard and assistive tap activate once without a timed hold', (
    tester,
  ) async {
    var count = 0;
    await _show(tester, () => count++);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    for (final key in [LogicalKeyboardKey.space, LogicalKeyboardKey.enter]) {
      await tester.sendKeyDownEvent(key);
      await tester.sendKeyRepeatEvent(key);
      await tester.sendKeyUpEvent(key);
    }
    expect(count, 2);
    final node = tester.getSemantics(find.byType(FilledButton));
    expect(node.label, 'Archive');
    node.owner!.performAction(node.id, SemanticsAction.tap);
    await tester.pump();
    expect(count, 3);
    await _show(tester, null);
    expect(
      tester
          .getSemantics(find.byType(FilledButton))
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isFalse,
    );
  });
}
