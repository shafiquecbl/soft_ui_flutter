# Run the reading list

The reading list uses `package:soft_ui_flutter/material.dart` for the gallery finish. From this directory, run `flutter pub get` and `flutter run -d chrome`.
Mark a chapter complete, switch brightness in the app bar, or open the corner
radius menu to compare the Original, 8 dp and Square finishes.

## Compare the same form

The README form uses standard Material widgets in `lib/collection_form.dart`.
From this directory, run one of the following. Each command launches the same
form with a different app theme.

```sh
flutter run -d chrome -t lib/form_comparison.dart --dart-define=FORM_STYLE=default
flutter run -d chrome -t lib/form_comparison.dart
flutter run -d chrome -t lib/form_comparison.dart --dart-define=FORM_STYLE=8
```

Use `4` or `0` for the other two radius previews.

## Try the motion studies

From the current GitHub checkout, run these commands in the `example` directory.

```sh
flutter pub get
flutter run -d chrome -t lib/motion_gallery.dart
```

Pick a study to interact with it. Hold and release **Save to library**, change weeks, open an album and go back, add an encore, or tap **Session credits**. **Sync library** simulates a failed refresh while keeping the saved tracks on screen. Tap **Retry** to complete the sync. Each study has its own [Dart source](lib/motion).

## Build the web playground

Use **Workspace** to try presets on a working mobile screen. **Components** groups the Material specimens by task, with everyday controls first and legacy buttons last. **Motion** includes individual interactions, the original motion studies and combined flows. The URL keeps the selected group or motion along with the appearance settings.

From the repository root, build and serve the site locally:

```sh
./tool/build_playground.sh /
python3 -m http.server 8080 --directory example/build/playground
```

Open `http://localhost:8080`. Use `./tool/build_playground.sh` without an argument to build for GitHub Pages at `/soft_ui_flutter/`. The `gh-pages` branch serves the contents of `example/build/playground/`, including the embedded Flutter preview. Each build stores the controls and preview together under a content-versioned directory. When deploying, copy the new release before replacing the root index and retain earlier releases so cached pages can still load their matching assets.
