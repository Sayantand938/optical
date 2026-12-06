import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/database/database.dart';
import 'package:optical/features/auth/data/drift_user_repository.dart';
import 'package:optical/features/auth/data/password_hasher.dart';
import 'package:optical/features/customers/customers.dart';
import 'package:optical/features/customers/data/drift_customer_repository.dart';
import 'package:optical/features/orders/data/drift_order_repository.dart';
import 'package:optical/features/orders/data/drift_prescription_repository.dart';
import 'package:optical/features/orders/orders.dart';

import '../support/test_db.dart';

final day = DateTime(2026, 6, 10);

Prescription _rx({int sph = -125, String medicine = ''}) => Prescription(
  date: DateTime(2026, 6, 10, 15, 30),
  right: EyePrescription(sph: sph, cyl: -50, axis: 90, va: '6/6'),
  left: const EyePrescription(sph: -100, clSph: -75, addition: 150),
  pdRight: 315,
  pdLeft: 320,
  medicine: medicine,
);

void main() {
  late AppDatabase db;
  late DriftOrderRepository orders;
  late DriftPrescriptionRepository repo;
  late String userId;

  Future<Order> newOrder({
    OrderStatus status = OrderStatus.ordered,
    Prescription? prescription,
  }) => orders.create(
    customerId: 'c1',
    orderDate: day,
    status: status,
    totalAmount: 100000,
    prescription: prescription,
    receivedBy: userId,
  );

  setUp(() async {
    db = inMemoryDb();
    orders = DriftOrderRepository(db, clock: () => day);
    repo = DriftPrescriptionRepository(db, clock: () => day);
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
    await DriftCustomerRepository(db).save(
      const Customer(
        id: 'c1',
        salutation: Salutation.mr,
        fullName: 'Ravi Kumar',
        phone1: '9876543210',
        ageGroup: AgeGroup.adult,
      ),
    );
  });
  tearDown(() => db.close());

  test('an order has none until one is saved', () async {
    final o = await newOrder();
    expect(await repo.getForOrder(o.id), isNull);
  });

  test(
    'saves and reads back every field, with the total PD worked out',
    () async {
      final o = await newOrder();
      await repo.save(o.id, _rx(medicine: '  Drops  '), UserRole.staff);

      final back = (await repo.getForOrder(o.id))!;
      expect(back.date, DateTime(2026, 6, 10)); // date only
      expect(back.right.sph, -125);
      expect(back.right.cyl, -50);
      expect(back.right.axis, 90);
      expect(back.right.va, '6/6');
      expect(back.left.clSph, -75);
      expect(back.left.addition, 150);
      expect(back.left.nearSph, 50);
      expect(back.pdRight, 315);
      expect(back.pdTotal, 635);
      expect(back.medicine, 'Drops');
      expect(back.notes, '');
    },
  );

  test(
    'saving again changes the one prescription, it does not add another',
    () async {
      final o = await newOrder();
      await repo.save(o.id, _rx(), UserRole.staff);
      await repo.save(o.id, _rx(sph: -300), UserRole.staff);
      expect((await repo.getForOrder(o.id))!.right.sph, -300);
      final rows = await db.select(db.prescriptions).get();
      expect(rows, hasLength(1));
    },
  );

  test('saving an empty one removes it, softly', () async {
    final o = await newOrder();
    await repo.save(o.id, _rx(), UserRole.staff);
    await repo.save(o.id, Prescription.blank(day), UserRole.staff);
    expect(await repo.getForOrder(o.id), isNull);
    final rows = await db.select(db.prescriptions).get();
    expect(rows.single.deletedAt, isNotNull);

    // And a new one can be added after.
    await repo.save(o.id, _rx(), UserRole.staff);
    expect(await repo.getForOrder(o.id), isNotNull);
  });

  test('saving an empty one for an order without one does nothing', () async {
    final o = await newOrder();
    await repo.save(o.id, Prescription.blank(day), UserRole.staff);
    expect(await db.select(db.prescriptions).get(), isEmpty);
  });

  test('an order made with one stores it in the same go', () async {
    final o = await newOrder(prescription: _rx());
    expect((await repo.getForOrder(o.id))!.right.sph, -125);
    // An empty one is not stored.
    final o2 = await newOrder(prescription: Prescription.blank(day));
    expect(await repo.getForOrder(o2.id), isNull);
  });

  test('it follows the order\'s edit rules', () async {
    final delivered = await newOrder(status: OrderStatus.ready);
    await orders.changeStatus(
      delivered.id,
      OrderStatus.delivered,
      UserRole.staff,
    );
    await expectLater(
      repo.save(delivered.id, _rx(), UserRole.staff),
      throwsA(isA<DomainException>()),
    );
    // The Owner may still correct a delivered order.
    await repo.save(delivered.id, _rx(), UserRole.owner);
    expect(await repo.getForOrder(delivered.id), isNotNull);

    final cancelled = await newOrder();
    await orders.changeStatus(
      cancelled.id,
      OrderStatus.cancelled,
      UserRole.staff,
    );
    await expectLater(
      repo.save(cancelled.id, _rx(), UserRole.owner),
      throwsA(isA<DomainException>()),
    );

    await expectLater(
      repo.save('missing', _rx(), UserRole.owner),
      throwsA(isA<DomainException>()),
    );
  });

  test('the watch emits as it changes', () async {
    final o = await newOrder();
    final seen = <int?>[];
    final sub = repo.watchForOrder(o.id).listen((p) => seen.add(p?.right.sph));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await repo.save(o.id, _rx(), UserRole.staff);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();
    expect(seen, [null, -125]);
  });

  test(
    'a database from before prescriptions existed gains the table on open',
    () async {
      final dir = await Directory.systemTemp.createTemp('optical-rx-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/old.sqlite');

      // The test database in setUp is open too; this one has its own file.
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(
        () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
      );

      // Open once to lay out the schema, then take the table away, as in a
      // file made by the first release.
      var old = AppDatabase(NativeDatabase(file));
      await old.customStatement('DROP TABLE prescriptions');
      await old.close();

      old = AppDatabase(NativeDatabase(file));
      addTearDown(old.close);
      final tables =
          (await old
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'table'",
                  )
                  .get())
              .map((r) => r.read<String>('name'));
      expect(tables, contains('prescriptions'));
      expect(await old.select(old.prescriptions).get(), isEmpty);
      // Its index comes back with it, and the schema version did not move.
      final index = await old
          .customSelect(
            "SELECT name FROM sqlite_master WHERE name = 'idx_prescriptions_order_id'",
          )
          .get();
      expect(index, hasLength(1));
      final version = await old.customSelect('PRAGMA user_version').getSingle();
      expect(version.data.values.first, 1);
    },
  );
}
