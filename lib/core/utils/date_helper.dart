import 'package:intl/intl.dart';

class DateHelper {
  static final DateFormat _full = DateFormat('dd MMM yyyy');
  static final DateFormat _withTime = DateFormat('dd MMM yyyy, hh:mm a');

  static String formatDate(DateTime date) {
    return _full.format(date);
  }

  static String formatDateTime(DateTime date) {
    return _withTime.format(date);
  }

  static bool isOverdue(DateTime dueDate, bool isCompleted) {
    if (isCompleted) return false;
    final today = DateTime.now();
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final now = DateTime(today.year, today.month, today.day);
    return due.isBefore(now);
  }
}
