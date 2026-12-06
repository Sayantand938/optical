import 'package:drift/drift.dart';

import '../../../core/core.dart';
import '../../../core/database/database.dart';
import '../../auth/auth.dart';

/// The rules for archiving a customer or consultant: only the Owner may, and
/// not while an order that references them is still open. [orderColumn]
/// picks the order column that points at them. Throws a `DomainException`.
Future<void> ensureCanArchive(
  AppDatabase db,
  UserRole role, {
  required String noun,
  required String id,
  required GeneratedColumn<String> Function($OrdersTable o) orderColumn,
}) async {
  if (!Permissions(role).canArchiveRecords) {
    throw const DomainException('Only the Owner can archive records');
  }
  final open =
      await (db.select(db.orders)
            ..where(
              (o) =>
                  orderColumn(o).equals(id) &
                  o.deletedAt.isNull() &
                  o.status.isNotInValues(OrderStatus.closed),
            )
            ..limit(1))
          .getSingleOrNull();
  if (open != null) {
    throw DomainException(
      'This $noun has an order that is not yet Delivered or Cancelled',
    );
  }
}
