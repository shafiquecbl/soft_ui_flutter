part of '../navigation.dart';

Widget _carousel({required bool weighted}) =>
    SampleValue<int>(0, (context, index, select) {
      final items = [for (final topic in _topics) Center(child: Text(topic))];
      return Column(
        children: [
          SizedBox(
            height: 112,
            child: weighted
                ? CarouselView.weighted(
                    flexWeights: const [3, 2, 1],
                    onTap: select,
                    children: items,
                  )
                : CarouselView(itemExtent: 144, onTap: select, children: items),
          ),
          Text('Selected: ${_topics[index]}'),
        ],
      );
    });

Widget _reorderable() => SampleValue<List<String>>(
  _topics.take(3).toList(),
  (context, items, change) => ReorderableListView(
    primary: false,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    onReorderItem: (from, to) {
      final ordered = [...items];
      final item = ordered.removeAt(from);
      ordered.insert(to, item);
      change(ordered);
    },
    children: [
      for (final item in items)
        ListTile(key: ValueKey(item), title: Text(item)),
    ],
  ),
);

Widget _dataTable() => SampleValue<bool>(true, (context, ascending, change) {
  final sorted = [..._topics]
    ..sort((a, b) => ascending ? a.compareTo(b) : b.compareTo(a));
  return SingleChildScrollView(
    primary: false,
    scrollDirection: Axis.horizontal,
    child: DataTable(
      sortColumnIndex: 0,
      sortAscending: ascending,
      columns: [
        DataColumn(
          label: const Text('Notebook'),
          onSort: (_, next) => change(next),
        ),
        const DataColumn(label: Text('Notes'), numeric: true),
      ],
      rows: [
        for (final topic in sorted)
          DataRow(
            cells: [
              DataCell(Text(topic)),
              DataCell(Text('${_topics.indexOf(topic) + 1}')),
            ],
          ),
      ],
    ),
  );
});
