import 'package:material_ui/material_ui.dart' as m;

/// Uses Material scrollbar styling on iOS without changing the list's platform.
class Scrollbar extends m.Scrollbar {
  const Scrollbar({
    super.key,
    required super.child,
    super.controller,
    super.thumbVisibility,
    super.trackVisibility,
    super.thickness,
    super.radius,
    super.notificationPredicate,
    super.interactive,
    super.scrollbarOrientation,
  });

  @override
  m.Widget build(m.BuildContext context) {
    final theme = m.Theme.of(context);
    final ios = theme.platform == m.TargetPlatform.iOS;
    final bar = m.Scrollbar(
      controller: controller,
      thumbVisibility: thumbVisibility,
      trackVisibility: trackVisibility,
      thickness: thickness,
      radius: radius,
      notificationPredicate: notificationPredicate,
      interactive: interactive,
      scrollbarOrientation: scrollbarOrientation,
      child: ios ? m.Theme(data: theme, child: child) : child,
    );
    return ios
        ? m.Theme(
            data: theme.copyWith(platform: m.TargetPlatform.android),
            child: bar,
          )
        : bar;
  }
}
