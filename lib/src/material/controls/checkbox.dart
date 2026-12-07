import 'package:material_ui/material_ui.dart' as material;

import 'selection_face.dart';

/// Aligns the painted checkbox within its native touch and semantics bounds.
class Checkbox extends material.StatelessWidget {
  const Checkbox({
    super.key,
    this.alignment = material.AlignmentDirectional.centerStart,
    required this.value,
    this.tristate = false,
    required this.onChanged,
    this.mouseCursor,
    this.activeColor,
    this.fillColor,
    this.checkColor,
    this.focusColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.materialTapTargetSize,
    this.visualDensity,
    this.focusNode,
    this.autofocus = false,
    this.shape,
    this.side,
    this.isError = false,
    this.semanticLabel,
    this.markInsets,
  }) : _adaptive = false,
       assert(tristate || value != null);

  const Checkbox.adaptive({
    super.key,
    this.alignment = material.AlignmentDirectional.centerStart,
    required this.value,
    this.tristate = false,
    required this.onChanged,
    this.mouseCursor,
    this.activeColor,
    this.fillColor,
    this.checkColor,
    this.focusColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.materialTapTargetSize,
    this.visualDensity,
    this.focusNode,
    this.autofocus = false,
    this.shape,
    this.side,
    this.isError = false,
    this.semanticLabel,
    this.markInsets,
  }) : _adaptive = true,
       assert(tristate || value != null);

  static const width = material.Checkbox.width;
  final bool _adaptive;
  final material.AlignmentGeometry alignment;
  final bool? value;
  final bool tristate;
  final material.ValueChanged<bool?>? onChanged;
  final material.MouseCursor? mouseCursor;
  final material.Color? activeColor;
  final material.WidgetStateProperty<material.Color?>? fillColor;
  final material.Color? checkColor;
  final material.Color? focusColor;
  final material.Color? hoverColor;
  final material.WidgetStateProperty<material.Color?>? overlayColor;
  final double? splashRadius;
  final material.MaterialTapTargetSize? materialTapTargetSize;
  final material.VisualDensity? visualDensity;
  final material.FocusNode? focusNode;
  final bool autofocus;
  final material.OutlinedBorder? shape;
  final material.BorderSide? side;
  final bool isError;
  final String? semanticLabel;
  final material.EdgeInsets? markInsets;

  @override
  material.Widget build(material.BuildContext context) {
    final build = _adaptive
        ? material.Checkbox.adaptive
        : material.Checkbox.new;
    final control = build(
      value: value,
      tristate: tristate,
      onChanged: onChanged,
      mouseCursor: mouseCursor,
      activeColor: activeColor,
      fillColor: fillColor,
      checkColor: checkColor,
      focusColor: focusColor,
      hoverColor: hoverColor,
      overlayColor: overlayColor,
      splashRadius: splashRadius,
      materialTapTargetSize: materialTapTargetSize,
      visualDensity: visualDensity,
      focusNode: focusNode,
      autofocus: autofocus,
      shape: shape,
      side: side,
      isError: isError,
      semanticLabel: semanticLabel,
      markInsets: markInsets,
    );

    if (_adaptive && usesCupertinoSelection(context)) return control;
    final face = shape ?? material.CheckboxTheme.of(context).shape;
    const box = material.Rect.fromLTWH(0, 0, width, width);
    final diameter =
        face
            ?.getOuterPath(
              box,
              textDirection: material.Directionality.of(context),
            )
            .getBounds()
            .width ??
        width;
    return SelectionFace(
      alignment: alignment,
      diameter: diameter,
      scale: 1,
      child: control,
    );
  }
}
