import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static const String _locale = 'kk_KZ';

  static String currency(double amount, String currencyCode) {
    final format = NumberFormat.simpleCurrency(
      locale: _locale,
      name: currencyCode,
      decimalDigits: 2,
    );
    return format.format(amount);
  }

  static String compactCurrency(double amount, String currencyCode) {
    final format = NumberFormat.compactCurrency(
      locale: _locale,
      name: currencyCode,
      decimalDigits: 1,
    );
    return format.format(amount);
  }

  static String date(DateTime date) =>
      DateFormat('dd MMM yyyy', _locale).format(date);

  static String shortDate(DateTime date) =>
      DateFormat('EEE, dd MMM', _locale).format(date);

  static String monthYear(DateTime date) =>
      DateFormat('MMMM yyyy', _locale).format(date);

  static String dayGroup(DateTime date) =>
      DateFormat('EEEE, dd MMM', _locale).format(date);

  static String monthKey(DateTime date) => DateFormat('yyyy-MM').format(date);

  static String monthLabelFromKey(String key) {
    final parsed = DateFormat('yyyy-MM').parseStrict(key);
    return monthYear(parsed);
  }
}
