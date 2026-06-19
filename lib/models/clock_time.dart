class ClockTime implements Comparable<ClockTime> {
  const ClockTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  final int hour;
  final int minute;

  static const wakeDefault = ClockTime(8, 0);
  static const sleepDefault = ClockTime(23, 0);
  static const reminderEndDefault = ClockTime(22, 0);

  int get minutesSinceMidnight => hour * 60 + minute;

  DateTime atDate(DateTime date) {
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  String toStorageString() {
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  String formatLabel() {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  ClockTime copyWith({int? hour, int? minute}) {
    return ClockTime(hour ?? this.hour, minute ?? this.minute);
  }

  static ClockTime fromDateTime(DateTime time) {
    return ClockTime(time.hour, time.minute);
  }

  factory ClockTime.parse(String value) {
    final parts = value.split(':');
    if (parts.length != 2) {
      throw FormatException('Expected HH:mm time', value);
    }
    return ClockTime(int.parse(parts[0]), int.parse(parts[1]));
  }

  static ClockTime? tryParse(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    try {
      return ClockTime.parse(value);
    } on FormatException {
      return null;
    }
  }

  @override
  int compareTo(ClockTime other) {
    return minutesSinceMidnight.compareTo(other.minutesSinceMidnight);
  }

  @override
  bool operator ==(Object other) {
    return other is ClockTime && other.hour == hour && other.minute == minute;
  }

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => toStorageString();
}
