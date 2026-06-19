import 'clock_time.dart';

class DailyLog {
  const DailyLog({
    required this.dateKey,
    required this.waterTotalMl,
    required this.exerciseMinutes,
    required this.studyMinutes,
    required this.healthScore,
    this.wakeTime,
    this.sleepTime,
    this.mood,
    this.energy,
  });

  factory DailyLog.empty(String dateKey) {
    return DailyLog(
      dateKey: dateKey,
      waterTotalMl: 0,
      exerciseMinutes: 0,
      studyMinutes: 0,
      healthScore: 0,
    );
  }

  final String dateKey;
  final ClockTime? wakeTime;
  final ClockTime? sleepTime;
  final int waterTotalMl;
  final int exerciseMinutes;
  final int studyMinutes;
  final int? mood;
  final int? energy;
  final int healthScore;

  DailyLog copyWith({
    String? dateKey,
    ClockTime? wakeTime,
    ClockTime? sleepTime,
    bool clearWakeTime = false,
    bool clearSleepTime = false,
    int? waterTotalMl,
    int? exerciseMinutes,
    int? studyMinutes,
    int? mood,
    int? energy,
    bool clearMood = false,
    bool clearEnergy = false,
    int? healthScore,
  }) {
    return DailyLog(
      dateKey: dateKey ?? this.dateKey,
      wakeTime: clearWakeTime ? null : wakeTime ?? this.wakeTime,
      sleepTime: clearSleepTime ? null : sleepTime ?? this.sleepTime,
      waterTotalMl: waterTotalMl ?? this.waterTotalMl,
      exerciseMinutes: exerciseMinutes ?? this.exerciseMinutes,
      studyMinutes: studyMinutes ?? this.studyMinutes,
      mood: clearMood ? null : mood ?? this.mood,
      energy: clearEnergy ? null : energy ?? this.energy,
      healthScore: healthScore ?? this.healthScore,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'date_key': dateKey,
      'wake_time': wakeTime?.toStorageString(),
      'sleep_time': sleepTime?.toStorageString(),
      'water_total_ml': waterTotalMl,
      'exercise_minutes': exerciseMinutes,
      'study_minutes': studyMinutes,
      'mood': mood,
      'energy': energy,
      'health_score': healthScore,
    };
  }

  factory DailyLog.fromMap(Map<String, Object?> map) {
    return DailyLog(
      dateKey: map['date_key'] as String,
      wakeTime: ClockTime.tryParse(map['wake_time'] as String?),
      sleepTime: ClockTime.tryParse(map['sleep_time'] as String?),
      waterTotalMl: map['water_total_ml'] as int? ?? 0,
      exerciseMinutes: map['exercise_minutes'] as int? ?? 0,
      studyMinutes: map['study_minutes'] as int? ?? 0,
      mood: map['mood'] as int?,
      energy: map['energy'] as int?,
      healthScore: map['health_score'] as int? ?? 0,
    );
  }
}
