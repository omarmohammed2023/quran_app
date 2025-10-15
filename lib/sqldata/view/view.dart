import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SQLiteAdminScreen extends StatefulWidget {
  const SQLiteAdminScreen({super.key});

  @override
  State<SQLiteAdminScreen> createState() => _SQLiteAdminScreenState();
}

class _SQLiteAdminScreenState extends State<SQLiteAdminScreen> {
  Database? db;
  List<String> tables = [];
  String? selectedTable;
  List<Map<String, dynamic>> tableData = [];

  @override
  void initState() {
    super.initState();
    _initDB();
  }

  Future<void> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'omar.db'); // غيّر الاسم هنا
    db = await openDatabase(path);
    await _loadTables();
  }

  Future<void> _loadTables() async {
    if (db == null) return;
    final result =
        await db!.rawQuery("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';");
    setState(() {
      tables = result.map((row) => row['name'].toString()).toList();
    });
  }

  Future<void> _loadTableData(String table) async {
    if (db == null) return;
    final result = await db!.rawQuery('SELECT * FROM $table');
    setState(() {
      selectedTable = table;
      tableData = result;
    });
  }

  Future<void> _deleteRow(String table, String idColumn, dynamic idValue) async {
    await db!.delete(table, where: '$idColumn = ?', whereArgs: [idValue]);
    _loadTableData(table);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SQLite Admin Panel')),
      drawer: Drawer(
        child: Container(
          width: 200,
          color: Colors.grey[200],
          child: ListView(
            children: tables
                .map(
                  (table) => ListTile(
                    title: Text(table),
                    selected: selectedTable == table,
                    onTap: () => _loadTableData(table),
                  ),
                )
                .toList(),
          ),
        ),
      ),
      body: Row(
        children: [
          // ✅ القائمة الجانبية للجداول

          // ✅ محتوى الجدول
          Expanded(
            child: selectedTable == null
                ? const Center(child: Text('اختر جدول لعرض البيانات'))
                : SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: tableData.isNotEmpty
                            ? tableData.first.keys.map((key) => DataColumn(label: Text(key))).toList()
                            : [const DataColumn(label: Text("لا يوجد بيانات"))],
                        rows: tableData.map((row) {
                          return DataRow(
                            cells: row.entries.map((entry) {
                              return DataCell(
                                Text(entry.value.toString()),
                                onTap: () {
                                  // مثال: طباعة القيمة عند النقر
                                  print('Tapped ${entry.key}: ${entry.value}');
                                },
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
      floatingActionButton: selectedTable != null
          ? FloatingActionButton(
              onPressed: () {
                // ممكن تفتح صفحة لإضافة صف جديد
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("أضف دالة لإدخال بيانات جديدة هنا")),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
