import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/orders/orders.dart';
import 'package:optical/features/profiles/profiles.dart';

final now = DateTime(2026, 12, 6);

OrderListItem item(
  String id,
  OrderStatus status, {
  String customer = 'c1',
  DateTime? date,
  DateTime? promised,
  int total = 10000,
  int paid = 0,
}) => OrderListItem(
  order: Order(
    id: id,
    number: 1,
    customerId: customer,
    orderDate: date ?? DateTime(2026, 12, 1),
    promisedDate: promised,
    status: status,
    totalAmount: total,
  ),
  customerName: 'X',
  customerPhone: '9876543210',
  paid: paid,
);

void main() {
  test('an empty history gives zeros and no dates', () {
    final s = PersonStats.of(const [], now);
    expect(s.total, 0);
    expect(s.average, 0);
    expect(s.firstOrder, isNull);
    expect(s.lastOrder, isNull);
  });

  test('counts, money and dates leave cancelled orders out of the money', () {
    final s = PersonStats.of([
      item(
        'a',
        OrderStatus.delivered,
        total: 10000,
        paid: 10000,
        date: DateTime(2026, 10, 1),
      ),
      item(
        'b',
        OrderStatus.inLab,
        total: 20000,
        paid: 5000,
        promised: DateTime(2026, 12, 3),
        customer: 'c2',
      ),
      item(
        'c',
        OrderStatus.cancelled,
        total: 99999,
        paid: 1000,
        date: DateTime(2026, 11, 1),
      ),
    ], now);
    expect(s.total, 3);
    expect(s.open, 1);
    expect(s.delivered, 1);
    expect(s.cancelled, 1);
    expect(s.overdue, 1);
    expect(s.billed, 30000);
    expect(s.paid, 15000);
    expect(s.outstanding, 15000);
    expect(s.average, 15000);
    expect(s.people, 2);
    expect(s.firstOrder, DateTime(2026, 10, 1));
    expect(s.lastOrder, DateTime(2026, 12, 1));
  });
}
