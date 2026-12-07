import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

bool usesCupertinoSelection(BuildContext context) =>
    switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };

/// Positions the painted face independently of the native focus, hit, and
/// accessibility bounds. This also keeps radio keyboard/group behavior native.
class SelectionFace extends SingleChildRenderObjectWidget {
  const SelectionFace({
    required this.alignment,
    required this.diameter,
    required this.scale,
    required super.child,
  });

  final AlignmentGeometry alignment;
  final double diameter;
  final double scale;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSelectionFace(
    alignment.resolve(Directionality.of(context)),
    diameter,
    scale,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderSelectionFace renderObject,
  ) {
    renderObject.configure(
      alignment.resolve(Directionality.of(context)),
      diameter,
      scale,
    );
  }
}

class _RenderSelectionFace extends RenderProxyBox {
  _RenderSelectionFace(this._alignment, this._diameter, this._scale);

  Alignment _alignment;
  double _diameter;
  double _scale;

  void configure(Alignment alignment, double diameter, double scale) {
    if (_alignment == alignment && _diameter == diameter && _scale == scale) {
      return;
    }
    _alignment = alignment;
    _diameter = diameter;
    _scale = scale;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final center = size.center(Offset.zero);
    final freeSpace = Offset(size.width - _diameter, size.height - _diameter);
    final alignedCenter =
        _alignment.alongOffset(freeSpace) +
        Offset(_diameter / 2, _diameter / 2);
    final transform = Matrix4.identity()
      ..translateByDouble(alignedCenter.dx, alignedCenter.dy, 0, 1)
      ..scaleByDouble(_scale, _scale, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
    context.pushTransform(needsCompositing, offset, transform, super.paint);
  }
}
