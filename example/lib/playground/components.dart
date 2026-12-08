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
    'TextButton',
    'IconButton',
    'IconButton.filled',
    'ElevatedButton',
    'FilledButton.tonal',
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
      body: ListView.separated(
        key: ValueKey(group),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: samples.length + 1,
        separatorBuilder: (_, index) => index == 0
            ? const SizedBox(height: 16)
            : const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: Divider(height: 1),
              ),
        itemBuilder: (context, index) => index == 0
            ? Text(group, style: Theme.of(context).textTheme.headlineSmall)
            : samples[index - 1],
      ),
    );
  }
}
