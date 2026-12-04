import 'package:material_ui/material_ui.dart';

class CountdownColors extends ThemeExtension<CountdownColors> {
  const CountdownColors({
    required this.normal,
    required this.warning,
    required this.critical,
  });
  final Color normal, warning, critical;

  @override
  CountdownColors copyWith({Color? normal, Color? warning, Color? critical}) =>
      CountdownColors(
        normal: normal ?? this.normal,
        warning: warning ?? this.warning,
        critical: critical ?? this.critical,
      );

  @override
  CountdownColors lerp(CountdownColors? other, double t) => other == null
      ? this
      : CountdownColors(
          normal: Color.lerp(normal, other.normal, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          critical: Color.lerp(critical, other.critical, t)!,
        );
}

const darkCountdownColors = CountdownColors(
  normal: Color(0xFF9DDA68),
  warning: Color(0xFFFFAB48),
  critical: Color(0xFFFF7873),
);

const lightCountdownColors = CountdownColors(
  normal: Color(0xFF65A82F),
  warning: Color(0xFFC56C07),
  critical: Color(0xFFD33231),
);
