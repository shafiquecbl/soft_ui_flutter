import 'package:material_ui/material_ui.dart';

class AppMediaColors extends ThemeExtension<AppMediaColors> {
  final Color onScrim;
  const AppMediaColors({required this.onScrim});

  static AppMediaColors of(BuildContext context) =>
      Theme.of(context).extension<AppMediaColors>()!;

  @override
  AppMediaColors copyWith({Color? onScrim}) =>
      AppMediaColors(onScrim: onScrim ?? this.onScrim);

  @override
  AppMediaColors lerp(AppMediaColors? other, double t) => other == null
      ? this
      : AppMediaColors(onScrim: Color.lerp(onScrim, other.onScrim, t)!);
}

const mediaColors = AppMediaColors(onScrim: Colors.white);
