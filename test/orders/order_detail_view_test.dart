import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/consultants/consultants.dart';
import 'package:optical/features/customers/customers.dart';
import 'package:optical/features/orders/domain/order_detail_view.dart';
import 'package:optical/features/orders/orders.dart';

final today = DateTime(2026, 12, 6);

Order order({
  OrderStatus status = OrderStatus.ordered,
  DateTime? promised,
  int total = 680000,
}) => Order(
  id: 'o',
  number: 8,
  customerId: 'c',
  orderDate: DateTime(2026, 12, 1),
  promisedDate: promised,
  status: status,
  totalAmount: total,
);

Payment payment(int amount) => Payment(
  id: 'p$amount',
  orderId: 'o',
  amount: amount,
  paidAt: DateTime(2026, 12, 2),
  method: PaymentMethod.cash,
  receivedBy: 'u',
);

OrderDetailView view(
  Order o, {
  List<Payment> payments = const [],
  Customer? customer,
  Consultant? consultant,
}) => OrderDetailView(
  detail: OrderDetail(order: o, payments: payments),
  today: today,
  customer: customer,
  consultant: consultant,
);

void main() {
  test('money comes from the payments', () {
    final v = view(order(), payments: [payment(200000), payment(80000)]);
    expect(v.paid, 280000);
    expect(v.balance, 400000);
    expect(v.settled, isFalse);
    expect(v.paidFraction, closeTo(280000 / 680000, 1e-9));
  });

  test('fully paid is settled; a cancelled order never is', () {
    final paid = view(order(), payments: [payment(680000)]);
    expect(paid.settled, isTrue);
    expect(paid.balance, 0);

    final cancelled = view(
      order(status: OrderStatus.cancelled),
      payments: [payment(680000)],
    );
    expect(cancelled.cancelled, isTrue);
    expect(cancelled.settled, isFalse);
  });

  test('a zero total has no paid fraction', () {
    expect(view(order(total: 0)).paidFraction, 0);
  });

  test('overdue and the due label follow today', () {
    final late = view(order(promised: DateTime(2026, 12, 4)));
    expect(late.overdue, isTrue);
    expect(late.due.late, isTrue);
    expect(late.due.sub, '2 days overdue');

    final onTime = view(order(promised: DateTime(2026, 12, 9)));
    expect(onTime.overdue, isFalse);
    expect(onTime.due.sub, 'in 3 days');

    final ready = view(
      order(status: OrderStatus.ready, promised: DateTime(2026, 12, 4)),
    );
    expect(ready.overdue, isFalse);
  });

  test('carries the people it was given', () {
    const customer = Customer(
      id: 'c',
      salutation: Salutation.mr,
      fullName: 'Asha Rao',
      phone1: '9876543210',
      ageGroup: AgeGroup.adult,
    );
    final v = view(order(), customer: customer);
    expect(v.customer?.displayName, 'Mr Asha Rao');
    expect(v.consultant, isNull);
  });
}
