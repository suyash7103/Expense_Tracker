import 'package:intl/intl.dart';

final _inr = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

final _inrPrecise = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

final _dateIn = DateFormat('d MMM yyyy', 'en_IN');
final _dateShort = DateFormat('d MMM', 'en_IN');
final _monthLabel = DateFormat('MMM yy', 'en_IN');

String formatInr(num amount) {
  final v = amount.toDouble();
  if (v == v.roundToDouble()) return _inr.format(v);
  return _inrPrecise.format(v);
}

String formatDateIn(DateTime d) => _dateIn.format(d);
String formatDateShort(DateTime d) => _dateShort.format(d);
String formatMonth(DateTime d) => _monthLabel.format(d);

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

DateTime endOfMonth(DateTime d) => DateTime(d.year, d.month + 1, 0, 23, 59, 59);

DateTime startOfWeek(DateTime d) {
  final weekday = d.weekday; // Mon=1
  return dateOnly(d).subtract(Duration(days: weekday - 1));
}
