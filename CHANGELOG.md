## 1.2.2

- A custom seed now changes brand accents while preserving the selected preset’s page, card, field and menu surfaces in light and dark mode. Explicit color schemes still take precedence.
- The package gallery now opens with a scrolling widget showcase.

## 1.2.1

- Dropdown values now use the same compact type as menu commands. All four dropdown constructors respect explicit text styles.
- Switching between filled and outlined filter chips preserves chip dimensions.
- Explore the presets, grouped components and motion examples in the [live playground](https://shafiquecbl.github.io/soft_ui_flutter/). Preset names stay on one line on desktop and mobile.

## 1.2.0

- Choose a complete light/dark preset with `ThemeSettings(preset: …)`. Soft Surface remains the default. Studio, Outlined, Tonal, Flat and Layered outline offer different combinations of surfaces and control finishes.
- Apply outlined or tonal finishes to chips and neutral icon actions with `ControlFinish.applyTo`. Primary filled and elevated buttons keep their action roles.
- Preserve the face of explicitly filled and outlined cards with the Soft UI Material import. Coordinate selected row foregrounds and fills, grouped rows, search focus and open menus across presets.
- Use 14 sp labels by default for chips, segmented controls, menu commands and Material editing actions. Primary action labels retain their 16 sp default.
- Add a same-screen visual preset guide, component style recipes and recorded motion previews.

## 1.1.0

- Add `material.dart`, an opt-in Material import for styled autocomplete results, search headers, dropdown menus, inset tab and segment selections, dialogs, selection controls and editing toolbars.
- Use rounded chevrons for dropdown triggers and keep directional arrows for nested submenus. Caller-provided icons take precedence.
- Add optional `motion.dart` interactions for press feedback, paging, dragging, list changes, async states and more.
- Refresh the example and README previews. The comparison form demonstrates ThemeData alone, and the scrolling gallery demonstrates the package Material import.

## 1.0.1

- Add a runnable form comparing the Flutter starter theme with Soft Surface.
- Show the same form across four corner settings in the README and add the creator support link.

## 1.0.0

- First release with coordinated light and dark themes for Material UI.
- Configure brand color schemes, typography, density, interaction feedback and corner radius from a shared settings object.
- Includes Poppins, semantic feedback colors and a runnable reading-list example.
