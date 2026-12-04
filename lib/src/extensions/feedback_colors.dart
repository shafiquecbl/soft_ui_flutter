import 'package:material_ui/material_ui.dart';

import 'badge_palette.dart';
import 'countdown_colors.dart';

/// Semantic feedback surfaces and the foreground painted on each surface.
@immutable
final class FeedbackColors extends ThemeExtension<FeedbackColors> {
  const FeedbackColors({
    required this.information,
    required this.onInformation,
    required this.warning,
    required this.onWarning,
    required this.success,
    required this.onSuccess,
  });

  final Color information,
      onInformation,
      warning,
      onWarning,
      success,
      onSuccess;

  @override
  FeedbackColors copyWith({
    Color? information,
    Color? onInformation,
    Color? warning,
    Color? onWarning,
    Color? success,
    Color? onSuccess,
  }) => FeedbackColors(
    information: information ?? this.information,
    onInformation: onInformation ?? this.onInformation,
    warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess,
  );

  @override
  FeedbackColors lerp(FeedbackColors? other, double t) => other == null
      ? this
      : FeedbackColors(
          information: Color.lerp(information, other.information, t)!,
          onInformation: Color.lerp(onInformation, other.onInformation, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          onWarning: Color.lerp(onWarning, other.onWarning, t)!,
          success: Color.lerp(success, other.success, t)!,
          onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
        );
}

FeedbackColors feedbackColors(
  Brightness brightness,
  BadgePalette badges,
  CountdownColors countdown,
) {
  final dark = brightness == Brightness.dark;
  final ink = dark ? Colors.white : const Color(0xFF141816);
  return FeedbackColors(
    information: badges.blue,
    onInformation: ink,
    warning: badges.amber,
    onWarning: Color.lerp(countdown.warning, ink, .36)!,
    success: badges.sage,
    onSuccess: dark ? const Color(0xFFD5EDC8) : const Color(0xFF283F23),
  );
}
