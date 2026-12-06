import 'package:drift/drift.dart';

import '../../../core/core.dart';
import '../../../core/database/database.dart';
import '../domain/order_rules.dart';
import '../domain/prescription.dart';
import '../domain/prescription_repository.dart';
import 'prescription_rows.dart';

class DriftPrescriptionRepository implements PrescriptionRepository {
  DriftPrescriptionRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  SimpleSelectStatement<$PrescriptionsTable, PrescriptionRow> _live(
    String orderId,
  ) => _db.select(_db.prescriptions)
    ..where((p) => p.orderId.equals(orderId) & p.deletedAt.isNull())
    ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
    ..limit(1);

  @override
  Stream<Prescription?> watchForOrder(String orderId) =>
      _live(orderId)
          .watchSingleOrNull()
          .map((r) => r == null ? null : toPrescription(r));

  @override
  Future<Prescription?> getForOrder(String orderId) async {
    final r = await _live(orderId).getSingleOrNull();
    return r == null ? null : toPrescription(r);
  }

  @override
  Future<void> save(String orderId, Prescription prescription, UserRole role) =>
      _db.transaction(() async {
        final order = await (_db.select(
          _db.orders,
        )..where((o) => o.id.equals(orderId))).getSingleOrNull();
        if (order == null) throw const DomainException('Order not found');
        if (!OrderRules.canEdit(order.status, role)) {
          throw const DomainException('This order can no longer be edited');
        }
        final existing = await _live(orderId).getSingleOrNull();
        final now = _now();
        if (prescription.isEmpty) {
          if (existing == null) return;
          await (_db.update(
            _db.prescriptions,
          )..where((p) => p.id.equals(existing.id))).write(
            PrescriptionsCompanion(
              deletedAt: Value(now),
              updatedAt: Value(now),
            ),
          );
          return;
        }
        final values = prescriptionValues(prescription);
        if (existing == null) {
          await _db
              .into(_db.prescriptions)
              .insert(values.copyWith(orderId: Value(orderId)));
        } else {
          await (_db.update(_db.prescriptions)
                ..where((p) => p.id.equals(existing.id)))
              .write(values.copyWith(updatedAt: Value(now)));
        }
      });
}

/// Inside the transaction that creates an order: stores its prescription.
Future<void> insertPrescription(
  AppDatabase db,
  String orderId,
  Prescription prescription,
) => db
    .into(db.prescriptions)
    .insert(prescriptionValues(prescription).copyWith(orderId: Value(orderId)));
