import 'package:flutter_test/flutter_test.dart';

import '../support/test_db.dart';

void main() {
  test(
    'foreign key indexes exist and the order list query uses them',
    () async {
      final db = inMemoryDb();
      addTearDown(db.close);

      final names =
          (await db
                  .customSelect(
                    "SELECT name FROM sqlite_master WHERE type = 'index'",
                  )
                  .get())
              .map((r) => r.read<String>('name'))
              .toSet();
      expect(
        names,
        containsAll([
          'idx_orders_customer_id',
          'idx_orders_consultant_id',
          'idx_payments_order_id',
        ]),
      );

      Future<String> plan(String sql) async =>
          (await db.customSelect('EXPLAIN QUERY PLAN $sql').get())
              .map((r) => r.read<String>('detail'))
              .join('\n');

      expect(
        await plan('SELECT SUM(amount) FROM payments WHERE order_id = \'x\''),
        contains('idx_payments_order_id'),
      );
      expect(
        await plan('SELECT 1 FROM orders WHERE customer_id = \'x\''),
        contains('idx_orders_customer_id'),
      );
    },
  );
}
