import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/azkar_models.dart';

class DbProvider {
  static Database? _database;
  static final DbProvider db = DbProvider._();

  DbProvider._();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, "MuslimAzkar.db");

    return await openDatabase(
      path,
      version: 1,
      onOpen: (db) {},
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE Categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            icon TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE AzkarItems (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category_id INTEGER,
            title TEXT,
            text TEXT,
            reference TEXT,
            target_count INTEGER,
            order_index INTEGER,
            notes TEXT,
            FOREIGN KEY (category_id) REFERENCES Categories (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE CustomAzkar (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            text TEXT,
            target_count INTEGER,
            notes TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE DailyStats (
            date TEXT PRIMARY KEY,
            total_repetitions INTEGER,
            completed_sessions INTEGER
          )
        ''');
        
        await db.execute('''
          CREATE TABLE TasbeehHistory (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            count INTEGER,
            timestamp TEXT
          )
        ''');
      },
    );
  }

  // Categories
  Future<List<AzkarCategory>> getAllCategories() async {
    final db = await database;
    final res = await db.query('Categories');
    return res.isNotEmpty ? res.map((c) => AzkarCategory.fromMap(c)).toList() : [];
  }

  // Azkar Items
  Future<List<ZikrItem>> getAzkarByCategoryId(int categoryId) async {
    final db = await database;
    final res = await db.query('AzkarItems', where: 'category_id = ?', whereArgs: [categoryId], orderBy: 'order_index ASC');
    return res.isNotEmpty ? res.map((c) => ZikrItem.fromMap(c)).toList() : [];
  }

  // Custom Azkar
  Future<int> insertCustomZikr(CustomZikr zikr) async {
    final db = await database;
    return await db.insert('CustomAzkar', zikr.toMap());
  }

  Future<List<CustomZikr>> getAllCustomAzkar() async {
    final db = await database;
    final res = await db.query('CustomAzkar');
    return res.isNotEmpty ? res.map((c) => CustomZikr.fromMap(c)).toList() : [];
  }

  // Daily Stats
  Future<DailyStats?> getDailyStats(String date) async {
    final db = await database;
    final res = await db.query('DailyStats', where: 'date = ?', whereArgs: [date]);
    return res.isNotEmpty ? DailyStats.fromMap(res.first) : null;
  }

  Future<void> updateDailyStats(String date, int reps, int sessions) async {
    final db = await database;
    final existing = await getDailyStats(date);
    if (existing != null) {
      await db.update(
        'DailyStats',
        {
          'total_repetitions': existing.totalRepetitions + reps,
          'completed_sessions': existing.completedSessions + sessions,
        },
        where: 'date = ?',
        whereArgs: [date],
      );
    } else {
      await db.insert('DailyStats', {
        'date': date,
        'total_repetitions': reps,
        'completed_sessions': sessions,
      });
    }
  }
}
