import 'package:flutter_test/flutter_test.dart';
import 'package:lifestyle_coach/models/app_settings.dart';
import 'package:lifestyle_coach/models/clock_time.dart';
import 'package:lifestyle_coach/models/daily_log.dart';
import 'package:lifestyle_coach/models/meal_entry.dart';
import 'package:lifestyle_coach/services/health_score_service.dart';

void main() {
  final settings = AppSettings.defaults();

  test('calculates a perfect score for a balanced routine', () {
    final log = DailyLog(
      dateKey: '2026-06-18',
      wakeTime: const ClockTime(7, 0),
      sleepTime: const ClockTime(23, 0),
      waterTotalMl: 2500,
      exerciseMinutes: 30,
      studyMinutes: 120,
      mood: 4,
      energy: 4,
      healthScore: 0,
    );

    final score = HealthScoreService.calculate(
      log: log,
      meals: [
        _meal('idli breakfast', 'breakfast', 8, 0),
        _meal('rice lunch', 'lunch', 13, 1),
        _meal('idli dinner', 'dinner', 19, 0),
      ],
      settings: settings,
    );

    expect(score, 100);
  });

  test('keeps an irregular day low without meals or check-ins', () {
    final log = DailyLog(
      dateKey: '2026-06-18',
      wakeTime: const ClockTime(9, 30),
      sleepTime: const ClockTime(2, 0),
      waterTotalMl: 300,
      exerciseMinutes: 0,
      studyMinutes: 0,
      healthScore: 0,
    );

    final score = HealthScoreService.calculate(
      log: log,
      meals: const [],
      settings: settings,
    );

    expect(score, lessThan(25));
  });

  test('gives partial credit for an average routine', () {
    final log = DailyLog(
      dateKey: '2026-06-18',
      wakeTime: const ClockTime(8, 30),
      sleepTime: const ClockTime(0, 30),
      waterTotalMl: 1400,
      exerciseMinutes: 15,
      studyMinutes: 60,
      mood: 3,
      healthScore: 0,
    );

    final score = HealthScoreService.calculate(
      log: log,
      meals: [
        _meal('rice lunch', 'lunch', 13, 1),
        _meal('dosa dinner', 'dinner', 20, 1),
      ],
      settings: settings,
    );

    expect(score, inInclusiveRange(45, 75));
  });
}

MealEntry _meal(String text, String type, int hour, int heaviness) {
  return MealEntry(
    dateKey: '2026-06-18',
    time: DateTime(2026, 6, 18, hour),
    mealType: type,
    rawText: text,
    tags: const [],
    heaviness: heaviness,
    advice: '',
  );
}
