import 'package:material_ui/material_ui.dart';

class BadgePalette extends ThemeExtension<BadgePalette> {
  const BadgePalette(
    this.lilac,
    this.teal, {
    required this.indigo,
    required this.sage,
    required this.amber,
    required this.rose,
    required this.blue,
  });
  final Color lilac, teal, indigo, sage, amber, rose, blue;

  @override
  BadgePalette copyWith({
    Color? lilac,
    Color? teal,
    Color? indigo,
    Color? sage,
    Color? amber,
    Color? rose,
    Color? blue,
  }) => BadgePalette(
    lilac ?? this.lilac,
    teal ?? this.teal,
    indigo: indigo ?? this.indigo,
    sage: sage ?? this.sage,
    amber: amber ?? this.amber,
    rose: rose ?? this.rose,
    blue: blue ?? this.blue,
  );
  @override
  BadgePalette lerp(BadgePalette? other, double t) => other == null
      ? this
      : BadgePalette(
          Color.lerp(lilac, other.lilac, t)!,
          Color.lerp(teal, other.teal, t)!,
          indigo: Color.lerp(indigo, other.indigo, t)!,
          sage: Color.lerp(sage, other.sage, t)!,
          amber: Color.lerp(amber, other.amber, t)!,
          rose: Color.lerp(rose, other.rose, t)!,
          blue: Color.lerp(blue, other.blue, t)!,
        );
}

const darkBadgePalette = BadgePalette(
  Color(0xFF49394E),
  Color(0xFF304846),
  indigo: Color(0xFF393D5C),
  sage: Color(0xFF394734),
  amber: Color(0xFF51422F),
  rose: Color(0xFF563845),
  blue: Color(0xFF30445B),
);

const lightBadgePalette = BadgePalette(
  Color(0xFFF0E1FA),
  Color(0xFFDBECEB),
  indigo: Color(0xFFE3E6FF),
  sage: Color(0xFFE3EBD9),
  amber: Color(0xFFFAE8CC),
  rose: Color(0xFFF9DEEA),
  blue: Color(0xFFDDEBFA),
);
