import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';

void main() {
  test('INR uses Indian digit grouping', () {
    expect(formatInr(12345600), '₹1,23,456');
    expect(formatInr(0), '₹0');
    expect(formatInr(123450), '₹1,234.50');
  });

  test('dates are dd MMM yyyy', () {
    expect(formatDate(DateTime(2026, 3, 5)), '05 Mar 2026');
  });

  test('phone validation wants exactly 10 digits', () {
    expect(phoneRequired('9876543210'), isNull);
    expect(phoneRequired('98765'), isNotNull);
    expect(phoneRequired(''), isNotNull);
    expect(phoneOptional(''), isNull);
    expect(phoneOptional('123'), isNotNull);
  });
}
