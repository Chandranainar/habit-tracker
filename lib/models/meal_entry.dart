import 'dart:convert';

class MealEntry {
  const MealEntry({
    required this.dateKey,
    required this.time,
    required this.mealType,
    required this.rawText,
    required this.tags,
    required this.heaviness,
    required this.advice,
    this.id,
  });

  final int? id;
  final String dateKey;
  final DateTime time;
  final String mealType;
  final String rawText;
  final List<String> tags;
  final int heaviness;
  final String advice;

  bool get isBreakfast => mealType == 'breakfast';
  bool get isDinner => mealType == 'dinner';
  bool get isHeavy => heaviness >= 2;

  MealEntry copyWith({
    int? id,
    String? dateKey,
    DateTime? time,
    String? mealType,
    String? rawText,
    List<String>? tags,
    int? heaviness,
    String? advice,
  }) {
    return MealEntry(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      time: time ?? this.time,
      mealType: mealType ?? this.mealType,
      rawText: rawText ?? this.rawText,
      tags: tags ?? this.tags,
      heaviness: heaviness ?? this.heaviness,
      advice: advice ?? this.advice,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'date_key': dateKey,
      'time_ms': time.millisecondsSinceEpoch,
      'meal_type': mealType,
      'raw_text': rawText,
      'tags_json': jsonEncode(tags),
      'heaviness': heaviness,
      'advice': advice,
    };
  }

  factory MealEntry.fromMap(Map<String, Object?> map) {
    final tagText = map['tags_json'] as String? ?? '[]';
    final tagData = jsonDecode(tagText);
    return MealEntry(
      id: map['id'] as int?,
      dateKey: map['date_key'] as String,
      time: DateTime.fromMillisecondsSinceEpoch(map['time_ms'] as int),
      mealType: map['meal_type'] as String? ?? 'snack',
      rawText: map['raw_text'] as String? ?? '',
      tags: tagData is List ? tagData.cast<String>() : const [],
      heaviness: map['heaviness'] as int? ?? 1,
      advice: map['advice'] as String? ?? '',
    );
  }
}
