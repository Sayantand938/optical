import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals;

import '../../../core/core.dart';
import '../../../core/database/database.dart';
import '../domain/person.dart';
import 'archive_guard.dart';

/// Everything customers and consultants share on the database side: search,
/// order counts, lookup, upsert, duplicate check and the soft-delete archive.
/// A subclass supplies its table, how a row becomes an entity, and the
/// companions that write one.
///
/// Both tables have the same name, phone and `SyncColumns` columns, so the
/// shared queries find them by name instead of repeating the code per table.
abstract class DriftPersonRepository<
  T extends Person,
  Tbl extends Table,
  Row extends DataClass
> {
  DriftPersonRepository(this.db, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;

  final AppDatabase db;
  final DateTime Function() now;

  TableInfo<Tbl, Row> get table;

  /// The `orders` column that points at this kind of person.
  String get orderColumnName;

  /// The word used in error messages ("customer", "consultant").
  String get noun;

  GeneratedColumn<String> Function($OrdersTable o) get orderColumn;

  T toEntity(Row row);

  /// Insert-or-update companion for [person] stamped [at].
  Insertable<Row> upsertCompanion(T person, DateTime at);

  /// Companion that marks a row archived at [at].
  Insertable<Row> archivedCompanion(DateTime at);

  GeneratedColumn<String> _text(String column) =>
      table.columnsByName[column]! as GeneratedColumn<String>;

  GeneratedColumn<DateTime> get _deletedAt =>
      table.columnsByName['deleted_at']! as GeneratedColumn<DateTime>;

  Stream<List<T>> watchAll({String query = ''}) {
    final q = query.trim();
    final stmt = db.select(table)
      ..where((_) => _deletedAt.isNull())
      ..orderBy([
        (_) => OrderingTerm.asc(_text('full_name').collate(Collate.noCase)),
      ]);
    if (q.isNotEmpty) {
      final like = '%${escapeLike(q)}%';
      stmt.where(
        (_) =>
            _text('full_name').like(like, escapeChar: r'\') |
            _text('phone1').like(like, escapeChar: r'\') |
            _text('phone2').like(like, escapeChar: r'\'),
      );
    }
    return stmt
        .watch()
        .map((rows) => rows.map(toEntity).toList())
        .distinct(listEquals);
  }

  Stream<Map<String, int>> watchOrderCounts() => db
      .customSelect(
        'SELECT $orderColumnName AS person_id, COUNT(*) AS n FROM orders '
        'WHERE deleted_at IS NULL AND $orderColumnName IS NOT NULL '
        'GROUP BY $orderColumnName',
        readsFrom: {db.orders},
      )
      .watch()
      .map(
        (rows) => {
          for (final r in rows) r.read<String>('person_id'): r.read<int>('n'),
        },
      );

  Future<T?> getById(String id) async {
    final row = await (db.select(
      table,
    )..where((_) => _text('id').equals(id))).getSingleOrNull();
    return row == null ? null : toEntity(row);
  }

  Stream<T?> watchById(String id) =>
      (db.select(table)..where((_) => _text('id').equals(id)))
          .watchSingleOrNull()
          .map((r) => r == null ? null : toEntity(r));

  /// Inserts or updates by `id` in one statement.
  Future<void> save(T person) =>
      db.into(table).insertOnConflictUpdate(upsertCompanion(person, now()));

  Future<List<T>> findDuplicates({
    required String fullName,
    required String phone,
    String? excludeId,
  }) async {
    final rows =
        await (db.select(table)..where(
              (_) =>
                  _deletedAt.isNull() &
                  _text('full_name')
                      .lower()
                      .equals(fullName.trim().toLowerCase()) &
                  _text('phone1').equals(phone.trim()),
            ))
            .get();
    return rows.map(toEntity).where((p) => p.id != excludeId).toList();
  }

  Future<void> archive(String id, UserRole role) async {
    await ensureCanArchive(
      db,
      role,
      noun: noun,
      id: id,
      orderColumn: orderColumn,
    );
    await (db.update(
      table,
    )..where((_) => _text('id').equals(id))).write(archivedCompanion(now()));
  }
}
