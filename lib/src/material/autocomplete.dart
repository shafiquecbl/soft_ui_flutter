import 'package:material_ui/material_ui.dart' as material;

import 'autocomplete_options.dart';

/// Material Autocomplete with an inset suggestions menu from the active theme.
/// An explicit optionsViewBuilder takes precedence over the package menu.
class Autocomplete<T extends Object> extends material.Autocomplete<T> {
  const Autocomplete({
    super.key,
    required super.optionsBuilder,
    super.displayStringForOption,
    super.fieldViewBuilder,
    super.focusNode,
    super.onSelected,
    super.optionsMaxHeight,
    super.optionsViewBuilder,
    super.optionsViewOpenDirection,
    super.textEditingController,
    super.initialValue,
  });

  @override
  material.Widget build(material.BuildContext context) =>
      material.RawAutocomplete<T>(
        displayStringForOption: displayStringForOption,
        fieldViewBuilder: fieldViewBuilder,
        focusNode: focusNode,
        textEditingController: textEditingController,
        initialValue: initialValue,
        optionsBuilder: optionsBuilder,
        optionsViewOpenDirection: optionsViewOpenDirection,
        onSelected: onSelected,
        optionsViewBuilder:
            optionsViewBuilder ??
            (context, select, options) => AutocompleteOptions<T>(
              options: options,
              displayLabel: displayStringForOption,
              onSelected: select,
              maxHeight: optionsMaxHeight,
            ),
      );
}
