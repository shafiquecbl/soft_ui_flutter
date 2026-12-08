import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

import '../segmented_sample.dart';

class SelectionDemo extends StatefulWidget {
  const SelectionDemo({super.key});

  @override
  State<SelectionDemo> createState() => _SelectionDemoState();
}

class _SelectionDemoState extends State<SelectionDemo> {
  final _section = ValueNotifier(0);
  final _showNotes = ValueNotifier(true);

  static const _plans = [
    (
      'Coastal walk',
      'Follow the water from the old harbour.',
      Icons.waves_rounded,
    ),
    (
      'Highland trail',
      'Take the ridge path before sunset.',
      Icons.landscape_outlined,
    ),
    (
      'Garden circuit',
      'Start at the greenhouse entrance.',
      Icons.park_outlined,
    ),
  ];

  @override
  void dispose() {
    _section.dispose();
    _showNotes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Walking plan', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 16),
        ValueListenableBuilder(
          valueListenable: _section,
          builder: (_, section, _) => segmentedSample(
            context,
            labels: const ['Today', 'Tomorrow', 'Weekend'],
            selected: {section},
            onChanged: (next) => _section.value = next.single,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ValueListenableBuilder(
            valueListenable: _section,
            builder: (_, section, _) => SoftSwipePanels(
              index: section,
              onIndexChanged: (index) => _section.value = index,
              children: [
                for (final plan in _plans)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Icon(plan.$3),
                        ),
                        const SizedBox(height: 16),
                        Text(plan.$1, style: theme.textTheme.titleLarge),
                        ValueListenableBuilder(
                          valueListenable: _showNotes,
                          builder: (_, showNotes, _) => SoftReveal(
                            expanded: showNotes,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(plan.$2),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder(
          valueListenable: _showNotes,
          builder: (_, showNotes, _) => SwitchListTile(
            title: const Text('Show route notes'),
            value: showNotes,
            onChanged: (value) => _showNotes.value = value,
          ),
        ),
      ],
    );
  }
}
