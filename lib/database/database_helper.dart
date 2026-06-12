import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/bmi_entry.dart';
import '../models/user_goal.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fitnova.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bmi_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        weight REAL NOT NULL,
        height REAL NOT NULL,
        bmi REAL NOT NULL,
        category TEXT NOT NULL,
        age INTEGER NOT NULL,
        gender TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE user_goals (
        id INTEGER PRIMARY KEY,
        targetWeight REAL NOT NULL,
        targetBmi REAL NOT NULL
      )
    ''');
  }

  // --- BMI Entries CRUD ---

  Future<int> insertBmiEntry(BmiEntry entry) async {
    final db = await instance.database;
    return await db.insert('bmi_entries', entry.toMap());
  }

  Future<List<BmiEntry>> getBmiEntries() async {
    final db = await instance.database;
    final result = await db.query('bmi_entries', orderBy: 'date DESC');
    return result.map((json) => BmiEntry.fromMap(json)).toList();
  }

  Future<int> updateBmiEntry(BmiEntry entry) async {
    final db = await instance.database;
    return await db.update(
      'bmi_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<int> deleteBmiEntry(int id) async {
    final db = await instance.database;
    return await db.delete(
      'bmi_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- User Goal CRUD ---

  Future<int> saveGoal(UserGoal goal) async {
    final db = await instance.database;
    return await db.insert(
      'user_goals',
      {
        'id': 1,
        'targetWeight': goal.targetWeight,
        'targetBmi': goal.targetBmi,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserGoal?> getGoal() async {
    final db = await instance.database;
    final maps = await db.query(
      'user_goals',
      where: 'id = 1',
    );
    if (maps.isNotEmpty) {
      return UserGoal.fromMap(maps.first);
    }
    return null;
  }

  // --- Reset All Data ---

  Future<void> resetAllData() async {
    final db = await instance.database;
    await db.delete('bmi_entries');
    await db.delete('user_goals');
  }

  Future<void> clearHistory() async {
    final db = await instance.database;
    await db.delete('bmi_entries');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
