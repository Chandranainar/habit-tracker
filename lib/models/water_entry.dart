class WaterEntry {
  const WaterEntry({
    required this.dateKey,
    required this.time,
    required this.amountMl,
    this.id,
  });

  final int? id;
  final String dateKey;
  final DateTime time;
  final int amountMl;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'date_key': dateKey,
      'time_ms': time.millisecondsSinceEpoch,
      'amount_ml': amountMl,
    };
  }

  factory WaterEntry.fromMap(Map<String, Object?> map) {
    return WaterEntry(
      id: map['id'] as int?,
      dateKey: map['date_key'] as String,
      time: DateTime.fromMillisecondsSinceEpoch(map['time_ms'] as int),
      amountMl: map['amount_ml'] as int? ?? 0,
    );
  }
}
