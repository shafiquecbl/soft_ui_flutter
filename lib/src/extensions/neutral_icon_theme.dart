import 'package:material_ui/material_ui.dart';

/// Optional finish for neutral circular actions, independent of global icon buttons.
@immutable
class NeutralIconTheme extends ThemeExtension<NeutralIconTheme> {
  const NeutralIconTheme(this.style);
  final ButtonStyle style;

  @override
  NeutralIconTheme copyWith({ButtonStyle? style}) =>
      NeutralIconTheme(style ?? this.style);

  @override
  NeutralIconTheme lerp(NeutralIconTheme? other, double t) =>
      NeutralIconTheme(ButtonStyle.lerp(style, other?.style, t) ?? style);
}
