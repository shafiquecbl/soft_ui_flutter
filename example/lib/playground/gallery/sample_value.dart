import 'package:flutter/widgets.dart';

/// Gives each interactive specimen its own small state, including reset.
class SampleValue<T> extends StatefulWidget {
  const SampleValue(this.initial, this.builder, {super.key});
  final T initial;
  final Widget Function(BuildContext context, T value, ValueChanged<T> change)
  builder;

  @override
  State<SampleValue<T>> createState() => _SampleValueState<T>();
}

class _SampleValueState<T> extends State<SampleValue<T>> {
  late T value = widget.initial;
  @override
  Widget build(BuildContext context) =>
      widget.builder(context, value, (next) => setState(() => value = next));
}
