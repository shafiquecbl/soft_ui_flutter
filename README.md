# Soft UI for Flutter

Give your existing Material screens a coherent design from the first build. Choose one of six light and dark presets, keep your Flutter constructors and callbacks, and change supported corners across the app with a single setting.

[![pub.dev version](https://img.shields.io/pub/v/soft_ui_flutter?label=pub.dev&color=426b27)](https://pub.dev/packages/soft_ui_flutter) [![Flutter 3.50.1 or later](https://img.shields.io/badge/Flutter-3.50.1%2B-176689)](https://pub.dev/packages/soft_ui_flutter/versions) [![BSD 3-Clause license](https://img.shields.io/badge/license-BSD_3--Clause-586454)](LICENSE)

[Quick start](#quick-start) · [Compare presets](#six-presets-on-the-same-screen) · [Component styles](#component-styles) · [Motion](#motion) · [Support](#support)

![The same collection form using the starter theme and Soft Surface. The chip, checkbox and primary action inherit their appearance.](media/form-before-after.gif)

Both forms run the same validation, layout and callbacks. The left uses the starter theme. The right changes only the app theme. [Form source](example/lib/collection_form.dart) · [Scrolling widget gallery (GIF, 1.8 MiB)](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/v1.2.0/media/theme-preview.gif)

## Why use it?

- **Give a new project a look on day one.** Apply the preset to the `MaterialApp` you already have. Fields, cards, buttons and dialogs inherit a finish designed to work together.
- **Carry review decisions into every screen.** When a designer asks for tighter corners, change the radius once. New screens inherit that decision too.
- **Keep the Flutter APIs you know.** The same `TextFormField` validator, checkbox callback and submit handler work under either theme. You can try the preset on a single screen using a local `Theme`.
- **Give AI-generated screens the same starting point.** Specify what each control does and let it inherit the theme. That gives a second developer or assistant the same colors, typography and control shapes to work with.

## Six presets on the same screen

Folio shows the same Work queue, selected filter, progress and weekly period in each capture. Follow the task card edge, the idle filter and the period field as you compare.

[![Folio Work in the six light presets](media/presets-light.webp)](media/presets-light.webp)
[![Folio Work in the six dark presets](media/presets-dark.webp)](media/presets-dark.webp)

| `ThemePreset` | What you see |
|---|---|
| `softSurface` | White records on a pale grey page, with rounded controls. |
| `studio` | Fine borders on records and fields, with softly filled filter chips. |
| `outlined` | Fine edges extend to idle chips and neutral icon actions. Primary actions stay filled. |
| `tonal` | Pale grey records on a white page. Surface contrast groups the content. |
| `flat` | Ordinary records share the canvas. Folio also removes their extra content inset. |
| `layered` | Contrasting card surfaces with a fine perimeter. |

## Component styles

This comparison keeps Soft Surface fixed. Each column shows the result of applying the named finish to the same components. Read across one row to compare a single group.

[![Cards, filters, the closed period field, selected tab and open period menu in preset, tonal and outlined finishes. The tab also supports underline.](media/component-styles.webp)](media/component-styles.webp)

| Change | What follows |
|---|---|
| Cards | Ordinary card surfaces, standalone list rows, expansion surfaces, carousel items and table surfaces. Explicitly filled and outlined cards retain their faces. |
| Controls | Filter and choice chips, other chip variants and neutral filled icon actions. Plain icons, primary buttons, checkboxes and switches retain their own roles. |
| Fields | Inputs, search and the **closed** dropdown. Focus and validation have separate states. |
| Tabs | The selected primary and secondary tab indicator. Choose tonal, outlined or underline. |
| Menus | The **open** dropdown, popup, autocomplete and nested menu panels. Legacy dropdown routes support a fill and radius. |

For example, set **Fields → Outlined** and **Menus → Tonal** for an outlined period selector that opens a softly filled menu. The selectors in Folio use the [example recipe](example/lib/folio_styles.dart). The package also provides `ControlFinish.tonal.applyTo(theme)` and `SoftSurfaceTheme.withCardSurface(...)`. Use ordinary component subthemes for individual changes. [Theme settings](doc/theme.md)

## Quick start

Use Flutter 3.50.1 or later with Dart 3.14 or later in the 3.x series. The six presets on this page are available from the GitHub 1.2.0 tag. Add this dependency to your pubspec to try that version.

```yaml
dependencies:
  soft_ui_flutter:
    git:
      url: https://github.com/shafiquecbl/soft_ui_flutter.git
      ref: v1.2.0
```

Run `flutter pub get`. To install the release currently available on pub.dev, use `flutter pub add soft_ui_flutter`. The package brings in standalone `material_ui`.

Use `package:soft_ui_flutter/material.dart` as the single Material widget import in your app entry point and each screen. It exports standard widgets such as `MaterialApp` and `Scaffold` alongside the finished controls. Keep writing `Autocomplete()`, `TextField()` and `FilledButton()` by their familiar names. The additional import in this entry point provides the theme factories.

```dart
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart' show SoftSurfaceTheme, ThemeSettings, ThemePreset;

void main() {
  final settings = ThemeSettings(preset: ThemePreset.studio);
  runApp(MaterialApp(
    theme: SoftSurfaceTheme.light(settings: settings),
    darkTheme: SoftSurfaceTheme.dark(settings: settings),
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

## Which import should I use?

| What you want | Import and setup |
|---|---|
| Apply only the theme to existing standalone Material screens | Keep `package:material_ui/material_ui.dart` and its dependency. Import `SoftSurfaceTheme` from `package:soft_ui_flutter/soft_ui_flutter.dart` where you configure `MaterialApp`. Buttons, cards, colors and type inherit the preset. |
| The widget finishes in the scrolling preview | Replace the Material widget import **in each Dart file that builds those controls** with `package:soft_ui_flutter/material.dart`. Keep the same app theme and familiar constructor names. |
| Motion | Import `package:soft_ui_flutter/motion.dart` where you use an interaction such as `SoftPress` or `SoftCarousel`. |

For example, change this import in the file that builds your search screen:

```diff
-import 'package:material_ui/material_ui.dart';
+import 'package:soft_ui_flutter/material.dart';
```

Your existing `Autocomplete(optionsBuilder: ...)` now gets the Soft UI suggestions panel. The same entry point supplies the sliding pill for `SegmentedButton`, inset menu selections and rounded dropdown chevrons. Nested submenus retain their directional arrow. With the raw Material import, widgets use the SDK implementations and the theme properties they support.

If you are migrating from the legacy Flutter SDK import (`package:flutter/material.dart`), migrate the Material ancestors too, starting with `MaterialApp` and `Scaffold`. With Flutter 3.50.1 a standalone Material text field under a legacy scaffold can fail to find its Material ancestor. A third-party library resolves widgets through its own imports. For a structured message dialog, use `AlertDialog.message` and supply your title, content and actions.

## Set the corners once

![One form at the original radius, 8 dp, 4 dp and square](media/form-radius.gif)

Pass `ThemeSettings(radius: 8)` to both theme factories. Supported field, card, checkbox, dialog and button shapes follow the same setting. Radios and slider thumbs retain their circular geometry. [Runnable example](example/README.md)

## Motion

| Filtering the task queue | Changing the activity period |
|---|---|
| ![Real Folio task rows entering and leaving as the filter changes](media/task-filter.gif) | ![Real Folio activity arc and percentage animating to the selected week](media/activity-period.gif) |
| `SoftAnimatedList` uses stable item IDs. | `SoftAnimatedValue` drives the number and arc together. |

Import `package:soft_ui_flutter/motion.dart` on screens that need motion. The 16 interactions include press, reveal, expand-card navigation, holds, paging and drag. [Motion examples and reduced-motion behavior](doc/motion.md)

## Roadmap

The GitHub release includes the six presets and the motion API shown here. Future work under consideration includes more surface combinations and additional motion studies.

## Support

[![Buy me a coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?style=flat&logo=buymeacoffee&logoColor=171717)](https://buymeacoffee.com/shafique.dev)

If you shipped a screen with Soft UI, a [star on GitHub](https://github.com/shafiquecbl/soft_ui_flutter) or a [like on pub.dev](https://pub.dev/packages/soft_ui_flutter) helps other Flutter developers discover it. To report a widget that looks out of place, [open an issue](https://github.com/shafiquecbl/soft_ui_flutter/issues) with the widget name, theme mode and a small example.

## License

Package code is licensed under BSD-3-Clause. Bundled Poppins fonts are licensed under the SIL Open Font License 1.1. See the [package license](LICENSE) and [font license](assets/fonts/OFL.txt).
