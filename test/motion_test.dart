import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

Widget _screen(Widget body, {bool reduced = false}) => MaterialApp(
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: body,
    ),
  ),
);

void main() {
  testWidgets(
    'press preserves the hit target and leaves disabled controls inert',
    (tester) async {
      var saves = 0;
      Widget button(bool enabled) => _screen(
        Center(
          child: SoftPress(
            builder: (_, states) => FilledButton(
              statesController: states,
              onPressed: enabled ? () => saves++ : null,
              child: const Text('Save'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(button(true));
      final transform = find
          .descendant(
            of: find.byType(SoftPress),
            matching: find.byType(Transform),
          )
          .first;
      final hitBox = tester.getRect(find.byType(SoftPress));
      final gesture = await tester.startGesture(hitBox.center);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      expect(
        tester.widget<Transform>(transform).transform.storage[0],
        closeTo(.98, .0001),
      );
      expect(tester.getRect(find.byType(SoftPress)), hitBox);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(saves, 1);
      await tester.pumpWidget(button(false));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(saves, 1);
    },
  );

  testWidgets(
    'a value retargets from the displayed frame and snaps on reduced motion',
    (tester) async {
      double shown = -1;
      Widget gauge(double target, {bool reduced = false}) => _screen(
        SoftAnimatedValue(
          value: target,
          builder: (_, value) {
            shown = value;
            return LinearProgressIndicator(value: value);
          },
        ),
        reduced: reduced,
      );
      await tester.pumpWidget(gauge(0));
      await tester.pumpWidget(gauge(1));
      await tester.pump(const Duration(milliseconds: 250));
      final intermediate = shown;
      expect(intermediate, inExclusiveRange(0, 1));
      await tester.pumpWidget(gauge(.12));
      expect(shown, closeTo(intermediate, .0001));
      await tester.pumpWidget(gauge(.12, reduced: true));
      expect(shown, .12);
      await tester.pumpWidget(gauge(.5, reduced: true));
      expect(shown, .5);
    },
  );

  testWidgets(
    'RTL swipe requests a change and a caller may keep the current tab',
    (tester) async {
      final requests = <int>[];
      Widget panels(int index) => _screen(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: 300,
            child: SoftSwipePanels(
              index: index,
              onIndexChanged: requests.add,
              children: [
                for (final label in ['A', 'B', 'C'])
                  SizedBox(height: 100, child: Center(child: Text(label))),
              ],
            ),
          ),
        ),
      );
      await tester.pumpWidget(panels(0));
      final origin = tester.getCenter(find.text('A'));
      await tester.drag(find.byType(SoftSwipePanels), const Offset(225, 0));
      await tester.pumpAndSettle();
      expect(requests, [1]);
      expect(tester.getCenter(find.text('A')), origin);
      await tester.pumpWidget(panels(1));
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('B')), origin);
    },
  );

  testWidgets(
    'system back seeks the card, cancels and commits from the dragged size',
    (tester) async {
      await tester.pumpWidget(
        _screen(
          Center(
            child: SizedBox(
              width: 300,
              child: SoftExpandCard(
                title: 'Lesson',
                cover: const ColoredBox(color: Colors.green),
                detailBuilder: (_) => const Text('Lesson body'),
              ),
            ),
          ),
        ),
      );
      final origin = tester.getRect(find.byType(SoftExpandCard));
      await tester.tap(find.text('Lesson'));
      await tester.pumpAndSettle();
      final surface = find.byKey(const ValueKey('soft-expand-surface'));
      final full = tester.getRect(surface);
      Future<void> back(String method, [double? progress]) async {
        final message = const StandardMethodCodec().encodeMethodCall(
          MethodCall(
            method,
            progress == null
                ? null
                : {
                    'touchOffset': <double>[5, 300],
                    'progress': progress,
                    'swipeEdge': 0,
                  },
          ),
        );
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/backgesture',
          message,
          (_) {},
        );
        await tester.pump();
      }

      await back('startBackGesture', 0);
      await back('updateBackGestureProgress', .40);
      final preview = tester.getRect(surface);
      expect(preview, Rect.lerp(full, origin, .40));
      await back('cancelBackGesture');
      await tester.pumpAndSettle();
      expect(tester.getRect(surface), full);
      await back('startBackGesture', 0);
      await back('updateBackGestureProgress', .40);
      expect(tester.getRect(surface), preview);
      await back('commitBackGesture');
      expect(tester.getRect(surface).width, lessThanOrEqualTo(preview.width));
      await tester.pumpAndSettle();
      expect(surface, findsNothing);
      expect(find.text('Lesson'), findsOneWidget);
      await tester.tap(find.text('Lesson'));
      await tester.pumpAndSettle();
      await back('startBackGesture', 0);
      await back('updateBackGestureProgress', .20);
      final context = tester.element(surface);
      final navigator = Navigator.of(context);
      navigator.removeRoute(ModalRoute.of(context)!);
      await tester.pumpAndSettle();
      expect(navigator.userGestureInProgress, isFalse);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('closing a detail whose source was removed dismisses cleanly', (
    tester,
  ) async {
    final visible = ValueNotifier(true);
    addTearDown(visible.dispose);
    await tester.pumpWidget(
      _screen(
        ValueListenableBuilder<bool>(
          valueListenable: visible,
          builder: (_, show, _) => show
              ? SoftExpandCard(
                  key: const ValueKey('lesson'),
                  title: 'Lesson',
                  cover: const ColoredBox(color: Colors.green),
                  detailBuilder: (_) => const Text('Lesson body'),
                )
              : const Text('No lessons'),
        ),
      ),
    );
    await tester.tap(find.text('Lesson'));
    await tester.pumpAndSettle();
    visible.value = false;
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(find.text('No lessons'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
