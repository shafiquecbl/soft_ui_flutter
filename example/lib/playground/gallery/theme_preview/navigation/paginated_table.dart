part of '../navigation.dart';

class _PaginatedTable extends StatefulWidget {
  const _PaginatedTable();

  @override
  State<_PaginatedTable> createState() => _PaginatedTableState();
}

class _PaginatedTableState extends State<_PaginatedTable> {
  final _source = _NotebookSource();

  @override
  void dispose() {
    _source.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PaginatedDataTable(
    primary: false,
    rowsPerPage: 3,
    columns: const [
      DataColumn(label: Text('Notebook')),
      DataColumn(label: Text('Notes'), numeric: true),
    ],
    source: _source,
  );
}

class _NotebookSource extends DataTableSource {
  @override
  int get rowCount => _topics.length;
  @override
  bool get isRowCountApproximate => false;
  @override
  int get selectedRowCount => 0;

  @override
  DataRow? getRow(int index) => index >= rowCount
      ? null
      : DataRow.byIndex(
          index: index,
          cells: [
            DataCell(Text(_topics[index])),
            DataCell(Text('${index + 1}')),
          ],
        );
}
