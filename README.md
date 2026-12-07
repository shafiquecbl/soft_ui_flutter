# Soft UI for Flutter

Give an ordinary Flutter form, a busy task queue and the next screen you build the same visual language. Soft UI provides six Material presets in light and dark, shared corners and optional motion. You keep the widget names, validators and callbacks you already use.

[![pub.dev release](https://img.shields.io/pub/v/soft_ui_flutter?label=pub.dev&color=426b27)](https://pub.dev/packages/soft_ui_flutter) [![GitHub preview 1.2.0](https://img.shields.io/badge/GitHub_preview-1.2.0-253d2d)](https://github.com/shafiquecbl/soft_ui_flutter/tree/v1.2.0) [![Flutter 3.50.1 or newer](https://img.shields.io/badge/Flutter-3.50.1%2B-176689?logo=flutter)](#quick-start)

**[Quick start](#quick-start)　·　[Compare presets](#six-presets-on-the-same-screen)　·　[Component styles](#component-styles)　·　[Motion](#motion)　·　[Run the example](example/README.md)**

![Scrolling gallery of real Flutter widgets in Soft Surface light and dark. The two columns cycle through controls, open menus, a calendar, a table and a confirmation dialog.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/f58faf8e334d8dacb4acd2a545ad3182c239e499/media/theme-preview.gif)

The banner uses the Soft UI Material import and the Soft Surface theme. [View a still frame](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/f58faf8e334d8dacb4acd2a545ad3182c239e499/media/soft-surface.png)

## Same form, two themes

A starter project gives you a working form. The styling work usually comes next, one button, field and dialog at a time. Here the same form runs twice. Watch the **My team** chip, the **Available offline** checkbox and the **Create** button. Only the app theme changes.

![One collection form running side by side under the Flutter starter theme and Soft Surface. The same chip and checkbox are selected on both sides.](media/form-before-after.gif)

The form itself has no Soft UI import or local decoration. Both sides use the same validation and submit handler. The theme handles shared color, typography and shapes. For details Flutter leaves to a widget, such as an autocomplete suggestions panel, use the package’s Material import. [Read the form](example/lib/collection_form.dart) · [Run the comparison](example/README.md#compare-the-same-form) · [Choose the right import](#which-import-should-i-use)

## Six presets on the same screen

Follow the edge of the **Spring campaign handoff** card and the inactive **Review** filter. Folio keeps the task, progress and selection fixed as the preset changes. Each frame pairs the light and dark appearances.

![The same Folio task and filters cycle through Soft Surface, Tonal, Studio, Outlined, Layered outline and Flat in light and dark.](media/folio-preset-tour.gif)

| If you want… | Start with |
|---|---|
| White cards on a light grey canvas | **Soft Surface** · `softSurface` |
| Light grey cards on a white canvas | **Tonal** · `tonal` |
| Fine card borders with softly filled filters | **Studio** · `studio` |
| Visible edges on cards, idle chips and neutral icon actions | **Outlined** · `outlined` |
| A card that stands apart through both surface color and a fine edge | **Layered outline** · `layered` |
| A continuous page where alignment and spacing group the tasks | **Flat** · `flat` |

**[All six full Work screens in light](media/presets-light.webp)　·　[All six in dark](media/presets-dark.webp)**

<details>
<summary>Compare the full screens here</summary>

![Full Folio Work screen under all six light presets](media/presets-light.webp)

![Full Folio Work screen under all six dark presets](media/presets-dark.webp)

</details>

## Quick start

**For the six presets shown here**, use the GitHub 1.2.0 tag with Flutter 3.50.1+ and Dart 3.14+ in the 3.x series. Add this to your pubspec and run `flutter pub get`.

```yaml
dependencies:
  soft_ui_flutter:
    git:
      url: https://github.com/shafiquecbl/soft_ui_flutter.git
      ref: v1.2.0
```

For the published release, use `flutter pub add soft_ui_flutter`. [See the current pub.dev version](https://pub.dev/packages/soft_ui_flutter)

```dart
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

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

### Which import should I use?

Use **one Material widget import per screen**. Soft UI brings in standalone `material_ui` and re-exports its widgets. A screen that needs the exact gallery finish can switch this one line and continue to call `Autocomplete()`, `DropdownMenu()` and `FilledButton()` by name.

```diff
-import 'package:material_ui/material_ui.dart';
+import 'package:soft_ui_flutter/material.dart';
```

| Entry point | Use it for |
|---|---|
| `soft_ui_flutter.dart` | Creating the app theme. Existing standalone Material screens inherit the properties their SDK widgets support. |
| `material.dart` | Building screens with the gallery’s autocomplete panels, sliding segments, menu selections and other widget finishes. |
| `motion.dart` | Adding an interaction where it serves the task. |

<details>
<summary>Migrating from Flutter’s legacy Material import or using local overrides</summary>

Start with the Material ancestors, including `MaterialApp` and `Scaffold`, when migrating from `package:flutter/material.dart`. A standalone Material field under a legacy scaffold can fail to find its Material ancestor. Third-party libraries resolve widgets through their own imports. Explicit widget colors and shapes take precedence over the theme. [Settings and override examples](doc/theme.md)

</details>

## Component styles

Suppose Studio is nearly right, but you want an outlined **This week** field that opens a softly filled menu. Change **Fields** and **Menus** independently. The primary action keeps its filled treatment. In the comparison below, read across a row to see exactly what changes.

[![Close-ups of a task card, filter chips, period and search fields, selected tab and open menu in preset, tonal and outlined finishes.](media/component-styles.webp)](media/component-styles.webp)

| Group | What follows the choice |
|---|---|
| **Cards** | Ordinary cards, standalone list rows, expansion surfaces, carousels and tables. Explicit filled and outlined cards keep their roles. |
| **Controls** | Chips and neutral filled icon actions. Primary buttons, plain icon buttons, checkboxes and switches keep their own treatments. |
| **Fields** | Inputs, search and the closed dropdown. Focus and error remain distinct states. |
| **Tabs** | The selected primary and secondary indicator, including an underline option. |
| **Menus** | Open dropdown, popup, autocomplete and nested panels. Legacy dropdown routes expose a fill and radius. |

Folio implements the five selectors in an **example recipe**. Use it as a starting point for your own viewer, or apply just the subtheme you need. [Folio style recipe](example/lib/folio_styles.dart) · [Package theme settings and overrides](doc/theme.md)

### Set the corners once

A design review asks for tighter corners. Pass `ThemeSettings(radius: 8)` to both theme factories. Watch the card, field, checkbox and button change together. Radio dots and slider thumbs keep their circular geometry.

![The same form cycling through the original corner shapes, 8 dp, 4 dp and square](media/form-radius.gif)

### Building screens with an AI assistant

Give the assistant the interaction and the widget roles. The installed theme carries the visual decisions to each new screen. For the form above, this is enough direction:

> Use the Soft UI Material import. Use a ChoiceChip for the audience, a CheckboxListTile for offline access and a FilledButton for Create. Inherit the app’s typography, colors and corners. Keep validation in the form.

## Motion

A filter change should help someone see which tasks stayed. A period change should keep the number and its graph in step. These loops come from those interactions in Folio.

| Filter the task queue | Change the activity period |
|---|---|
| [![Task rows entering and leaving as the filter changes](media/task-filter.gif)](media/task-filter.gif) | [![The arc and percentage moving together as the period changes](media/activity-period.gif)](media/activity-period.gif) |
| `SoftAnimatedList` tracks rows by a stable ID. | `SoftAnimatedValue` drives the label and the arc from the same value. |

Add motion where you need it with `package:soft_ui_flutter/motion.dart`. The 16 interactions also cover press feedback, card expansion, paging, dragging and holds. They respect the system’s reduced-motion preference. [Interaction guide and code examples](doc/motion.md)

## Support

[Run the Flutter example](example/README.md) · [Published API reference](https://pub.dev/documentation/soft_ui_flutter/latest/) · [Changelog](CHANGELOG.md) · [Report a widget issue](https://github.com/shafiquecbl/soft_ui_flutter/issues)

**On the roadmap** → Further surface combinations and reusable motion studies. Share a screen or a small reproduction in an issue if there is a widget or transition you would like covered.

If Soft UI saved you a styling pass, a [GitHub star](https://github.com/shafiquecbl/soft_ui_flutter) or a [pub.dev like](https://pub.dev/packages/soft_ui_flutter) helps other Flutter developers find it.

[![Support the maintainer on Buy Me a Coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?logo=buymeacoffee&logoColor=171717)](https://buymeacoffee.com/shafique.dev)

[BSD-3-Clause license](LICENSE) · [Poppins font license](assets/fonts/OFL.txt)
