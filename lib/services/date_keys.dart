String dateKey(DateTime date) {
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

DateTime parseDateKey(String key) {
  final parts = key.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

DateTime dateOnly(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

List<String> recentDateKeys(DateTime now, int days) {
  return List.generate(days, (index) {
    return dateKey(dateOnly(now).subtract(Duration(days: days - index - 1)));
  });
}
