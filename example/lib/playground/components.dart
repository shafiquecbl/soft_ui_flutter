import 'package:soft_ui_flutter/material.dart';

import 'gallery/theme_preview/controls.dart';
import 'gallery/theme_preview/navigation.dart';
import 'gallery/theme_preview/feedback.dart';
import 'gallery/widget_sample.dart';

List<WidgetSample> _commonFirst(
  Iterable<WidgetSample> samples,
  List<String> names,
) {
  final byName = {for (final s in samples) s.constructor: s};
  return [
    for (final name in names)
      if (byName.containsKey(name)) byName.remove(name)!,
    ...byName.values,
  ];
}

final componentGroups = <String, List<WidgetSample>>{
  'Buttons': _commonFirst(controlGroups['Buttons']!.where((s) => !_legacy(s)), [
    'FilledButton',
    'OutlinedButton',
    'FilledButton.tonal',
    'ElevatedButton',
    'TextButton',
    'TextButton.icon',
  ]),
  'Fields & search': controlGroups['Inputs']!,
  'Selection': controlGroups['Selection']!,
  'Cards & lists': navigationGroups['Surfaces']!
      .where((s) => !_collection(s))
      .toList(),
  'Menus': controlGroups['Menus']!,
  'Feedback & dialogs': _commonFirst(feedbackGroups['Feedback']!, [
    'SnackBar · SnackBarAction',
    'AlertDialog',
    'BottomSheet',
    'LinearProgressIndicator',
    'CircularProgressIndicator',
  ]),
  'Navigation': navigationGroups['Navigation']!,
  'Date & time': feedbackGroups['Pickers']!,
  'Tables & scrolling': navigationGroups['Surfaces']!
      .where(_collection)
      .toList(),
  'Text editing': feedbackGroups['Text editing']!,
  'Legacy buttons': controlGroups['Buttons']!.where(_legacy).toList(),
};
bool _legacy(WidgetSample s) => const {
  'MaterialButton',
  'RawMaterialButton',
  'ButtonBar',
  'ButtonTheme',
}.contains(s.constructor.split(' · ').first);
bool _collection(WidgetSample s) => const [
  'Scrollbar',
  'CarouselView',
  'ReorderableListView',
  'DataTable',
  'PaginatedDataTable',
  'TableRowInkWell',
  'MergeableMaterial',
].any(s.constructor.startsWith);

class ComponentPreview extends StatelessWidget {
  const ComponentPreview({
    super.key,
    required this.group,
    required this.onGroupChanged,
  });
  final String group;
  final ValueChanged<String> onGroupChanged;

  @override
  Widget build(BuildContext context) {
    final samples = componentGroups[group]!;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('Components'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Choose widget group',
            icon: const Icon(Icons.category_outlined),
            initialValue: group,
            onSelected: onGroupChanged,
            itemBuilder: (_) => [
              for (final name in componentGroups.keys)
                PopupMenuItem(value: name, child: Text(name)),
            ],
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final type = Theme.of(context).textTheme;
          // Pair comparable buttons only when their labels have room to wrap.
          final pairButtons =
              group == 'Buttons' &&
              constraints.maxWidth >= 360 &&
              MediaQuery.textScalerOf(context).scale(14) <= 17;
          final columns = pairButtons ? 2 : 1;
          return ListView.separated(
            key: ValueKey(group),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            itemCount: (samples.length / columns).ceil() + 1,
            separatorBuilder: (_, index) => index == 0
                ? const SizedBox(height: 24)
                : const Padding(
                    padding: EdgeInsets.only(bottom: 16, top: 4),
                    child: Divider(height: 1),
                  ),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text(group, style: type.headlineSmall),
                    Text('${samples.length} examples', style: type.labelMedium),
                  ],
                );
              }
              final first = (index - 1) * columns;
              if (!pairButtons) return samples[first];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: samples[first]),
                  const SizedBox(width: 16),
                  Expanded(
                    child: first + 1 < samples.length
                        ? samples[first + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
