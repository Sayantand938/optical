import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/database/database.dart';
import 'package:optical/features/auth/data/drift_user_repository.dart';
import 'package:optical/features/auth/data/password_hasher.dart';
import 'package:optical/features/customers/customers.dart';
import 'package:optical/features/customers/data/drift_customer_repository.dart';
import 'package:optical/features/orders/data/drift_order_repository.dart';
import 'package:optical/features/orders/orders.dart';

import '../support/test_db.dart';

final today = DateTime(2026, 6, 10);

void main() {
  late AppDatabase db;
  late DriftOrderRepository repo;
  late String userId;

  Future<void> addCustomer(String id, String name, String phone) =>
      DriftCustomerRepository(db).save(
        Customer(
          id: id,
          salutation: Salutation.mr,
          fullName: name,
          phone1: phone,
          ageGroup: AgeGroup.adult,
        ),
      );

  Future<Order> newOrder({
    String customerId = 'c1',
    int total = 100000,
    DateTime? promised,
    OrderStatus status = OrderStatus.ordered,
    PaymentDraft? firstPayment,
    int? number,
  }) => repo.create(
    number: number,
    customerId: customerId,
    orderDate: today,
    promisedDate: promised,
    status: status,
    totalAmount: total,
    firstPayment: firstPayment,
    receivedBy: userId,
  );

  PaymentDraft pay(int amount) =>
      PaymentDraft(amount: amount, paidAt: today, method: PaymentMethod.upi);

  setUp(() async {
    db = inMemoryDb();
    repo = DriftOrderRepository(db, clock: () => today);
    userId =
        (await DriftUserRepository(
              db,
              const PasswordHasher(iterations: 1000),
            ).createUser(
              actingRole: UserRole.owner,
              username: 'o',
              displayName: 'O',
              password: 'secret1',
              role: UserRole.owner,
            ))
            .id;
    await addCustomer('c1', 'Ravi Kumar', '9876543210');
    await addCustomer('c2', 'Sita Devi', '9000000001');
  });
  tearDown(() => db.close());

  group('create', () {
    test('numbers are sequential', () async {
      expect((await newOrder()).code, 'ORD-0001');
      expect((await newOrder()).code, 'ORD-0002');
    });

    test(
      'the first order is 1 and the suggestion follows the highest',
      () async {
        expect(await repo.nextNumber(), 1);
        await newOrder();
        expect(await repo.nextNumber(), 2);
      },
    );

    test(
      'a typed order id is used, and the next one continues from it',
      () async {
        expect((await newOrder(number: 10023)).number, 10023);
        expect(await repo.nextNumber(), 10024);
        expect((await newOrder()).number, 10024);
      },
    );

    test('an order id already used or below 1 is rejected', () async {
      await newOrder(number: 7);
      expect(() => newOrder(number: 7), throwsA(isA<DomainException>()));
      expect(() => newOrder(number: 0), throwsA(isA<DomainException>()));
      expect(await repo.nextNumber(), 8);
    });

    test('records the first payment in the ledger', () async {
      final o = await newOrder(firstPayment: pay(30000));
      final d = (await repo.watchDetail(o.id).first)!;
      expect(d.payments, hasLength(1));
      expect(d.payments.single.receivedBy, userId);
      expect(d.balance, 70000);
    });

    test('rejects a first payment above the total', () {
      expect(
        () => newOrder(total: 1000, firstPayment: pay(2000)),
        throwsA(isA<DomainException>()),
      );
    });

    test('rejects zero total and a Cancelled start', () {
      expect(() => newOrder(total: 0), throwsA(isA<DomainException>()));
      expect(
        () => newOrder(status: OrderStatus.cancelled),
        throwsA(isA<DomainException>()),
      );
    });

    test('a failed first payment leaves no order behind', () async {
      await expectLater(
        newOrder(total: 1000, firstPayment: pay(2000)),
        throwsA(isA<DomainException>()),
      );
      expect(await repo.watchList(const OrderFilter()).first, isEmpty);
    });
  });

  group('status flow', () {
    test('staff go forward; delivered_at is stamped', () async {
      final o = await newOrder();
      await repo.changeStatus(o.id, OrderStatus.inLab, UserRole.staff);
      await repo.changeStatus(o.id, OrderStatus.ready, UserRole.staff);
      expect((await repo.watchDetail(o.id).first)!.order.deliveredAt, isNull);
      await repo.changeStatus(o.id, OrderStatus.delivered, UserRole.staff);
      final d = (await repo.watchDetail(o.id).first)!;
      expect(d.order.status, OrderStatus.delivered);
      expect(d.order.deliveredAt, today);
    });

    test('staff cannot skip or go back; owner can go back', () async {
      final o = await newOrder();
      await expectLater(
        repo.changeStatus(o.id, OrderStatus.ready, UserRole.staff),
        throwsA(isA<DomainException>()),
      );
      await repo.changeStatus(o.id, OrderStatus.inLab, UserRole.staff);
      await expectLater(
        repo.changeStatus(o.id, OrderStatus.ordered, UserRole.staff),
        throwsA(isA<DomainException>()),
      );
      await repo.changeStatus(o.id, OrderStatus.ordered, UserRole.owner);
      expect(
        (await repo.watchDetail(o.id).first)!.order.status,
        OrderStatus.ordered,
      );
    });

    test('moving back from Delivered clears delivered_at', () async {
      final o = await newOrder(status: OrderStatus.ready);
      await repo.changeStatus(o.id, OrderStatus.delivered, UserRole.staff);
      await repo.changeStatus(o.id, OrderStatus.ready, UserRole.owner);
      expect((await repo.watchDetail(o.id).first)!.order.deliveredAt, isNull);
    });

    test('cancelling a Delivered order keeps delivered_at', () async {
      final o = await newOrder(status: OrderStatus.ready);
      await repo.changeStatus(o.id, OrderStatus.delivered, UserRole.staff);
      await repo.changeStatus(o.id, OrderStatus.cancelled, UserRole.owner);
      final d = (await repo.watchDetail(o.id).first)!;
      expect(d.order.status, OrderStatus.cancelled);
      expect(d.order.deliveredAt, today);
    });

    test('cancelled is terminal and keeps the ledger', () async {
      final o = await newOrder(firstPayment: pay(30000));
      await repo.changeStatus(o.id, OrderStatus.cancelled, UserRole.staff);
      await expectLater(
        repo.changeStatus(o.id, OrderStatus.ordered, UserRole.owner),
        throwsA(isA<DomainException>()),
      );
      final d = (await repo.watchDetail(o.id).first)!;
      expect(d.paid, 30000);
      await expectLater(
        repo.addPayment(o.id, pay(100), userId),
        throwsA(isA<DomainException>()),
      );
    });

    test(
      'only the owner adjusts delivered_at, and only when Delivered',
      () async {
        final o = await newOrder(status: OrderStatus.ready);
        final earlier = DateTime(2026, 6, 12);
        await expectLater(
          repo.setDeliveredAt(o.id, earlier, UserRole.owner),
          throwsA(isA<DomainException>()),
        );
        await repo.changeStatus(o.id, OrderStatus.delivered, UserRole.staff);
        await expectLater(
          repo.setDeliveredAt(o.id, earlier, UserRole.staff),
          throwsA(isA<DomainException>()),
        );
        await repo.setDeliveredAt(o.id, earlier, UserRole.owner);
        expect(
          (await repo.watchDetail(o.id).first)!.order.deliveredAt,
          earlier,
        );
      },
    );
  });

  group('integrity', () {
    test('a delivery date before the order date is rejected', () async {
      final o = await newOrder(status: OrderStatus.ready);
      await repo.changeStatus(o.id, OrderStatus.delivered, UserRole.staff);
      await expectLater(
        repo.setDeliveredAt(o.id, DateTime(2026, 6, 9), UserRole.owner),
        throwsA(isA<DomainException>()),
      );
    });

    test('an archived order cannot be opened or changed', () async {
      final o = await newOrder();
      await (db.update(db.orders)..where((x) => x.id.equals(o.id))).write(
        OrdersCompanion(deletedAt: Value(today)),
      );
      expect(await repo.watchDetail(o.id).first, isNull);
      await expectLater(
        repo.addPayment(o.id, pay(100), userId),
        throwsA(isA<DomainException>()),
      );
    });

    test('rejects a missing or archived customer', () async {
      await expectLater(
        newOrder(customerId: 'nobody'),
        throwsA(isA<DomainException>()),
      );
      await DriftCustomerRepository(db).archive('c2', UserRole.owner);
      await expectLater(
        newOrder(customerId: 'c2'),
        throwsA(isA<DomainException>()),
      );
      expect(await repo.watchList(const OrderFilter()).first, isEmpty);
    });

    test('a whole-number search lists the exact order first', () async {
      for (final n in [10, 1, 100, 21]) {
        await newOrder(number: n);
      }
      final found = await repo
          .watchList(const OrderFilter(query: '1'))
          .first
          .then((l) => l.map((i) => i.order.number).toList());
      expect(found, [1, 100, 21, 10]);
    });

    test('a detail stream ignores writes to other orders', () async {
      final a = await newOrder();
      final b = await newOrder();
      var emissions = 0;
      final sub = repo.watchDetail(a.id).listen((_) => emissions++);
      await pumpEventQueue();
      await repo.addPayment(b.id, pay(100), userId);
      await pumpEventQueue();
      expect(emissions, 1);
      await repo.addPayment(a.id, pay(100), userId);
      await pumpEventQueue();
      expect(emissions, 2);
      await sub.cancel();
    });

    test('rejects a missing consultant', () async {
      await expectLater(
        repo.create(
          customerId: 'c1',
          consultantId: 'nobody',
          orderDate: today,
          status: OrderStatus.ordered,
          totalAmount: 1000,
          receivedBy: userId,
        ),
        throwsA(isA<DomainException>()),
      );
    });
  });

  group('payments', () {
    test('cannot exceed the total across several payments', () async {
      final o = await newOrder(total: 100000);
      await repo.addPayment(o.id, pay(60000), userId);
      await expectLater(
        repo.addPayment(o.id, pay(40001), userId),
        throwsA(isA<DomainException>()),
      );
      await repo.addPayment(o.id, pay(40000), userId);
      expect((await repo.watchDetail(o.id).first)!.balance, 0);
    });

    test('staff cannot edit or delete; owner can', () async {
      final o = await newOrder(firstPayment: pay(30000));
      final p = (await repo.watchDetail(o.id).first)!.payments.single;
      await expectLater(
        repo.updatePayment(p.id, pay(10000), UserRole.staff),
        throwsA(isA<DomainException>()),
      );
      await expectLater(
        repo.deletePayment(p.id, UserRole.staff),
        throwsA(isA<DomainException>()),
      );
      await repo.updatePayment(p.id, pay(10000), UserRole.owner);
      expect((await repo.watchDetail(o.id).first)!.paid, 10000);
      await repo.deletePayment(p.id, UserRole.owner);
      expect((await repo.watchDetail(o.id).first)!.payments, isEmpty);
    });

    test('editing a payment is checked against the total without double-counting it', () async {
      final o = await newOrder(total: 100000, firstPayment: pay(60000));
      final p = (await repo.watchDetail(o.id).first)!.payments.single;
      await repo.updatePayment(p.id, pay(100000), UserRole.owner);
      await expectLater(
        repo.updatePayment(p.id, pay(100001), UserRole.owner),
        throwsA(isA<DomainException>()),
      );
    });
  });

  group('updateDetails', () {
    test('staff edit open orders; total cannot fall below payments', () async {
      final o = await newOrder(firstPayment: pay(50000));
      await expectLater(
        repo.updateDetails(
          o.id,
          orderDate: today,
          totalAmount: 40000,
          role: UserRole.staff,
        ),
        throwsA(isA<DomainException>()),
      );
      await repo.updateDetails(
        o.id,
        orderDate: today,
        promisedDate: DateTime(2026, 6, 20, 14),
        totalAmount: 90000,
        role: UserRole.staff,
      );
      final order = (await repo.watchDetail(o.id).first)!.order;
      expect(order.totalAmount, 90000);
      expect(order.promisedDate, DateTime(2026, 6, 20));
    });

    test('delivered orders are owner-only', () async {
      final o = await newOrder(status: OrderStatus.ready);
      await repo.changeStatus(o.id, OrderStatus.delivered, UserRole.staff);
      await expectLater(
        repo.updateDetails(
          o.id,
          orderDate: today,
          totalAmount: 5000,
          role: UserRole.staff,
        ),
        throwsA(isA<DomainException>()),
      );
      await repo.updateDetails(
        o.id,
        orderDate: today,
        totalAmount: 5000,
        role: UserRole.owner,
      );
    });

    test('customer is locked: there is no API to change it', () async {
      final o = await newOrder();
      await repo.updateDetails(
        o.id,
        orderDate: today,
        totalAmount: 5000,
        role: UserRole.owner,
      );
      expect((await repo.watchDetail(o.id).first)!.order.customerId, 'c1');
    });
  });

  group('list', () {
    late Order a, b, c;
    setUp(() async {
      a = await newOrder(
        promised: DateTime(2026, 6, 1),
        firstPayment: pay(25000),
      ); // overdue
      b = await newOrder(customerId: 'c2', promised: DateTime(2026, 6, 30));
      c = await newOrder(
        promised: DateTime(2026, 6, 1),
        status: OrderStatus.ready,
      );
    });

    Future<List<String>> codes(OrderFilter f) async =>
        (await repo.watchList(f).first).map((i) => i.order.code).toList();

    test('only one customer\'s orders', () async {
      expect(await codes(const OrderFilter(customerId: 'c2')), [b.code]);
      expect(await codes(const OrderFilter(customerId: 'c1')), [
        c.code,
        a.code,
      ]);
      expect(await codes(const OrderFilter(customerId: 'nobody')), isEmpty);
    });

    test('only one consultant\'s orders, with their name', () async {
      expect(await codes(const OrderFilter(consultantId: 'k1')), isEmpty);
      final items = await repo.watchList(const OrderFilter()).first;
      expect(items.every((i) => i.consultantName == null), isTrue);
    });

    test('newest first, with customer and paid amount', () async {
      final items = await repo.watchList(const OrderFilter()).first;
      expect(items.map((i) => i.order.id), [c.id, b.id, a.id]);
      expect(items.last.customerName, 'Ravi Kumar');
      expect(items.last.paid, 25000);
      expect(items.last.balance, 75000);
    });

    test('search by number in several spellings', () async {
      expect(await codes(const OrderFilter(query: 'ORD-0002')), ['ORD-0002']);
      expect(await codes(const OrderFilter(query: '0002')), ['ORD-0002']);
      expect(await codes(const OrderFilter(query: 'ord-2')), ['ORD-0002']);
      expect(await codes(const OrderFilter(query: 'ord2')), ['ORD-0002']);
    });

    test('search by customer name or phone', () async {
      expect(await codes(const OrderFilter(query: 'sita')), ['ORD-0002']);
      expect(await codes(const OrderFilter(query: '98765')), [
        'ORD-0003',
        'ORD-0001',
      ]);
    });

    test('status and overdue filters', () async {
      expect(await codes(const OrderFilter(status: OrderStatus.ready)), [
        'ORD-0003',
      ]);
      // c is Ready so it is not overdue; b is promised in the future.
      expect(await codes(const OrderFilter(overdueOnly: true)), ['ORD-0001']);
      expect(
        await codes(
          const OrderFilter(overdueOnly: true, status: OrderStatus.ready),
        ),
        isEmpty,
      );
    });

    test('overdue filter agrees with OrderRules.isOverdue', () async {
      for (final status in OrderStatus.values) {
        await (db.update(db.orders)).write(
          OrdersCompanion(
            status: Value(status),
            promisedDate: Value(DateTime(2026, 6, 1)),
          ),
        );
        final listed =
            (await repo.watchList(const OrderFilter(overdueOnly: true)).first)
                .length;
        final items = await repo.watchList(const OrderFilter()).first;
        final expected = items
            .where((i) => OrderRules.isOverdue(i.order, today))
            .length;
        expect(listed, expected, reason: status.name);
      }
    });

    test('percent signs in search are literal', () async {
      expect(await codes(const OrderFilter(query: '%')), isEmpty);
    });

    test('orders of an archived customer still list with the name', () async {
      await db
          .update(db.customers)
          .write(CustomersCompanion(deletedAt: Value(today)));
      expect((await repo.watchList(const OrderFilter()).first), hasLength(3));
    });
  });
}
