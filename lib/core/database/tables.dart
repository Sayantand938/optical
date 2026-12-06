import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../enums.dart';

const _uuid = Uuid();

/// New random UUID v4 primary key.
String newId() => _uuid.v4();

/// Sync-ready columns shared by every table: UUID key, timestamps and a
/// soft-delete marker.
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(newId)();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('UserRow')
class Users extends Table with SyncColumns {
  TextColumn get username => text().unique()();
  TextColumn get displayName => text()();
  TextColumn get passwordHash => text()();
  TextColumn get role => textEnum<UserRole>()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

@DataClassName('CustomerRow')
class Customers extends Table with SyncColumns {
  TextColumn get salutation => textEnum<Salutation>()();
  TextColumn get fullName => text()();
  TextColumn get phone1 => text()();
  TextColumn get phone2 => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get gender => textEnum<Gender>().nullable()();
  TextColumn get ageGroup => textEnum<AgeGroup>()();
}

@DataClassName('ConsultantRow')
class Consultants extends Table with SyncColumns {
  TextColumn get salutation => textEnum<Salutation>()();
  TextColumn get fullName => text()();
  TextColumn get phone1 => text()();
  TextColumn get phone2 => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get gender => textEnum<Gender>().nullable()();
  TextColumn get role => textEnum<ConsultantRole>()();
}

/// Money columns are integer paise. The order number is a local sequence
/// shown as `ORD-0001`; the UUID stays the real identity.
@DataClassName('OrderRow')
class Orders extends Table with SyncColumns {
  IntColumn get number => integer().unique()();
  TextColumn get customerId => text().references(Customers, #id)();
  TextColumn get consultantId =>
      text().nullable().references(Consultants, #id)();
  DateTimeColumn get orderDate => dateTime()();
  DateTimeColumn get promisedDate => dateTime().nullable()();
  TextColumn get status => textEnum<OrderStatus>()();
  DateTimeColumn get deliveredAt => dateTime().nullable()();
  IntColumn get totalAmount => integer()();
}

@DataClassName('PaymentRow')
class Payments extends Table with SyncColumns {
  TextColumn get orderId => text().references(Orders, #id)();
  IntColumn get amount => integer()();
  DateTimeColumn get paidAt => dateTime()();
  TextColumn get method => textEnum<PaymentMethod>()();
  TextColumn get receivedBy => text().references(Users, #id)();
}
