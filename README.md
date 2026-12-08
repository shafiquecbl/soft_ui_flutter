# Soft UI for Flutter

Styling one form is easy. Keeping every field, menu and dialog consistent across screens and dark mode takes repeated work. Soft UI gives your existing Material widgets a shared theme and lets you add motion where a state change needs explaining.

![Scrolling gallery of real Flutter widgets in Soft Surface light and dark. The two columns cycle through controls, open menus, a calendar, a table and a confirmation dialog.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/f58faf8e334d8dacb4acd2a545ad3182c239e499/media/theme-preview.gif)

[![pub.dev release](https://img.shields.io/pub/v/soft_ui_flutter?label=pub.dev&color=426b27)](https://pub.dev/packages/soft_ui_flutter) [![Flutter 3.50.1 or newer](https://img.shields.io/badge/Flutter-3.50.1%2B-176689?logo=flutter)](#quick-start)

**[Quick start](#quick-start) · [Compare presets](#six-presets-on-the-same-screen) · [Component styles](#component-styles) · [Explore motion](#motion) · [Run the example](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md)**

Soft Surface in light and dark · built with the Soft UI Material import. [View a still frame](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/f58faf8e334d8dacb4acd2a545ad3182c239e499/media/soft-surface.png)

## Same form, two themes

**“Do I have to rebuild my form?”** Keep the same `TextFormField`, `ChoiceChip` and submit handler. Set the two themes on the app, or try the change on just one form with a local `Theme`. Both sides below run the same collection form.

![One collection form running side by side under the Flutter starter theme and Soft Surface. The same chip and checkbox are selected on both sides.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/form-before-after.gif)

```dart
Widget previewForm(Widget form) => Theme(
  data: SoftSurfaceTheme.light(),
  child: form,
);
```

[Run the before/after example](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md#compare-the-same-form) · [See the unchanged form](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/collection_form.dart)

## Quick start

With Flutter 3.50.1+ and Dart 3.14+ in the 3.x series, install the package from pub.dev.

```sh
flutter pub add soft_ui_flutter
```

### Which import should I use?

Use `package:soft_ui_flutter/material.dart` as the **single Material widget import** in your app entry point and on screens that need the gallery finish. It exports familiar constructors such as `Scaffold`, `TextField` and `Autocomplete`. Import `soft_ui_flutter.dart` where you create the theme.



```dart
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

void main() => runApp(MaterialApp(
  theme: SoftSurfaceTheme.light(),
  darkTheme: SoftSurfaceTheme.dark(),
  home: Scaffold(body: Center(child: TextField(
    decoration: InputDecoration(labelText: 'Collection name'),
  ))),
));
```

An existing standalone `material_ui` screen can inherit the theme alone. Switch its widget import for details such as the autocomplete panel and inset menu selections. When migrating from `package:flutter/material.dart`, switch the Material ancestors too, starting with `MaterialApp` and `Scaffold`. An explicit color or shape on a widget overrides the theme. [Theme and override guide](doc/theme.md)

## Six presets on the same screen

**“Design wants outlined cards. How many screens do I touch?”** Pick a preset once for both appearances. Follow the task card edge and the idle filter in the GIF. Studio pairs outlined records with soft filters. Outlined carries the edge onto the filters too.

![The same Folio task and filters cycle through Soft Surface, Tonal, Studio, Outlined, Layered outline and Flat in light and dark.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/folio-preset-tour.gif)

```dart
Widget studioApp(Widget home) {
  final settings = ThemeSettings(preset: ThemePreset.studio);
  return MaterialApp(
    theme: SoftSurfaceTheme.light(settings: settings),
    darkTheme: SoftSurfaceTheme.dark(settings: settings),
    home: home,
  );
}
```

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

## Component styles

**“I like this preset. Can I change just the filters?”** Apply a control finish to the base theme. Watch the Controls portion of the tour. In the outlined finish, the idle filter gains an edge, and the primary action keeps its filled treatment.

![Folio widgets moving through preset, tonal and outlined finishes, plus an underline for tabs.](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/component-styles.gif)

```dart
final studio = ThemeSettings(preset: ThemePreset.studio);
final light = ControlFinish.outlined.applyTo(SoftSurfaceTheme.light(settings: studio));
final dark = ControlFinish.outlined.applyTo(SoftSurfaceTheme.dark(settings: studio));
```

The tour also shows independent field and menu finishes. For an outlined **This week** field that opens a tonal menu, copy the linked Folio recipe into your example or app. `FolioStyles`, `FolioGroup` and `FolioFinish` belong to that example.

```dart
ThemeData stylePeriodSelector(ThemeData base) {
  final styles = FolioStyles()
    ..choose(FolioGroup.fields, FolioFinish.outlined)
    ..choose(FolioGroup.menus, FolioFinish.tonal);
  final theme = styles.apply(base);
  styles.dispose();
  return theme;
}
```

[Copy the Folio recipe](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/folio_styles.dart) · [Compare all component styles in a still image](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/component-styles.webp)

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

### Set the corners once

**“Can we try 8 dp instead of round?”** Pass one radius to the light and dark factories. Watch the text field, card, checkbox and primary button together. Radios and slider thumbs keep their circular shape.

![The same form cycling through the original corner shapes, 8 dp, 4 dp and square](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/form-radius.gif)

```dart
final corners = ThemeSettings(radius: 8);
final lightTheme = SoftSurfaceTheme.light(settings: corners);
final darkTheme = SoftSurfaceTheme.dark(settings: corners);
```

### Give AI-generated screens the same finish

A generated screen can pick the right widgets and still add its own colors and padding to every control. Give the assistant the job of each widget and tell it where the design comes from. For the collection form above:

> Use the Soft UI Material import. Use ChoiceChip for the audience, CheckboxListTile for offline access and FilledButton for Create. Inherit the app’s colors, typography and control shapes. Keep validation in the form.

## Motion

Add `import 'package:soft_ui_flutter/motion.dart';` alongside the Soft UI Material import on screens that use these examples. Each snippet takes state or a callback from your screen. Tap a GIF for its complete runnable source.

### Give Save a pressed state

A tap can feel unregistered before the label changes. Pass the controller from `SoftPress` to the existing button. It compresses on press, releases on lift, and your callback updates the saved state.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/press.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/press.gif" width="330" alt="The Save button compresses under a press, releases and confirms that the record was saved."></a>

```dart
Widget saveButton(bool saved, VoidCallback onSave) => SoftPress(
  builder: (_, states) => FilledButton(
    statesController: states,
    onPressed: onSave,
    child: Text(saved ? 'Saved to library' : 'Save to library'),
  ),
);
```


### Keep a number and its ring in step

When a weekly target changes from 32% to 84%, an instant label beside a moving ring shows two readings. Build both from the same interpolated value.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/progress.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/progress.gif" width="330" alt="Changing weeks moves one value from 32 to 84 percent. The number and progress ring follow it together."></a>

```dart
Widget listeningGoal(double percent) => SoftAnimatedValue(
  value: percent,
  builder: (_, shown) => SizedBox.square(
    dimension: 120,
    child: Stack(fit: StackFit.expand, children: [
      CircularProgressIndicator(value: shown / 100),
      Center(child: Text('${shown.round()}%')),
    ]),
  ),
);
```


### Open detail without losing the card

A new route can hide the connection to the item someone tapped. Give the transition the cover, title and detail body. On back, the cover returns to its card.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/expand.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/expand.gif" width="330" alt="An album sleeve opens into its detail route. On back, the cover and title return to the same card."></a>

```dart
Widget recordCard(Widget sleeve) => SoftExpandCard(
  key: const ValueKey('after-hours'),
  cover: sleeve,
  title: 'After Hours',
  detailBuilder: (_) => const Text('A late set for piano, bass and brushed drums.'),
);
```


### Make an insertion easy to follow

When an encore is added between two tracks, rows can appear to change places instantly. Give each track a stable ID so neighbors move into their new positions.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/list.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/list.gif" width="330" alt="Encore is inserted between two tracks and removed again. The surrounding rows move into place."></a>

```dart
Widget queue(List<({String id, String title})> tracks) => SoftAnimatedList(
  items: tracks,
  itemId: (track) => track.id,
  itemBuilder: (_, track, _) => ListTile(title: Text(track.title)),
);
```


### Open details in reading order

Session credits take up space until someone asks for them. Toggle one flag to reveal the rows in order and collapse them on the next tap.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/reveal.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/reveal.gif" width="330" alt="Session credits open in reading order, then collapse back into the same row."></a>

```dart
Widget credits(bool expanded) => SoftReveal(
  expanded: expanded,
  children: const [
    ListTile(title: Text('Piano'), trailing: Text('Alex Reed')),
    ListTile(title: Text('Bass'), trailing: Text('Kit Rivers')),
    ListTile(title: Text('Drums'), trailing: Text('Sam Ellis')),
  ],
);
```


### Keep saved data visible during retry

Replacing a library with a spinner makes the saved tracks disappear. Keep the last successful count and use the feedback slot for loading and retry. In the GIF, 12 tracks stay visible through a failed sync and update to 14 after retry.

<a href="https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/lib/motion/recovery.dart"><img src="https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/motion/recovery.gif" width="330" alt="Twelve saved tracks stay visible during sync and connection loss. Retry runs again and returns fourteen tracks."></a>

```dart
Widget librarySync(int saved, bool syncing, Object? error, VoidCallback retry) =>
    SoftAsyncContent<int>(
      data: saved,
      isLoading: syncing,
      error: error,
      progressBuilder: (_, _) => const LinearProgressIndicator(),
      errorBuilder: (_, _, _) => TextButton(onPressed: retry, child: const Text('Retry')),
      contentBuilder: (_, count, feedback) => Column(children: [
        Text('$count saved tracks'),
        if (feedback != null) feedback,
      ]),
    );
```

**[Try the six interactions locally](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md#try-the-motion-studies) · [Browse all 16 APIs](doc/motion.md)**

Import `package:soft_ui_flutter/motion.dart` on the screen that needs the interaction. Your button owns its callback, your list owns its items and your request owns retry. The motion widgets respect the system’s reduced-motion setting.

<details>
<summary>See the same APIs in the Folio Work screen</summary>

| Filter the task queue | Change the activity period |
|---|---|
| ![Task rows reposition as the filter changes](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/task-filter.gif) | ![The weekly arc and number move to the new period](https://raw.githubusercontent.com/shafiquecbl/soft_ui_flutter/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/media/activity-period.gif) |
| `SoftAnimatedList` tracks rows by ID. | `SoftAnimatedValue` drives both the label and the arc. |

</details>

## Support

[Run the Flutter example](https://github.com/shafiquecbl/soft_ui_flutter/blob/6a4d84f5ddc97509a2a1f9c3534aacd0f676d7ad/example/README.md) · [Published API reference](https://pub.dev/documentation/soft_ui_flutter/latest/) · [Changelog](CHANGELOG.md) · [Report a widget issue](https://github.com/shafiquecbl/soft_ui_flutter/issues)

**On the roadmap** → Further surface combinations and reusable motion studies. Share a screen or a small reproduction in an issue if there is a widget or transition you would like covered.

If Soft UI saved you a styling pass, a [GitHub star](https://github.com/shafiquecbl/soft_ui_flutter) or a [pub.dev like](https://pub.dev/packages/soft_ui_flutter) helps other Flutter developers find it.

[![Support the maintainer on Buy Me a Coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?logo=buymeacoffee&logoColor=171717)](https://buymeacoffee.com/shafique.dev)

[BSD-3-Clause license](LICENSE) · [Poppins font license](assets/fonts/OFL.txt)
