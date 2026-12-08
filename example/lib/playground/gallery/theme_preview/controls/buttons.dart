part of '../controls.dart';

WidgetSample _action(String name, Widget Function(VoidCallback press) build) =>
    _inline(
      name,
      Builder(
        builder: (context) => build(() => _notice(context, '$name pressed')),
      ),
    );

final _buttons = [
  _action(
    'FilledButton',
    (press) => FilledButton(onPressed: press, child: const Text('Save')),
  ),
  _action(
    'FilledButton.icon',
    (press) => FilledButton.icon(
      onPressed: press,
      icon: const Icon(Icons.save_outlined),
      label: const Text('Save'),
    ),
  ),
  _action(
    'FilledButton.tonal',
    (press) => FilledButton.tonal(onPressed: press, child: const Text('Save')),
  ),
  _action(
    'FilledButton.tonalIcon',
    (press) => FilledButton.tonalIcon(
      onPressed: press,
      icon: const Icon(Icons.save_outlined),
      label: const Text('Save'),
    ),
  ),
  _action(
    'ElevatedButton',
    (press) => ElevatedButton(onPressed: press, child: const Text('Save')),
  ),
  _action(
    'ElevatedButton.icon',
    (press) => ElevatedButton.icon(
      onPressed: press,
      icon: const Icon(Icons.save_outlined),
      label: const Text('Save'),
    ),
  ),
  _action(
    'OutlinedButton',
    (press) => OutlinedButton(onPressed: press, child: const Text('Save')),
  ),
  _action(
    'OutlinedButton.icon',
    (press) => OutlinedButton.icon(
      onPressed: press,
      icon: const Icon(Icons.save_outlined),
      label: const Text('Save'),
    ),
  ),
  _action(
    'TextButton',
    (press) => TextButton(onPressed: press, child: const Text('Save')),
  ),
  _action(
    'TextButton.icon',
    (press) => TextButton.icon(
      onPressed: press,
      icon: const Icon(Icons.save_outlined),
      label: const Text('Save'),
    ),
  ),
  _action(
    'IconButton',
    (press) => IconButton(
      tooltip: 'Bookmark',
      onPressed: press,
      icon: const Icon(Icons.bookmark_outline),
    ),
  ),
  _action(
    'IconButton.filled',
    (press) => IconButton.filled(
      tooltip: 'Bookmark',
      onPressed: press,
      icon: const Icon(Icons.bookmark_outline),
    ),
  ),
  _action(
    'IconButton.filledTonal',
    (press) => IconButton.filledTonal(
      tooltip: 'Bookmark',
      onPressed: press,
      icon: const Icon(Icons.bookmark_outline),
    ),
  ),
  _inline(
    'IconButton.outlined',
    SampleValue(
      false,
      (_, bookmarked, change) => IconButton.outlined(
        tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark',
        isSelected: bookmarked,
        onPressed: () => change(!bookmarked),
        icon: const Icon(Icons.bookmark_outline),
        selectedIcon: const Icon(Icons.bookmark),
      ),
    ),
  ),
  _action(
    'FloatingActionButton',
    (press) => FloatingActionButton(
      heroTag: null,
      tooltip: 'Add',
      onPressed: press,
      child: const Icon(Icons.add),
    ),
  ),
  _action(
    'FloatingActionButton.small',
    (press) => FloatingActionButton.small(
      heroTag: null,
      tooltip: 'Add',
      onPressed: press,
      child: const Icon(Icons.add),
    ),
  ),
  _action(
    'FloatingActionButton.large',
    (press) => FloatingActionButton.large(
      heroTag: null,
      tooltip: 'Add',
      onPressed: press,
      child: const Icon(Icons.add),
    ),
  ),
  _action(
    'FloatingActionButton.extended',
    (press) => FloatingActionButton.extended(
      heroTag: null,
      tooltip: 'Add',
      onPressed: press,
      icon: const Icon(Icons.add),
      label: const Text('Add'),
    ),
  ),
  _action(
    'MaterialButton',
    (press) => MaterialButton(onPressed: press, child: const Text('Apply')),
  ),
  _action(
    'RawMaterialButton',
    (press) => RawMaterialButton(
      onPressed: press,
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.add_rounded, size: 20),
          SizedBox(width: 8),
          Text('Add item'),
        ],
      ),
    ),
  ),

  WidgetSample(
    'ButtonBar',
    Builder(
      builder: (context) {
        // The gallery includes the legacy constructor for comparison.
        // ignore: deprecated_member_use
        return ButtonBar(
          children: [
            TextButton(
              onPressed: () => _notice(context, 'Canceled'),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => _notice(context, 'Applied'),
              child: const Text('Apply'),
            ),
          ],
        );
      },
    ),
  ),
];
