import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:ethinfin/core/utils/date_helper.dart';

void main() {
  setUpAll(() async {
    Intl.defaultLocale = 'en';
    await initializeDateFormatting('en');
  });
  test('formatDate uses day month year', () {
    expect(DateHelper.formatDate(DateTime(2026, 8, 20)), '20 Aug 2026');
  });

  test('completed task is never overdue', () {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    expect(DateHelper.isOverdue(yesterday, true), isFalse);
  });

  test('pending task with past due date is overdue', () {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    expect(DateHelper.isOverdue(yesterday, false), isTrue);
  });

  test('pending task due today is not overdue', () {
    final today = DateTime.now();
    expect(DateHelper.isOverdue(today, false), isFalse);
  });
}
