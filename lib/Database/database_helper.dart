import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// Only create the database file if it does not exist
  Future<void> createDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'MedixcelConcierge.db');

    final dbFile = File(path);
    if (await dbFile.exists()) {
      print('Database already exists at $path');
      _database = await openDatabase(path); // Open existing database
    } else {
      print('Creating new database at $path');
      _database = await openDatabase(path, version: 1);
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    throw Exception("Database not initialized. Call createDatabase first.");
  }

  /// Method to create a table when needed
  Future<void> createTable(Database db, String tableName, String query) async {
    await db.execute(''' 
      CREATE TABLE IF NOT EXISTS $tableName (
        $query
      )
    ''');

    print('Table $tableName created with query: $query');

  }

  Future<void> close() async {

    final db = await database;
    await db.close();

  }

  /// Insert data into a specified table.
  Future<int> insert(Map<String, dynamic> data, String tableName) async {

    final db = await database;
    return await db.insert(tableName, data);

  }


  Future<void> addMissingColumnsFromSchema(
      Database db, String tableName, String tableSchema) async {
    // 1. Get existing column names from DB
    final tableInfo = await db.rawQuery('PRAGMA table_info($tableName);');
    final existingColumns =
    tableInfo.map((col) => col['name'] as String).toSet();

    // 2. Parse tableSchema to extract expected columns
    final expectedColumns = _parseTableSchema(tableSchema);

    // 3. Add missing columns
    for (final entry in expectedColumns.entries) {
      if (!existingColumns.contains(entry.key)) {
        await db.execute(
          'ALTER TABLE $tableName ADD COLUMN ${entry.key} ${entry.value};',
        );
      }
    }
  }


  static Map<String, String> _parseTableSchema(String schema) {
    final Map<String, String> columnMap = {};

    // Split by comma, then extract column name and type
    final lines = schema.split(',');
    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty) continue;

      final parts = line.split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        final columnName = parts[0];
        final columnType = parts.sublist(1).join(' ');
        columnMap[columnName] = columnType;
      }
    }

    return columnMap;
  }

  /// Retrieve all records from a specified table.
  Future<List<Map<String, dynamic>>> selectAll(String tableName) async {

    final db = await database;
    return await db.query(tableName);

  }

  /// Retrieve a single record from a specified table.
  Future<Map<String, dynamic>?> selectOne(String tableName, String whereClause, List<dynamic> whereArgs) async {

    final db = await database;
    final results = await db.query(
      tableName,
      where: whereClause,
      whereArgs: whereArgs,
      limit: 1, // Limit to 1 record
    );
    return results.isNotEmpty ? results.first : null; // Return the first result if it exists

  }

  /// Check if a table exists in the database.
  Future<bool> checkTableExists(String tableName) async {

    final db = await database;
    // Query sqlite_master to check if the table exists
    final result = await db.rawQuery('''
      SELECT name FROM sqlite_master WHERE type='table' AND name=?;
    ''', [tableName]);

    return result.isNotEmpty; // Return true if the table exists
  }

  Future<bool> exist(String tableName, List<dynamic> whereArgs) async {
    final db = await database;


    final results = await db.query(
      tableName,
      columns: ['1'], // Only select a single column to optimize performance
      whereArgs: whereArgs,
      limit: 1, // Limit to 1 result
    );
    return results.isNotEmpty; // Return true if there is at least one record



  }



  /// Check if a record exists in a specified table.
  Future<bool> exists(String tableName, String? whereClause, List<dynamic> whereArgs) async {
    final db = await database;

    // Perform the query with or without the WHERE condition based on whether it's null
    final results = await db.query(
      tableName,
      columns: ['1'], // Only select a single column to optimize performance
      where: whereClause, // Use whereClause directly (may be null)
      whereArgs: whereClause != null ? whereArgs : null, // Only pass whereArgs if whereClause is not null
      limit: 1, // Limit to 1 result
    );

    return results.isNotEmpty; // Return true if there is at least one record
  }

  /// Update records in a specified table.
  Future<int> update(String tableName, Map<String, dynamic> data, String whereClause, List<dynamic> whereArgs) async {
    final db = await database;
    return await db.update(
      tableName,
      data,
      where: whereClause,
      whereArgs: whereArgs,
    );
  }

  // Retrieve records based on a condition and print them to the console
  Future<List<Map<String, dynamic>>> fetchRecords(String tableName,String whereClause, List<dynamic> whereArgs) async {

    final db = await DatabaseHelper.instance.database;
    // Query the database with a WHERE condition
    return await db.query(
      tableName,
      where: whereClause,
      whereArgs:whereArgs,
    );
  }

  Future<List<Map<String, dynamic>>> fetchRecordsByOrder(
      String tableName, String whereClause, List<dynamic> whereArgs,String orderParam) async {

    final db = await DatabaseHelper.instance.database;
    // Query the database with a WHERE condition and ORDER BY isactive DESC (1 first)
    return await db.query(
      tableName,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy:orderParam , // This orders by isactive, with 1 coming first
    );
  }


}
