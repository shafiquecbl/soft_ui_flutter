# Soft UI for Flutter

**Soft Surface**, the first preset in Soft UI for Flutter, gives an existing Material app a coordinated light and dark finish with two `ThemeData` factories. Soft Surface pairs flat cards on a quiet canvas with rounded controls, a lime primary action and bundled Poppins typography.

![Soft Surface light and dark controls, with open menus, a date range, data table and confirmation dialog](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/v1.0.0/media/theme-preview.gif)

## Why we built it

Changing a seed color is a quick way to brand a Flutter app. The work usually starts on the next screen. A dropdown opens on a different surface from the menu beside it. The primary button has new corners, but the search field and checkbox still use their old shapes. A dialog looks right in light mode, then its secondary action blends into the background in dark mode. Copying the fix into each screen gives the next design change more places to touch.

Soft Surface puts those decisions in the app theme. Keep building with familiar Material widgets and give new screens the same starting point as the ones you already polished.

| When you need to… | What you can do in 1.0 |
|---|---|
| Carry a design through an existing app | Apply the preset to `MaterialApp`. Buttons, cards, fields, navigation, menus, pickers and feedback surfaces read their component themes. Existing local styles still take precedence. |
| Change the brand or square off the controls | Pass one `ThemeSettings` to light and dark. Set the seed, typography or radius once. The same radius reaches supported checkbox faces, menu panels and dialog corners. |
| Make primary and secondary actions easy to distinguish | Use `FilledButton` for the primary action, `FilledButton.tonal` for a quieter filled action, or `OutlinedButton` for a border-only action. |
| Make an exception for one feature | Use an ordinary Flutter component theme or `copyWith`. A dense data table can have its own settings while the rest of the app keeps the preset. |

The banner shows actual Flutter renders. The expanded dropdown and the paired dialog buttons illustrate how themed controls can be composed. The app still owns its content, state, layout and actions.

## Install

Requires Flutter 3.50.1 or later and Dart 3.14 or later in the 3.x series. Use the standalone Material UI library in the app that receives the theme.

```sh
flutter pub add soft_ui_flutter material_ui
```

```dart
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() => runApp(MaterialApp(
  theme: SoftSurfaceTheme.light(),
  darkTheme: SoftSurfaceTheme.dark(),
  themeMode: ThemeMode.system,
  home: Builder(builder: (context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () {
            final today = DateTime.now();
            showDatePicker(
              context: context,
              initialDate: today,
              firstDate: DateTime(today.year),
              lastDate: DateTime(today.year + 1, 12, 31),
              builder: SoftSurfaceTheme.datePickerBuilder,
            );
          },
          child: const Text('Choose a date'),
        ),
      ),
    );
  }),
));
```

## Shared settings

Both factories accept the same settings. Omit them for the Original preset. A radius of 8 or 4 gives supported controls that corner radius in logical pixels. Zero produces square corners.

```dart
final appearance = ThemeSettings(
  radius: 8,
  seedColor: const Color(0xFF6750A4),
  density: ThemeDensity.compact,
);

final light = SoftSurfaceTheme.light(settings: appearance);
final dark = SoftSurfaceTheme.dark(settings: appearance);
```

| Setting | Effect |
|---|---|
| `seedColor`, `lightScheme`, `darkScheme` | A seed generates both palettes. An explicit scheme takes precedence for its brightness. |
| `fontFamily`, `textTheme` | Replace Poppins or override individual type roles. Supply font assets for additional families in the consuming app. |
| `density` | Comfortable or compact control and content padding. Primary actions preserve their touch height. |
| `pressFeedback` | Enables additional press ink, hover and focus feedback. |
| `radius` | Changes supported buttons, cards, fields, chips, checkbox faces, dialogs and menus. Bottom sheets keep square lower corners. |

## Component overrides

Flutter component themes and local widget styles take precedence. For example, change card elevation throughout the app while keeping the rest of Soft Surface:

```dart
final base = SoftSurfaceTheme.light();
final customized = base.copyWith(
  cardTheme: base.cardTheme.copyWith(elevation: 2),
);
```

For a single subtree use `CardTheme(data: const CardThemeData(), child: ...)` to restore Material's card styling under the current colors and typography. For your own components, `ThemeGeometry.of(context)` exposes resolved corner shapes, section and content gaps. Semantic extensions cover feedback, countdown, badge and on-media colors.

### Material control details

- Standard checkboxes have a 24 dp face. For the 26 dp radio finish, apply `radioPaintScale` to a standalone radio using `Transform.scale`, or use `RadioListTile.radioScaleFactor`. Radio dots, switch internals and slider thumbs retain their native geometry.
- Transparent edge actions can use `SoftSurfaceTheme.plainIconButtonStyle(AlignmentDirectional.centerEnd)` to align the glyph within a 48 dp target.
- For legacy popup menus, pass `popupItemHeight(context)` to items. Legacy dropdown constructors expose menu color, radius and elevation directly.
- For the compact single-date dialog use `SoftSurfaceTheme.datePickerBuilder` as the builder of `showDatePicker`.

## Try the example

The included `example/` is a runnable reading list. Check off a chapter, switch light and dark, and compare radius settings using the menu. From the example directory, run `flutter pub get` and `flutter run -d chrome`. The package screenshots include a scrolling widget gallery and a still preview.

## What we’re exploring next

- **Outlined surfaces** and an optional border treatment for teams that prefer more separation between adjacent cards.
- **Reusable compositions** for patterns that need layout as well as theming, starting with two-action feedback dialogs and search fields.
- **Motion** for content appearing, state changes and transitions between screens, including reduced-motion behavior.

These are directions for future releases. Version 1.0 ships the Soft Surface preset, its settings and the runnable example.

## License

Package code is licensed under BSD-3-Clause. Bundled Poppins fonts are licensed under the SIL Open Font License 1.1. Both notices are included in the package.
