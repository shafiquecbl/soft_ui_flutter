import 'package:material_ui/material_ui.dart';

/// Lets the enclosing surface own the perimeter while rows keep their
/// selection, ink response and any explicit per-tile overrides.
class GroupedListTiles extends StatelessWidget {
  const GroupedListTiles({
    super.key,
    required this.child,
    this.outlinedOnly = false,
  });

  final Widget child;
  final bool outlinedOnly;

  @override
  Widget build(BuildContext context) {
    final rows = ListTileTheme.of(context);
    final card = CardTheme.of(context);
    final defaultShape = Theme.of(context).listTileTheme.shape;
    final inheritedPerimeter =
        defaultShape is OutlinedBorder &&
        defaultShape.side.style == BorderStyle.solid &&
        defaultShape == card.shape;
    final group = !outlinedOnly || inheritedPerimeter;
    return ListTileTheme(
      data: group
          ? rows.copyWith(
              tileColor:
                  rows.tileColor == card.color ||
                      rows.tileColor ==
                          Theme.of(context).listTileTheme.tileColor
                  ? Colors.transparent
                  : rows.tileColor,
              shape: rows.shape == defaultShape
                  ? const RoundedRectangleBorder()
                  : rows.shape,
            )
          : rows,
      child: child,
    );
  }
}
