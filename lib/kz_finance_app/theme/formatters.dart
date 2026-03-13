import 'package:intl/intl.dart';

class KzFormatters {
  KzFormatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'kk_KZ',
    symbol: '₸',
    decimalDigits: 0,
  );

  static final NumberFormat _compact = NumberFormat.compact(
    locale: 'kk_KZ',
  );

  static String money(double value) {
    return _currency.format(value);
  }

  static String compactMoney(double value) {
    return '${_compact.format(value)} ₸';
  }

  static String monthLabel(DateTime date) {
    const months = [
      'Қаңтар',
      'Ақпан',
      'Наурыз',
      'Сәуір',
      'Мамыр',
      'Маусым',
      'Шілде',
      'Тамыз',
      'Қыркүйек',
      'Қазан',
      'Қараша',
      'Желтоқсан',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  static String dateLabel(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day.$month.${date.year}';
  }
}
