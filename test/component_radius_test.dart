import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final build in [AppMaterialTheme.light, AppMaterialTheme.dark]) {
    final preset = build();
    for (final radius in [0.0, 4.0, 8.0]) {
      test('${preset.brightness.name} corners at ${radius}dp', () {
        final theme = build(settings: ThemeSettings(radius: radius));
        final corners = BorderRadius.circular(radius);
        final shape = RoundedRectangleBorder(borderRadius: corners);
        expect(
          theme.bottomSheetTheme.shape,
          RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
          ),
        );
        for (final face in [
          theme.floatingActionButtonTheme.shape,
          theme.buttonTheme.shape,
          theme.chipTheme.shape,
          theme.searchViewTheme.shape,
          theme.popupMenuTheme.shape,
          theme.cardTheme.shape,
          theme.dialogTheme.shape,
          theme.snackBarTheme.shape,
          theme.carouselViewTheme.shape,
          (theme.dataTableTheme.decoration as ShapeDecoration).shape,
          theme.listTileTheme.shape,
          theme.expansionTileTheme.shape,
          theme.expansionTileTheme.collapsedShape,
          theme.appBarTheme.shape,
          theme.drawerTheme.shape,
          theme.drawerTheme.endShape,
          theme.navigationBarTheme.indicatorShape,
          theme.navigationRailTheme.indicatorShape,
          theme.navigationDrawerTheme.indicatorShape,
          (theme.tabBarTheme.indicator as ShapeDecoration).shape,
          theme.datePickerTheme.shape,
          theme.datePickerTheme.rangePickerShape,
          theme.timePickerTheme.shape,
          theme.timePickerTheme.hourMinuteShape,
          theme.timePickerTheme.dayPeriodShape,
        ]) {
          expect(face, shape);
        }
        expect(theme.tabBarTheme.splashBorderRadius, corners);
        expect(theme.toggleButtonsTheme.borderRadius, corners);
        expect(theme.progressIndicatorTheme.borderRadius, corners);
        expect(theme.scrollbarTheme.radius, Radius.circular(radius));
        expect(
          (theme.tooltipTheme.decoration as BoxDecoration).borderRadius,
          corners,
        );
        expect(theme.cardTheme.clipBehavior, Clip.antiAlias);
        expect(theme.bottomSheetTheme.clipBehavior, Clip.antiAlias);
        expect(theme.dialogTheme.clipBehavior, Clip.antiAlias);

        for (final property in [
          theme.filledButtonTheme.style?.shape,
          theme.elevatedButtonTheme.style?.shape,
          theme.outlinedButtonTheme.style?.shape,
          theme.textButtonTheme.style?.shape,
          theme.iconButtonTheme.style?.shape,
          theme.menuTheme.style?.shape,
          theme.menuBarTheme.style?.shape,
          theme.menuButtonTheme.style?.shape,
          theme.dropdownMenuTheme.menuStyle?.shape,
          theme.searchBarTheme.shape,
          theme.segmentedButtonTheme.style?.shape,
          theme.datePickerTheme.dayShape,
          theme.datePickerTheme.yearShape,
          theme.datePickerTheme.confirmButtonStyle?.shape,
          theme.datePickerTheme.cancelButtonStyle?.shape,
          theme.timePickerTheme.confirmButtonStyle?.shape,
          theme.timePickerTheme.cancelButtonStyle?.shape,
        ]) {
          for (final states in [
            <WidgetState>{},
            {WidgetState.selected},
            {WidgetState.focused},
            {WidgetState.hovered},
            {WidgetState.pressed},
            {WidgetState.disabled},
          ]) {
            expect(property?.resolve(states), shape);
          }
        }
        for (final fields in [
          theme.inputDecorationTheme,
          theme.dropdownMenuTheme.inputDecorationTheme!,
          theme.timePickerTheme.inputDecorationTheme!,
        ]) {
          for (final border in [
            fields.border,
            fields.enabledBorder,
            fields.disabledBorder,
            fields.focusedBorder,
            fields.errorBorder,
            fields.focusedErrorBorder,
          ]) {
            expect((border as OutlineInputBorder).borderRadius, corners);
          }
        }
        for (final fields in [
          theme.inputDecorationTheme,
          theme.dropdownMenuTheme.inputDecorationTheme!,
        ]) {
          expect(
            fields.focusedBorder!.borderSide,
            preset.inputDecorationTheme.focusedBorder!.borderSide,
          );
          expect(
            fields.errorBorder!.borderSide,
            preset.inputDecorationTheme.errorBorder!.borderSide,
          );
        }
        expect(
          theme.timePickerTheme.inputDecorationTheme!.contentPadding,
          EdgeInsets.zero,
        );
        expect(
          theme
              .timePickerTheme
              .inputDecorationTheme!
              .focusedErrorBorder!
              .borderSide
              .color,
          theme.colorScheme.error,
        );
        expect(
          theme.filledButtonTheme.style?.minimumSize,
          preset.filledButtonTheme.style?.minimumSize,
        );
        expect(
          theme.segmentedButtonTheme.style?.side,
          preset.segmentedButtonTheme.style?.side,
        );
        expect(theme.switchTheme.padding, preset.switchTheme.padding);
        expect(
          theme.sliderTheme.thumbShape.runtimeType,
          preset.sliderTheme.thumbShape.runtimeType,
        );
        expect(preset.cardTheme.shape, AppRadius.r16Shape);
      });
    }
  }

  testWidgets('tonal buttons and icons share their ink contour with the face', (
    tester,
  ) async {
    final theme = AppMaterialTheme.light(
      settings: ThemeSettings(radius: 4, pressFeedback: true),
    );
    final corners = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(4),
    );
    final override = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const action = Key('action');
    const icon = Key('icon');
    const local = Key('local');
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Column(
            children: [
              FilledButton.tonal(
                key: action,
                onPressed: () {},
                child: const Text('Apply'),
              ),
              IconButton.filled(
                key: icon,
                onPressed: () {},
                icon: const Icon(Icons.add),
              ),
              FilledButton(
                key: local,
                style: FilledButton.styleFrom(shape: override),
                onPressed: () {},
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(action)),
    );
    await tester.pump();
    for (final (key, expected) in [
      (action, corners),
      (icon, corners),
      (local, override),
    ]) {
      final parent = find.byKey(key);
      final ink = tester.widget<InkWell>(
        find.descendant(of: parent, matching: find.byType(InkWell)),
      );
      final face = tester.widget<Material>(
        find.descendant(of: parent, matching: find.byType(Material)),
      );
      expect(ink.customBorder, expected);
      expect(face.shape, expected);
    }
    expect(tester.getSize(find.byKey(icon)), const Size.square(48));
    await gesture.up();
  });

  testWidgets('checkbox keeps its 24dp face inside its 48dp hit target', (
    tester,
  ) async {
    final preset = AppMaterialTheme.light();
    const box = Rect.fromLTWH(0, 0, Checkbox.width, Checkbox.width);
    for (final theme in [
      preset,
      for (final radius in [8.0, 4.0, 0.0])
        AppMaterialTheme.light(settings: ThemeSettings(radius: radius)),
    ]) {
      final face = theme.checkboxTheme.shape!;
      expect(
        face.getOuterPath(box).getBounds(),
        box.inflate((24 - Checkbox.width) / 2),
      );
      expect(
        face
            .copyWith(side: const BorderSide(width: 1))
            .getOuterPath(box)
            .getBounds()
            .size,
        const Size.square(24),
      );
      for (final pair in [
        (preset.checkboxTheme.shape!, face),
        (face, preset.checkboxTheme.shape!),
      ]) {
        final tween = OutlinedBorder.lerp(pair.$1, pair.$2, .5)!;
        expect(tween.getOuterPath(box).getBounds().size, const Size.square(24));
      }
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: Checkbox(
                value: false,
                onChanged: (value) => result = value,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final target = tester.getRect(find.byType(Checkbox));
      expect(target.size, const Size.square(48));
      await tester.tapAt(target.topLeft + const Offset(2, 2));
      expect(result, isTrue);
    }
  });
}
