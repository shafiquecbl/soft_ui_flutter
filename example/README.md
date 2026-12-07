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
