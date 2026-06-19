import 'package:flutter/foundation.dart';

import '../data/lifestyle_repository.dart';
import '../models/app_settings.dart';
import '../models/daily_log.dart';
import '../models/meal_entry.dart';
import '../models/water_entry.dart';
import '../services/date_keys.dart';
import '../services/food_coach.dart';
import '../services/health_score_service.dart';
import '../services/notification_service.dart';
import '../services/reminder_planner.dart';

class LifestyleController extends ChangeNotifier {
  LifestyleController({
    required LifestyleRepository repository,
    required NotificationService notificationService,
    DateTime Function()? now,
  }) : _repository = repository,
       _notificationService = notificationService,
       _now = now ?? DateTime.now {
    final today = dateKey(_now());
    todayLog = DailyLog.empty(today);
  }

  final LifestyleRepository _repository;
  final NotificationService _notificationService;
  final DateTime Function() _now;

  AppSettings settings = AppSettings.defaults();
  late DailyLog todayLog;
  List<MealEntry> todayMeals = const [];
  List<MealEntry> recentMeals = const [];
  List<DailyLog> weekLogs = const [];
  List<MealEntry> weekMeals = const [];
  List<String> insights = const [];
  bool isReady = false;
  bool isBusy = false;

  String get todayKey => dateKey(_now());

  HealthScoreBreakdown get todayBreakdown {
    return HealthScoreService.calculateBreakdown(
      log: todayLog,
      meals: todayMeals,
      settings: settings,
    );
  }

  String get latestSuggestion {
    if (todayMeals.isNotEmpty) {
      return todayMeals.last.advice;
    }
    if (insights.isNotEmpty) {
      return insights.first;
    }
    return 'Start by logging water, breakfast, sleep, and energy for today.';
  }

  Future<void> initialize() async {
    settings = await _repository.loadSettings();
    await refresh();
    isReady = true;
    notifyListeners();
    await _rescheduleReminders();
  }

  Future<void> refresh() async {
    final key = todayKey;
    final keys = recentDateKeys(_now(), 7);
    todayLog = await _repository.getDailyLog(key);
    todayMeals = await _repository.getMeals(key);
    recentMeals = await _repository.getRecentMeals();
    weekLogs = await _repository.getDailyLogs(keys);
    weekMeals = await _repository.getMealsForDates(keys);
    insights = FoodCoach.weeklyInsights(
      logs: weekLogs,
      meals: weekMeals,
      settings: settings,
    );
    final scored = _withScore(todayLog, todayMeals);
    if (scored.healthScore != todayLog.healthScore) {
      todayLog = scored;
      await _repository.saveDailyLog(todayLog);
    }
    notifyListeners();
  }

  Future<void> addWater(int amountMl) async {
    await _runBusy(() async {
      final now = _now();
      await _repository.addWaterEntry(
        WaterEntry(dateKey: todayKey, time: now, amountMl: amountMl),
      );
      final updated = todayLog.copyWith(
        waterTotalMl: todayLog.waterTotalMl + amountMl,
      );
      await _saveToday(updated);
      await _rescheduleReminders();
    });
  }

  Future<void> saveDailyDetails({required DailyLog log}) async {
    await _runBusy(() async {
      await _saveToday(log);
      await _rescheduleReminders();
    });
  }

  Future<MealEntry> addMeal(String rawText) async {
    late MealEntry saved;
    await _runBusy(() async {
      final now = _now();
      final analysis = FoodCoach.analyze(rawText, at: now);
      saved = await _repository.addMeal(
        MealEntry(
          dateKey: todayKey,
          time: now,
          mealType: analysis.mealType,
          rawText: rawText.trim(),
          tags: analysis.tags,
          heaviness: analysis.heaviness,
          advice: analysis.advice,
        ),
      );
      todayMeals = [...todayMeals, saved];
      await _saveToday(todayLog);
    });
    return saved;
  }

  Future<void> saveSettings(AppSettings nextSettings) async {
    await _runBusy(() async {
      settings = nextSettings;
      await _repository.saveSettings(settings);
      insights = FoodCoach.weeklyInsights(
        logs: weekLogs,
        meals: weekMeals,
        settings: settings,
      );
      await _saveToday(todayLog);
      await _rescheduleReminders();
    });
  }

  DailyLog _withScore(DailyLog log, List<MealEntry> meals) {
    final score = HealthScoreService.calculate(
      log: log,
      meals: meals,
      settings: settings,
    );
    return log.copyWith(healthScore: score);
  }

  Future<void> _saveToday(DailyLog log) async {
    todayLog = _withScore(log, todayMeals);
    await _repository.saveDailyLog(todayLog);
    await refresh();
  }

  Future<void> _rescheduleReminders() async {
    final reminders = ReminderPlanner.planForToday(
      now: _now(),
      settings: settings,
      waterTotalMl: todayLog.waterTotalMl,
    );
    if (reminders.isEmpty) {
      await _notificationService.cancelWaterReminders();
      return;
    }
    await _notificationService.scheduleWaterReminders(reminders);
  }

  Future<void> _runBusy(Future<void> Function() action) async {
    isBusy = true;
    notifyListeners();
    try {
      await action();
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }
}
