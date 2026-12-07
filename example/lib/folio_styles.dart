import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/soft_ui_flutter.dart';

enum FolioGroup {
  cards('Cards'),
  controls('Controls'),
  fields('Fields'),
  tabs('Tabs'),
  menus('Menus');

  const FolioGroup(this.label);
  final String label;
  Iterable<FolioFinish> get choices => FolioFinish.values.where(
    (finish) => finish != FolioFinish.underline || this == FolioGroup.tabs,
  );
}

enum FolioFinish {
  preset('Preset'),
  tonal('Tonal'),
  outlined('Outlined'),
  underline('Underline');

  const FolioFinish(this.label);
  final String label;
}

/// Session-only experiments. Always resolve against the unmodified preset.
class FolioStyles extends ChangeNotifier {
  final _choices = <FolioGroup, FolioFinish>{};
  FolioFinish operator [](FolioGroup group) =>
      _choices[group] ?? FolioFinish.preset;
  bool get hasOverrides => _choices.isNotEmpty;

  void choose(FolioGroup group, FolioFinish finish) {
    if (!group.choices.contains(finish)) throw ArgumentError.value(finish);
    if (this[group] == finish) return;
    if (finish == FolioFinish.preset) {
      _choices.remove(group);
    } else {
      _choices[group] = finish;
    }
    notifyListeners();
  }

  void reset() {
    if (!hasOverrides) return;
    _choices.clear();
    notifyListeners();
  }

  ThemeData apply(ThemeData base) {
    var theme = base;
    final colors = base.colorScheme;
    final tone = Color.alphaBlend(
      colors.onSurface.withValues(
        alpha: base.brightness == Brightness.light ? .065 : .13,
      ),
      colors.surface,
    );
    final edge = BorderSide(color: colors.outline);
    for (final entry in _choices.entries) {
      final outlined = entry.value == FolioFinish.outlined;
      final side = outlined ? edge : BorderSide.none;
      final fill = outlined ? colors.surface : tone;
      switch (entry.key) {
        case FolioGroup.cards:
          final shape = base.cardTheme.shape as OutlinedBorder;
          theme = SoftSurfaceTheme.withCardSurface(
            theme,
            color: fill,
            shape: shape.copyWith(side: side),
          );
        case FolioGroup.controls:
          theme = (outlined ? ControlFinish.outlined : ControlFinish.tonal)
              .applyTo(theme);
        case FolioGroup.fields:
          final field = base.inputDecorationTheme;
          final border = (field.enabledBorder as OutlineInputBorder).copyWith(
            borderSide: side,
          );
          final fields = field.copyWith(
            fillColor: fill,
            border: border,
            enabledBorder: border,
            disabledBorder: border.copyWith(
              borderSide: outlined
                  ? BorderSide(color: colors.outlineVariant)
                  : BorderSide.none,
            ),
          );
          theme = theme.copyWith(
            inputDecorationTheme: fields,
            dropdownMenuTheme: theme.dropdownMenuTheme.copyWith(
              inputDecorationTheme: fields,
            ),
            searchBarTheme: base.searchBarTheme.copyWith(
              backgroundColor: WidgetStatePropertyAll(fill),
              side: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.focused)
                    ? field.focusedBorder?.borderSide
                    : side,
              ),
            ),
          );
        case FolioGroup.tabs:
          final indicator = entry.value == FolioFinish.underline
              ? UnderlineTabIndicator(
                  borderSide: BorderSide(color: colors.secondary, width: 2.5),
                  insets: const EdgeInsets.symmetric(horizontal: 12),
                )
              : ShapeDecoration(
                  shape: ThemeGeometry.ofTheme(base)
                      .shapeOr(StadiumBorder(side: side)),
                  color: outlined
                      ? Colors.transparent
                      : colors.secondaryContainer,
                );
          theme = theme.copyWith(
            tabBarTheme: base.tabBarTheme.copyWith(
              indicator: indicator,
              labelColor: outlined || entry.value == FolioFinish.underline
                  ? colors.onSurface
                  : colors.onSecondaryContainer,
            ),
          );
        case FolioGroup.menus:
          final popup = base.popupMenuTheme;
          MenuStyle menu(MenuStyle? style) =>
              (style ?? const MenuStyle()).copyWith(
                backgroundColor: WidgetStatePropertyAll(fill),
                side: WidgetStatePropertyAll(side),
              );
          theme = theme.copyWith(
            popupMenuTheme: popup.copyWith(
              color: fill,
              shape: (popup.shape as OutlinedBorder).copyWith(side: side),
            ),
            menuTheme: MenuThemeData(style: menu(base.menuTheme.style)),
            dropdownMenuTheme: theme.dropdownMenuTheme.copyWith(
              menuStyle: menu(base.dropdownMenuTheme.menuStyle),
            ),
          );
      }
    }
    return theme;
  }
}
