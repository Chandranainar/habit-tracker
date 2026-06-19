import 'clock_time.dart';

class AppSettings {
  const AppSettings({
    required this.wakeTime,
    required this.sleepTime,
    required this.waterTargetMl,
    required this.reminderIntervalMinutes,
    required this.reminderEndTime,
    required this.exerciseGoalMinutes,
    required this.studyGoalMinutes,
    required this.remindersEnabled,
  });

  factory AppSettings.defaults() {
    return const AppSettings(
      wakeTime: ClockTime.wakeDefault,
      sleepTime: ClockTime.sleepDefault,
      waterTargetMl: 2500,
      reminderIntervalMinutes: 90,
      reminderEndTime: ClockTime.reminderEndDefault,
      exerciseGoalMinutes: 30,
      studyGoalMinutes: 120,
      remindersEnabled: true,
    );
  }

  final ClockTime wakeTime;
  final ClockTime sleepTime;
  final int waterTargetMl;
  final int reminderIntervalMinutes;
  final ClockTime reminderEndTime;
  final int exerciseGoalMinutes;
  final int studyGoalMinutes;
  final bool remindersEnabled;

  AppSettings copyWith({
    ClockTime? wakeTime,
    ClockTime? sleepTime,
    int? waterTargetMl,
    int? reminderIntervalMinutes,
    ClockTime? reminderEndTime,
    int? exerciseGoalMinutes,
    int? studyGoalMinutes,
    bool? remindersEnabled,
  }) {
    return AppSettings(
      wakeTime: wakeTime ?? this.wakeTime,
      sleepTime: sleepTime ?? this.sleepTime,
      waterTargetMl: waterTargetMl ?? this.waterTargetMl,
      reminderIntervalMinutes:
          reminderIntervalMinutes ?? this.reminderIntervalMinutes,
      reminderEndTime: reminderEndTime ?? this.reminderEndTime,
      exerciseGoalMinutes: exerciseGoalMinutes ?? this.exerciseGoalMinutes,
      studyGoalMinutes: studyGoalMinutes ?? this.studyGoalMinutes,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': 1,
      'wake_time': wakeTime.toStorageString(),
      'sleep_time': sleepTime.toStorageString(),
      'water_target_ml': waterTargetMl,
      'reminder_interval_minutes': reminderIntervalMinutes,
      'reminder_end_time': reminderEndTime.toStorageString(),
      'exercise_goal_minutes': exerciseGoalMinutes,
      'study_goal_minutes': studyGoalMinutes,
      'reminders_enabled': remindersEnabled ? 1 : 0,
    };
  }

  factory AppSettings.fromMap(Map<String, Object?> map) {
    return AppSettings(
      wakeTime:
          ClockTime.tryParse(map['wake_time'] as String?) ??
          ClockTime.wakeDefault,
      sleepTime:
          ClockTime.tryParse(map['sleep_time'] as String?) ??
          ClockTime.sleepDefault,
      waterTargetMl: map['water_target_ml'] as int? ?? 2500,
      reminderIntervalMinutes: map['reminder_interval_minutes'] as int? ?? 90,
      reminderEndTime:
          ClockTime.tryParse(map['reminder_end_time'] as String?) ??
          ClockTime.reminderEndDefault,
      exerciseGoalMinutes: map['exercise_goal_minutes'] as int? ?? 30,
      studyGoalMinutes: map['study_goal_minutes'] as int? ?? 120,
      remindersEnabled: (map['reminders_enabled'] as int? ?? 1) == 1,
    );
  }
}
