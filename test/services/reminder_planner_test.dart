import 'package:flutter_test/flutter_test.dart';
import 'package:lifestyle_coach/models/app_settings.dart';
import 'package:lifestyle_coach/models/clock_time.dart';
import 'package:lifestyle_coach/services/reminder_planner.dart';

void main() {
  test('plans reminders only between wake time and 10 PM', () {
    final settings = AppSettings.defaults().copyWith(
      wakeTime: const ClockTime(9, 0),
      reminderEndTime: const ClockTime(22, 0),
      reminderIntervalMinutes: 90,
    );

    final reminders = ReminderPlanner.planForToday(
      now: DateTime(2026, 6, 18, 6),
      settings: settings,
      waterTotalMl: 0,
    );

    expect(reminders, isNotEmpty);
    expect(reminders.first.time.hour, 9);
    expect(reminders.every((item) => item.time.hour >= 9), isTrue);
    expect(
      reminders.every(
        (item) =>
            item.time.hour < 22 ||
            (item.time.hour == 22 && item.time.minute == 0),
      ),
      isTrue,
    );
  });

  test('does not schedule after active window', () {
    final reminders = ReminderPlanner.planForToday(
      now: DateTime(2026, 6, 18, 21, 30),
      settings: AppSettings.defaults(),
      waterTotalMl: 0,
    );

    expect(reminders, isEmpty);
  });

  test('cancels planning when water target is reached', () {
    final reminders = ReminderPlanner.planForToday(
      now: DateTime(2026, 6, 18, 12),
      settings: AppSettings.defaults(),
      waterTotalMl: 2500,
    );

    expect(reminders, isEmpty);
  });
}
