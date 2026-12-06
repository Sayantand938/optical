import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../enums.dart';
import 'database_location.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Users, Customers, Consultants, Orders, Payments, Prescriptions],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: databaseName,
              native: DriftNativeOptions(
                databasePath: () async => (await databaseFile()).path,
              ),
            ),
      );

  @override
  int get schemaVersion => 1;

  /// Indexes on the foreign keys the lists and archive checks filter by.
  ///
  /// Created on every open with `IF NOT EXISTS` instead of through a schema
  /// bump, because a restore needs the backup's `user_version` to equal the
  /// current one: bumping it would make every existing backup unrestorable.
  /// They hold no data, so a restored file without them just gets them here.
  static const _indexes = [
    'CREATE INDEX IF NOT EXISTS idx_orders_customer_id '
        'ON orders (customer_id)',
    'CREATE INDEX IF NOT EXISTS idx_orders_consultant_id '
        'ON orders (consultant_id)',
    'CREATE INDEX IF NOT EXISTS idx_payments_order_id '
        'ON payments (order_id)',
    'CREATE INDEX IF NOT EXISTS idx_prescriptions_order_id '
        'ON prescriptions (order_id)',
  ];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Prescriptions arrived after the first release. Like the indexes, the
      // table is created here (drift writes `IF NOT EXISTS`) instead of by a
      // schema bump, so backups made before it stay restorable and a restored
      // one just gets an empty table.
      await createMigrator().createTable(prescriptions);
      for (final statement in _indexes) {
        await customStatement(statement);
      }
    },
  );
}
