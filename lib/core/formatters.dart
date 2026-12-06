import 'package:intl/intl.dart';

import 'config.dart';

NumberFormat _currency(int digits) => NumberFormat.currency(
  locale: FormatConfig.locale,
  symbol: FormatConfig.currencySymbol,
  decimalDigits: digits,
);

final _inr = _currency(0);
final _inrPaise = _currency(2);
final _date = DateFormat(FormatConfig.datePattern);
final _dayMonth = DateFormat(FormatConfig.dayMonthPattern);

/// Amounts are stored as integer paise. Shows `₹1,23,456` or `₹1,234.50`.
String formatInr(int paise) => paise % 100 == 0
    ? _inr.format(paise ~/ 100)
    : _inrPaise.format(paise / 100);

String formatDate(DateTime d) => _date.format(d);

/// `03 Dec`, for tight rows where the year is obvious.
String formatDayMonth(DateTime d) => _dayMonth.format(d);
