import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/database/database.dart';
import 'package:optical/features/consultants/consultants.dart';
import 'package:optical/features/consultants/data/drift_consultant_repository.dart';
import 'package:optical/features/customers/customers.dart';
import 'package:optical/features/customers/data/drift_customer_repository.dart';

import '../support/test_db.dart';

Consultant consultant(String id, String name, ConsultantRole role) =>
    Consultant(
      id: id,
      salutation: Salutation.dr,
      fullName: name,
      phone1: '9876543210',
      role: role,
    );

void main() {
  late AppDatabase db;
  late DriftConsultantRepository repo;

  setUp(() {
    db = inMemoryDb();
    repo = DriftConsultantRepository(db);
  });
  tearDown(() => db.close());

  test('save, update and search by name or phone', () async {
    await repo.save(consultant('a', 'Meera Rao', ConsultantRole.optometrist));
    await repo.save(
      consultant('b', 'Anil Shah', ConsultantRole.ophthalmologist),
    );
    await repo.save(consultant('a', 'Meera R', ConsultantRole.optometrist));
    expect(
      (await repo.watchAll(query: 'meera').first).single.fullName,
      'Meera R',
    );
    expect(await repo.watchAll(query: '9876').first, hasLength(2));
    expect((await repo.getById('b'))?.role, ConsultantRole.ophthalmologist);
  });

  test(
    'archive is blocked while an open order references the consultant',
    () async {
      await repo.save(consultant('a', 'Meera Rao', ConsultantRole.optometrist));
      await DriftCustomerRepository(db).save(
        const Customer(
          id: 'c',
          salutation: Salutation.mr,
          fullName: 'Ravi',
          phone1: '9876543210',
          ageGroup: AgeGroup.adult,
        ),
      );
      await insertOrder(db, number: 1, customerId: 'c', consultantId: 'a');
      expect(
        () => repo.archive('a', UserRole.owner),
        throwsA(isA<DomainException>()),
      );

      await db
          .update(db.orders)
          .write(const OrdersCompanion(status: Value(OrderStatus.cancelled)));
      await repo.archive('a', UserRole.owner);
      expect(await repo.watchAll().first, isEmpty);
      expect((await repo.getById('a'))?.fullName, 'Meera Rao');
    },
  );

  test('staff cannot archive', () async {
    await repo.save(consultant('a', 'Meera Rao', ConsultantRole.optometrist));
    await expectLater(
      repo.archive('a', UserRole.staff),
      throwsA(isA<DomainException>()),
    );
    expect(await repo.watchAll().first, hasLength(1));
  });

  test(
    'order counts per consultant ignore archived and unassigned orders',
    () async {
      await repo.save(consultant('a', 'Meera Rao', ConsultantRole.optometrist));
      await repo.save(consultant('b', 'Anil Shah', ConsultantRole.optometrist));
      await DriftCustomerRepository(db).save(
        const Customer(
          id: 'c',
          salutation: Salutation.mr,
          fullName: 'Ravi',
          phone1: '9876543210',
          ageGroup: AgeGroup.adult,
        ),
      );
      await insertOrder(db, number: 1, customerId: 'c', consultantId: 'a');
      await insertOrder(db, number: 2, customerId: 'c', consultantId: 'a');
      await insertOrder(db, number: 3, customerId: 'c', consultantId: 'b');
      await insertOrder(db, number: 4, customerId: 'c');
      await (db.update(db.orders)..where((o) => o.number.equals(3))).write(
        OrdersCompanion(deletedAt: Value(DateTime(2026, 1, 1))),
      );
      expect(await repo.watchOrderCounts().first, {'a': 2});
    },
  );

  test('search matches phone and treats % and _ literally', () async {
    await repo.save(consultant('a', 'Meera Iyer', ConsultantRole.optometrist));
    await repo.save(consultant('b', 'Dev_Rao', ConsultantRole.optometrist));
    expect((await repo.watchAll(query: '98765').first), hasLength(2));
    expect((await repo.watchAll(query: '_').first).map((c) => c.id), ['b']);
    expect(await repo.watchAll(query: '%').first, isEmpty);
  });

  test('watchById emits again after a save', () async {
    await repo.save(consultant('a', 'Meera', ConsultantRole.optometrist));
    final names = <String?>[];
    final sub = repo.watchById('a').listen((c) => names.add(c?.fullName));
    await pumpEventQueue();
    await repo.save(consultant('a', 'Meera Iyer', ConsultantRole.optometrist));
    await pumpEventQueue();
    await sub.cancel();
    expect(names, ['Meera', 'Meera Iyer']);
  });
}
