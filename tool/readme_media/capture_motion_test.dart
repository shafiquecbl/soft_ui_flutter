// Set MOTION_MEDIA_DIR to capture the runnable motion gallery for the README.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

import '../../example/lib/motion_gallery.dart';

void main() {
  final out = Platform.environment['MOTION_MEDIA_DIR'];
  testWidgets(
    'capture six interactions through their actual controls',
    (tester) async {
      final type = FontLoader('packages/soft_ui_flutter/Poppins');
      for (final weight in [400, 500, 600, 700]) {
        type.addFont(
          rootBundle.load('packages/soft_ui_flutter/assets/fonts/$weight.ttf'),
        );
      }
      final icons = FontLoader('MaterialIcons')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              File(
                '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
              ).readAsBytesSync(),
            ),
          ),
        );
      await Future.wait([type.load(), icons.load()]);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(352, 320);
      addTearDown(tester.view.reset);

      for (final scene in MotionScene.values) {
        final key = GlobalKey();
        final directory = Directory('$out/${scene.name}')
          ..createSync(recursive: true);
        final delays = <int>[];
        Future<void> frame(int held) async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final img = await boundary.toImage(pixelRatio: 1.5);
            final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
            File('${directory.path}/${delays.length}.png')
                .writeAsBytesSync(bytes!.buffer.asUint8List());
            img.dispose();
          });
          delays.add(held);
        }

        Future<void> play(int count) async {
          await tester.pump();
          for (var n = 0; n < count; n++) {
            await tester.pump(const Duration(milliseconds: 40));
            await frame(40);
          }
        }

        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: [MotionScene.progress, MotionScene.reveal].contains(scene)
                  ? SoftSurfaceTheme.dark()
                  : SoftSurfaceTheme.light(),
              home: scene.page(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await frame(950);
        switch (scene) {
          case MotionScene.press:
            final tap = await tester.startGesture(
              tester.getCenter(find.text('Save to library')),
            );
            await play(5);
            await frame(260);
            await tap.up();
            await play(8);
            expect(find.text('Saved to library'), findsOneWidget);
            await frame(1050);
            await tester.tap(find.text('Saved to library'));
            await play(7);
          case MotionScene.progress:
            await tester.tap(find.text('Last week'));
            await play(21);
            expect(find.text('84%'), findsOneWidget);
            await frame(900);
            await tester.tap(find.text('This week'));
            await play(21);
            expect(find.text('32%'), findsOneWidget);
          case MotionScene.expand:
            await tester.tap(find.text('After Hours'));
            await play(24);
            expect(find.textContaining('brushed drums'), findsWidgets);
            await frame(1100);
            await tester.pageBack();
            await play(22);
          case MotionScene.list:
            await tester.tap(find.text('Add encore'));
            await play(10);
            expect(find.text('Encore'), findsOneWidget);
            await frame(900);
            await tester.tap(find.text('Remove encore'));
            await play(10);
            expect(find.text('Encore'), findsNothing);
          case MotionScene.reveal:
            await tester.tap(find.text('Session credits'));
            await play(15);
            expect(find.text('Sam Ellis').hitTestable(), findsOneWidget);
            await frame(900);
            await tester.tap(find.text('Session credits'));
            await play(15);
            expect(find.text('Sam Ellis'), findsNothing);
          case MotionScene.recovery:
            await tester.tap(find.text('Sync library'));
            await play(30);
            expect(find.text('12 saved tracks'), findsOneWidget);
            expect(find.text('Retry'), findsOneWidget);
            await frame(950);
            await tester.tap(find.text('Retry'));
            await play(32);
            expect(find.text('14 saved tracks'), findsOneWidget);
            await frame(1050);
        }
        expect(tester.takeException(), isNull);
        File('${directory.path}/timings.txt')
            .writeAsStringSync(delays.join('\n'));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    },
    skip: out == null,
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
