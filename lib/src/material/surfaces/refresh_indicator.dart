import 'package:material_ui/material_ui.dart' as m;

/// Material refresh control with compact Soft Surface defaults.
class RefreshIndicator extends m.RefreshIndicator {
  const RefreshIndicator({
    super.key,
    super.displacement = 8,
    super.edgeOffset,
    required super.onRefresh,
    super.color,
    super.backgroundColor,
    super.notificationPredicate,
    super.semanticsLabel,
    super.semanticsValue,
    super.strokeWidth,
    super.triggerMode,
    super.elevation = 0,
    required super.child,
  });
  const RefreshIndicator.adaptive({
    super.key,
    super.displacement = 8,
    super.edgeOffset,
    required super.onRefresh,
    super.color,
    super.backgroundColor,
    super.notificationPredicate,
    super.semanticsLabel,
    super.semanticsValue,
    super.strokeWidth,
    super.triggerMode,
    super.elevation = 0,
    required super.child,
  }) : super.adaptive();
  const RefreshIndicator.noSpinner({
    super.key,
    required super.onRefresh,
    super.onStatusChange,
    super.notificationPredicate,
    super.semanticsLabel,
    super.semanticsValue,
    super.triggerMode,
    super.elevation = 0,
    required super.child,
  }) : super.noSpinner();
}
