import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/orders/orders.dart';

final now = DateTime(2026, 12, 6);

OrderListItem item(
  OrderStatus status, {
  DateTime? promised,
  int total = 10000,
  int paid = 0,
}) => OrderListItem(
  order: Order(
    id: '${status.name}$total$paid',
    number: 1,
    customerId: 'c',
    orderDate: DateTime(2026, 12, 1),
    promisedDate: promised,
    status: status,
    totalAmount: total,
  ),
  customerName: 'X',
  customerPhone: '9876543210',
  paid: paid,
);

void main() {
  providerTests();
  test('counts open, ready, overdue and outstanding', () {
    final s = OrderSummary.of([
      item(OrderStatus.ordered, promised: DateTime(2026, 12, 3), paid: 2500),
      item(OrderStatus.inLab, promised: DateTime(2026, 12, 20), paid: 5000),
      item(OrderStatus.ready, promised: DateTime(2026, 12, 1), total: 8000),
      item(OrderStatus.delivered, paid: 10000),
      item(OrderStatus.cancelled, paid: 1000),
    ], now);

    expect(s.total, 5);
    expect(s.open, 3);
    expect(s.ready, 1);
    expect(s.overdue, 1); // only the first: a Ready order is never overdue
    // 7500 + 5000 + 8000 owed; the cancelled order owes nothing.
    expect(s.outstanding, 20500);
    expect(s.byStatus[OrderStatus.cancelled], 1);
    expect(s.byStatus[OrderStatus.ordered], 1);
  });

  test('an empty list is all zeros', () {
    final s = OrderSummary.of(const [], now);
    expect(s.total, 0);
    expect(s.outstanding, 0);
    expect(s.byStatus.values.every((n) => n == 0), isTrue);
  });
}

class _ListOnly extends Fake implements OrderRepository {
  _ListOnly(this.items);
  final List<OrderListItem> items;

  @override
  Stream<List<OrderListItem>> watchList(OrderFilter filter) =>
      Stream.value(items);
}

void providerTests() {
  test('the summary provider counts every order for today', () async {
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        orderRepositoryProvider.overrideWithValue(
          _ListOnly([
            item(OrderStatus.ordered, promised: DateTime(2026, 12, 1)),
            item(OrderStatus.ready),
            item(OrderStatus.delivered),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(orderSummaryProvider), isNull); // still loading
    container.listen(orderSummaryProvider, (_, _) {});
    await container.read(orderListProvider(const OrderFilter()).future);
    final s = container.read(orderSummaryProvider)!;
    expect((s.total, s.open, s.ready, s.overdue), (3, 2, 1, 1));
  });
}
