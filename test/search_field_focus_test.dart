import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as sdk;
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'Tonal expanded search follows input focus and explicit borders · dark=$dark',
      (tester) async {
        final settings = ThemeSettings(surfaceStyle: SurfaceStyle.tonal);
        final base = dark
            ? SoftSurfaceTheme.dark(settings: settings)
            : SoftSurfaceTheme.light(settings: settings);
        const explicitSide = BorderSide(color: Color(0xFF0A78B5), width: 3);
        const override = OutlineInputBorder(borderSide: explicitSide);
        for (final focused in [
          base.inputDecorationTheme.focusedBorder!,
          override,
        ]) {
          final controller = SearchController();
          addTearDown(controller.dispose);
          final theme = base.copyWith(
            inputDecorationTheme: base.inputDecorationTheme.copyWith(
              focusedBorder: focused,
            ),
          );
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: SearchAnchor.bar(
                  searchController: controller,
                  suggestionsBuilder: (_, _) => [],
                ),
              ),
            ),
          );
          controller.openView();
          await tester.pumpAndSettle();
          final bar = find.byType(sdk.SearchBar).last;
          final input = tester.widget<EditableText>(
            find.descendant(of: bar, matching: find.byType(EditableText)),
          );
          final leading = tester.widget<sdk.SearchBar>(bar).leading!;
          final fieldFace = find.descendant(
            of: find.byWidget(leading),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is ShapeDecoration &&
                  (w.decoration as ShapeDecoration).color ==
                      theme.inputDecorationTheme.fillColor,
            ),
          );
          BorderSide activeSide() =>
              ((tester.widget<DecoratedBox>(fieldFace).decoration
                              as ShapeDecoration)
                          .shape
                      as OutlinedBorder)
                  .side;
          expect(input.focusNode.hasFocus, isTrue);
          expect(activeSide(), focused.borderSide);
          final header = tester.widget<Material>(
            find.descendant(of: bar, matching: find.byType(Material)).first,
          );
          expect((header.shape! as OutlinedBorder).side, BorderSide.none);
          // The field begins after the back control, so its focus ring only frames the editor.
          expect(
            tester.getTopLeft(fieldFace).dx,
            greaterThan(tester.getTopRight(find.byTooltip('Back').last).dx),
          );
          input.focusNode.unfocus();
          await tester.pumpAndSettle();
          expect(activeSide(), BorderSide.none);
          input.focusNode.requestFocus();
          await tester.pumpAndSettle();
          expect(activeSide(), focused.borderSide);
          controller.closeView(null);
          await tester.pumpAndSettle();
          await tester.pumpWidget(const SizedBox.shrink());
        }
      },
    );
  }
}
