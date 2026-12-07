import 'package:material_ui/material_ui.dart';

/// Sweeps a highlight over [child] once on appearance and when [direction]
/// changes. Reduced motion displays the child immediately.
class SoftShimmerHint extends StatefulWidget {
  const SoftShimmerHint({
    super.key,
    required this.direction,
    required this.child,
  });

  /// The physical direction in which the highlight travels.
  final AxisDirection direction;
  final Widget child;

  @override
  State<SoftShimmerHint> createState() => _SoftShimmerHintState();
}

class _SoftShimmerHintState extends State<SoftShimmerHint>
    with SingleTickerProviderStateMixin {
  late final _pass = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1650),
    value: 1,
  );
  // Keep the child's element, focus and gesture recognizers when removing the mask.
  final _childKey = GlobalKey();
  bool _pending = true;

  void _sync() {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final visible = TickerMode.valuesOf(context).enabled;
    if (reduced || !visible) {
      if (reduced) _pending = false;
      _pass.value = 1;
    } else if (_pending) {
      _pending = false;
      _pass.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SoftShimmerHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.direction != widget.direction) {
      _pending = true;
      _sync();
    }
  }

  @override
  void dispose() {
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final axis = switch (widget.direction) {
      AxisDirection.up => Alignment.topCenter,
      AxisDirection.right => Alignment.centerRight,
      AxisDirection.down => Alignment.bottomCenter,
      AxisDirection.left => Alignment.centerLeft,
    };
    final highlight = Theme.of(context).colorScheme.tertiaryContainer;
    final clear = highlight.withValues(alpha: 0);
    return AnimatedBuilder(
      animation: _pass,
      child: KeyedSubtree(key: _childKey, child: widget.child),
      builder: (context, child) {
        if (_pass.isCompleted) return child!;
        final position = _pass.value * 4 - 2;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: axis * (position - 1),
            end: axis * (position + 1),
            colors: [clear, highlight.withValues(alpha: .75), clear],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}
