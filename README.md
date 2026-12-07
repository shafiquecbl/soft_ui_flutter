# Soft UI for Flutter

Give Flutter Material widgets a shared visual style. Apply the theme to your app, then use the Soft UI Material import on screens that need the gallery’s menus, search results and selection controls. **Soft Surface** pairs white cards on a light grey canvas with rounded controls, Poppins typography and a lime primary action. A matching dark theme is included.

[![pub.dev version](https://img.shields.io/pub/v/soft_ui_flutter?label=pub.dev&color=426b27)](https://pub.dev/packages/soft_ui_flutter) [![Flutter 3.50.1 or later](https://img.shields.io/badge/Flutter-3.50.1%2B-176689)](https://pub.dev/packages/soft_ui_flutter/versions) [![BSD 3-Clause license](https://img.shields.io/badge/license-BSD_3--Clause-586454)](LICENSE)

[Quick start](#quick-start) · [API reference](https://pub.dev/documentation/soft_ui_flutter/latest/) · [Runnable example](example/README.md) · [Support](#support)

![Soft Surface widget gallery scrolling through light and dark buttons, fields, open menus, a range calendar and dialogs.](media/theme-preview.gif)

The scrolling preview uses `package:soft_ui_flutter/material.dart` together with the light and dark themes. The form comparisons below demonstrate the theme alone.

## Why use it?

- **Give a new project a look on day one.** Apply the preset to the `MaterialApp` you already have. Fields, cards, buttons and dialogs inherit a finish designed to work together.
- **Carry review decisions into every screen.** When a designer asks for tighter corners, change the radius once. New screens inherit that decision too.
- **Keep the Flutter APIs you know.** The same `TextFormField` validator, checkbox callback and submit handler work under either theme. You can try the preset on a single screen using a local `Theme`.
- **Give AI-generated screens the same starting point.** Specify what each control does and let it inherit the theme. That gives a second developer or assistant the same colors, typography and control shapes to work with.

## Same form, two themes

![The same collection form under the Flutter starter theme and Soft Surface. Both select My team and toggle Available offline.](media/form-before-after.gif)

Watch the selected chip, checkbox and Create button. Both sides run the [same form](example/lib/collection_form.dart) with identical validation, callbacks and layout. The left uses the Flutter 3.50.1 starter project's deep-purple seed. The right uses `SoftSurfaceTheme.light()`. The form has no package imports or widget-level styling.

## Quick start

Use Flutter 3.50.1 or later with Dart 3.14 or later in the 3.x series. Add `soft_ui_flutter` as your only UI package dependency. It brings in standalone `material_ui` for you.

```sh
flutter pub add soft_ui_flutter
```

Use `package:soft_ui_flutter/material.dart` as the single Material widget import in your app entry point and each screen. It exports standard widgets such as `MaterialApp` and `Scaffold` alongside the finished controls. Keep writing `Autocomplete()`, `TextField()` and `FilledButton()` by their familiar names. The additional import in this entry point provides the theme factories.

```dart
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart' show SoftSurfaceTheme;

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

- The Soft UI Material import gives checkboxes a 24 dp face and radios a 26 dp face automatically. With the raw Material import, the 26 dp radio treatment requires explicit `radioPaintScale` or `RadioListTile.radioScaleFactor`.
- Transparent edge actions can use `SoftSurfaceTheme.plainIconButtonStyle(AlignmentDirectional.centerEnd)` to align the glyph within a 48 dp target.
- The Soft UI import supplies compact popup item heights. With raw Material popup items, pass `popupItemHeight(context)` explicitly. Legacy dropdown constructors expose menu color, radius and elevation directly.
- For the compact single-date dialog use `SoftSurfaceTheme.datePickerBuilder` as the builder of `showDatePicker`.

## Try the example

Run the [comparison form](example/README.md#compare-the-same-form) with the starter theme, the original preset or a radius value. The included `example/` also has a runnable reading list. Check off a chapter, switch light and dark, and compare radius settings using the menu. From the example directory, run `flutter pub get` and `flutter run -d chrome`. The package screenshots include a scrolling widget gallery and a still preview.

## Optional motion

Version 1.1 includes optional interactions in a separate entry point. They work with either Soft Surface or your existing Material theme and respect the system's reduced-motion preference.

```dart
import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

Widget saveButton(VoidCallback? onSave) => SoftPress(
  builder: (_, states) => FilledButton(
    statesController: states,
    onPressed: onSave,
    child: const Text('Save'),
  ),
);
```

| Interaction | Usage |
|---|---|
| `SoftPress` | Pass its states controller to the regular button. The button still owns activation, focus and hit testing. |
| `SoftSwipePanels` | Give it a bounded width, a selected index and a list of panels. Update the same index from your tabs and its `onIndexChanged` callback. |
| `SoftPageIndicator` | Supply the same `PageController` as your `PageView` and an item count. Choose a stretching pill or an active dot. It follows partial swipes in both directions. |
| `SoftCarousel` | Supply `itemCount` and an `itemBuilder`. Enable `loop` for first/last wrap, choose page or deck presentation, and optionally provide thumbnails and accessible item names. Dots, previous/next controls and thumbnail selection share one position. |
| `SoftDragPanel` | Place the panel in a bounded area, such as an `Expanded`. Supply a header and title, then attach the controller from `bodyBuilder` to your scrolling list. The handle supports drag and button activation. |
| `SoftShimmerHint` | Wrap the icon inside an existing control and supply an `AxisDirection`. The highlight runs once on appearance and again when direction changes. The enclosing button keeps its original action and semantics. |
| `SoftActionFeedback` | Pass a `SoftActionState`, four localized labels and your callback. Set `working` as the operation begins, then `success` or `failure` from its result. Tapping the failure state calls the same callback to retry. |
| `SoftReveal` | Set `expanded` and supply one section or several rows. Keep persistent input values in the parent when closing a section. |
| `SoftExpandCard` | Supply a cover, title and detail body. A stable item key allows the transition to find the same card on return. The detail route provides the surrounding scroll view. |
| `SoftAnimatedValue` | Set a numeric target. Use the builder's displayed value for both the number and its graphic so they move together. |
| `SoftAnimatedList<T>` | Provide items, a stable ID and a row builder. Update the same list to insert, remove or undo. Supply `onReorder` for draggable rows. |
| `SoftAsyncContent<T>` | Pass the last good data, loading flag and error. Place the feedback slot alongside your content. Brief requests skip the loading indicator, and a refresh can show progress or retry alongside existing data. The app owns the request. |
| `SoftStreamingText` | Pass a reply ID, cumulative text and streaming flag. Incoming text is revealed in place. Change the ID for a replacement reply or set `isStreaming` to false on stop or completion. |
| `SoftHoldToConfirm` | Supply a label and `onConfirmed`. Releasing early cancels. The screen owns the confirmed state and decides what happens next. |
| `SoftHoldToRepeat` | Supply an icon, tooltip and `onStep`. Tap for one step or hold for repeated steps. Pass null at the limit to disable the control. |
| `SoftFavouriteTransfer` | Give the destination control a stable global key. Pass that key and the saved state to the source. When the user saves, update the state and call the builder's flight callback. Unsave to cancel a flight. |

### Paging and photo motion

For an existing pager, place `SoftPageIndicator(controller: pages, itemCount: photos.length)` below its `PageView`. The screen owns and disposes `pages`. For a carousel that owns paging and controls, pass builders instead:

```dart
Widget postcards(List<({String name, String asset})> photos) => SoftCarousel(
  itemCount: photos.length,
  itemLabel: (i) => photos[i].name,
  loop: true,
  layout: SoftCarouselLayout.deck,
  indicator: SoftDotStyle.stretch,
  thumbnailBuilder: (_, i) => Image.asset(photos[i].asset, fit: BoxFit.cover),
  itemBuilder: (_, i) => Image.asset(photos[i].asset, fit: BoxFit.cover),
);
```

For a scrolling photo behind a stationary caption, use `SoftCarouselLayout.page` and wrap just the image in `SoftCarouselParallax(child: ...)`. The crop also works with reduced motion. `onIndexChanged` reports indices into your original collection when the selection changes, including at a loop boundary.

## Roadmap

- **Outlined surfaces** and an optional border treatment for teams that prefer more separation between adjacent cards.
- **Reusable compositions** for patterns that need layout as well as theming, building on the dialog and search treatments available in 1.1.

These are directions for future releases. The current release includes the Soft Surface preset, Material widget entry point and optional motion library.

## Support

[![Buy me a coffee](https://img.shields.io/badge/Buy_me_a_coffee-FFDD00?style=flat&logo=buymeacoffee&logoColor=171717)](https://buymeacoffee.com/shafique.dev)

If you shipped a screen with Soft UI, a [star on GitHub](https://github.com/shafiquecbl/soft_ui_flutter) or a [like on pub.dev](https://pub.dev/packages/soft_ui_flutter) helps other Flutter developers discover it. To report a widget that looks out of place, [open an issue](https://github.com/shafiquecbl/soft_ui_flutter/issues) with the widget name, theme mode and a small example.

## License

Package code is licensed under BSD-3-Clause. Bundled Poppins fonts are licensed under the SIL Open Font License 1.1. See the [package license](LICENSE) and [font license](assets/fonts/OFL.txt).
