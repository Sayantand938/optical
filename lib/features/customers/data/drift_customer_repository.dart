import 'package:drift/drift.dart';

import '../../../core/database/database.dart';
import '../../../core/core.dart';
import '../../people/data/archive_guard.dart';
import '../domain/customer.dart';
import '../domain/customer_repository.dart';

class DriftCustomerRepository implements CustomerRepository {
  DriftCustomerRepository(this._db);
  final AppDatabase _db;

  static Customer _toEntity(CustomerRow r) => Customer(
    id: r.id,
    salutation: r.salutation,
    fullName: r.fullName,
    phone1: r.phone1,
    phone2: r.phone2,
    address: r.address,
    gender: r.gender,
    ageGroup: r.ageGroup,
  );

  @override
  Stream<List<Customer>> watchAll({String query = ''}) {
    final q = query.trim();
    final stmt = _db.select(_db.customers)
      ..where((c) => c.deletedAt.isNull())
      ..orderBy([(c) => OrderingTerm.asc(c.fullName.collate(Collate.noCase))]);
    if (q.isNotEmpty) {
      stmt.where(
        (c) =>
            c.fullName.contains(q) |
            c.phone1.contains(q) |
            c.phone2.contains(q),
      );
    }
    return stmt.watch().map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Stream<Map<String, int>> watchOrderCounts() => _db
      .customSelect(
        'SELECT customer_id, COUNT(*) AS n FROM orders '
        'WHERE deleted_at IS NULL GROUP BY customer_id',
        readsFrom: {_db.orders},
      )
      .watch()
      .map(
        (rows) => {
          for (final r in rows) r.read<String>('customer_id'): r.read<int>('n'),
        },
      );

  @override
  Future<Customer?> getById(String id) async {
    final row = await (_db.select(
      _db.customers,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<void> save(Customer c) async {
    final exists = await getById(c.id) != null;
    if (exists) {
      await (_db.update(_db.customers)..where((r) => r.id.equals(c.id))).write(
        CustomersCompanion(
          salutation: Value(c.salutation),
          fullName: Value(c.fullName.trim()),
          phone1: Value(c.phone1.trim()),
          phone2: Value(blankToNull(c.phone2)),
          address: Value(blankToNull(c.address)),
          gender: Value(c.gender),
          ageGroup: Value(c.ageGroup),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } else {
      await _db
          .into(_db.customers)
          .insert(
            CustomersCompanion.insert(
              id: Value(c.id),
              salutation: c.salutation,
              fullName: c.fullName.trim(),
              phone1: c.phone1.trim(),
              phone2: Value(blankToNull(c.phone2)),
              address: Value(blankToNull(c.address)),
              gender: Value(c.gender),
              ageGroup: c.ageGroup,
            ),
          );
    }
  }

  @override
  Future<List<Customer>> findDuplicates({
    required String fullName,
    required String phone,
    String? excludeId,
  }) async {
    final rows =
        await (_db.select(_db.customers)..where(
              (c) =>
                  c.deletedAt.isNull() &
                  c.fullName.lower().equals(fullName.trim().toLowerCase()) &
                  c.phone1.equals(phone.trim()),
            ))
            .get();
    return rows.where((r) => r.id != excludeId).map(_toEntity).toList();
  }

  @override
  Future<void> archive(String id, UserRole role) async {
    await ensureCanArchive(
      _db,
      role,
      noun: 'customer',
      id: id,
      orderColumn: (o) => o.customerId,
    );
    final now = DateTime.now();
    await (_db.update(_db.customers)..where((c) => c.id.equals(id))).write(
      CustomersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
