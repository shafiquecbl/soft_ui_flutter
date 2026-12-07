import 'package:material_ui/material_ui.dart' as m;

import '../../extensions/preset_card_defaults.dart';
import 'grouped_list_tiles.dart';

enum _Face { preset, filled, outlined }

/// A card owns the perimeter of the list rows it contains.
class Card extends m.Card {
  const Card({
    super.key,
    super.color,
    super.shadowColor,
    super.surfaceTintColor,
    super.elevation,
    super.shape,
    super.borderOnForeground,
    super.margin,
    super.clipBehavior,
    super.child,
    super.semanticContainer,
  }) : _face = _Face.preset;

  const Card.filled({
    super.key,
    super.color,
    super.shadowColor,
    super.surfaceTintColor,
    super.elevation,
    super.shape,
    super.borderOnForeground,
    super.margin,
    super.clipBehavior,
    super.child,
    super.semanticContainer,
  }) : _face = _Face.filled,
       super.filled();

  const Card.outlined({
    super.key,
    super.color,
    super.shadowColor,
    super.surfaceTintColor,
    super.elevation,
    super.shape,
    super.borderOnForeground,
    super.margin,
    super.clipBehavior,
    super.child,
    super.semanticContainer,
  }) : _face = _Face.outlined,
       super.outlined();

  final _Face _face;

  @override
  m.Widget build(m.BuildContext context) {
    final theme = m.Theme.of(context);
    final inherited = m.CardTheme.of(context);
    final geometry = inherited.shape;
    final preset = theme.extension<PresetCardDefaults>();
    if (_face == _Face.preset ||
        !theme.useMaterial3 ||
        preset == null ||
        geometry is! m.OutlinedBorder) {
      return GroupedListTiles(outlinedOnly: true, child: super.build(context));
    }

    final colors = theme.colorScheme;
    final filled = _face == _Face.filled;
    // A named variant owns its face. The preset still supplies its geometry.
    return m.Card(
      color:
          color ??
          (inherited.color != preset.color ? inherited.color : null) ??
          (filled ? colors.surfaceContainerHighest : colors.surface),
      shape:
          shape ??
          (geometry != preset.shape ? geometry : null) ??
          geometry.copyWith(
            side: filled
                ? m.BorderSide.none
                : m.BorderSide(color: colors.outline),
          ),
      elevation: elevation,
      shadowColor: shadowColor,
      surfaceTintColor: surfaceTintColor,
      margin: margin,
      clipBehavior: clipBehavior,
      semanticContainer: semanticContainer,
      borderOnForeground: borderOnForeground,
      child: child == null ? null : GroupedListTiles(child: child!),
    );
  }
}
