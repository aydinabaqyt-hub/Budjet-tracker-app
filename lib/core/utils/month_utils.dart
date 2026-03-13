import 'formatters.dart';

class MonthUtils {
  MonthUtils._();

  static DateTime nowMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  static String currentMonthKey() => Formatters.monthKey(DateTime.now());

  static DateTime previousMonth(DateTime date) {
    return DateTime(date.year, date.month - 1);
  }

  static DateTime nextMonth(DateTime date) {
    return DateTime(date.year, date.month + 1);
  }
}
