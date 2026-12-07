import 'package:material_ui/material_ui.dart' as m;

/// Legacy card-surface action inheriting button geometry from the active theme.
class RawMaterialButton extends m.RawMaterialButton {
  const RawMaterialButton({
    super.key,
    required super.onPressed,
    super.onLongPress,
    super.onHighlightChanged,
    super.mouseCursor,
    super.textStyle,
    super.fillColor,
    super.focusColor,
    super.hoverColor,
    super.highlightColor,
    super.splashColor,
    super.elevation = 0,
    super.focusElevation = 0,
    super.hoverElevation = 0,
    super.highlightElevation = 0,
    super.disabledElevation,
    m.EdgeInsetsGeometry? padding,
    m.VisualDensity? visualDensity,
    m.BoxConstraints? constraints,
    m.ShapeBorder? shape,
    super.animationDuration,
    super.clipBehavior,
    super.focusNode,
    super.autofocus,
    super.materialTapTargetSize,
    super.child,
    super.enableFeedback,
  }) : _padding = padding,
       _visualDensity = visualDensity,
       _constraints = constraints,
       _shape = shape,
       super(
         padding: padding ?? m.EdgeInsets.zero,
         shape: shape ?? const m.RoundedRectangleBorder(),
         constraints:
             constraints ?? const m.BoxConstraints(minWidth: 88, minHeight: 36),
         visualDensity: visualDensity ?? m.VisualDensity.standard,
       );

  final m.EdgeInsetsGeometry? _padding;
  final m.ShapeBorder? _shape;
  final m.BoxConstraints? _constraints;
  final m.VisualDensity? _visualDensity;

  @override
  m.State<m.RawMaterialButton> createState() => _RawButtonState();
}

class _RawButtonState extends m.State<RawMaterialButton> {
  @override
  m.Widget build(m.BuildContext context) {
    final theme = m.Theme.of(context);
    final legacy = m.ButtonTheme.of(context);
    return m.RawMaterialButton(
      onPressed: widget.onPressed,
      onLongPress: widget.onLongPress,
      onHighlightChanged: widget.onHighlightChanged,
      mouseCursor: widget.mouseCursor,
      textStyle:
          widget.textStyle ??
          theme.textTheme.labelLarge?.copyWith(
            color: widget.enabled
                ? theme.colorScheme.onSurface
                : theme.disabledColor,
          ),
      fillColor:
          widget.fillColor ??
          (widget.enabled
              ? theme.cardColor
              : theme.colorScheme.onSurface.withValues(alpha: .12)),
      focusColor: widget.focusColor,
      hoverColor: widget.hoverColor,
      highlightColor: widget.highlightColor,
      splashColor: widget.splashColor,
      elevation: widget.elevation,
      focusElevation: widget.focusElevation,
      hoverElevation: widget.hoverElevation,
      highlightElevation: widget.highlightElevation,
      disabledElevation: widget.disabledElevation,
      padding: widget._padding ?? legacy.padding,
      visualDensity: widget._visualDensity ?? theme.visualDensity,
      constraints: widget._constraints ?? legacy.constraints,
      shape: widget._shape ?? legacy.shape,
      animationDuration: widget.animationDuration,
      clipBehavior: widget.clipBehavior,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      materialTapTargetSize: widget.materialTapTargetSize,
      child: widget.child,
      enableFeedback: widget.enableFeedback,
    );
  }
}
