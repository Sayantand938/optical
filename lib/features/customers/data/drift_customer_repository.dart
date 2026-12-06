import 'package:drift/drift.dart';

import '../../../core/core.dart';
import '../../../core/database/database.dart';
import '../../people/data/drift_person_repository.dart';
import '../domain/customer.dart';
import '../domain/customer_repository.dart';

class DriftCustomerRepository
    extends DriftPersonRepository<Customer, $CustomersTable, CustomerRow>
    implements CustomerRepository {
  DriftCustomerRepository(super.db, {super.clock});

  @override
  TableInfo<$CustomersTable, CustomerRow> get table => db.customers;

  @override
  String get orderColumnName => 'customer_id';

  @override
  String get noun => 'customer';

  @override
  GeneratedColumn<String> Function($OrdersTable o) get orderColumn =>
      (o) => o.customerId;

  @override
  Customer toEntity(CustomerRow r) => Customer(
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
  Insertable<CustomerRow> upsertCompanion(Customer c, DateTime at) =>
      CustomersCompanion(
        id: Value(c.id),
        salutation: Value(c.salutation),
        fullName: Value(c.fullName.trim()),
        phone1: Value(c.phone1.trim()),
        phone2: Value(blankToNull(c.phone2)),
        address: Value(blankToNull(c.address)),
        gender: Value(c.gender),
        ageGroup: Value(c.ageGroup),
        updatedAt: Value(at),
      );

  @override
  Insertable<CustomerRow> archivedCompanion(DateTime at) =>
      CustomersCompanion(deletedAt: Value(at), updatedAt: Value(at));
}
