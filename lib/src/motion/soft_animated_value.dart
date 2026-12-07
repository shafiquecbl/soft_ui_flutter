import 'package:material_ui/material_ui.dart';

/// Displays a finite value and retargets from the current frame when it changes.
/// The builder receives the same interpolated value for labels and graphics.
class SoftAnimatedValue extends StatelessWidget {
  const SoftAnimatedValue({
    super.key,
    required this.value,
    required this.builder,
  });

  final double value;
  final Widget Function(BuildContext context, double displayedValue) builder;

  @override
  Widget build(BuildContext context) {
    assert(value.isFinite);
    final reduced = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(reduced),
      tween: Tween(end: value),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, shown, _) => builder(context, reduced ? value : shown),
    );
  }
}
