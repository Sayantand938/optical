import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/database/database.dart';
import 'package:optical/features/customers/customers.dart';
import 'package:optical/features/customers/data/drift_customer_repository.dart';

import '../support/test_db.dart';

Customer customer(String id, String name, String phone, {String? phone2}) =>
    Customer(
      id: id,
      salutation: Salutation.mr,
      fullName: name,
      phone1: phone,
      phone2: phone2,
      ageGroup: AgeGroup.adult,
    );

void main() {
  late AppDatabase db;
  late DriftCustomerRepository repo;

  setUp(() {
    db = inMemoryDb();
    repo = DriftCustomerRepository(db);
  });
  tearDown(() => db.close());

  test('save inserts, then updates by id', () async {
    await repo.save(customer('a', 'Ravi Kumar', '9876543210'));
    await repo.save(customer('a', 'Ravi K', '9876543210'));
    final all = await repo.watchAll().first;
    expect(all, hasLength(1));
    expect(all.single.fullName, 'Ravi K');
  });

  test('blank optional fields are stored as null', () async {
    await repo.save(
      const Customer(
        id: 'a',
        salutation: Salutation.ms,
        fullName: 'Ann',
        phone1: '9876543210',
        phone2: '  ',
        address: '',
        ageGroup: AgeGroup.teen,
      ),
    );
    final c = (await repo.getById('a'))!;
    expect(c.phone2, isNull);
    expect(c.address, isNull);
  });

  test('search matches name or either phone, case-insensitively', () async {
    await repo.save(customer('a', 'Ravi Kumar', '9876543210'));
    await repo.save(
      customer('b', 'Sita Devi', '9000000001', phone2: '8111111111'),
    );
    expect((await repo.watchAll(query: 'ravi').first).map((c) => c.id), ['a']);
    expect((await repo.watchAll(query: '9000').first).map((c) => c.id), ['b']);
    expect((await repo.watchAll(query: '8111').first).map((c) => c.id), ['b']);
    expect(await repo.watchAll(query: 'zzz').first, isEmpty);
    expect(await repo.watchAll().first, hasLength(2));
  });

  test(
    'duplicate detection uses name and phone, ignoring the record itself',
    () async {
      await repo.save(customer('a', 'Ravi Kumar', '9876543210'));
      expect(
        await repo.findDuplicates(fullName: 'ravi kumar', phone: '9876543210'),
        hasLength(1),
      );
      expect(
        await repo.findDuplicates(
          fullName: 'ravi kumar',
          phone: '9876543210',
          excludeId: 'a',
        ),
        isEmpty,
      );
      expect(
        await repo.findDuplicates(fullName: 'Ravi Kumar', phone: '9999999999'),
        isEmpty,
      );
    },
  );

  test('order counts per customer ignore archived orders', () async {
    await repo.save(customer('a', 'Ravi', '9876543210'));
    await repo.save(customer('b', 'Sita', '9876500000'));
    await insertOrder(db, number: 1, customerId: 'a');
    await insertOrder(db, number: 2, customerId: 'a');
    await insertOrder(db, number: 3, customerId: 'b');
    await (db.update(db.orders)..where((o) => o.number.equals(3))).write(
      OrdersCompanion(deletedAt: Value(DateTime(2026, 1, 1))),
    );
    expect(await repo.watchOrderCounts().first, {'a': 2});
  });

  test('search treats % and _ literally', () async {
    await repo.save(customer('a', 'Ravi Kumar', '9876543210'));
    await repo.save(customer('b', 'Sita_Devi', '9000000001'));
    expect((await repo.watchAll(query: '_').first).map((c) => c.id), ['b']);
    expect(await repo.watchAll(query: '%').first, isEmpty);
  });

  test('watchById emits again after a save', () async {
    await repo.save(customer('a', 'Ravi', '9876543210'));
    final names = <String?>[];
    final sub = repo.watchById('a').listen((c) => names.add(c?.fullName));
    await pumpEventQueue();
    await repo.save(customer('a', 'Ravi Kumar', '9876543210'));
    await pumpEventQueue();
    await sub.cancel();
    expect(names, ['Ravi', 'Ravi Kumar']);
  });

  test('phone numbers are not unique', () async {
    await repo.save(customer('a', 'Ravi', '9876543210'));
    await repo.save(customer('b', 'Sita', '9876543210'));
    expect(await repo.watchAll().first, hasLength(2));
  });

  test('archive hides from search but getById still finds it', () async {
    await repo.save(customer('a', 'Ravi', '9876543210'));
    await repo.archive('a', UserRole.owner);
    expect(await repo.watchAll().first, isEmpty);
    expect((await repo.getById('a'))?.fullName, 'Ravi');
  });

  test('staff cannot archive', () async {
    await repo.save(customer('a', 'Ravi', '9876543210'));
    await expectLater(
      repo.archive('a', UserRole.staff),
      throwsA(isA<DomainException>()),
    );
    expect(await repo.watchAll().first, hasLength(1));
  });

  test('archive is blocked by an open order, allowed once closed', () async {
    await repo.save(customer('a', 'Ravi', '9876543210'));
    await insertOrder(
      db,
      number: 1,
      customerId: 'a',
      status: OrderStatus.ready,
    );
    expect(
      () => repo.archive('a', UserRole.owner),
      throwsA(isA<DomainException>()),
    );

    await (db.update(db.orders))
        .write(const OrdersCompanion(status: Value(OrderStatus.delivered)));
    await repo.archive('a', UserRole.owner);
    expect(await repo.watchAll().first, isEmpty);
  });
}
