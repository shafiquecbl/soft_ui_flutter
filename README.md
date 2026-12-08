# Soft UI for Flutter

Give standard Flutter fields, buttons, menus and dialogs a consistent style across screens. Choose from six light and dark presets, set a shared corner radius, and add motion to individual widgets.

**[Open the live playground →](https://shafiquecbl.github.io/soft_ui_flutter/)** · Switch themes, combine component styles and try animations in your browser.

![Light and dark Material widgets, including open menus, a calendar and dialogs.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/f58faf8e334d8dacb4acd2a545ad3182c239e499/media/theme-preview.gif)

[![pub.dev release](https://img.shields.io/pub/v/soft_ui_flutter?label=pub.dev&color=426b27)](https://pub.dev/packages/soft_ui_flutter) [![Flutter 3.50.1 or newer](https://img.shields.io/badge/Flutter-3.50.1%2B-176689?logo=flutter)](#quick-start)

[Quick start](#quick-start) · [Presets](#presets) · [Component styles](#component-styles) · [Motion](#motion) · [Static preview](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/f58faf8e334d8dacb4acd2a545ad3182c239e499/media/soft-surface.png)

## Quick start

```sh
flutter pub add soft_ui_flutter
```

Use the package’s `material.dart` as the only Material import in each screen you want styled. Set the themes on your `MaterialApp` once.

```dart
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() => runApp(MaterialApp(
  theme: SoftSurfaceTheme.light(),
  darkTheme: SoftSurfaceTheme.dark(),
  home: const Scaffold(body: Center(child: TextField())),
));
```

The same form with Flutter’s starter theme (left) and Soft Surface (right). Its fields, validation and submit handler are the same in both.

![The same Material form with the starter theme and Soft Surface.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/form-before-after.gif)

## Presets

Change the preset to restyle the whole app. Use the same settings for light and dark.

```dart
final settings = ThemeSettings(preset: ThemePreset.outlined);
final light = SoftSurfaceTheme.light(settings: settings);
final dark = SoftSurfaceTheme.dark(settings: settings);
```

![The same card and filters under all six presets, in light and dark.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/folio-preset-tour.gif)

<details>
<summary>Compare all six presets</summary>

| Preset | Light appearance |
|---|---|
| `softSurface` | White cards on pale grey |
| `tonal` | Light grey cards on white |
| `studio` | Outlined cards and soft filters |
| `outlined` | Outlined cards, filters and neutral icon actions |
| `layered` | Contrasting card surfaces with a fine border |
| `flat` | Cards share the page background |

![All six light presets.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/presets-light.webp)

![All six dark presets.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/presets-dark.webp)

</details>

## Component styles

For outlined chips and neutral icon actions, apply a control finish to either theme. Primary buttons keep their fill.

```dart
final theme = ControlFinish.outlined.applyTo(SoftSurfaceTheme.light());
```

![Card, control, field, tab and menu finishes. Each group changes independently.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/component-styles.gif)

[Try component styles live](https://shafiquecbl.github.io/soft_ui_flutter/?view=components) · [Compare finishes side by side](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/component-styles.webp) · [Field, tab and menu override examples](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/folio_styles.dart)

### Corner radius

Change supported corners together across cards, inputs, buttons and dialogs. Pass the setting to both theme factories.

```dart
final settings = ThemeSettings(radius: 8);
```

![Rounded, 8 dp, 4 dp and square corners applied to the same form.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/form-radius.gif)

[Colors, typography, density and overrides](doc/theme.md)

**Using an AI coding assistant?** Ask it to use standard Material widgets and inherit colors, text styles and shapes from the app theme.

## Motion

[Explore the motion library](https://shafiquecbl.github.io/soft_ui_flutter/?view=motion)

Add `package:soft_ui_flutter/motion.dart` on screens that use motion. These widgets respect the system’s reduced-motion setting.

### Button press

Give a button press feedback while its existing callback handles the action.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/press.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/press.gif" width="330" alt="Button press in Flutter."></a>

```dart
Widget pressButton(VoidCallback onPressed) => SoftPress(
  builder: (_, states) => FilledButton(
    statesController: states,
    onPressed: onPressed,
    child: const Text('Save'),
  ),
);
```

### Animated progress

Drive the indicator and its label from one value so they stay in sync.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/progress.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/progress.gif" width="330" alt="Animated progress in Flutter."></a>

```dart
Widget progress(double percent) => SoftAnimatedValue(
  value: percent,
  builder: (_, value) => Stack(alignment: Alignment.center, children: [
    SizedBox.square(dimension: 80, child: CircularProgressIndicator(value: value / 100)),
    Text('${value.round()}%'),
  ]),
);
```

### Card expansion

Open a detail view from a card and return to the tapped item.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/expand.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/expand.gif" width="330" alt="Card expansion in Flutter."></a>

```dart
Widget itemCard(String id, String title, Widget cover, Widget details) =>
    SoftExpandCard(
      key: ValueKey(id),
      title: title,
      cover: cover,
      detailBuilder: (_) => details,
    );
```

### List changes

Give each item a stable ID to animate insertions and removals.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/list.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/list.gif" width="330" alt="List changes in Flutter."></a>

```dart
Widget itemList(List<({int id, String title})> items) => SoftAnimatedList(
  items: items,
  itemId: (item) => item.id,
  itemBuilder: (_, item, _) => ListTile(title: Text(item.title)),
);
```

### Expandable sections

Show or hide rows when the user toggles a section.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/reveal.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/reveal.gif" width="330" alt="Expandable sections in Flutter."></a>

```dart
Widget section(bool isOpen, List<Widget> rows) =>
    SoftReveal(expanded: isOpen, children: rows);
```

### Loading and retry

Keep the last successful result visible during refresh. Show loading or retry alongside it.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/recovery.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/recovery.gif" width="330" alt="Loading and retry in Flutter."></a>

```dart
Widget results(int count, bool loading, Object? error, VoidCallback retry) =>
    SoftAsyncContent<int>(
      data: count,
      isLoading: loading,
      error: error,
      progressBuilder: (_, _) => const LinearProgressIndicator(),
      errorBuilder: (_, _, _) => TextButton(onPressed: retry, child: const Text('Retry')),
      contentBuilder: (_, total, feedback) => Column(children: [
        Text('$total items'),
        if (feedback != null) feedback,
      ]),
    );
```

[All 16 motion widgets](doc/motion.md) · [Run the demos](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md#try-the-motion-studies)

<details>
<summary>List and progress animations on a full screen</summary>

| Filtering a list | Updating progress |
|---|---|
| ![Rows moving as the filter changes.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/task-filter.gif) | ![A progress arc and percentage updating together.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/activity-period.gif) |

</details>

## Support

[API reference](https://pub.dev/documentation/soft_ui_flutter/latest/) · [Examples](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md) · [Changelog](CHANGELOG.md) · [Report an issue](https://github.com/shafiquecbl/soft_ui_flutter/issues)

Future release ideas include additional surface styles and motion patterns.

[![Support the maintainer on Buy Me a Coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?logo=buymeacoffee&logoColor=171717)](https://buymeacoffee.com/shafique.dev)

[BSD-3-Clause license](LICENSE) · [Poppins font license](assets/fonts/OFL.txt)
