import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as upstream show IconButton;
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  final constructors = [
    IconButton.new,
    IconButton.filled,
    IconButton.filledTonal,
    IconButton.outlined,
  ];

  for (final dark in [false, true]) {
    testWidgets('raw Material retains its icon surfaces (dark=$dark)', (
      tester,
    ) async {
      final theme = dark ? SoftSurfaceTheme.dark() : SoftSurfaceTheme.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Row(
              children: [
                for (final (index, make) in [
                  upstream.IconButton.new,
                  upstream.IconButton.filled,
                  upstream.IconButton.filledTonal,
                ].indexed)
                  make(
                    key: ValueKey(index),
                    onPressed: () {},
                    icon: const Icon(Icons.add),
                  ),
              ],
            ),
          ),
        ),
      );
      final fills = [
        Colors.transparent,
        theme.colorScheme.primary,
        theme.colorScheme.secondaryContainer,
      ];
      for (final (index, fill) in fills.indexed) {
        final face = tester.widget<Material>(
          find.descendant(
            of: find.byKey(ValueKey(index)),
            matching: find.byType(Material),
          ),
        );
        expect(face.color, fill);
      }
    });

    testWidgets('icon variants, geometry and custom styles (dark=$dark)', (
      tester,
    ) async {
      final theme = dark ? SoftSurfaceTheme.dark() : SoftSurfaceTheme.light();
      final scheme = theme.colorScheme;
      final colors = [
        Colors.transparent,
        theme.cardTheme.color,
        scheme.secondaryContainer,
        theme.cardTheme.color,
      ];
      for (final local in [false, true]) {
        for (final explicit in [false, true]) {
          final buttons = Row(
            children: [
              for (final (index, make) in constructors.indexed)
                make(
                  key: ValueKey(index),
                  onPressed: () {},
                  icon: const Icon(Icons.add),
                  style: explicit
                      ? IconButton.styleFrom(backgroundColor: Colors.orange)
                      : null,
                ),
            ],
          );
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: local
                    ? IconButtonTheme(
                        data: IconButtonThemeData(
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.blue,
                          ),
                        ),
                        child: buttons,
                      )
                    : buttons,
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final (i, color) in colors.indexed) {
            final button = find.byKey(ValueKey(i));
            final face = tester.widget<Material>(
              find.descendant(of: button, matching: find.byType(Material)),
            );
            expect(
              face.color,
              explicit
                  ? Colors.orange
                  : local
                  ? Colors.blue
                  : color,
              reason: 'variant $i',
            );
            if (!local && !explicit) {
              expect(tester.getSize(button), const Size.square(48));
              final glyph = find.descendant(
                of: button,
                matching: find.byIcon(Icons.add),
              );
              if (i == 0) {
                expect(
                  tester.getTopLeft(glyph).dx,
                  tester.getTopLeft(button).dx,
                );
              } else {
                expect(tester.getCenter(glyph).dx, tester.getCenter(button).dx);
              }
              if (i == 3)
                expect(
                  (face.shape! as OutlinedBorder).side.color,
                  scheme.outline,
                );
            }
          }
        }
      }
    });

    testWidgets('card rows and chip elevation render in dark=$dark', (
      tester,
    ) async {
      final theme = dark ? SoftSurfaceTheme.dark() : SoftSurfaceTheme.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Column(
              children: [
                const ListTile(title: Text('Normal')),
                CheckboxListTile(
                  title: const Text('Checkbox'),
                  value: false,
                  onChanged: (_) {},
                ),
                SwitchListTile(
                  title: const Text('Switch'),
                  value: false,
                  onChanged: (_) {},
                ),
                RadioGroup<int>(
                  groupValue: 1,
                  onChanged: (_) {},
                  child: const RadioListTile<int>(
                    title: Text('Radio'),
                    value: 1,
                  ),
                ),
                ActionChip(label: const Text('Flat'), onPressed: () {}),
                ActionChip.elevated(
                  label: const Text('Raised action'),
                  onPressed: () {},
                ),
                FilterChip.elevated(
                  label: const Text('Raised filter'),
                  selected: true,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final label in ['Normal', 'Checkbox', 'Switch', 'Radio']) {
        final tile = find.widgetWithText(ListTile, label);
        final ink = tester.widget<Ink>(
          find.descendant(of: tile, matching: find.byType(Ink)).first,
        );
        final decoration = ink.decoration! as ShapeDecoration;
        expect(decoration.shape, theme.cardTheme.shape);
        expect(decoration.color, theme.cardTheme.color);
      }
      for (final (label, elevation) in [
        ('Flat', 0.0),
        ('Raised action', 1.0),
        ('Raised filter', 1.0),
      ]) {
        final face = tester.widget<Material>(
          find
              .ancestor(of: find.text(label), matching: find.byType(Material))
              .first,
        );
        expect(face.elevation, elevation);
        if (elevation > 0) expect(face.shadowColor, theme.colorScheme.shadow);
      }
    });
  }

  testWidgets(
    'partial subtree styles preserve the variant for all other states',
    (tester) async {
      final theme = SoftSurfaceTheme.light();
      final selected = WidgetStatesController();
      addTearDown(selected.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: IconButtonTheme(
              data: IconButtonThemeData(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.hovered)
                        ? Colors.pink
                        : null,
                  ),
                ),
              ),
              child: IconButton.filled(
                onPressed: () {},
                statesController: selected,
                icon: const Icon(Icons.add),
              ),
            ),
          ),
        ),
      );
      Material face() => tester.widget<Material>(
        find.descendant(
          of: find.byType(IconButton),
          matching: find.byType(Material),
        ),
      );
      expect(face().color, theme.cardColor);
      selected.update(WidgetState.hovered, true);
      await tester.pumpAndSettle();
      expect(face().color, Colors.pink);
    },
  );

  for (final direction in TextDirection.values) {
    testWidgets(
      'paint aligns to $direction start while touch and semantics keep 48 dp',
      (tester) async {
        final theme = SoftSurfaceTheme.light();
        final boundary = GlobalKey();
        var checked = false;
        var selected = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Directionality(
                textDirection: direction,
                child: Center(
                  child: RepaintBoundary(
                    key: boundary,
                    child: ColoredBox(
                      color: Colors.black,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: false,
                            onChanged: (v) => checked = v!,
                          ),
                          RadioGroup<int>(
                            groupValue: 0,
                            onChanged: (v) => selected = v!,
                            child: const Radio<int>(value: 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final target = find.byKey(boundary);
        expect(tester.getSize(target), const Size(48, 96));
        final pixels = await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          image.dispose();
          return bytes!;
        });
        final semanticTargets = find.semantics
            .byAction(ui.SemanticsAction.tap)
            .evaluate();
        expect(semanticTargets.map((node) => node.rect.size), [
          const Size.square(48),
          const Size.square(48),
        ]);
        for (final (i, diameter, control) in [
          (0, 24, find.byType(Checkbox)),
          (1, 26, find.byType(Radio<int>)),
        ]) {
          final line = [
            for (var x = 0; x < 48; x++)
              if (pixels!.getUint8(((i * 48 + 24) * 48 + x) * 4) > 20) x,
          ];
          expect(line.length, diameter);
          expect(
            line.first,
            direction == TextDirection.ltr ? 0 : 48 - diameter,
          );

          final rect = tester.getRect(control);
          await tester.tapAt(
            Offset(
              direction == TextDirection.ltr ? rect.right - 1 : rect.left + 1,
              rect.center.dy,
            ),
          );
        }
        expect(checked, true);
        expect(selected, 1);
      },
    );
  }
}
