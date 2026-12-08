part of '../navigation.dart';

Widget _listTile() => SampleValue<bool>(
  false,
  (context, selected, change) => ListTile(
    leading: const Icon(Icons.menu_book_outlined),
    title: const Text('Field notes'),
    subtitle: Text(selected ? 'Saved' : 'Save to library'),
    selected: selected,
    trailing: Icon(selected ? Icons.bookmark : Icons.bookmark_outline),
    onTap: () => change(!selected),
  ),
);

Widget _panels() => SampleValue<bool>(
  false,
  (context, expanded, change) => ExpansionPanelList(
    expansionCallback: (_, next) => change(next),
    children: [
      ExpansionPanel(
        headerBuilder: (_, _) => const ListTile(title: Text('Notebook')),
        body: const ListTile(title: Text('Field notes')),
        isExpanded: expanded,
        canTapOnHeader: true,
      ),
    ],
  ),
);

Widget _radioPanels() => ExpansionPanelList.radio(
  children: [
    for (final topic in _topics.take(2))
      ExpansionPanelRadio(
        value: topic,
        canTapOnHeader: true,
        headerBuilder: (_, _) => ListTile(title: Text(topic)),
        body: ListTile(title: Text('$topic entries')),
      ),
  ],
);

Widget _ink({required bool response}) =>
    SampleValue<int>(0, (context, count, change) {
      final child = Padding(
        padding: const EdgeInsets.all(12),
        child: Text('Taps: $count'),
      );
      return Material(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Ink(
            child: response
                ? InkResponse(onTap: () => change(count + 1), child: child)
                : InkWell(onTap: () => change(count + 1), child: child),
          ),
        ),
      );
    });

Widget _rowInk() => SampleValue<int>(
  0,
  (context, count, change) => Material(
    child: Table(
      children: [
        TableRow(
          children: [
            TableRowInkWell(
              onTap: () => change(count + 1),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Tap row'),
              ),
            ),
            TableRowInkWell(
              onTap: () => change(count + 1),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Taps: $count'),
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);

Widget _mergeable() => SampleValue<bool>(
  false,
  (context, separated, change) => MergeableMaterial(
    children: [
      MaterialSlice(
        key: const ValueKey('first'),
        child: ListTile(
          title: Text(separated ? 'Merge sections' : 'Separate sections'),
          onTap: () => change(!separated),
        ),
      ),
      if (separated) const MaterialGap(key: ValueKey('gap')),
      const MaterialSlice(
        key: ValueKey('second'),
        child: ListTile(title: Text('Field notes')),
      ),
    ],
  ),
);
