import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import '../models/daily_log.dart';
import '../models/meal_entry.dart';
import '../models/water_entry.dart';
import 'lifestyle_repository.dart';

class SQLiteLifestyleRepository implements LifestyleRepository {
  Database? _database;

  Future<Database> get _db async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }
    final dbPath = path.join(await getDatabasesPath(), 'lifestyle_coach.db');
    final opened = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE settings (
            id INTEGER PRIMARY KEY,
            wake_time TEXT NOT NULL,
            sleep_time TEXT NOT NULL,
            water_target_ml INTEGER NOT NULL,
            reminder_interval_minutes INTEGER NOT NULL,
            reminder_end_time TEXT NOT NULL,
            exercise_goal_minutes INTEGER NOT NULL,
            study_goal_minutes INTEGER NOT NULL,
            reminders_enabled INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE daily_logs (
            date_key TEXT PRIMARY KEY,
            wake_time TEXT,
            sleep_time TEXT,
            water_total_ml INTEGER NOT NULL,
            exercise_minutes INTEGER NOT NULL,
            study_minutes INTEGER NOT NULL,
            mood INTEGER,
            energy INTEGER,
            health_score INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE meals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date_key TEXT NOT NULL,
            time_ms INTEGER NOT NULL,
            meal_type TEXT NOT NULL,
            raw_text TEXT NOT NULL,
            tags_json TEXT NOT NULL,
            heaviness INTEGER NOT NULL,
            advice TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE water_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date_key TEXT NOT NULL,
            time_ms INTEGER NOT NULL,
            amount_ml INTEGER NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX meals_date_idx ON meals(date_key, time_ms)',
        );
        await db.execute(
          'CREATE INDEX water_entries_date_idx ON water_entries(date_key, time_ms)',
        );
      },
    );
    _database = opened;
    return opened;
  }

  @override
  Future<AppSettings> loadSettings() async {
    final db = await _db;
    final rows = await db.query('settings', where: 'id = ?', whereArgs: [1]);
    if (rows.isEmpty) {
      final defaults = AppSettings.defaults();
      await saveSettings(defaults);
      return defaults;
    }
    return AppSettings.fromMap(rows.first);
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final db = await _db;
    await db.insert(
      'settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<DailyLog> getDailyLog(String dateKey) async {
    final db = await _db;
    final rows = await db.query(
      'daily_logs',
      where: 'date_key = ?',
      whereArgs: [dateKey],
    );
    if (rows.isEmpty) {
      return DailyLog.empty(dateKey);
    }
    return DailyLog.fromMap(rows.first);
  }

  @override
  Future<List<DailyLog>> getDailyLogs(List<String> dateKeys) async {
    if (dateKeys.isEmpty) {
      return const [];
    }
    final db = await _db;
    final placeholders = List.filled(dateKeys.length, '?').join(',');
    final rows = await db.query(
      'daily_logs',
      where: 'date_key IN ($placeholders)',
      whereArgs: dateKeys,
      orderBy: 'date_key ASC',
    );
    final byDate = {
      for (final row in rows) row['date_key'] as String: DailyLog.fromMap(row),
    };
    return [for (final key in dateKeys) byDate[key] ?? DailyLog.empty(key)];
  }

  @override
  Future<void> saveDailyLog(DailyLog log) async {
    final db = await _db;
    await db.insert(
      'daily_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<WaterEntry> addWaterEntry(WaterEntry entry) async {
    final db = await _db;
    final id = await db.insert('water_entries', entry.toMap());
    return WaterEntry(
      id: id,
      dateKey: entry.dateKey,
      time: entry.time,
      amountMl: entry.amountMl,
    );
  }

  @override
  Future<List<WaterEntry>> getWaterEntries(String dateKey) async {
    final db = await _db;
    final rows = await db.query(
      'water_entries',
      where: 'date_key = ?',
      whereArgs: [dateKey],
      orderBy: 'time_ms ASC',
    );
    return rows.map(WaterEntry.fromMap).toList();
  }

  @override
  Future<MealEntry> addMeal(MealEntry meal) async {
    final db = await _db;
    final id = await db.insert('meals', meal.toMap());
    return meal.copyWith(id: id);
  }

  @override
  Future<List<MealEntry>> getMeals(String dateKey) async {
    final db = await _db;
    final rows = await db.query(
      'meals',
      where: 'date_key = ?',
      whereArgs: [dateKey],
      orderBy: 'time_ms ASC',
    );
    return rows.map(MealEntry.fromMap).toList();
  }

  @override
  Future<List<MealEntry>> getMealsForDates(List<String> dateKeys) async {
    if (dateKeys.isEmpty) {
      return const [];
    }
    final db = await _db;
    final placeholders = List.filled(dateKeys.length, '?').join(',');
    final rows = await db.query(
      'meals',
      where: 'date_key IN ($placeholders)',
      whereArgs: dateKeys,
      orderBy: 'time_ms ASC',
    );
    return rows.map(MealEntry.fromMap).toList();
  }

  @override
  Future<List<MealEntry>> getRecentMeals({int limit = 20}) async {
    final db = await _db;
    final rows = await db.query('meals', orderBy: 'time_ms DESC', limit: limit);
    return rows.map(MealEntry.fromMap).toList();
  }
}
