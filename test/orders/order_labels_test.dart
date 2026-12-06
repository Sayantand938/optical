import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/orders/orders.dart';

final now = DateTime(2026, 12, 6, 15, 30);

Order order({
  OrderStatus status = OrderStatus.ordered,
  DateTime? promised,
  DateTime? deliveredAt,
  int total = 680000,
}) => Order(
  id: 'o',
  number: 8,
  customerId: 'c',
  orderDate: DateTime(2026, 12, 1),
  promisedDate: promised,
  status: status,
  deliveredAt: deliveredAt,
  totalAmount: total,
);

void main() {
  group('dueLabel', () {
    test('future date counts days ahead', () {
      final l = dueLabel(order(promised: DateTime(2026, 12, 12)), now);
      expect(l.main, '12 Dec');
      expect(l.sub, 'in 6 days');
      expect(l.late, isFalse);
    });

    test('tomorrow is singular and today says so', () {
      expect(
        dueLabel(order(promised: DateTime(2026, 12, 7)), now).sub,
        'in 1 day',
      );
      expect(
        dueLabel(order(promised: DateTime(2026, 12, 6)), now).sub,
        'Due today',
      );
    });

    test('past date is overdue while ordered or in the lab', () {
      final l = dueLabel(
        order(status: OrderStatus.inLab, promised: DateTime(2026, 12, 2)),
        now,
      );
      expect(l.sub, '4 days overdue');
      expect(l.late, isTrue);
    });

    test('ready orders are not overdue whatever the date', () {
      final l = dueLabel(
        order(status: OrderStatus.ready, promised: DateTime(2026, 12, 2)),
        now,
      );
      expect(l.sub, 'Ready to collect');
      expect(l.late, isFalse);
    });

    test('delivered shows the delivery date', () {
      final l = dueLabel(
        order(
          status: OrderStatus.delivered,
          promised: DateTime(2026, 12, 28),
          deliveredAt: DateTime(2026, 11, 29),
        ),
        now,
      );
      expect(l.main, '28 Dec');
      expect(l.sub, 'Delivered 29 Nov');
    });

    test('no promised date and cancelled orders', () {
      expect(dueLabel(order(), now).main, 'Not set');
      expect(dueLabel(order(status: OrderStatus.cancelled), now).main, '—');
    });
  });

  group('paymentLabel', () {
    test('part paid', () {
      final l = paymentLabel(order(), 200000);
      expect(l.headline, 'Balance ₹4,800');
      expect(l.detail, '₹2,000 of ₹6,800 paid');
      expect(l.fraction, closeTo(0.294, 0.001));
      expect(l.owing, isTrue);
    });

    test('paid in full', () {
      final l = paymentLabel(order(total: 320000), 320000);
      expect(l.headline, 'Paid in full');
      expect(l.settled, isTrue);
      expect(l.fraction, 1);
    });

    test('cancelled keeps what was paid and owes nothing', () {
      final l = paymentLabel(order(status: OrderStatus.cancelled), 100000);
      expect(l.headline, 'Cancelled');
      expect(l.detail, '₹1,000 paid');
      expect(l.owing, isFalse);
      expect(l.settled, isFalse);
    });
  });
}
