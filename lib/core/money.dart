/// Parses rupee text such as `1234`, `1,234` or `1234.5` into paise.
/// Returns null for anything else (negative numbers, 3 decimals, letters).
int? parseRupees(String? input) {
  final t = (input ?? '').trim().replaceAll(',', '');
  final m = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(t);
  if (m == null) return null;
  final rupees = int.parse(m.group(1)!);
  final paise = int.parse((m.group(2) ?? '').padRight(2, '0'));
  return rupees * 100 + paise;
}

/// Plain editable text for an amount: `1234` or `1234.50`.
String paiseToInput(int paise) =>
    paise % 100 == 0 ? '${paise ~/ 100}' : (paise / 100).toStringAsFixed(2);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// [dateOnly] for an optional date.
DateTime? dateOnlyOrNull(DateTime? d) => d == null ? null : dateOnly(d);
