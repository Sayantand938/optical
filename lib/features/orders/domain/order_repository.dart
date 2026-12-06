import '../../../core/core.dart';
import 'order.dart';
import 'prescription.dart';

/// Operations take the acting [UserRole] so owner-only rules are enforced
/// in one place, whatever UI calls them. Rule violations throw
/// `DomainException`.
abstract interface class OrderRepository {
  /// Newest first. Archived customers' orders are included.
  Stream<List<OrderListItem>> watchList(OrderFilter filter);

  /// Emits `null` if the order does not exist.
  Stream<OrderDetail?> watchDetail(String orderId);

  /// The number a new order gets when none is typed: one more than the
  /// highest in use, or 1 for the first order.
  Future<int> nextNumber();

  /// A non-empty [prescription] is stored with the order, in the same
  /// transaction.
  ///
  /// [number] is the shop's own order id. Left out, the order gets
  /// [nextNumber]. It must be a positive number no other order uses.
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
  });

  /// Customer and consultant are locked after save.
  Future<void> updateDetails(
    String orderId, {
    required DateTime orderDate,
    DateTime? promisedDate,
    required int totalAmount,
    required UserRole role,
  });

  Future<void> changeStatus(String orderId, OrderStatus to, UserRole role);

  /// Owner only, and only while the order is Delivered.
  Future<void> setDeliveredAt(String orderId, DateTime at, UserRole role);

  Future<void> addPayment(
    String orderId,
    PaymentDraft draft,
    String receivedBy,
  );

  /// Owner only.
  Future<void> updatePayment(
    String paymentId,
    PaymentDraft draft,
    UserRole role,
  );

  /// Owner only. Soft delete.
  Future<void> deletePayment(String paymentId, UserRole role);
}
