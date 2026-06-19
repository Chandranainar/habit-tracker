import '../models/app_settings.dart';
import '../models/daily_log.dart';
import '../models/meal_entry.dart';

class FoodAnalysis {
  const FoodAnalysis({
    required this.mealType,
    required this.tags,
    required this.heaviness,
    required this.advice,
  });

  final String mealType;
  final List<String> tags;
  final int heaviness;
  final String advice;
}

class FoodCoach {
  static const _heavyFoods = {
    'parotta',
    'paratha',
    'biryani',
    'fried rice',
    'noodles',
    'burger',
    'pizza',
    'poori',
    'puri',
    'samosa',
    'chips',
    'shawarma',
  };

  static const _normalFoods = {
    'dosa',
    'rice',
    'chapati',
    'roti',
    'pongal',
    'sambar',
    'curd rice',
  };

  static const _lightFoods = {
    'idli',
    'upma',
    'oats',
    'fruit',
    'banana',
    'egg',
    'salad',
    'dal',
    'vegetable',
    'veg',
    'sprouts',
  };

  static const _caffeine = {'coffee', 'tea', 'chai'};

  static FoodAnalysis analyze(String entry, {DateTime? at}) {
    final time = at ?? DateTime.now();
    final text = entry.trim().toLowerCase();
    if (text.isEmpty) {
      return const FoodAnalysis(
        mealType: 'snack',
        tags: [],
        heaviness: 0,
        advice: 'Add a food item so I can give a useful suggestion.',
      );
    }

    final tags = <String>{};
    for (final food in [..._heavyFoods, ..._normalFoods, ..._lightFoods]) {
      if (text.contains(food)) {
        tags.add(food);
      }
    }
    for (final drink in _caffeine) {
      if (text.contains(drink)) {
        tags.add(drink);
      }
    }
    if (text.contains('fried') || text.contains('oil')) {
      tags.add('oily');
    }
    if (text.contains('night') || text.contains('late')) {
      tags.add('late');
    }

    final quantity = _firstQuantity(text);
    final mealType = _inferMealType(text, time);
    var heaviness = _inferHeaviness(text, quantity);

    if (mealType == 'dinner' && text.contains('dosa') && quantity >= 2) {
      heaviness = heaviness < 2 ? 2 : heaviness;
    }
    if (_caffeine.any(text.contains) && tags.length == 1) {
      heaviness = 0;
    }

    return FoodAnalysis(
      mealType: mealType,
      tags: tags.toList()..sort(),
      heaviness: heaviness,
      advice: _buildAdvice(text, mealType, tags, heaviness, quantity),
    );
  }

  static List<String> weeklyInsights({
    required List<DailyLog> logs,
    required List<MealEntry> meals,
    required AppSettings settings,
  }) {
    final insights = <String>[];
    final mealsByDate = <String, List<MealEntry>>{};
    for (final meal in meals) {
      mealsByDate.putIfAbsent(meal.dateKey, () => []).add(meal);
    }

    var skippedBreakfast = 0;
    var heavyDinner = 0;
    var lowWater = 0;
    var lateSleep = 0;
    var exerciseMissed = 0;

    for (final log in logs) {
      final dayMeals = mealsByDate[log.dateKey] ?? const <MealEntry>[];
      if (!dayMeals.any((meal) => meal.mealType == 'breakfast')) {
        skippedBreakfast++;
      }
      if (dayMeals.any((meal) => meal.mealType == 'dinner' && meal.isHeavy)) {
        heavyDinner++;
      }
      if (log.waterTotalMl < settings.waterTargetMl) {
        lowWater++;
      }
      final sleep = log.sleepTime;
      if (sleep != null && sleep.hour < 4) {
        lateSleep++;
      }
      if (log.exerciseMinutes < settings.exerciseGoalMinutes) {
        exerciseMissed++;
      }
    }

    if (skippedBreakfast >= 3) {
      insights.add(
        'Breakfast was missed on $skippedBreakfast recent days. Try a small option like idli, egg, fruit, or upma before coffee.',
      );
    }
    if (heavyDinner >= 3) {
      insights.add(
        'Heavy dinners appeared $heavyDinner times. Keep parotta, fried rice, and biryani occasional at night, and choose idli, dosa with sambar, or curd rice more often.',
      );
    }
    if (lowWater >= 3) {
      insights.add(
        'Water target was missed on $lowWater days. Use the reminder window and finish one bottle before lunch.',
      );
    }
    if (lateSleep >= 3) {
      insights.add(
        'Sleep was after midnight on $lateSleep days. Move bedtime earlier by 15 minutes for the next few nights.',
      );
    }
    if (exerciseMissed >= 4) {
      insights.add(
        'Exercise was low on $exerciseMissed days. Even a 10-minute walk counts as a restart.',
      );
    }

    if (insights.isEmpty) {
      insights.add(
        'Your recent routine has no strong warning pattern. Keep logging honestly and maintain steady sleep, water, and meal timing.',
      );
    }
    return insights;
  }

  static int _firstQuantity(String text) {
    final match = RegExp(r'\b(\d+)\b').firstMatch(text);
    return match == null ? 1 : int.parse(match.group(1)!);
  }

  static String _inferMealType(String text, DateTime time) {
    if (text.contains('breakfast') ||
        text.contains('morning') ||
        text.contains('tiffin')) {
      return 'breakfast';
    }
    if (text.contains('lunch') || text.contains('afternoon')) {
      return 'lunch';
    }
    if (text.contains('dinner') || text.contains('night')) {
      return 'dinner';
    }
    if (text.contains('snack') || text.contains('evening')) {
      return 'snack';
    }
    if (time.hour < 11) {
      return 'breakfast';
    }
    if (time.hour < 16) {
      return 'lunch';
    }
    if (time.hour < 19) {
      return 'snack';
    }
    return 'dinner';
  }

  static int _inferHeaviness(String text, int quantity) {
    var heaviness = 1;
    if (_lightFoods.any(text.contains)) {
      heaviness = 0;
    }
    if (_normalFoods.any(text.contains)) {
      heaviness = heaviness < 1 ? 1 : heaviness;
    }
    if (_heavyFoods.any(text.contains)) {
      heaviness = 2;
    }
    if (text.contains('fried') || text.contains('oil')) {
      heaviness++;
    }
    if (quantity >= 3) {
      heaviness = heaviness < 2 ? 2 : heaviness;
    }
    if (quantity >= 4) {
      heaviness = 3;
    }
    return heaviness.clamp(0, 3);
  }

  static String _buildAdvice(
    String text,
    String mealType,
    Set<String> tags,
    int heaviness,
    int quantity,
  ) {
    if (mealType == 'breakfast' && _caffeine.any(text.contains)) {
      return 'Coffee or tea alone is not breakfast. Add something small like idli, egg, banana, oats, or upma.';
    }
    if (tags.contains('parotta')) {
      return 'Parotta is fine occasionally, but avoid making it a late-night habit. Balance the next meal with protein, vegetables, and water.';
    }
    if (text.contains('dosa') && mealType == 'dinner' && quantity >= 2) {
      return 'Two or more dosa at night can feel heavy. Keep dinner earlier and add sambar or chutney instead of extra oil.';
    }
    if (mealType == 'dinner' && heaviness >= 2) {
      return 'This is heavy for dinner. Next time, reduce the quantity and choose a lighter meal like idli, dosa with sambar, curd rice, or vegetables.';
    }
    if (heaviness >= 2) {
      return 'This meal is on the heavier side. Keep the next meal lighter and drink water before adding snacks.';
    }
    if (_lightFoods.any(text.contains)) {
      return 'Good light choice. Add enough water and keep the next meal on time.';
    }
    return 'Logged. Try to keep breakfast, lunch, and dinner at regular times, with water between meals.';
  }
}
