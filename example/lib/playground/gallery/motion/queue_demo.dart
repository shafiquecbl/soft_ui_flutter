import 'package:material_ui/material_ui.dart';
import 'package:soft_ui_flutter/motion.dart';

class QueueDemo extends StatefulWidget {
  const QueueDemo({super.key});

  @override
  State<QueueDemo> createState() => _QueueDemoState();
}

class _QueueDemoState extends State<QueueDemo> {
  static const _decks = [
    ('Coastal landforms', 'Geography'),
    ('Leaf structures', 'Biology'),
    ('Mountain weather', 'Earth science'),
    ('Reading a map', 'Navigation'),
    ('Ocean currents', 'Geography'),
    ('Night skies', 'Astronomy'),
  ];
  final _ids = ValueNotifier([0, 1, 2, 3]);
  var _next = 4;

  String _name(int id) {
    final name = _decks[id % _decks.length].$1;
    final edition = id ~/ _decks.length + 1;
    return edition == 1 ? name : '$name · Set $edition';
  }

  void _reorder(int oldIndex, int newIndex) {
    final reordered = [..._ids.value];
    final id = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, id);
    _ids.value = reordered;
  }

  void _remove(int id) {
    final index = _ids.value.indexOf(id);
    final next = index + 1 < _ids.value.length ? _ids.value[index + 1] : null;
    _ids.value = [..._ids.value]..removeAt(index);
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${_name(id)} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted || _ids.value.contains(id)) return;
              final neighbour = next == null ? -1 : _ids.value.indexOf(next);
              _ids.value = [..._ids.value]
                ..insert(
                  neighbour >= 0
                      ? neighbour
                      : index.clamp(0, _ids.value.length),
                  id,
                );
            },
          ),
        ),
      );
  }

  Widget _row(BuildContext context, int id, int displayIndex) {
    final name = _name(id);
    final index = _ids.value.indexOf(id);
    return Card.filled(
      key: ValueKey('queue-$id'),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: ReorderableDragStartListener(
          index: displayIndex,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.drag_indicator, semanticLabel: 'Drag $name'),
          ),
        ),
        title: Text(name),
        subtitle: Text(_decks[id % _decks.length].$2),
        trailing: PopupMenuButton<String>(
          tooltip: 'Options for $name',
          icon: Icon(
            Icons.more_vert,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          itemBuilder: (_) => [
            if (index > 0)
              const PopupMenuItem(value: 'up', child: Text('Move up')),
            if (index < _ids.value.length - 1)
              const PopupMenuItem(value: 'down', child: Text('Move down')),
            const PopupMenuItem(value: 'remove', child: Text('Remove deck')),
          ],
          onSelected: (action) {
            final current = _ids.value.indexOf(id);
            if (current < 0) return;
            if (action == 'remove') {
              _remove(id);
            } else {
              final target = current + (action == 'up' ? -1 : 1);
              if (target >= 0 && target < _ids.value.length) {
                _reorder(current, target);
              }
            }
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ids.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ValueListenableBuilder(
          valueListenable: _ids,
          builder: (_, ids, _) {
            final count = ids.length;
            return SoftAnimatedList<int>(
              items: ids,
              itemId: (id) => id,
              itemBuilder: _row,
              onReorder: _reorder,
              padding: const EdgeInsets.all(20),
              buildDefaultDragHandles: false,
              header: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Study queue', style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    const Text(
                      'Drag a deck by its handle. Use its menu to move or remove it.',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              '$count ${count == 1 ? 'deck' : 'decks'}',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              _ids.value = [_next++, ..._ids.value],
                          icon: const Icon(Icons.add),
                          label: const Text('Add deck'),
                        ),
                      ],
                    ),
                    if (count == 0)
                      const Padding(
                        padding: EdgeInsets.only(top: 20),
                        child: Text(
                          'Your queue is empty. Add a deck to start a study session.',
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
