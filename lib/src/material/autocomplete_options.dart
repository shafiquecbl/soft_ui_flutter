import 'package:material_ui/material_ui.dart';

import '../components/menus/popup_menu_theme.dart';
import '../foundations/theme_geometry.dart';

class AutocompleteOptions<T extends Object> extends StatefulWidget {
  const AutocompleteOptions({
    super.key,
    required this.options,
    required this.displayLabel,
    required this.onSelected,
    required this.maxHeight,
  });

  final Iterable<T> options;
  final AutocompleteOptionToString<T> displayLabel;
  final AutocompleteOnSelected<T> onSelected;
  final double maxHeight;

  @override
  State<AutocompleteOptions<T>> createState() => _AutocompleteOptionsState<T>();
}

class _AutocompleteOptionsState<T extends Object>
    extends State<AutocompleteOptions<T>> {
  final highlightedRow = GlobalKey();
  int? previousHighlight;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final index = AutocompleteHighlightedOption.of(context);
    if (index == previousHighlight) return;
    previousHighlight = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = highlightedRow.currentContext;
      if (row != null) Scrollable.ensureVisible(row, alignment: .5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final panel = PopupMenuTheme.of(context);
    final rowStyle = MenuButtonTheme.of(context).style;
    final highlight = AutocompleteHighlightedOption.of(context);

    Widget optionRow(int index, T option) {
      final highlighted = index == highlight;
      final states = {if (highlighted) WidgetState.focused};
      final shape =
          rowStyle?.shape?.resolve(states) ??
          ThemeGeometry.of(context).shapeOr(const StadiumBorder());
      return Semantics(
        key: highlighted ? highlightedRow : null,
        button: true,
        selected: highlighted,
        child: Material(
          shape: shape.copyWith(side: rowStyle?.side?.resolve(states)),
          color:
              rowStyle?.backgroundColor?.resolve(states) ?? Colors.transparent,
          child: InkWell(
            canRequestFocus: false,
            customBorder: shape,
            onTap: () => widget.onSelected(option),
            child: Container(
              alignment: AlignmentDirectional.centerStart,
              constraints: BoxConstraints(minHeight: popupItemHeight(context)),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  widget.displayLabel(option),
                  style: TextStyle(
                    color: rowStyle?.foregroundColor?.resolve(states),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Material(
          color: panel.color,
          shape: panel.shape,
          elevation: panel.elevation ?? 0,
          surfaceTintColor: panel.surfaceTintColor,
          shadowColor: panel.shadowColor,
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            primary: false,
            padding: panel.menuPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, option) in widget.options.indexed)
                  optionRow(i, option),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
