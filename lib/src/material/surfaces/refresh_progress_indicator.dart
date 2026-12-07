import 'package:material_ui/material_ui.dart' as m;

/// Shares the approved refresh geometry, while retaining the native painter.
class RefreshProgressIndicator extends m.RefreshProgressIndicator {
  const RefreshProgressIndicator({
    super.key,
    super.value,
    super.backgroundColor,
    super.color,
    super.valueColor,
    super.strokeWidth,
    super.strokeAlign,
    super.semanticsLabel,
    super.semanticsValue,
    super.strokeCap,
    super.elevation = 0,
    super.indicatorMargin = m.EdgeInsets.zero,
    super.indicatorPadding = const m.EdgeInsets.all(8),
  });
  static const defaultStrokeWidth =
      m.RefreshProgressIndicator.defaultStrokeWidth;

  @override
  m.State<m.RefreshProgressIndicator> createState() => _RefreshState();
}

class _RefreshState extends m.State<RefreshProgressIndicator> {
  @override
  m.Widget build(m.BuildContext context) => m.RefreshProgressIndicator(
    value: widget.value,
    backgroundColor: widget.backgroundColor,
    color: widget.color ?? m.Theme.of(context).colorScheme.secondary,
    valueColor: widget.valueColor,
    strokeWidth: widget.strokeWidth,
    strokeAlign: widget.strokeAlign,
    semanticsLabel: widget.semanticsLabel,
    semanticsValue: widget.semanticsValue,
    strokeCap: widget.strokeCap,
    elevation: widget.elevation,
    indicatorMargin: widget.indicatorMargin,
    indicatorPadding: widget.indicatorPadding,
  );
}
