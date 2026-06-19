import '../models/app_settings.dart';
import '../models/daily_log.dart';
import '../models/meal_entry.dart';
import '../models/water_entry.dart';

abstract class LifestyleRepository {
  Future<AppSettings> loadSettings();

  Future<void> saveSettings(AppSettings settings);

  Future<DailyLog> getDailyLog(String dateKey);

  Future<List<DailyLog>> getDailyLogs(List<String> dateKeys);

  Future<void> saveDailyLog(DailyLog log);

  Future<WaterEntry> addWaterEntry(WaterEntry entry);

  Future<List<WaterEntry>> getWaterEntries(String dateKey);

  Future<MealEntry> addMeal(MealEntry meal);

  Future<List<MealEntry>> getMeals(String dateKey);

  Future<List<MealEntry>> getMealsForDates(List<String> dateKeys);

  Future<List<MealEntry>> getRecentMeals({int limit = 20});
}
