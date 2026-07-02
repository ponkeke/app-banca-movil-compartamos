import 'package:intl/intl.dart';

class Formatters {
  static final _currency = NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ', decimalDigits: 2);
  static final _date = DateFormat('dd/MM/yyyy');
  static final _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final _number = NumberFormat('#,##0', 'es_PE');
  static final _percent = NumberFormat('#,##0.0', 'es_PE');

  static String currency(double value) => _currency.format(value);
  static String date(DateTime? dt) => dt != null ? _date.format(dt) : '-';
  static String dateTime(DateTime? dt) => dt != null ? _dateTime.format(dt) : '-';
  static String number(dynamic value) => _number.format(value);
  static String percent(double value) => '${_percent.format(value)}%';
}
