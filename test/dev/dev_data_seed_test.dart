import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/database/database.dart';
import 'package:optical/dev/dev_seed.dart';
import 'package:optical/features/auth/data/drift_user_repository.dart';
import 'package:optical/features/auth/data/password_hasher.dart';
import 'package:optical/features/consultants/data/drift_consultant_repository.dart';
import 'package:optical/features/customers/data/drift_customer_repository.dart';
import 'package:optical/features/orders/data/drift_order_repository.dart';
import 'package:optical/features/orders/data/drift_prescription_repository.dart';
import 'package:optical/features/orders/orders.dart';

import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  late DriftUserRepository users;
  late DriftCustomerRepository customers;
  late DriftConsultantRepository consultants;
  late DriftOrderRepository orders;

  setUp(() {
    db = inMemoryDb();
    users = DriftUserRepository(db, const PasswordHasher(iterations: 1000));
    customers = DriftCustomerRepository(db);
    consultants = DriftConsultantRepository(db);
    orders = DriftOrderRepository(db);
  });
  tearDown(() => db.close());

  Future<bool> seed() => seedDevDataIfEmpty(
    users: users,
    customers: customers,
    consultants: consultants,
    orders: orders,
  );

  test('needs an Owner, and adds nothing without one', () async {
    expect(await seed(), isFalse);
    expect(await customers.watchAll().first, isEmpty);
  });

  test('adds customers, consultants and orders in every status', () async {
    await seedDevAccountsIfEmpty(users);
    expect(await seed(), isTrue);

    expect(await customers.watchAll().first, hasLength(12));
    expect(await consultants.watchAll().first, hasLength(3));

    final all = await orders.watchList(const OrderFilter()).first;
    expect(all.length, greaterThan(25));
    expect(all.map((i) => i.order.status).toSet(), OrderStatus.values.toSet());
    final now = DateTime.now();
    expect(all.any((i) => OrderRules.isOverdue(i.order, now)), isTrue);
    expect(all.any((i) => i.balance > 0), isTrue);

    // About half the orders have an eye test.
    final rx = DriftPrescriptionRepository(db);
    final withRx = [
      for (final i in all)
        if (await rx.getForOrder(i.order.id) != null) i,
    ];
    expect(withRx, isNotEmpty);
    expect(withRx.length, lessThan(all.length));
  });

  test('does nothing the second time', () async {
    await seedDevAccountsIfEmpty(users);
    await seed();
    expect(await seed(), isFalse);
    expect(await customers.watchAll().first, hasLength(12));
  });
}
