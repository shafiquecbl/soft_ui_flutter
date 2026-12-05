# Soft UI for Flutter

Give standard Flutter Material widgets a shared visual style with one `ThemeData`. **Soft Surface** pairs white cards on a light grey canvas with rounded controls, Poppins typography and a lime primary action. A matching dark theme is included.

[![pub.dev version](https://img.shields.io/pub/v/soft_ui_flutter?label=pub.dev&color=426b27)](https://pub.dev/packages/soft_ui_flutter) [![Flutter 3.50.1 or later](https://img.shields.io/badge/Flutter-3.50.1%2B-176689)](https://pub.dev/packages/soft_ui_flutter/versions) [![BSD 3-Clause license](https://img.shields.io/badge/license-BSD_3--Clause-586454)](LICENSE)

[Quick start](#quick-start) · [API reference](https://pub.dev/documentation/soft_ui_flutter/latest/) · [Runnable example](example/README.md) · [Support](#support)

![Soft Surface widget gallery scrolling through light and dark buttons, fields, open menus, a range calendar and dialogs.](media/theme-preview.gif)

## Why use it?

- **Give a new project a look on day one.** Apply the preset to the `MaterialApp` you already have. Fields, cards, buttons and dialogs inherit a finish designed to work together.
- **Carry review decisions into every screen.** When a designer asks for tighter corners, change the radius once. New screens inherit that decision too.
- **Keep the Flutter APIs you know.** The same `TextFormField` validator, checkbox callback and submit handler work under either theme. You can try the preset on a single screen using a local `Theme`.
- **Give AI-generated screens the same starting point.** Specify what each control does and let it inherit the theme. That gives a second developer or assistant the same colors, typography and control shapes to work with.

## Same form, two themes

![The same collection form under the Flutter starter theme and Soft Surface. Both select My team and toggle Available offline.](media/form-before-after.gif)

Watch the selected chip, checkbox and Create button. Both sides run the [same form](example/lib/collection_form.dart) with identical validation, callbacks and layout. The left uses the Flutter 3.50.1 starter project's deep-purple seed. The right uses `SoftSurfaceTheme.light()`. The form has no package imports or widget-level styling.

## Quick start

Use Flutter 3.50.1 or later with Dart 3.14 or later in the 3.x series. The preset targets the standalone `material_ui` package.

```sh
flutter pub add soft_ui_flutter material_ui
```

Set the two themes on your existing app. Here is a minimal, runnable entry point.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() {
  runApp(MaterialApp(
    theme: SoftSurfaceTheme.light(),
    darkTheme: SoftSurfaceTheme.dark(),
    themeMode: ThemeMode.system,
    home: Scaffold(
      body: Center(
        child: FilledButton(onPressed: () {}, child: const Text('Continue')),
      ),
    ),
  ));
}
```

Existing widget-level colors and shapes take precedence. Remove a local override where you want that widget to inherit the preset again.

## Change the corners once

Suppose the design review comes back with “less rounded.” Pass the same settings to both theme factories. The field, choices, card, checkbox face and primary button below follow that one decision. The original preset uses shapes suited to each control. Set a number to give supported corners that radius in logical pixels.

![One form cycling through the original preset, 8 dp, 4 dp and square corners.](media/form-radius.gif)

```dart
final settings = ThemeSettings(radius: 8);
final light = SoftSurfaceTheme.light(settings: settings);
final dark = SoftSurfaceTheme.dark(settings: settings);
```

Native radio dots and slider thumbs stay round. Custom painted shapes can opt in through `ThemeGeometry.of(context)`.

## Use it with an AI coding assistant

Give the assistant the flow and the job of each control. For a collection form that might mean a name field, one audience choice, an independent offline setting and a single create action. Your UX guide can help it choose the widgets and their placement. The installed theme supplies the visual finish whenever those controls read their theme.

A short instruction you can reuse:

> Build this flow with standard Material widgets. Use ChoiceChip for the single audience choice, CheckboxListTile for offline access and FilledButton for Create. Inherit colors, type and control shapes from the app theme. Keep field validation and submission behavior in the form.

## Settings reference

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

Run the [comparison form](example/README.md#compare-the-same-form) with the starter theme, the original preset or a radius value. The included `example/` also has a runnable reading list. Check off a chapter, switch light and dark, and compare radius settings using the menu. From the example directory, run `flutter pub get` and `flutter run -d chrome`. The package screenshots include a scrolling widget gallery and a still preview.

## Roadmap

- **Outlined surfaces** and an optional border treatment for teams that prefer more separation between adjacent cards.
- **Reusable compositions** for patterns that need layout as well as theming, starting with two-action feedback dialogs and search fields.
- **Motion** for content appearing, state changes and transitions between screens, including reduced-motion behavior.

These are directions for future releases. Version 1.0 ships the Soft Surface preset, its settings and the runnable example.

## Support

[![Buy me a coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?style=flat&logo=buymeacoffee&logoColor=171717)](https://buymeacoffee.com/shafique.dev)

If you shipped a screen with Soft UI, a [star on GitHub](https://github.com/shafiquecbl/soft_ui_flutter) or a [like on pub.dev](https://pub.dev/packages/soft_ui_flutter) helps other Flutter developers discover it. To report a widget that looks out of place, [open an issue](https://github.com/shafiquecbl/soft_ui_flutter/issues) with the widget name, theme mode and a small example.

## License

Package code is licensed under BSD-3-Clause. Bundled Poppins fonts are licensed under the SIL Open Font License 1.1. See the [package license](LICENSE) and [font license](assets/fonts/OFL.txt).
