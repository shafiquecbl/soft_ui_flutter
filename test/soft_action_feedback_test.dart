import 'dart:ui' show SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

const labels = [
  'Save',
  'Submitting your changes',
  'Your changes have been saved',
  'Could not save. Try again',
];

Future<void> showAction(
  WidgetTester tester,
  SoftActionState state,
  VoidCallback? onPressed, {
  bool reduced = false,
  double width = 500,
  double scale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(
            disableAnimations: reduced,
            textScaler: TextScaler.linear(scale),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
                  child: SoftActionFeedback(
                    state: state,
                    idleLabel: labels[0],
                    workingLabel: labels[1],
                    successLabel: labels[2],
                    failureLabel: labels[3],
                    onPressed: onPressed,
                  ),
                ),
                TextButton(onPressed: () {}, child: const Text('Next action')),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('exposes the current label, result and native tap availability', (
    tester,
  ) async {
    var submissions = 0;
    final button = find.byType(FilledButton);
    for (final state in SoftActionState.values) {
      await showAction(tester, state, () => submissions++);
      final node = tester.getSemantics(button);
      expect(node.label, labels[state.index]);
      expect(node.flagsCollection.isButton, isTrue);
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        state != SoftActionState.working,
      );
      expect(node.flagsCollection.isLiveRegion, state != SoftActionState.idle);
      await tester.tap(button);
    }
    expect(submissions, 3);
    await showAction(tester, SoftActionState.failure, null);
    await tester.tap(button);
    expect(submissions, 3);
  });

  testWidgets(
    'all states keep their bounds at natural width and with wrapped large text',
    (tester) async {
      final button = find.byType(FilledButton);
      for (final width in [500.0, 210.0]) {
        final scale = width == 210 ? 2.0 : 1.0;
        await showAction(
          tester,
          SoftActionState.idle,
          () {},
          width: width,
          scale: scale,
        );
        final bounds = tester.getRect(button);
        for (final state in SoftActionState.values) {
          await showAction(tester, state, () {}, width: width, scale: scale);
          expect(tester.getRect(button), bounds);
          expect(find.text(labels[state.index]), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets(
    'platform motion change replaces the working spinner immediately',
    (tester) async {
      await showAction(tester, SoftActionState.working, null);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await showAction(tester, SoftActionState.working, null, reduced: true);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byIcon(Icons.schedule), findsOneWidget);
      expect(find.text(labels[1]), findsOneWidget);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'keyboard retry keeps its place unless the user tabs away while waiting',
    (tester) async {
      var submissions = 0;
      void submit() => submissions++;
      await showAction(tester, SoftActionState.idle, submit);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(submissions, 1);
      await showAction(tester, SoftActionState.working, submit);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(submissions, 1);
      await showAction(tester, SoftActionState.failure, submit);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(submissions, 2);
      await showAction(tester, SoftActionState.working, submit);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final next = find.byType(TextButton);
      expect(
        tester.getSemantics(next).flagsCollection.isFocused.name,
        'isTrue',
      );
      await showAction(tester, SoftActionState.failure, submit);
      await tester.pump();
      expect(
        tester.getSemantics(next).flagsCollection.isFocused.name,
        'isTrue',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(submissions, 2);
    },
  );
}
