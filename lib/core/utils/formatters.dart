import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final _money = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: 'FBU',
    decimalDigits: 0,
  );

  static final _date = DateFormat.yMMMd('fr_FR');
  static final _shortDate = DateFormat('dd/MM/yyyy', 'fr_FR');
  static final _month = DateFormat.yMMMM('fr_FR');

  static String money(double amount) => _money.format(amount);

  static String date(DateTime date) => _date.format(date);

  static String shortDate(DateTime date) => _shortDate.format(date);

  static String month(DateTime date) => _month.format(date);

  static double parseAmount(String value) {
    final normalized = value
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll('FBU', '')
        .replaceAll('F', '')
        .replaceAll(',', '.');
    return double.tryParse(normalized) ?? 0;
  }
}
