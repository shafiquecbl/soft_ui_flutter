import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

import '../../foundations/app_radius.dart';
import '../../foundations/theme_geometry.dart';

/// An inset Material banner, including when presented by ScaffoldMessenger.
class MaterialBanner extends material.MaterialBanner {
  const MaterialBanner({
    super.key,
    required super.content,
    super.contentTextStyle,
    required super.actions,
    super.elevation,
    super.leading,
    super.backgroundColor,
    super.surfaceTintColor,
    super.shadowColor,
    super.dividerColor,
    super.padding,
    super.margin,
    super.leadingPadding,
    super.forceActionsBelow,
    super.overflowAlignment,
    super.animation,
    super.onVisible,
    super.minActionBarHeight,
  });

  static AnimationController createAnimationController({
    required TickerProvider vsync,
  }) => material.MaterialBanner.createAnimationController(vsync: vsync);

  @override
  MaterialBanner withAnimation(
    Animation<double> newAnimation, {
    Key? fallbackKey,
  }) => MaterialBanner(
    key: key ?? fallbackKey,
    animation: newAnimation,
    content: content,
    contentTextStyle: contentTextStyle,
    actions: actions,
    elevation: elevation,
    leading: leading,
    backgroundColor: backgroundColor,
    surfaceTintColor: surfaceTintColor,
    shadowColor: shadowColor,
    dividerColor: dividerColor,
    padding: padding,
    margin: margin,
    leadingPadding: leadingPadding,
    forceActionsBelow: forceActionsBelow,
    overflowAlignment: overflowAlignment,
    onVisible: onVisible,
    minActionBarHeight: minActionBarHeight,
  );

  @override
  State<MaterialBanner> createState() => _BannerState();
}

class _BannerState extends State<MaterialBanner> {
  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: widget.margin ?? const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: ThemeGeometry.of(context).borderRadiusOr(AppRadius.r16),
        child: material.MaterialBanner(
          margin: EdgeInsets.zero,
          content: widget.content,
          contentTextStyle: widget.contentTextStyle,
          actions: widget.actions,
          elevation: widget.elevation,
          leading: widget.leading,
          backgroundColor: widget.backgroundColor,
          surfaceTintColor: widget.surfaceTintColor,
          shadowColor: widget.shadowColor,
          dividerColor: widget.dividerColor,
          padding: widget.padding,
          leadingPadding: widget.leadingPadding,
          forceActionsBelow: widget.forceActionsBelow,
          overflowAlignment: widget.overflowAlignment,
          animation: widget.animation,
          onVisible: widget.onVisible,
          minActionBarHeight: widget.minActionBarHeight,
        ),
      ),
    ),
  );
}
