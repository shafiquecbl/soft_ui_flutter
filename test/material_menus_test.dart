import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as sdk;
import 'package:soft_ui_flutter/material.dart' as soft;
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

const options = [
  sdk.DropdownMenuItem(value: 'Name', child: sdk.Text('Name')),
  sdk.DropdownMenuItem(value: 'Date', child: sdk.Text('Date')),
];
const entries = [
  sdk.DropdownMenuEntry(value: 'Name', label: 'Name'),
  sdk.DropdownMenuEntry(value: 'Date', label: 'Date'),
];

void main() {
  final theme = SoftSurfaceTheme.dark(
    settings: ThemeSettings(radius: 8, pressFeedback: true),
  );
  Future<void> mount(WidgetTester tester, sdk.Widget child) =>
      tester.pumpWidget(
        sdk.MaterialApp(
          theme: theme,
          home: sdk.Scaffold(
            body: sdk.Center(child: sdk.SizedBox(width: 300, child: child)),
          ),
        ),
      );
  void checkSelected(WidgetTester tester, String label) {
    final marker = find.byIcon(sdk.Icons.check_rounded).hitTestable();
    expect(marker, findsOneWidget);
    final face = tester
        .widgetList<sdk.Material>(
          find.ancestor(of: marker, matching: find.byType(sdk.Material)),
        )
        .firstWhere(
          (material) => material.color == theme.colorScheme.secondaryContainer,
        );
    expect(
      face.shape,
      sdk.RoundedRectangleBorder(borderRadius: sdk.BorderRadius.circular(8)),
    );
    expect(
      find.descendant(of: find.byWidget(face), matching: find.text(label)),
      findsOneWidget,
    );
  }

  testWidgets(
    'Legacy field face, native keyboard activation and selected overlay',
    (tester) async {
      String? value = 'Name';
      final focus = sdk.FocusNode();
      addTearDown(focus.dispose);
      await mount(
        tester,
        sdk.StatefulBuilder(
          builder: (_, update) => soft.DropdownButton<String>(
            focusNode: focus,
            value: value,
            isExpanded: true,
            items: options,
            onChanged: (next) => update(() => value = next),
          ),
        ),
      );
      expect(find.byType(sdk.InputDecorator), findsOneWidget);
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      checkSelected(tester, 'Name');
      final option = tester.getRect(
        find
            .ancestor(
              of: find.byIcon(sdk.Icons.check_rounded),
              matching: find.byType(sdk.Material),
            )
            .first,
      );
      final panel = tester.getRect(find.byType(sdk.ListView));
      expect(option.left - panel.left, closeTo(option.top - panel.top, .1));
      await tester.tap(find.text('Date').last);
      await tester.pumpAndSettle();
      expect(value, 'Date');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Closed legacy dropdowns share field height, text inset and edge hit area',
    (tester) async {
      final rects = <sdk.Rect>[];
      final insets = <double>[];
      for (final form in [false, true]) {
        await mount(
          tester,
          form
              ? soft.DropdownButtonFormField<String>(
                  initialValue: 'Name',
                  items: options,
                  onChanged: (_) {},
                )
              : soft.DropdownButton<String>(
                  value: 'Name',
                  items: options,
                  isExpanded: true,
                  onChanged: (_) {},
                ),
        );
        final face = tester.getRect(find.byType(sdk.InputDecorator));
        rects.add(face);
        insets.add(tester.getTopLeft(find.text('Name')).dx - face.left);
        await tester.tapAt(sdk.Offset(face.right - 2, face.center.dy));
        await tester.pumpAndSettle();
        expect(find.byType(sdk.ListView), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
      expect(rects.first.height, closeTo(rects.last.height, 1));
      expect(insets.first, closeTo(insets.last, 1));
    },
  );

  testWidgets(
    'Dropdown faces share the control label and respect explicit styles',
    (tester) async {
      for (final style in [null, const sdk.TextStyle(fontSize: 18)]) {
        final fields = [
          soft.DropdownButton<String>(
            style: style,
            value: 'Name',
            items: options,
            onChanged: (_) {},
          ),
          soft.DropdownButtonFormField<String>(
            style: style,
            initialValue: 'Name',
            items: options,
            decoration: const sdk.InputDecoration(labelText: 'Sort by'),
            onChanged: (_) {},
          ),
          soft.DropdownMenu<String>(
            textStyle: style,
            initialSelection: 'Name',
            label: const sdk.Text('Sort by'),
            dropdownMenuEntries: entries,
          ),
          soft.DropdownMenuFormField<String>(
            textStyle: style,
            initialSelection: 'Name',
            label: const sdk.Text('Sort by'),
            dropdownMenuEntries: entries,
          ),
        ];
        for (final field in fields) {
          await mount(tester, field);
          final editable = find.byType(sdk.EditableText);
          final legacy = editable.evaluate().isEmpty;
          final value = legacy ? find.text('Name') : editable;
          final actual = legacy
              ? sdk.DefaultTextStyle.of(tester.element(value)).style
              : tester.widget<sdk.EditableText>(editable).style;
          expect(actual.fontSize, style?.fontSize ?? 14);
          final arrow = tester.getCenter(
            find.byIcon(sdk.Icons.expand_more_rounded).first,
          );
          final offset = tester.getCenter(value).dy - arrow.dy;
          expect(offset, closeTo(0, 1));
          final face = tester.getCenter(find.byType(sdk.InputDecorator));
          expect(tester.getCenter(value).dy, closeTo(face.dy, 1));
        }
      }
    },
  );

  for (final modern in [false, true]) {
    testWidgets(
      'Dropdown form selection, validation, reset and save (modern = $modern)',
      (tester) async {
        final key = sdk.GlobalKey<sdk.FormFieldState<String>>();
        var last = '';
        String? saved;
        await mount(
          tester,
          modern
              ? soft.DropdownMenuFormField<String>(
                  key: key,
                  initialSelection: 'Name',
                  selectOnly: true,
                  dropdownMenuEntries: entries,
                  onSelected: (v) => last = v ?? '',
                  validator: (v) => v == 'Date' ? 'Unavailable' : null,
                  onSaved: (v) => saved = v,
                )
              : soft.DropdownButtonFormField<String>(
                  key: key,
                  initialValue: 'Name',
                  items: options,
                  onChanged: (v) => last = v ?? '',
                  validator: (v) => v == 'Date' ? 'Unavailable' : null,
                  onSaved: (v) => saved = v,
                ),
        );
        await tester.tap(find.byType(sdk.InputDecorator));
        await tester.pumpAndSettle();
        checkSelected(tester, 'Name');
        await tester.tap(find.text('Date').hitTestable().last);
        await tester.pumpAndSettle();
        expect(last, 'Date');
        expect(key.currentState!.value, 'Date');
        expect(key.currentState!.validate(), isFalse);
        await tester.pumpAndSettle();
        expect(find.text('Unavailable'), findsOneWidget);
        key.currentState!.reset();
        await tester.pumpAndSettle();
        key.currentState!.save();
        expect(saved, 'Name');
        expect(find.text('Unavailable'), findsNothing);
      },
    );
  }

  testWidgets(
    'Material editable menu retains its new selection across reopening',
    (tester) async {
      var last = '';
      await mount(
        tester,
        soft.DropdownMenu<String>(
          initialSelection: 'Name',
          dropdownMenuEntries: entries,
          onSelected: (v) => last = v ?? '',
        ),
      );
      await tester.tap(find.byType(sdk.IconButton).first);
      await tester.pumpAndSettle();
      checkSelected(tester, 'Name');
      await tester.tap(find.text('Date').hitTestable().last);
      await tester.pumpAndSettle();
      expect(last, 'Date');
      await tester.tap(find.byType(sdk.IconButton).first);
      await tester.pumpAndSettle();
      checkSelected(tester, 'Date');
    },
  );

  testWidgets(
    'Form preserves keyboard highlight inputs through unrelated parent rebuilds',
    (tester) async {
      late sdk.StateSetter update;
      final controller = sdk.TextEditingController();
      addTearDown(controller.dispose);
      await mount(
        tester,
        sdk.StatefulBuilder(
          builder: (_, setState) {
            update = setState;
            return soft.DropdownMenuFormField<String>(
              dropdownMenuEntries: entries,
              initialSelection: 'Name',
              controller: controller,
              width: 152,
              enableFilter: true,
              requestFocusOnTap: true,
              filterCallback: (visible, query) {
                expect(identical(visible.first, entries.first), isTrue);
                return visible;
              },
            );
          },
        ),
      );
      final native = find.byType(sdk.DropdownMenu<String>);
      final before = tester.widget<sdk.DropdownMenu<String>>(native);
      update(() {});
      await tester.pump();
      final after = tester.widget<sdk.DropdownMenu<String>>(native);
      expect(
        identical(before.dropdownMenuEntries, after.dropdownMenuEntries),
        isTrue,
      );
      expect(after.width, 152);
      expect(after.controller, controller);
      expect(
        after.filterCallback!(after.dropdownMenuEntries, 'Name').length,
        2,
      );
    },
  );

  testWidgets(
    'Popup keeps checked and ordinary entry actions and public state',
    (tester) async {
      final key = sdk.GlobalKey<sdk.PopupMenuButtonState<String>>();
      var last = '';
      var taps = 0;
      await mount(
        tester,
        soft.PopupMenuButton<String>(
          key: key,
          initialValue: 'Name',
          onSelected: (v) => last = v,
          itemBuilder: (_) => [
            const soft.CheckedPopupMenuItem(
              value: 'Name',
              checked: true,
              child: sdk.Text('Name'),
            ),
            const sdk.PopupMenuDivider(),
            soft.PopupMenuItem(
              value: 'Date',
              onTap: () => taps++,
              child: const sdk.Text('Date'),
            ),
          ],
        ),
      );
      key.currentState!.showButtonMenu();
      await tester.pumpAndSettle();
      checkSelected(tester, 'Name');
      expect(
        tester.getSize(find.byType(soft.CheckedPopupMenuItem<String>)).height,
        44,
      );
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(last, 'Date');
    },
  );

  testWidgets(
    'Anchor trigger uses the field face and panel entries keep the menu row style',
    (tester) async {
      final controller = sdk.MenuController();
      var actions = 0;
      await mount(
        tester,
        soft.MenuAnchor(
          controller: controller,
          builder: (_, ctrl, _) => sdk.MenuItemButton(
            closeOnActivate: false,
            onPressed: ctrl.open,
            child: const sdk.Text('Actions'),
          ),
          menuChildren: [
            sdk.MenuItemButton(
              onPressed: () => actions++,
              child: const sdk.Text('Copy'),
            ),
          ],
        ),
      );
      sdk.ButtonStyle styleFor(String label) => tester
          .widget<sdk.TextButton>(
            find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(sdk.TextButton),
                )
                .first,
          )
          .style!;
      expect(
        styleFor('Actions').minimumSize!.resolve({}),
        const sdk.Size(208, 48),
      );
      expect(styleFor('Actions').backgroundColor!.resolve({}), theme.cardColor);
      await tester.tap(find.text('Actions'));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);
      expect(styleFor('Copy').minimumSize!.resolve({})?.height, 44);
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(actions, 1);
      expect(controller.isOpen, isFalse);
    },
  );

  testWidgets(
    'Accelerator label, nested menu and action retain native activation',
    (tester) async {
      var activated = 0;
      await mount(
        tester,
        sdk.MenuBar(
          children: [
            soft.SubmenuButton(
              child: const sdk.MenuAcceleratorLabel('&File'),
              menuChildren: [
                soft.SubmenuButton(
                  child: const sdk.Text('New'),
                  menuChildren: [
                    sdk.MenuItemButton(
                      onPressed: () => activated++,
                      child: const sdk.Text('Note'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
      expect(find.byIcon(sdk.Icons.expand_more_rounded), findsOneWidget);
      expect(
        tester.getSize(find.byType(sdk.TextButton).first).width,
        greaterThanOrEqualTo(208),
      );
      await tester.tap(find.text('File', findRichText: true));
      await tester.pumpAndSettle();
      expect(find.byIcon(sdk.Icons.arrow_right), findsWidgets);
      await tester.tap(find.text('New'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Note'));
      await tester.pumpAndSettle();
      expect(activated, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
