String? notificationText(Object? value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty || text.toLowerCase() == 'null' ? null : text;
}

int? notificationResourceId(Object? value) {
  final int? id = switch (value) {
    int number => number,
    double number when number.isFinite && number == number.toInt() =>
      number.toInt(),
    String text when RegExp(r'^\d+$').hasMatch(text.trim()) => int.tryParse(
      text.trim(),
    ),
    _ => null,
  };
  return id != null && id > 0 ? id : null;
}

String? notificationRecordId(Object? value) {
  final id = notificationText(value);
  if (id != null &&
      RegExp(
        r'^[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}$',
        caseSensitive: false,
      ).hasMatch(id)) {
    return id;
  }
  return null;
}
