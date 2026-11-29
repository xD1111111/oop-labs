import 'package:flutter/material.dart';

class TableRowData {
  final String name;
  final double x1;
  final double y1;
  final double x2;
  final double y2;

  const TableRowData({
    required this.name,
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
  });
}

class MyTable extends StatelessWidget {
  final List<TableRowData> rows;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onDelete;
  final VoidCallback onClose;

  const MyTable({
    super.key,
    required this.rows,
    required this.selectedIndex,
    required this.onSelect,
    required this.onDelete,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Таблиця об'єктів"),
        backgroundColor: Colors.blue.shade100,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              "Кількість об'єктів: ${rows.length}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: rows.isEmpty
                ? const Center(child: Text("Об'єкти ще не додано"))
                : SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        showCheckboxColumn: false,
                        headingRowColor: WidgetStatePropertyAll(
                          Colors.blue.shade50,
                        ),
                        columns: const [
                          DataColumn(label: Text('Назва')),
                          DataColumn(label: Text('x1')),
                          DataColumn(label: Text('y1')),
                          DataColumn(label: Text('x2')),
                          DataColumn(label: Text('y2')),
                        ],
                        rows: List.generate(rows.length, (index) {
                          final row = rows[index];

                          return DataRow(
                            selected: selectedIndex == index,
                            onSelectChanged: (_) {
                              onSelect(index);
                            },
                            cells: [
                              DataCell(Text(row.name)),
                              DataCell(Text(row.x1.toStringAsFixed(1))),
                              DataCell(Text(row.y1.toStringAsFixed(1))),
                              DataCell(Text(row.x2.toStringAsFixed(1))),
                              DataCell(Text(row.y2.toStringAsFixed(1))),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 12,
              children: [
                FilledButton.icon(
                  onPressed:
                      selectedIndex != null &&
                          selectedIndex! >= 0 &&
                          selectedIndex! < rows.length
                      ? () => onDelete(selectedIndex!)
                      : null,
                  icon: const Icon(Icons.delete),
                  label: const Text('Видалити'),
                ),
                OutlinedButton.icon(
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                  label: const Text('Закрити'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
