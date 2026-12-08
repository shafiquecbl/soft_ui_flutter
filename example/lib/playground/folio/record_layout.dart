import 'package:soft_ui_flutter/material.dart';

/// Whether a page record shares the canvas and has no visible perimeter.
/// Resolve the actual card theme so a viewer override restores the matching inset.
bool isFlushPageRecord(BuildContext context) {
  final card = CardTheme.of(context);
  final shape = card.shape;
  return card.color == Theme.of(context).scaffoldBackgroundColor &&
      shape is OutlinedBorder &&
      shape.side.style == BorderStyle.none &&
      card.elevation == 0;
}
