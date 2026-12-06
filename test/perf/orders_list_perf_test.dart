// The SQL below is full of single-quoted literals, so double quotes are clearer.
// ignore_for_file: prefer_single_quotes

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/database/database.dart';

import '../support/test_db.dart';

/// Skipped unless `PERF=1` is set: `PERF=1 flutter test test/perf`. Prints
/// timings for the orders list query on 10,000 orders; asserts only that the
/// two query shapes agree.
final _skip = Platform.environment['PERF'] == null ? 'set PERF=1 to run' : null;

void main() {
  late AppDatabase db;

  setUp(() async {
    if (_skip != null) return;
    db = inMemoryDb();
    await db.transaction(() async {
      await db.customStatement(
        "INSERT INTO users (id, username, display_name, password_hash, role, is_active, created_at, updated_at) "
        "VALUES ('u','u','U','x','owner',1,0,0)",
      );
      for (var c = 0; c < 500; c++) {
        await db.customStatement(
          "INSERT INTO customers (id, salutation, full_name, phone1, age_group, created_at, updated_at) "
          "VALUES ('c$c','mr','Customer $c','9${c.toString().padLeft(9, '0')}','adult',0,0)",
        );
      }
      for (var o = 1; o <= 10000; o++) {
        await db.customStatement(
          "INSERT INTO orders (id, number, customer_id, order_date, status, total_amount, created_at, updated_at) "
          "VALUES ('o$o',$o,'c${o % 500}',0,'ordered',100000,0,0)",
        );
        for (var k = 0; k < 3; k++) {
          await db.customStatement(
            "INSERT INTO payments (id, order_id, amount, paid_at, method, received_by, created_at, updated_at) "
            "VALUES ('p$o-$k','o$o',10000,0,'cash','u',0,0)",
          );
        }
      }
    });
  });
  tearDown(() async {
    if (_skip == null) await db.close();
  });

  const correlated = '''
SELECT o.id, COALESCE((SELECT SUM(p.amount) FROM payments p
  WHERE p.order_id = o.id AND p.deleted_at IS NULL), 0) AS paid
FROM orders o WHERE o.deleted_at IS NULL %WHERE% ORDER BY o.number DESC''';
  const grouped = '''
SELECT o.id, COALESCE(p.paid, 0) AS paid FROM orders o
LEFT JOIN (SELECT order_id, SUM(amount) AS paid FROM payments
  WHERE deleted_at IS NULL GROUP BY order_id) p ON p.order_id = o.id
WHERE o.deleted_at IS NULL %WHERE% ORDER BY o.number DESC''';

  Future<int> time(String sql) async {
    final sw = Stopwatch()..start();
    for (var i = 0; i < 5; i++) {
      await db.customSelect(sql).get();
    }
    return sw.elapsedMilliseconds ~/ 5;
  }

  for (final where in ['', "AND o.customer_id = 'c7'"]) {
    test(
      'orders list ${where.isEmpty ? 'unfiltered' : 'one customer'}',
      skip: _skip,
      () async {
        final a = await db
            .customSelect(correlated.replaceAll('%WHERE%', where))
            .get();
        final b = await db
            .customSelect(grouped.replaceAll('%WHERE%', where))
            .get();
        expect(
          {for (final r in a) r.read<String>('id'): r.read<int>('paid')},
          {for (final r in b) r.read<String>('id'): r.read<int>('paid')},
        );
        // ignore: avoid_print
        print(
          '[$where] correlated ${await time(correlated.replaceAll('%WHERE%', where))} ms, '
          'grouped ${await time(grouped.replaceAll('%WHERE%', where))} ms',
        );
      },
    );
  }
}
