// From the package, run with FORM_MEDIA_DIR set to the output directory and
// FLUTTER_ROOT set to the SDK used for the default Roboto typeface.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

import '../../example/lib/collection_form.dart';

void main() {
  final out = Platform.environment['FORM_MEDIA_DIR'];
  testWidgets('capture the same Material form across theme and radius choices', (
    tester,
  ) async {
    final previousShadows = debugDisableShadows;
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = previousShadows);
    final sdk = Platform.environment['FLUTTER_ROOT']!;
    final roboto = FontLoader('Roboto');
    for (final name in ['Regular', 'Medium', 'Bold']) {
      final file = File(
        '$sdk/bin/cache/artifacts/material_fonts/Roboto-$name.ttf',
      );
      roboto.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    final poppins = FontLoader('packages/soft_ui_flutter/Poppins');
    for (final weight in [400, 500, 600, 700]) {
      poppins.addFont(
        rootBundle.load('packages/soft_ui_flutter/assets/fonts/$weight.ttf'),
      );
    }
    // The host package is a theme library. Load the SDK icon font explicitly.
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File(
              '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
            ).readAsBytesSync(),
          ),
        ),
      );
    await Future.wait([roboto.load(), poppins.load(), icons.load()]);

    Directory(out!).createSync(recursive: true);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(380, 445);
    addTearDown(tester.view.reset);
    final boundary = GlobalKey();
    Future<void> capture(String name) async {
      expect(find.text('Create collection').hitTestable(), findsOneWidget);
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$out/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    for (final preset in ['default', 'original', '8', '4', '0']) {
      // Compare independent app launches, exactly as in the runnable sample.
      await tester.pumpWidget(const SizedBox());
      final theme = preset == 'default'
          ? ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            )
          : SoftSurfaceTheme.light(
              settings: ThemeSettings(radius: double.tryParse(preset)),
            );
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: boundary,
            child: const Scaffold(body: CollectionForm()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await capture(preset);
      if (preset == 'default' || preset == 'original') {
        await tester.tap(find.text('My team'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'My team'))
              .selected,
          isTrue,
        );
        await capture('$preset-team');
        await tester.tap(find.byType(Checkbox));
        await tester.pumpAndSettle();
        expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
        await capture('$preset-offline');
        await tester.tap(find.byType(Checkbox));
        await tester.tap(find.text('Just me'));
        await tester.pumpAndSettle();
      }
    }
  }, skip: out == null);
}
