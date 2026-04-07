import 'package:flutter/material.dart';
import 'package:hostel_care/services/database_helper.dart';

class DatabaseViewerScreen extends StatefulWidget {
  const DatabaseViewerScreen({super.key});

  @override
  State<DatabaseViewerScreen> createState() => _DatabaseViewerScreenState();
}

class _DatabaseViewerScreenState extends State<DatabaseViewerScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<String> _tables = [];
  String? _selectedTable;
  List<Map<String, dynamic>> _data = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTables();
  }

  Future<void> _loadTables() async {
    setState(() => _isLoading = true);
    final db = await _dbHelper.database;
    // Query to get all table names in SQLite
    final List<Map<String, dynamic>> tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'android_%'",
    );

    setState(() {
      _tables = tables.map((e) => e['name'] as String).toList();
      _isLoading = false;
      if (_tables.isNotEmpty) {
        _selectedTable = _tables.first;
        _loadTableData(_selectedTable!);
      }
    });
  }

  Future<void> _loadTableData(String tableName) async {
    setState(() {
      _selectedTable = tableName;
      _isLoading = true;
    });

    final db = await _dbHelper.database;
    final data = await db.query(tableName);

    setState(() {
      _data = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Database Viewer')),
      body: Column(
        children: [
          // Table Selector
          if (_tables.isNotEmpty)
            Container(
              height: 50,
              margin: EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: _tables.length,
                itemBuilder: (context, index) {
                  final table = _tables[index];
                  final isSelected = table == _selectedTable;
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(table.toUpperCase()),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) _loadTableData(table);
                      },
                    ),
                  );
                },
              ),
            ),

          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_data.isEmpty)
            const Expanded(
              child: Center(child: Text('No records found in this table')),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: _data.first.keys
                        .map((key) => DataColumn(label: Text(key)))
                        .toList(),
                    rows: _data.map((row) {
                      return DataRow(
                        cells: row.values.map((value) {
                          return DataCell(
                            Container(
                              constraints: const BoxConstraints(maxWidth: 200),
                              child: Text(
                                value.toString(),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
