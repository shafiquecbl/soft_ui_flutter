import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

class ProgressExample extends StatefulWidget {
  const ProgressExample({super.key});
  @override
  State<ProgressExample> createState() => _ProgressExampleState();
}

class _ProgressExampleState extends State<ProgressExample> {
  final week = ValueNotifier(false);
  @override
  void dispose() {
    week.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: week,
    builder: (context, lastWeek, _) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SoftAnimatedValue(
          value: lastWeek ? 84 : 32,
          builder: (_, value) => SizedBox.square(
            dimension: 120,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: value / 100,
                  strokeWidth: 9,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                ),
                Center(
                  child: Text(
                    '${value.round()}%',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('This week')),
            ButtonSegment(value: true, label: Text('Last week')),
          ],
          selected: {lastWeek},
          onSelectionChanged: (values) => week.value = values.single,
        ),
      ],
    ),
  );
}
