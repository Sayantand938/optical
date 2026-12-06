import 'package:drift/drift.dart';

/// Writes shared by every table that uses the `SyncColumns` mixin. Rows are
/// never hard-deleted: archiving sets `deleted_at` (and `updated_at`).
extension SyncWrites on GeneratedDatabase {
  /// Archives the rows of [table] that match [where], stamping them [at].
  /// Returns how many rows changed.
  Future<int> softDelete<T extends Table, R>(
    TableInfo<T, R> table,
    Expression<bool> Function(T table) where,
    DateTime at,
  ) => (update(table)..where(where)).write(
    RawValuesInsertable<R>({
      'deleted_at': Variable<DateTime>(at),
      'updated_at': Variable<DateTime>(at),
    }),
  );
}
