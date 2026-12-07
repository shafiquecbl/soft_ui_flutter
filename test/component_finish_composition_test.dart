import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

import '../example/lib/folio_styles.dart';

void main() {
  for (final mode in Brightness.values) {
    testWidgets(
      'rendered period field and menu remain independent in ${mode.name}',
      (tester) async {
        final styles = FolioStyles();
        addTearDown(styles.dispose);
        final base = mode == Brightness.light
            ? SoftSurfaceTheme.light()
            : SoftSurfaceTheme.dark();
        for (final group in [FolioGroup.menus, FolioGroup.fields]) {
          styles.reset();
          styles.choose(group, FolioFinish.tonal);
          final other = group == FolioGroup.menus
              ? FolioGroup.fields
              : FolioGroup.menus;
          styles.choose(other, FolioFinish.outlined);
          final themed = styles.apply(base);
          final panel = themed.dropdownMenuTheme.menuStyle!;
          final field = themed.inputDecorationTheme;
          expect(
            panel.side!.resolve({})!.style,
            group == FolioGroup.menus ? BorderStyle.none : BorderStyle.solid,
          );
          expect(
            field.enabledBorder!.borderSide.style,
            group == FolioGroup.fields ? BorderStyle.none : BorderStyle.solid,
          );
          const options = [
            DropdownMenuEntry(value: 0, label: 'This week'),
            DropdownMenuEntry(value: 1, label: 'Last week'),
          ];
          for (final control in <Widget>[
            const DropdownMenu<int>(
              initialSelection: 0,
              dropdownMenuEntries: options,
            ),
            DropdownMenuFormField<int>(
              initialSelection: 0,
              dropdownMenuEntries: options,
            ),
          ]) {
            await tester.pumpWidget(
              MaterialApp(
                theme: themed,
                home: Scaffold(body: control),
              ),
            );
            await tester.pumpAndSettle();
            final editor = tester.widget<InputDecorator>(
              find.byType(InputDecorator).first,
            );
            expect(editor.decoration.fillColor, field.fillColor);
            expect(editor.decoration.enabledBorder, field.enabledBorder);
            await tester.tap(find.byType(EditableText).first);
            await tester.pumpAndSettle();
            final option = find.text('Last week').hitTestable().last;
            final surfaces = tester.widgetList<Material>(
              find.ancestor(of: option, matching: find.byType(Material)),
            );
            expect(
              surfaces.any(
                (surface) =>
                    surface.color == panel.backgroundColor!.resolve({}) &&
                    surface.shape is OutlinedBorder &&
                    (surface.shape! as OutlinedBorder).side ==
                        panel.side!.resolve({}),
              ),
              isTrue,
            );
            await tester.tap(option);
            await tester.pumpAndSettle();
            expect(
              tester
                  .widget<EditableText>(find.byType(EditableText).first)
                  .controller
                  .text,
              'Last week',
            );
            await tester.pumpWidget(const SizedBox());
          }
        }
      },
    );
  }
}
