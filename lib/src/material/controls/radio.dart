// Forward the pinned Material API for callers migrating to RadioGroup.
// ignore_for_file: deprecated_member_use

import 'package:material_ui/material_ui.dart' as material;

import '../../components/selection/radio_theme.dart';
import 'selection_face.dart';

/// Aligns the painted radio within its native touch and semantics bounds.
class Radio<T> extends material.StatelessWidget {
  const Radio({
    super.key,
    this.alignment = material.AlignmentDirectional.centerStart,
    required this.value,
    @Deprecated('Use a RadioGroup ancestor') this.groupValue,
    @Deprecated('Use a RadioGroup ancestor') this.onChanged,
    this.mouseCursor,
    this.toggleable = false,
    this.activeColor,
    this.fillColor,
    this.focusColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.materialTapTargetSize,
    this.visualDensity,
    this.focusNode,
    this.autofocus = false,
    this.enabled,
    this.groupRegistry,
    this.backgroundColor,
    this.side,
    this.innerRadius,
  }) : _adaptive = false,
       useCupertinoCheckmarkStyle = false;

  const Radio.adaptive({
    super.key,
    this.alignment = material.AlignmentDirectional.centerStart,
    required this.value,
    @Deprecated('Use a RadioGroup ancestor') this.groupValue,
    @Deprecated('Use a RadioGroup ancestor') this.onChanged,
    this.mouseCursor,
    this.toggleable = false,
    this.activeColor,
    this.fillColor,
    this.focusColor,
    this.hoverColor,
    this.overlayColor,
    this.splashRadius,
    this.materialTapTargetSize,
    this.visualDensity,
    this.focusNode,
    this.autofocus = false,
    this.useCupertinoCheckmarkStyle = false,
    this.enabled,
    this.groupRegistry,
    this.backgroundColor,
    this.side,
    this.innerRadius,
  }) : _adaptive = true;

  final bool _adaptive;
  final material.AlignmentGeometry alignment;
  final T value;
  @Deprecated('Use a RadioGroup ancestor')
  final T? groupValue;
  @Deprecated('Use a RadioGroup ancestor')
  final material.ValueChanged<T?>? onChanged;
  final material.MouseCursor? mouseCursor;
  final bool toggleable;
  final material.Color? activeColor;
  final material.WidgetStateProperty<material.Color?>? fillColor;
  final material.Color? focusColor;
  final material.Color? hoverColor;
  final material.WidgetStateProperty<material.Color?>? overlayColor;
  final double? splashRadius;
  final material.MaterialTapTargetSize? materialTapTargetSize;
  final material.VisualDensity? visualDensity;
  final material.FocusNode? focusNode;
  final bool autofocus;
  final bool useCupertinoCheckmarkStyle;
  final bool? enabled;
  final material.RadioGroupRegistry<T>? groupRegistry;
  final material.WidgetStateProperty<material.Color?>? backgroundColor;
  final material.BorderSide? side;
  final material.WidgetStateProperty<double?>? innerRadius;

  @override
  material.Widget build(material.BuildContext context) {
    if (_adaptive && usesCupertinoSelection(context)) {
      return material.Radio<T>.adaptive(
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
        mouseCursor: mouseCursor,
        toggleable: toggleable,
        activeColor: activeColor,
        focusColor: focusColor,
        focusNode: focusNode,
        autofocus: autofocus,
        useCupertinoCheckmarkStyle: useCupertinoCheckmarkStyle,
        enabled: enabled,
        groupRegistry: groupRegistry,
      );
    }
    final control = material.Radio<T>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      mouseCursor: mouseCursor,
      toggleable: toggleable,
      activeColor: activeColor,
      fillColor: fillColor,
      focusColor: focusColor,
      hoverColor: hoverColor,
      overlayColor: overlayColor,
      splashRadius: splashRadius,
      materialTapTargetSize: materialTapTargetSize,
      visualDensity: visualDensity,
      focusNode: focusNode,
      autofocus: autofocus,
      enabled: enabled,
      groupRegistry: groupRegistry,
      backgroundColor: backgroundColor,
      side: side,
      innerRadius: innerRadius,
    );
    return SelectionFace(
      alignment: alignment,
      diameter: radioDiameter,
      scale: radioPaintScale,
      child: control,
    );
  }
}
