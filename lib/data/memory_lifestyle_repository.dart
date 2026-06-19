import '../models/app_settings.dart';
import '../models/daily_log.dart';
import '../models/meal_entry.dart';
import '../models/water_entry.dart';
import 'lifestyle_repository.dart';

class MemoryLifestyleRepository implements LifestyleRepository {
  AppSettings _settings = AppSettings.defaults();
  final Map<String, DailyLog> _logs = {};
  final Map<String, List<MealEntry>> _meals = {};
  final Map<String, List<WaterEntry>> _waterEntries = {};
  var _mealId = 1;
  var _waterId = 1;

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<DailyLog> getDailyLog(String dateKey) async {
    return _logs[dateKey] ?? DailyLog.empty(dateKey);
  }

  @override
  Future<List<DailyLog>> getDailyLogs(List<String> dateKeys) async {
    return [for (final key in dateKeys) _logs[key] ?? DailyLog.empty(key)];
  }

  @override
  Future<void> saveDailyLog(DailyLog log) async {
    _logs[log.dateKey] = log;
  }

  @override
  Future<WaterEntry> addWaterEntry(WaterEntry entry) async {
    final saved = WaterEntry(
      id: _waterId++,
      dateKey: entry.dateKey,
      time: entry.time,
      amountMl: entry.amountMl,
    );
    _waterEntries.putIfAbsent(entry.dateKey, () => []).add(saved);
    return saved;
  }

  @override
  Future<List<WaterEntry>> getWaterEntries(String dateKey) async {
    return List.unmodifiable(_waterEntries[dateKey] ?? const []);
  }

  @override
  Future<MealEntry> addMeal(MealEntry meal) async {
    final saved = meal.copyWith(id: _mealId++);
    _meals.putIfAbsent(meal.dateKey, () => []).add(saved);
    return saved;
  }

  @override
  Future<List<MealEntry>> getMeals(String dateKey) async {
    return List.unmodifiable(_meals[dateKey] ?? const []);
  }

  @override
  Future<List<MealEntry>> getMealsForDates(List<String> dateKeys) async {
    return [for (final key in dateKeys) ...(_meals[key] ?? const <MealEntry>[])]
      ..sort((a, b) => a.time.compareTo(b.time));
  }

  @override
  Future<List<MealEntry>> getRecentMeals({int limit = 20}) async {
    final meals =
        _meals.values.expand((items) => items).toList()
          ..sort((a, b) => b.time.compareTo(a.time));
    return meals.take(limit).toList();
  }
}
