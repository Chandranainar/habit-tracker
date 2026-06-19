import 'package:flutter_test/flutter_test.dart';
import 'package:lifestyle_coach/models/app_settings.dart';
import 'package:lifestyle_coach/models/daily_log.dart';
import 'package:lifestyle_coach/services/food_coach.dart';

void main() {
  test('detects heavy late parotta dinner', () {
    final result = FoodCoach.analyze(
      '3 parotta at night',
      at: DateTime(2026, 6, 18, 21),
    );

    expect(result.mealType, 'dinner');
    expect(result.tags, contains('parotta'));
    expect(result.heaviness, greaterThanOrEqualTo(2));
    expect(result.advice.toLowerCase(), contains('late-night'));
  });

  test('detects dosa dinner as heavier when quantity is two or more', () {
    final result = FoodCoach.analyze(
      '2 dosa for dinner',
      at: DateTime(2026, 6, 18, 20),
    );

    expect(result.mealType, 'dinner');
    expect(result.tags, contains('dosa'));
    expect(result.heaviness, 2);
    expect(result.advice, contains('Two or more dosa'));
  });

  test('warns that coffee alone is not breakfast', () {
    final result = FoodCoach.analyze(
      'coffee morning',
      at: DateTime(2026, 6, 18, 9),
    );

    expect(result.mealType, 'breakfast');
    expect(result.heaviness, 0);
    expect(result.advice.toLowerCase(), contains('not breakfast'));
  });

  test('reports skipped breakfast pattern over recent logs', () {
    final logs = List.generate(
      7,
      (index) =>
          DailyLog.empty('2026-06-${(12 + index).toString().padLeft(2, '0')}'),
    );

    final insights = FoodCoach.weeklyInsights(
      logs: logs,
      meals: const [],
      settings: AppSettings.defaults(),
    );

    expect(insights.first, contains('Breakfast was missed'));
  });
}
