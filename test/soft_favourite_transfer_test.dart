import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

void main() {
  final heart = find.byIcon(Icons.favorite);
  final source = find.byKey(const ValueKey('source'));

  Future<_SceneState> show(WidgetTester tester, {Brightness brightness = Brightness.light}) async {
    final key = GlobalKey<_SceneState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: _Scene(key: key),
      ),
    );
    return key.currentState!;
  }

  testWidgets('flies from the actual tap to a live target in another subtree', (tester) async {
    final scene = await show(tester);
    final tap = tester.getTopLeft(source) + const Offset(12, 23);
    await tester.tapAt(tap);
    await tester.pump();
    expect(scene.saved, isTrue);
    expect(tester.getCenter(heart), tap);
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getCenter(heart), tap);
    scene.moveTarget();
    await tester.pump(const Duration(milliseconds: 425));
    final destination = tester.getCenter(find.byKey(scene.target));
    expect((tester.getCenter(heart) - destination).distance, lessThan(6));
    await tester.pump(const Duration(milliseconds: 50));
    expect(heart, findsNothing);
    expect(scene.saved, isTrue);
  });

  for (final brightness in Brightness.values) {
    testWidgets('tracks a resized view and uses its ${brightness.name} theme colour', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(340, 720);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final scene = await show(tester, brightness: brightness);
      await tester.tap(source);
      await tester.pump();
      final sourceColor = Theme.of(tester.element(source)).colorScheme.primary;
      expect(IconTheme.of(tester.element(heart)).color, sourceColor);
      await tester.pump(const Duration(milliseconds: 210));
      tester.view.physicalSize = const Size(620, 360);
      await tester.pump(const Duration(milliseconds: 300));
      final destination = tester.getCenter(find.byKey(scene.target));
      expect((tester.getCenter(heart) - destination).distance, lessThan(6));
      await tester.pumpAndSettle();
      expect(heart, findsNothing);
    });
  }

  testWidgets('retrigger, centre fallback, unsave and target removal settle safely', (tester) async {
    final scene = await show(tester);
    await tester.tap(source);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 230));
    scene.fly();
    await tester.pump();
    expect(heart, findsOneWidget);
    expect(tester.getCenter(heart), tester.getCenter(source));
    scene.unsave();
    await tester.pump();
    expect(heart, findsNothing);
    await tester.tap(source);
    await tester.pump();
    scene.removeTarget();
    await tester.pump();
    await tester.pump();
    expect(heart, findsNothing);
    await tester.tap(source);
    await tester.pump();
    expect(heart, findsNothing);
    expect(scene.saved, isTrue);
  });

  testWidgets('reduced motion cancels a flight and keeps the app save action working', (tester) async {
    final scene = await show(tester);
    await tester.tap(source);
    await tester.pump();
    expect(heart, findsOneWidget);
    scene.reduceMotion();
    await tester.pump();
    expect(heart, findsNothing);
    scene.unsave();
    await tester.pump();
    await tester.tap(source);
    await tester.pump();
    expect(heart, findsNothing);
    expect(scene.saved, isTrue);
  });
}

class _Scene extends StatefulWidget {
  const _Scene({super.key});

  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> {
  final target = GlobalKey();
  late void Function([Offset?]) fly;
  bool saved = false;
  bool reduced = false;
  bool targetPresent = true;
  Alignment placement = Alignment.bottomRight;

  void reduceMotion() => setState(() => reduced = true);
  void moveTarget() => setState(() => placement = Alignment.topRight);
  void unsave() => setState(() => saved = false);
  void removeTarget() => setState(() => targetPresent = false);

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
      child: Stack(
        children: [
          Center(
            child: SizedBox(
              width: 90,
              height: 70,
              child: Overlay.wrap(
                child: SoftFavouriteTransfer(
                  saved: saved,
                  destinationKey: target,
                  builder: (context, flyFrom) {
                    fly = flyFrom;
                    return GestureDetector(
                      key: const ValueKey('source'),
                      onTapUp: (details) {
                        setState(() => saved = true);
                        flyFrom(details.globalPosition);
                      },
                      behavior: HitTestBehavior.opaque,
                      child: const SizedBox(width: 90, height: 70),
                    );
                  },
                ),
              ),
            ),
          ),
          if (targetPresent)
            Align(
              alignment: placement,
              child: SizedBox(key: target, height: 50, width: 50),
            ),
        ],
      ),
    );
  }
}
