import 'package:soft_ui_flutter/material.dart';
import 'package:soft_ui_flutter/motion.dart';

class IndicatorDemo extends StatefulWidget {
  const IndicatorDemo({super.key});

  @override
  State<IndicatorDemo> createState() => _IndicatorDemoState();
}

class _IndicatorDemoState extends State<IndicatorDemo> {
  final controller = PageController();
  final index = ValueNotifier(0);
  final style = ValueNotifier(SoftDotStyle.stretch);
  static const places = [
    ('Coastal path', 'assets/coast.jpg'),
    ('Highland trail', 'assets/highlands.jpg'),
    ('Evening hills', 'assets/evening.png'),
  ];

  @override
  void dispose() {
    controller.dispose();
    index.dispose();
    style.dispose();
    super.dispose();
  }

  void select(int next) {
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpToPage(next);
    } else {
      controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      SizedBox(
        height: 220,
        child: PageView(
          controller: controller,
          onPageChanged: (value) => index.value = value,
          children: [
            for (final place in places)
              Card(
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  place.$2,
                  fit: BoxFit.cover,
                  semanticLabel: place.$1,
                ),
              ),
          ],
        ),
      ),
      ValueListenableBuilder(
        valueListenable: index,
        builder: (_, selected, _) => Row(
          children: [
            IconButton(
              tooltip: 'Previous page',
              onPressed: selected == 0 ? null : () => select(selected - 1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Center(
                child: ValueListenableBuilder(
                  valueListenable: style,
                  builder: (_, current, _) => SoftPageIndicator(
                    controller: controller,
                    itemCount: places.length,
                    style: current,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next page',
              onPressed: selected == places.length - 1
                  ? null
                  : () => select(selected + 1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      ValueListenableBuilder(
        valueListenable: style,
        builder: (_, current, _) => SegmentedButton<SoftDotStyle>(
          segments: const [
            ButtonSegment(value: SoftDotStyle.stretch, label: Text('Stretch')),
            ButtonSegment(
              value: SoftDotStyle.active,
              label: Text('Active dot'),
            ),
          ],
          selected: {current},
          onSelectionChanged: (values) => style.value = values.single,
        ),
      ),
    ],
  );
}
