# Soft UI for Flutter

Style the Material widgets you already use. Pick a preset for the whole app, then add motion to the moments people touch, open, change or retry.

![Scrolling gallery of real Flutter widgets in Soft Surface light and dark. The two columns cycle through controls, open menus, a calendar, a table and a confirmation dialog.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/f58faf8e334d8dacb4acd2a545ad3182c239e499/media/theme-preview.gif)

[![pub.dev release](https://img.shields.io/pub/v/soft_ui_flutter?label=pub.dev&color=426b27)](https://pub.dev/packages/soft_ui_flutter) [![Flutter 3.50.1 or newer](https://img.shields.io/badge/Flutter-3.50.1%2B-176689?logo=flutter)](#quick-start)

**[Quick start](#quick-start) · [Compare presets](#six-presets-on-the-same-screen) · [Component styles](#component-styles) · [Explore motion](#motion) · [Run the example](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md)**

Soft Surface in light and dark · built with the Soft UI Material import. [View a still frame](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/f58faf8e334d8dacb4acd2a545ad3182c239e499/media/soft-surface.png)

## Same form, two themes

Watch the **My team** chip, the checkbox and **Create**. Both forms run identical Flutter code. Changing the app theme carries the new finish through all three controls.

![One collection form running side by side under the Flutter starter theme and Soft Surface. The same chip and checkbox are selected on both sides.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/form-before-after.gif)

The form keeps its validators and callbacks. Its color, type and shapes come from the theme. The package’s Material import adds the widget-specific finishes shown in the banner. [Read the form](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/collection_form.dart) · [Run the comparison](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md#compare-the-same-form) · [Choose the right import](#which-import-should-i-use)

## Six presets on the same screen

Follow the edge of the **Spring campaign handoff** card and the inactive **Review** filter. Folio keeps the task, progress and selection fixed as the preset changes. Each frame pairs the light and dark appearances.

![The same Folio task and filters cycle through Soft Surface, Tonal, Studio, Outlined, Layered outline and Flat in light and dark.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/folio-preset-tour.gif)

**[All six full Work screens in light](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/presets-light.webp) · [All six in dark](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/presets-dark.webp)**

<details>
<summary>Compare the full screens and choose a preset</summary>

| If you want… | Start with |
|---|---|
| White cards on a light grey canvas | **Soft Surface** · `softSurface` |
| Light grey cards on a white canvas | **Tonal** · `tonal` |
| Fine card borders with softly filled filters | **Studio** · `studio` |
| Visible edges on cards, idle chips and neutral icon actions | **Outlined** · `outlined` |
| A card that stands apart through both surface color and a fine edge | **Layered outline** · `layered` |
| A continuous page where alignment and spacing group the tasks | **Flat** · `flat` |

![Full Folio Work screen under all six light presets](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/presets-light.webp)

![Full Folio Work screen under all six dark presets](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/presets-dark.webp)

</details>

## Motion

Press a button, change a target or retry a request. These six small Flutter examples use the public motion API. Open a preview to read the Dart that drives it.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/press.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/press.gif" width="330" alt="The Save button compresses under a press, releases and confirms that the record was saved."></a>
<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/progress.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/progress.gif" width="330" alt="Changing weeks moves one value from 32 to 84 percent. The number and progress ring follow it together."></a>
<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/expand.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/expand.gif" width="330" alt="An album sleeve opens into its detail route. On back, the cover and title return to the same card."></a>
<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/list.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/list.gif" width="330" alt="Encore is inserted between two tracks and removed again. The surrounding rows move into place."></a>
<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/reveal.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/reveal.gif" width="330" alt="Session credits open in reading order, then collapse back into the same row."></a>
<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/recovery.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/recovery.gif" width="330" alt="Twelve saved tracks stay visible during sync and connection loss. Retry runs again and returns fourteen tracks."></a>

**[Try the six interactions locally](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md#try-the-motion-studies) · [Browse all 16 APIs](doc/motion.md)**

Import `package:soft_ui_flutter/motion.dart` on the screen that needs the interaction. Your button owns its callback, your list owns its items and your request owns retry. The motion widgets respect the system’s reduced-motion setting.

<details>
<summary>See the same APIs in the Folio Work screen</summary>

| Filter the task queue | Change the activity period |
|---|---|
| ![Task rows reposition as the filter changes](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/task-filter.gif) | ![The weekly arc and number move to the new period](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/activity-period.gif) |
| `SoftAnimatedList` tracks rows by ID. | `SoftAnimatedValue` drives both the label and the arc. |

</details>

## Component styles

Suppose Studio is nearly right, but you want an outlined **This week** field that opens a softly filled menu. Change **Fields** and **Menus** independently. The primary action keeps its filled treatment. The tour walks through cards, controls, fields, tabs and open menus. Each group stays in place as its finish changes. Tabs also demonstrate an underline.

![Folio widgets moving through preset, tonal and outlined finishes, plus an underline for tabs.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/component-styles.gif)

[Compare all component styles in a still image](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/component-styles.webp)

<details>
<summary>Which widgets follow each style?</summary>

| Group | What follows the choice |
|---|---|
| **Cards** | Ordinary cards, standalone list rows, expansion surfaces, carousels and tables. Explicit filled and outlined cards keep their roles. |
| **Controls** | Chips and neutral filled icon actions. Primary buttons, plain icon buttons, checkboxes and switches keep their own treatments. |
| **Fields** | Inputs, search and the closed dropdown. Focus and error remain distinct states. |
| **Tabs** | The selected primary and secondary indicator, including an underline option. |
| **Menus** | Open dropdown, popup, autocomplete and nested panels. Legacy dropdown routes expose a fill and radius. |

</details>

Folio implements the five selectors in an **example recipe**. Use it as a starting point for your own viewer, or apply just the subtheme you need. [Folio style recipe](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/folio_styles.dart) · [Package theme settings and overrides](doc/theme.md)

### Set the corners once

A design review asks for tighter corners. Pass `ThemeSettings(radius: 8)` to both theme factories. Watch the card, field, checkbox and button change together. Radio dots and slider thumbs keep their circular geometry.

![The same form cycling through the original corner shapes, 8 dp, 4 dp and square](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/form-radius.gif)

### Building screens with an AI assistant

Give the assistant the interaction and the widget roles. The installed theme carries the visual decisions to each new screen. For the form above, this is enough direction:

> Use the Soft UI Material import. Use a ChoiceChip for the audience, a CheckboxListTile for offline access and a FilledButton for Create. Inherit the app’s typography, colors and corners. Keep validation in the form.

## Quick start

With Flutter 3.50.1 or later and Dart 3.14 or later in the 3.x series, add the package from pub.dev.

```sh
flutter pub add soft_ui_flutter
```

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

## Support

[Run the Flutter example](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md) · [Published API reference](https://pub.dev/documentation/soft_ui_flutter/latest/) · [Changelog](CHANGELOG.md) · [Report a widget issue](https://github.com/shafiquecbl/soft_ui_flutter/issues)

**On the roadmap** → Further surface combinations and reusable motion studies. Share a screen or a small reproduction in an issue if there is a widget or transition you would like covered.

If Soft UI saved you a styling pass, a [GitHub star](https://github.com/shafiquecbl/soft_ui_flutter) or a [pub.dev like](https://pub.dev/packages/soft_ui_flutter) helps other Flutter developers find it.

[![Support the maintainer on Buy Me a Coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?logo=buymeacoffee&logoColor=171717)](https://buymeacoffee.com/shafique.dev)

[BSD-3-Clause license](LICENSE) · [Poppins font license](assets/fonts/OFL.txt)
