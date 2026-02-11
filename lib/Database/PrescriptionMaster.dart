import 'database_helper.dart';

class PrescriptionMasterTable {
  static const String tableName = 'prescription_master';
  static const String tableSchema = '''
    prescription_master_id INTEGER PRIMARY KEY AUTOINCREMENT,
    response TEXT NOT NULL,
    isactive TEXT NOT NULL,
    created_by TEXT NOT NULL,
    created_dt TEXT NOT NULL
  ''';

  /*static Future<void> initializeDatabase() async {
    await DatabaseHelper.instance.createDatabase();
    final db = await DatabaseHelper.instance.database;
    await DatabaseHelper.instance.createTable(
        db, ChatMasterTable.tableName, ChatMasterTable.tableSchema);
  }*/

  static Future<void> initializeDatabase() async {
    await DatabaseHelper.instance.createDatabase();
    final db = await DatabaseHelper.instance.database;

    final tableName = PrescriptionMasterTable.tableName;
    final schema = PrescriptionMasterTable.tableSchema;

    final tableCheck = await db.rawQuery('''
    SELECT name FROM sqlite_master 
    WHERE type='table' AND name='$tableName';
  ''');

    if (tableCheck.isNotEmpty) {
      await DatabaseHelper.instance
          .addMissingColumnsFromSchema(db, tableName, schema);
    } else {
      await DatabaseHelper.instance.createTable(db, tableName, schema);
    }
  }

  static Future<int> insert(Map<String, dynamic> data) async {
    final db = await DatabaseHelper.instance.database;

    bool tableExists =
    await DatabaseHelper.instance.checkTableExists(tableName);

    print('tableExists $tableExists');

    if (!tableExists) {
      await DatabaseHelper.instance
          .createTable(db, PrescriptionMasterTable.tableName, PrescriptionMasterTable.tableSchema);
    }

    return await DatabaseHelper.instance.insert(data, tableName);
  }

  static Future<List<Map<String, dynamic>>> selectAll() async {
    return await DatabaseHelper.instance.selectAll(tableName);
  }

  static Future<int> update(Map<String, dynamic> data, String whereClause,
      List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance
        .update(tableName, data, whereClause, whereArgs);
  }

  static Future<bool> checkExistence(
      String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance
        .exists(tableName, whereClause, whereArgs);
  }

  static Future<Map<String, dynamic>?> getRecord(
      String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance
        .selectOne(tableName, whereClause, whereArgs);
  }

  static Future<List<Map<String, dynamic>>> fetchRecords(
      String whereClause, List<dynamic> whereArgs) async {
    return await DatabaseHelper.instance
        .fetchRecords(tableName, whereClause, whereArgs);
  }

  static Future<List<Map<String, dynamic>>> fetchRecordsByOrder(
      String whereClause, List<dynamic> whereArgs, String orderParam) async {
    return await DatabaseHelper.instance.fetchRecordsByOrder(
        PrescriptionMasterTable.tableName, whereClause, whereArgs, orderParam);
  }

  static Future<int?> getMaxIdWhere(
      String columnName, String whereClause, List<dynamic> whereArgs) async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.rawQuery(
      'SELECT MAX($columnName) as max_id FROM $tableName WHERE $whereClause',
      whereArgs,
    );
    if (result.isNotEmpty && result.first['max_id'] != null) {
      return result.first['max_id'] as int;
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> rawSelect(String query,
      [List<dynamic>? args]) async {
    final db = await DatabaseHelper.instance.database;
    return await db.rawQuery(query, args);
  }
}
