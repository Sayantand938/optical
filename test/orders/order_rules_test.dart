import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/orders/orders.dart';

Order order({OrderStatus status = OrderStatus.ordered, DateTime? promised}) =>
    Order(
      id: 'o',
      number: 7,
      customerId: 'c',
      orderDate: DateTime(2026, 1, 1),
      promisedDate: promised,
      status: status,
      totalAmount: 100000,
    );

void main() {
  group('balance', () {
    test('is total minus payments', () {
      expect(OrderRules.balance(100000, [30000, 20000]), 50000);
      expect(OrderRules.balance(100000, []), 100000);
      expect(OrderRules.balance(100000, [100000]), 0);
    });

    test('OrderDetail computes paid and balance from the ledger', () {
      final d = OrderDetail(
        order: order(),
        payments: [
          for (final a in [25000, 5000])
            Payment(
              id: '$a',
              orderId: 'o',
              amount: a,
              paidAt: DateTime(2026, 1, 2),
              method: PaymentMethod.cash,
              receivedBy: 'u',
            ),
        ],
      );
      expect(d.paid, 30000);
      expect(d.balance, 70000);
    });
  });

  group('status transitions', () {
    test('staff move forward exactly one step', () {
      const s = UserRole.staff;
      expect(
        OrderRules.canTransition(OrderStatus.ordered, OrderStatus.inLab, s),
        isTrue,
      );
      expect(
        OrderRules.canTransition(OrderStatus.inLab, OrderStatus.ready, s),
        isTrue,
      );
      expect(
        OrderRules.canTransition(OrderStatus.ready, OrderStatus.delivered, s),
        isTrue,
      );
      expect(
        OrderRules.canTransition(OrderStatus.ordered, OrderStatus.ready, s),
        isFalse,
      );
      expect(
        OrderRules.canTransition(OrderStatus.ordered, OrderStatus.delivered, s),
        isFalse,
      );
    });

    test('only the owner moves backwards', () {
      expect(
        OrderRules.canTransition(
          OrderStatus.ready,
          OrderStatus.inLab,
          UserRole.staff,
        ),
        isFalse,
      );
      expect(
        OrderRules.canTransition(
          OrderStatus.ready,
          OrderStatus.inLab,
          UserRole.owner,
        ),
        isTrue,
      );
      expect(
        OrderRules.canTransition(
          OrderStatus.delivered,
          OrderStatus.ordered,
          UserRole.owner,
        ),
        isTrue,
      );
    });

    test('the owner still cannot skip forward', () {
      expect(
        OrderRules.canTransition(
          OrderStatus.ordered,
          OrderStatus.ready,
          UserRole.owner,
        ),
        isFalse,
      );
    });

    test('cancelled is terminal for everyone', () {
      for (final role in UserRole.values) {
        for (final to in OrderStatus.values) {
          expect(
            OrderRules.canTransition(OrderStatus.cancelled, to, role),
            isFalse,
          );
        }
      }
    });

    test('staff can cancel an open order but not a delivered one', () {
      expect(
        OrderRules.canTransition(
          OrderStatus.inLab,
          OrderStatus.cancelled,
          UserRole.staff,
        ),
        isTrue,
      );
      expect(
        OrderRules.canTransition(
          OrderStatus.delivered,
          OrderStatus.cancelled,
          UserRole.staff,
        ),
        isFalse,
      );
      expect(
        OrderRules.canTransition(
          OrderStatus.delivered,
          OrderStatus.cancelled,
          UserRole.owner,
        ),
        isTrue,
      );
    });

    test('delivered is read-only for staff', () {
      for (final to in OrderStatus.values) {
        expect(
          OrderRules.canTransition(OrderStatus.delivered, to, UserRole.staff),
          isFalse,
        );
      }
    });

    test('next and previous follow the chain', () {
      expect(OrderRules.next(OrderStatus.ordered), OrderStatus.inLab);
      expect(OrderRules.next(OrderStatus.delivered), isNull);
      expect(OrderRules.next(OrderStatus.cancelled), isNull);
      expect(OrderRules.previous(OrderStatus.ready), OrderStatus.inLab);
      expect(OrderRules.previous(OrderStatus.ordered), isNull);
    });
  });

  group('editing', () {
    test('staff edit open orders only; owner can also edit delivered', () {
      expect(OrderRules.canEdit(OrderStatus.ready, UserRole.staff), isTrue);
      expect(
        OrderRules.canEdit(OrderStatus.delivered, UserRole.staff),
        isFalse,
      );
      expect(OrderRules.canEdit(OrderStatus.delivered, UserRole.owner), isTrue);
      expect(
        OrderRules.canEdit(OrderStatus.cancelled, UserRole.owner),
        isFalse,
      );
    });

    test('payments cannot exceed the total', () {
      expect(OrderRules.paymentError(50000, 50000, 100000), isNull);
      expect(OrderRules.paymentError(50001, 50000, 100000), isNotNull);
      expect(OrderRules.paymentError(0, 0, 100000), isNotNull);
    });

    test('total cannot drop below what was paid', () {
      expect(OrderRules.totalError(40000, 50000), isNotNull);
      expect(OrderRules.totalError(50000, 50000), isNull);
      expect(OrderRules.totalError(0, 0), isNotNull);
    });
  });

  group('overdue', () {
    final now = DateTime(2026, 6, 10, 15, 30);

    test('past promised date and still in progress', () {
      expect(
        OrderRules.isOverdue(order(promised: DateTime(2026, 6, 9)), now),
        isTrue,
      );
      expect(
        OrderRules.isOverdue(
          order(status: OrderStatus.inLab, promised: DateTime(2026, 6, 1)),
          now,
        ),
        isTrue,
      );
    });

    test('due today is not overdue yet', () {
      expect(
        OrderRules.isOverdue(order(promised: DateTime(2026, 6, 10)), now),
        isFalse,
      );
    });

    test('ready, delivered, cancelled or undated are never overdue', () {
      final late = DateTime(2026, 6, 1);
      for (final s in [
        OrderStatus.ready,
        OrderStatus.delivered,
        OrderStatus.cancelled,
      ]) {
        expect(
          OrderRules.isOverdue(order(status: s, promised: late), now),
          isFalse,
        );
      }
      expect(OrderRules.isOverdue(order(), now), isFalse);
    });
  });

  test('order numbers show as ORD-0001', () {
    expect(formatOrderNumber(1), 'ORD-0001');
    expect(formatOrderNumber(12345), 'ORD-12345');
  });

  test('rupee text parses to paise', () {
    expect(parseRupees('1234'), 123400);
    expect(parseRupees('1,234.5'), 123450);
    expect(parseRupees('0.05'), 5);
    expect(parseRupees('12.345'), isNull);
    expect(parseRupees('-5'), isNull);
    expect(parseRupees('abc'), isNull);
    expect(parseRupees(''), isNull);
    expect(paiseToInput(123450), '1234.50');
    expect(paiseToInput(123400), '1234');
  });
}
