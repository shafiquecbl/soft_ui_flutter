# Theme settings and overrides

Chip labels, segmented options, menu commands and Material editing actions use the size of `TextTheme.titleSmall` (14 sp by default) with the face and weight of `labelLarge`. Primary buttons retain the full `labelLarge` style (16 sp by default). Use component subthemes for individual chip, segmented-button or menu-button overrides.

| Setting | Effect |
|---|---|
| `preset` | `ThemePreset.studio` pairs outlined records with soft controls. `ThemePreset.outlined` adds outlined neutral icon actions, chips and search. Both preserve primary, tonal and elevated button roles and the active tab treatment. `ThemePreset.flat` gives ordinary records the page color and keeps fields filled. `ThemePreset.layered` pairs contrasting cards with fine edges. `ThemePreset.softSurface` and `ThemePreset.tonal` are also available. Use `ThemeSettings(preset: ThemePreset.outlined)` for either brightness. |
| `surfaceStyle` | `SurfaceStyle.soft` (default) places light cards on a grey page. `SurfaceStyle.outlined` gives records a fine edge and keeps idle filters softly filled. `SurfaceStyle.tonal` places light grey records on a white page. Each style has a dark palette. |
| `seedColor`, `lightScheme`, `darkScheme` | A seed generates light and dark brand accents. The selected preset retains its page, card, field, and menu surfaces. An explicit scheme takes precedence for its brightness. |
| `fontFamily`, `textTheme` | Replace Poppins or override individual type roles. Supply font assets for additional families in the consuming app. |
| `density` | Comfortable or compact control and content padding. Primary actions preserve their touch height. |
| `pressFeedback` | Enables additional press ink, hover and focus feedback. |
| `radius` | Changes supported buttons, cards, fields, chips, checkbox faces, dialogs and menus. Bottom sheets keep square lower corners. |

In Outlined and Tonal, a modern open menu uses an opaque panel with a fine outer edge. A selected command has its own inset highlight. The legacy `DropdownButton` route uses a tonal surface where its native painter cannot draw that edge. The expanded search field follows `InputDecorationTheme.focusedBorder`, including when the idle field has no border.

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

## Independent field and menu finishes

A select-only `DropdownMenu` uses its input decoration for the closed field and its menu style for the open panel. `DropdownMenuFormField` follows the same split. When composing overrides, change the appropriate property on the **current** `dropdownMenuTheme`. Starting again from the original theme can silently undo the other choice. Legacy dropdowns read the input decoration for the trigger and the popup theme for the route. The [complete recipe](../example/lib/folio_styles.dart) also preserves focus borders, error borders and the primary button role.

Use `SoftSurfaceTheme.withCardSurface` to coordinate ordinary cards with standalone list rows, expansion tiles, carousel items and tables. Named card variants and explicitly selected rows retain their own visual cues. Primary and secondary tab bars honor a custom indicator, including an underline.
