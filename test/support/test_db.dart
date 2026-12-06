import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:optical/core/database/database.dart';
import 'package:optical/core/core.dart';

AppDatabase inMemoryDb() => AppDatabase(NativeDatabase.memory());

/// Inserts a minimal order directly, since order repositories come later.
Future<void> insertOrder(
  AppDatabase db, {
  required int number,
  required String customerId,
  String? consultantId,
  OrderStatus status = OrderStatus.ordered,
}) => db
    .into(db.orders)
    .insert(
      OrdersCompanion.insert(
        number: number,
        customerId: customerId,
        consultantId: Value(consultantId),
        orderDate: DateTime(2026, 1, 1),
        status: status,
        totalAmount: 100000,
      ),
    );
