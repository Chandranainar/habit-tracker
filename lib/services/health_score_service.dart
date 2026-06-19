import '../models/app_settings.dart';
import '../models/clock_time.dart';
import '../models/daily_log.dart';
import '../models/meal_entry.dart';

class HealthScoreBreakdown {
  const HealthScoreBreakdown({
    required this.sleep,
    required this.meals,
    required this.hydration,
    required this.exercise,
    required this.study,
    required this.checkIn,
  });

  final int sleep;
  final int meals;
  final int hydration;
  final int exercise;
  final int study;
  final int checkIn;

  int get total => sleep + meals + hydration + exercise + study + checkIn;
}

class HealthScoreService {
  static HealthScoreBreakdown calculateBreakdown({
    required DailyLog log,
    required List<MealEntry> meals,
    required AppSettings settings,
  }) {
    return HealthScoreBreakdown(
      sleep: _sleepPoints(log.wakeTime, log.sleepTime),
      meals: _mealPoints(meals),
      hydration: _ratioPoints(log.waterTotalMl, settings.waterTargetMl, 20),
      exercise: _ratioPoints(
        log.exerciseMinutes,
        settings.exerciseGoalMinutes,
        15,
      ),
      study: _ratioPoints(log.studyMinutes, settings.studyGoalMinutes, 10),
      checkIn: _checkInPoints(log),
    );
  }

  static int calculate({
    required DailyLog log,
    required List<MealEntry> meals,
    required AppSettings settings,
  }) {
    return calculateBreakdown(
      log: log,
      meals: meals,
      settings: settings,
    ).total.clamp(0, 100);
  }

  static int _sleepPoints(ClockTime? wakeTime, ClockTime? sleepTime) {
    if (wakeTime == null || sleepTime == null) {
      return 0;
    }

    var durationMinutes =
        wakeTime.minutesSinceMidnight - sleepTime.minutesSinceMidnight;
    if (durationMinutes <= 0) {
      durationMinutes += 24 * 60;
    }
    final durationHours = durationMinutes / 60;

    var points = 0;
    if (durationHours >= 7 && durationHours <= 9) {
      points += 14;
    } else if (durationHours >= 6 && durationHours < 10) {
      points += 10;
    } else if (durationHours >= 5 && durationHours < 11) {
      points += 6;
    } else {
      points += 2;
    }

    if (sleepTime.hour >= 20 &&
        sleepTime.minutesSinceMidnight <= 23 * 60 + 30) {
      points += 6;
    } else if (sleepTime.hour == 0 && sleepTime.minute <= 30) {
      points += 3;
    } else {
      points += 1;
    }
    return points.clamp(0, 20);
  }

  static int _mealPoints(List<MealEntry> meals) {
    var points = 0;
    final hasBreakfast = meals.any((meal) => meal.mealType == 'breakfast');
    final hasLunch = meals.any((meal) => meal.mealType == 'lunch');
    final dinners = meals.where((meal) => meal.mealType == 'dinner').toList();

    if (hasBreakfast) {
      points += 10;
    }
    if (hasLunch) {
      points += 5;
    }
    if (dinners.isNotEmpty) {
      points += 5;
      final hasLightDinner = dinners.any((meal) {
        return !meal.isHeavy && meal.time.hour < 22;
      });
      if (hasLightDinner) {
        points += 5;
      }
    }
    return points.clamp(0, 25);
  }

  static int _ratioPoints(int value, int target, int maxPoints) {
    if (target <= 0 || value <= 0) {
      return 0;
    }
    return ((value / target) * maxPoints).round().clamp(0, maxPoints);
  }

  static int _checkInPoints(DailyLog log) {
    var points = 0;
    if (log.mood != null) {
      points += 5;
    }
    if (log.energy != null) {
      points += 5;
    }
    return points;
  }
}
