import '../models/app_settings.dart';

class ScheduledReminder {
  const ScheduledReminder({required this.id, required this.time});

  final int id;
  final DateTime time;
}

class ReminderPlanner {
  static const firstWaterReminderId = 1000;
  static const maxWaterReminders = 80;

  static List<ScheduledReminder> planForToday({
    required DateTime now,
    required AppSettings settings,
    required int waterTotalMl,
  }) {
    if (!settings.remindersEnabled ||
        waterTotalMl >= settings.waterTargetMl ||
        settings.reminderIntervalMinutes <= 0) {
      return const [];
    }

    final wake = settings.wakeTime.atDate(now);
    final end = settings.reminderEndTime.atDate(now);
    if (!wake.isBefore(end) || now.isAfter(end)) {
      return const [];
    }

    var next =
        now.isBefore(wake)
            ? wake
            : now.add(Duration(minutes: settings.reminderIntervalMinutes));
    if (next.isBefore(wake)) {
      next = wake;
    }

    final reminders = <ScheduledReminder>[];
    var index = 0;
    while (!next.isAfter(end) && index < maxWaterReminders) {
      reminders.add(
        ScheduledReminder(id: firstWaterReminderId + index, time: next),
      );
      next = next.add(Duration(minutes: settings.reminderIntervalMinutes));
      index++;
    }
    return reminders;
  }
}
