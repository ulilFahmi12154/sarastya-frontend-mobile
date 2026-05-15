import 'package:intl/intl.dart';

class DateFormatter {
  const DateFormatter._();

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  static DateTime? tryParse(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;

    final text = value.toString();
    if (text.isEmpty) return null;

    return DateTime.tryParse(text);
  }

  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    return _dateFormat.format(date.toLocal());
  }

  static String formatApiDate(DateTime date) {
    return date.toUtc().toIso8601String();
  }

  static DateTime dateOnlyWithMidday(DateTime date) {
    return DateTime(date.year, date.month, date.day, 12);
  }
}
