import 'package:material_ui/material_ui.dart';

ListTileThemeData listTileTheme(CardThemeData card) => ListTileThemeData(
  shape: card.shape,
  tileColor: card.color,
  selectedTileColor: card.color,
  controlAffinity: ListTileControlAffinity.trailing,
  contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 8),
);
