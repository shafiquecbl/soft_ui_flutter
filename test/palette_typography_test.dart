import 'package:flutter_test/flutter_test.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  return a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
}

void main() {
  const selected = {WidgetState.selected};
  const disabled = {WidgetState.disabled, WidgetState.selected};
  for (final brightness in Brightness.values) {
    final build = brightness == Brightness.dark
        ? AppMaterialTheme.dark
        : AppMaterialTheme.light;
    test('compact controls inherit their type roles in ${brightness.name}', () {
      for (final size in [14.0, 19.0]) {
        final theme = build(settings: ThemeSettings(
          textTheme: size == 14 ? null : TextTheme(
            titleSmall: TextStyle(fontSize: size),
            labelLarge: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ));
        final labels = [
          theme.chipTheme.labelStyle!,
          theme.dropdownMenuTheme.textStyle!,
          theme.popupMenuTheme.labelTextStyle!.resolve({})!,
          theme.segmentedButtonTheme.style!.textStyle!.resolve({})!,
          theme.menuButtonTheme.style!.textStyle!.resolve({WidgetState.selected})!,
        ];
        for (final label in labels) {
          expect(label.fontSize, size);
          expect(label.fontWeight, theme.textTheme.labelLarge!.fontWeight);
        }
        expect(theme.textTheme.labelLarge!.fontSize, 16);
      }
    });
    for (final seed in [const Color(0xFF843ECF), const Color(0xFF005952)]) {
      test(
        'generated selection, focus and feedback in ${brightness.name} for $seed',
        () {
          final theme = build(settings: ThemeSettings(seedColor: seed));
          final scheme = ColorScheme.fromSeed(
            seedColor: seed,
            brightness: brightness,
          );
          final original = build();
          expect(theme.colorScheme.primary, scheme.primary);
          expect(theme.scaffoldBackgroundColor, original.scaffoldBackgroundColor);
          expect(theme.cardTheme.color, original.cardTheme.color);
          expect(
            theme.radioTheme.backgroundColor!.resolve(selected),
            scheme.primaryContainer,
          );
          expect(
            theme.radioTheme.fillColor!.resolve(selected),
            scheme.onPrimaryContainer,
          );
          expect(theme.radioTheme.fillColor!.resolve(disabled), isNull);
          expect(
            WidgetStateProperty.resolveAs<BorderSide?>(
              theme.radioTheme.side,
              selected,
            )!.color,
            scheme.primary,
          );
          expect(
            theme.checkboxTheme.checkColor!.resolve(selected),
            scheme.onPrimaryContainer,
          );
          expect(
            theme.switchTheme.thumbColor!.resolve(selected),
            scheme.onPrimary,
          );
          expect(
            theme.inputDecorationTheme.focusedBorder!.borderSide.color,
            scheme.primary,
          );
          expect(
            theme.inputDecorationTheme.errorBorder!.borderSide.color,
            original.inputDecorationTheme.errorBorder!.borderSide.color,
          );
          expect(
            theme.chipTheme.color!.resolve(selected),
            scheme.secondaryContainer,
          );
          expect(
            WidgetStateProperty.resolveAs(
              theme.chipTheme.labelStyle!.color!,
              selected,
            ),
            scheme.onSecondaryContainer,
          );
          expect(
            theme.navigationRailTheme.selectedIconTheme!.color,
            scheme.onSecondaryContainer,
          );
          expect(theme.snackBarTheme.backgroundColor, original.snackBarTheme.backgroundColor);
          expect(
            theme.snackBarTheme.contentTextStyle!.color,
            original.snackBarTheme.contentTextStyle!.color,
          );
          expect(
            contrast(theme.snackBarTheme.actionTextColor!, theme.snackBarTheme.backgroundColor!),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            contrast(scheme.onPrimaryContainer, scheme.primaryContainer),
            greaterThanOrEqualTo(4.5),
          );
          final semantic = theme.extension<FeedbackColors>()!;
          for (final pair in [
            (semantic.success, semantic.onSuccess),
            (semantic.information, semantic.onInformation),
            (semantic.warning, semantic.onWarning),
          ]) {
            expect(contrast(pair.$2, pair.$1), greaterThanOrEqualTo(4.5));
          }
        },
      );
    }

    test(
      'font family and role overrides reach stored component styles in ${brightness.name}',
      () {
        final theme = build(
          settings: ThemeSettings(
            fontFamily: 'Brand Sans',
            textTheme: const TextTheme(
              titleSmall: TextStyle(fontSize: 19, fontFamily: 'Tab Face'),
              bodyMedium: TextStyle(fontSize: 18, letterSpacing: 1.2),
            ),
          ),
        );
        expect(theme.textTheme.bodyLarge!.fontFamily, 'Brand Sans');
        expect(theme.tabBarTheme.labelStyle!.fontFamily, 'Tab Face');
        expect(theme.tabBarTheme.labelStyle!.fontSize, 19);
        expect(theme.inputDecorationTheme.labelStyle!.fontSize, 18);
        expect(theme.inputDecorationTheme.labelStyle!.fontFamily, 'Brand Sans');
        expect(theme.inputDecorationTheme.hintStyle!.letterSpacing, 1.2);
        expect(theme.snackBarTheme.contentTextStyle!.fontSize, 18);
        expect(theme.datePickerTheme.headerHelpStyle!.fontFamily, 'Tab Face');
      },
    );
  }

  testWidgets(
    'field, tab and dialog keep their typography at double text scale',
    (tester) async {
      final theme = AppMaterialTheme.light(
        settings: ThemeSettings(
          fontFamily: 'App Font',
          textTheme: const TextTheme(
            titleSmall: TextStyle(fontFamily: 'Tab Font', fontSize: 18),
            bodyMedium: TextStyle(fontFamily: 'Body Font', fontSize: 17),
          ),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const DefaultTabController(
            length: 1,
            child: Scaffold(
              body: Column(
                children: [
                  TabBar(tabs: [Tab(text: 'Overview')]),
                  TextField(decoration: InputDecoration(labelText: 'Name')),
                  AlertDialog(
                    title: Text('Review'),
                    content: Text('Confirmation'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final entry in {
        'Overview': ('Tab Font', 18.0),
        'Name': ('Body Font', 17.0),
        'Review': ('App Font', 24.0),
        'Confirmation': ('Body Font', 17.0),
      }.entries) {
        final rich = tester.widget<RichText>(
          find.descendant(
            of: find.text(entry.key),
            matching: find.byType(RichText),
          ),
        );
        expect(rich.text.style!.fontFamily, entry.value.$1);
        expect(rich.text.style!.fontSize, entry.value.$2);
        expect(rich.textScaler.scale(entry.value.$2), entry.value.$2 * 2);
      }
      expect(tester.takeException(), isNull);
    },
  );

  test('exact scheme wins per brightness, and the other mode falls back independently', () {
    const seed = Color(0xFF006B5C);
    final exact = ColorScheme.fromSeed(seedColor: const Color(0xFF5E30A5))
        .copyWith(
          primary: const Color(0xFF491C64),
          error: const Color(0xFF8D2448),
        );
    final settings = ThemeSettings(seedColor: seed, lightScheme: exact);
    final light = AppMaterialTheme.light(settings: settings);
    expect(light.colorScheme, exact);
    expect(
      light.inputDecorationTheme.errorBorder!.borderSide.color,
      exact.error,
    );
    expect(light.sliderTheme.activeTrackColor, exact.primary);
    final dark = AppMaterialTheme.dark(settings: settings);
    expect(
      dark.colorScheme.primary,
      ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark).primary,
    );
    final darkOnly = ThemeSettings(darkScheme: dark.colorScheme);
    expect(
      AppMaterialTheme.light(settings: darkOnly).colorScheme,
      AppMaterialTheme.light().colorScheme,
    );
    expect(
      AppMaterialTheme.dark(settings: darkOnly).colorScheme,
      dark.colorScheme,
    );
  });

  test('semantic foreground and background interpolate and accept independent overrides', () {
    final light = AppMaterialTheme.light();
    final dark = AppMaterialTheme.dark();
    final first = light.extension<FeedbackColors>()!;
    final last = dark.extension<FeedbackColors>()!;
    expect(first.copyWith(warning: Colors.pink).onWarning, first.onWarning);
    final mid = ThemeData.lerp(light, dark, .5).extension<FeedbackColors>()!;
    expect(mid.warning, Color.lerp(first.warning, last.warning, .5));
    expect(mid.onWarning, Color.lerp(first.onWarning, last.onWarning, .5));
  });
}
