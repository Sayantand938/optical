import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals;

import '../../../core/core.dart';
import '../../../core/database/database.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';
import '../domain/order_repository.dart';
import '../domain/order_rules.dart';
import '../domain/prescription.dart';
import 'drift_prescription_repository.dart' show insertPrescription;

class DriftOrderRepository implements OrderRepository {
  DriftOrderRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  static Order _toOrder(OrderRow r) => Order(
    id: r.id,
    number: r.number,
    customerId: r.customerId,
    consultantId: r.consultantId,
    orderDate: r.orderDate,
    promisedDate: r.promisedDate,
    status: r.status,
    deliveredAt: r.deliveredAt,
    totalAmount: r.totalAmount,
  );

  static Payment _toPayment(PaymentRow r) => Payment(
    id: r.id,
    orderId: r.orderId,
    amount: r.amount,
    paidAt: r.paidAt,
    method: r.method,
    receivedBy: r.receivedBy,
  );

  // ---- reads -------------------------------------------------------------

  @override
  Stream<List<OrderListItem>> watchList(OrderFilter filter) {
    final where = <String>['o.deleted_at IS NULL'];
    final vars = <Variable>[];
    var orderBy = 'o.number DESC';
    Variable<int>? exactNumber;

    final q = filter.query.trim();
    if (q.isNotEmpty) {
      final like = '%${escapeLike(q)}%';
      final parts = [
        "c.full_name LIKE ? ESCAPE '\\'",
        "c.phone1 LIKE ? ESCAPE '\\'",
        "c.phone2 LIKE ? ESCAPE '\\'",
      ];
      vars.addAll([for (var i = 0; i < 3; i++) Variable<String>(like)]);
      // "ORD-0042", "0042" and "42" all find order 42 (and 142, 420, ...).
      final digits = q
          .replaceFirst(RegExp(r'^ord-?', caseSensitive: false), '')
          .replaceFirst(RegExp(r'^0+'), '');
      if (RegExp(r'^\d+$').hasMatch(digits)) {
        parts.add("CAST(o.number AS TEXT) LIKE ? ESCAPE '\\'");
        vars.add(Variable<String>('%$digits%'));
        // "42" also finds 142 and 420, but order 42 itself comes first.
        final n = int.tryParse(digits);
        if (n != null) {
          exactNumber = Variable<int>(n);
          orderBy = '(o.number = ?) DESC, o.number DESC';
        }
      }
      where.add('(${parts.join(' OR ')})');
    }
    if (filter.status != null) {
      where.add('o.status = ?');
      vars.add(Variable<String>(filter.status!.name));
    }
    if (filter.customerId != null) {
      where.add('o.customer_id = ?');
      vars.add(Variable<String>(filter.customerId!));
    }
    if (filter.consultantId != null) {
      where.add('o.consultant_id = ?');
      vars.add(Variable<String>(filter.consultantId!));
    }
    if (filter.overdueOnly) {
      const statuses = OrderRules.overdueStatuses;
      where.add(
        'o.promised_date IS NOT NULL AND o.promised_date < ? '
        'AND o.status IN (${List.filled(statuses.length, '?').join(', ')})',
      );
      vars.add(Variable<DateTime>(dateOnly(_now())));
      vars.addAll([for (final s in statuses) Variable<String>(s.name)]);
    }

    final sql =
        '''
SELECT o.*, c.full_name AS customer_name, c.phone1 AS customer_phone,
  k.full_name AS consultant_name,
  COALESCE((SELECT SUM(p.amount) FROM payments p
            WHERE p.order_id = o.id AND p.deleted_at IS NULL), 0) AS paid
FROM orders o JOIN customers c ON c.id = o.customer_id
LEFT JOIN consultants k ON k.id = o.consultant_id
WHERE ${where.join(' AND ')}
ORDER BY $orderBy''';

    return _db
        .customSelect(
          sql,
          variables: [...vars, ?exactNumber],
          readsFrom: {_db.orders, _db.customers, _db.consultants, _db.payments},
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              OrderListItem(
                order: _toOrder(_db.orders.map(r.data)),
                customerName: r.read<String>('customer_name'),
                customerPhone: r.read<String>('customer_phone'),
                paid: r.read<int>('paid'),
                consultantName: r.read<String?>('consultant_name'),
              ),
          ],
        )
        // Any write to the four tables re-runs the query; only pass on a
        // result that is actually different.
        .distinct(listEquals);
  }

  @override
  Stream<OrderDetail?> watchDetail(String orderId) => _db
      .customSelect(
        'SELECT id FROM orders WHERE id = ?',
        variables: [Variable<String>(orderId)],
        readsFrom: {_db.orders, _db.payments},
      )
      .watch()
      .asyncMap((_) => _loadDetail(orderId))
      // Writes to other orders re-run this too; equal details are dropped.
      .distinct();

  Future<OrderDetail?> _loadDetail(String orderId) async {
    final row =
        await (_db.select(_db.orders)
              ..where((o) => o.id.equals(orderId) & o.deletedAt.isNull()))
            .getSingleOrNull();
    if (row == null) return null;
    final payments =
        await (_db.select(_db.payments)
              ..where((p) => p.orderId.equals(orderId) & p.deletedAt.isNull())
              ..orderBy([
                (p) => OrderingTerm.asc(p.paidAt),
                (p) => OrderingTerm.asc(p.createdAt),
              ]))
            .get();
    return OrderDetail(
      order: _toOrder(row),
      payments: payments.map(_toPayment).toList(),
    );
  }

  Future<OrderDetail> _require(String orderId) async =>
      await _loadDetail(orderId) ??
      (throw const DomainException('Order not found'));

  // ---- writes ------------------------------------------------------------

  Future<int> _nextNumber() async {
    final max = await _db
        .customSelect('SELECT COALESCE(MAX(number), 0) AS m FROM orders')
        .getSingle();
    return max.read<int>('m') + 1;
  }

  @override
  Future<int> nextNumber() => _nextNumber();

  @override
  Future<Order> create({
    int? number,
    required String customerId,
    String? consultantId,
    required DateTime orderDate,
    DateTime? promisedDate,
    required OrderStatus status,
    required int totalAmount,
    PaymentDraft? firstPayment,
    Prescription? prescription,
    required String receivedBy,
  }) async {
    if (status == OrderStatus.cancelled) {
      throw const DomainException('A new order cannot start as Cancelled');
    }
    final totalError = OrderRules.totalError(totalAmount, 0);
    if (totalError != null) throw DomainException(totalError);
    if (firstPayment != null) {
      final e = OrderRules.paymentError(firstPayment.amount, 0, totalAmount);
      if (e != null) throw DomainException(e);
    }
    if (number != null && number < 1) {
      throw const DomainException('The order ID must be 1 or more');
    }
    return _db.transaction(() async {
      if (number != null) {
        final taken = await (_db.select(
          _db.orders,
        )..where((o) => o.number.equals(number))).getSingleOrNull();
        if (taken != null) {
          throw DomainException(
            'Order ID $number is already used. '
            'Pick another on the "Dates and status" step.',
          );
        }
      }
      final customer =
          await (_db.select(_db.customers)
                ..where((c) => c.id.equals(customerId) & c.deletedAt.isNull()))
              .getSingleOrNull();
      if (customer == null) {
        throw const DomainException('The customer was not found');
      }
      if (consultantId != null) {
        final consultant =
            await (_db.select(_db.consultants)..where(
                  (c) => c.id.equals(consultantId) & c.deletedAt.isNull(),
                ))
                .getSingleOrNull();
        if (consultant == null) {
          throw const DomainException('The consultant was not found');
        }
      }
      final id = newId();
      final OrderRow row;
      try {
        row = await _db
            .into(_db.orders)
            .insertReturning(
              OrdersCompanion.insert(
                id: Value(id),
                number: number ?? await _nextNumber(),
                customerId: customerId,
                consultantId: Value(consultantId),
                orderDate: dateOnly(orderDate),
                promisedDate: Value(
                  promisedDate == null ? null : dateOnly(promisedDate),
                ),
                status: status,
                totalAmount: totalAmount,
              ),
            );
      } on Exception catch (e) {
        // Lost a race for the number (another app instance, or a restore).
        // The error may arrive wrapped, so match on the message.
        if (e.toString().contains('UNIQUE constraint failed: orders.number')) {
          throw const DomainException(
            'That order ID was just taken. Pick another on the '
            '"Dates and status" step.',
          );
        }
        rethrow;
      }
      if (firstPayment != null) {
        await _insertPayment(id, firstPayment, receivedBy);
      }
      if (prescription != null && !prescription.isEmpty) {
        await insertPrescription(_db, id, prescription);
      }
      return _toOrder(row);
    });
  }

  @override
  Future<void> updateDetails(
    String orderId, {
    required DateTime orderDate,
    DateTime? promisedDate,
    required int totalAmount,
    required UserRole role,
  }) => _db.transaction(() async {
    final d = await _require(orderId);
    if (!OrderRules.canEdit(d.order.status, role)) {
      throw const DomainException('This order can no longer be edited');
    }
    final e = OrderRules.totalError(totalAmount, d.paid);
    if (e != null) throw DomainException(e);
    await _touch(
      orderId,
      OrdersCompanion(
        orderDate: Value(dateOnly(orderDate)),
        promisedDate: Value(
          promisedDate == null ? null : dateOnly(promisedDate),
        ),
        totalAmount: Value(totalAmount),
      ),
    );
  });

  @override
  Future<void> changeStatus(String orderId, OrderStatus to, UserRole role) =>
      _db.transaction(() async {
        final d = await _require(orderId);
        final e = OrderRules.transitionError(d.order.status, to, role);
        if (e != null) throw DomainException(e);
        await _touch(
          orderId,
          OrdersCompanion(
            status: Value(to),
            // Cancelling keeps the delivery date for the record; only moving
            // back down the chain clears it.
            deliveredAt: switch (to) {
              OrderStatus.delivered => Value(_now()),
              OrderStatus.cancelled => const Value.absent(),
              _ => const Value(null),
            },
          ),
        );
      });

  @override
  Future<void> setDeliveredAt(
    String orderId,
    DateTime at,
    UserRole role,
  ) async {
    if (!Permissions(role).canAdjustDeliveredAt) {
      throw const DomainException(
        'Only the Owner can adjust the delivery date',
      );
    }
    await _db.transaction(() async {
      final d = await _require(orderId);
      if (d.order.status != OrderStatus.delivered) {
        throw const DomainException('The order is not Delivered');
      }
      final e = OrderRules.deliveredAtError(at, d.order.orderDate);
      if (e != null) throw DomainException(e);
      await _touch(orderId, OrdersCompanion(deliveredAt: Value(at)));
    });
  }

  @override
  Future<void> addPayment(
    String orderId,
    PaymentDraft draft,
    String receivedBy,
  ) => _db.transaction(() async {
    final d = await _require(orderId);
    if (!OrderRules.canRecordPayment(d.order.status)) {
      throw const DomainException('A cancelled order cannot take payments');
    }
    final e = OrderRules.paymentError(
      draft.amount,
      d.paid,
      d.order.totalAmount,
    );
    if (e != null) throw DomainException(e);
    await _insertPayment(orderId, draft, receivedBy);
    await _touch(orderId, const OrdersCompanion());
  });

  @override
  Future<void> updatePayment(
    String paymentId,
    PaymentDraft draft,
    UserRole role,
  ) => _db.transaction(() async {
    final p = await _ownerPayment(paymentId, role);
    final d = await _require(p.orderId);
    final e = OrderRules.paymentError(
      draft.amount,
      d.paid - p.amount,
      d.order.totalAmount,
    );
    if (e != null) throw DomainException(e);
    await (_db.update(
      _db.payments,
    )..where((x) => x.id.equals(paymentId))).write(
      PaymentsCompanion(
        amount: Value(draft.amount),
        paidAt: Value(dateOnly(draft.paidAt)),
        method: Value(draft.method),
        updatedAt: Value(_now()),
      ),
    );
    await _touch(p.orderId, const OrdersCompanion());
  });

  @override
  Future<void> deletePayment(String paymentId, UserRole role) =>
      _db.transaction(() async {
        final p = await _ownerPayment(paymentId, role);
        final now = _now();
        await (_db.update(
          _db.payments,
        )..where((x) => x.id.equals(paymentId))).write(
          PaymentsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
        await _touch(p.orderId, const OrdersCompanion());
      });

  // ---- helpers -----------------------------------------------------------

  /// Loads a live payment after checking the role and that the ledger of its
  /// order is still open.
  Future<PaymentRow> _ownerPayment(String paymentId, UserRole role) async {
    if (!Permissions(role).canEditOrDeletePayments) {
      throw const DomainException(
        'Only the Owner can change recorded payments',
      );
    }
    final p =
        await (_db.select(_db.payments)
              ..where((x) => x.id.equals(paymentId) & x.deletedAt.isNull()))
            .getSingleOrNull();
    if (p == null) throw const DomainException('Payment not found');
    final d = await _require(p.orderId);
    if (!OrderRules.canRecordPayment(d.order.status)) {
      throw const DomainException('A cancelled order\'s ledger cannot change');
    }
    return p;
  }

  Future<void> _insertPayment(
    String orderId,
    PaymentDraft d,
    String receivedBy,
  ) => _db
      .into(_db.payments)
      .insert(
        PaymentsCompanion.insert(
          orderId: orderId,
          amount: d.amount,
          paidAt: dateOnly(d.paidAt),
          method: d.method,
          receivedBy: receivedBy,
        ),
      );

  Future<void> _touch(String orderId, OrdersCompanion changes) =>
      (_db.update(_db.orders)..where((o) => o.id.equals(orderId))).write(
        changes.copyWith(updatedAt: Value(_now())),
      );
}
